#!/usr/bin/env bash
#
#  Copyright (c) 2026 -         Jeong Han Lee
#
#  The program is free software: you can redistribute
#  it and/or modify it under the terms of the GNU General Public License
#  as published by the Free Software Foundation, either version 2 of the
#  License, or any newer version.
#
#  This program is distributed in the hope that it will be useful, but WITHOUT
#  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
#  FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for
#  more details.
#
#  You should have received a copy of the GNU General Public License along with
#  this program. If not, see https://www.gnu.org/licenses/gpl-2.0.txt
#
# Compares scripts/setEpicsEnv.sh (bash --posix and dash) and
# scripts/setEpicsEnv.zsh (zsh) against scripts/setEpicsEnv.bash (bash): the
# output, the status, the variables of the shell, and the variables that a
# child process receives. Each case runs in a new shell with a clean
# environment, on scratch trees with a small EpicsHostArch.pl.
#
# Usage: verify_set_epics_env.bash [<bash_script> [<sh_script> [<zsh_script>]]]
#
# The scratch directory is made under ${TMPDIR:-/tmp}; it is removed when
# every check passes and kept, with its path printed, otherwise.
# verify_set_epics_env_mutations.pl proves that the checks can fail.
#
# Exit status: 0 every check passes; 1 a check fails; 2 the test cannot run.

set -uo pipefail

SCRIPT_NAME="${0##*/}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_TOP="$(cd "${SCRIPT_DIR}/.." && pwd)"
BASH_TARGET="${1:-${REPO_TOP}/scripts/setEpicsEnv.bash}"
SH_TARGET="${2:-${REPO_TOP}/scripts/setEpicsEnv.sh}"
ZSH_TARGET="${3:-${REPO_TOP}/scripts/setEpicsEnv.zsh}"
readonly SCRIPT_NAME SCRIPT_DIR REPO_TOP BASH_TARGET SH_TARGET ZSH_TARGET
readonly ARCH="test-arch-64"

WORK=""
TREE1=""
TREE2=""
TREE_NOARCH=""
TREE_FAIL=""
TREE_BYTES=""
CHECKS_OK=0
CHECKS_FAIL=0

# Prints the variables of the shell, then those that a child process receives.
# shellcheck disable=SC2016
readonly DUMP_ENV='
printf "RC=%s\n" "${rc}"
printf "EPICS_PATH=%s\n" "${EPICS_PATH-UNSET}"
printf "EPICS_BASE=%s\n" "${EPICS_BASE-UNSET}"
printf "EPICS_MODULES=%s\n" "${EPICS_MODULES-UNSET}"
printf "EPICS_HOST_ARCH=%s\n" "${EPICS_HOST_ARCH-UNSET}"
printf "EPICS_ENV_SCRIPT=%s\n" "${EPICS_ENV_SCRIPT-UNSET}"
printf "PATH=%s\n" "${PATH-UNSET}"
printf "LD_LIBRARY_PATH=%s\n" "${LD_LIBRARY_PATH-UNSET}"
/usr/bin/env | LC_ALL=C /usr/bin/sed -n -E "s/^(EPICS_[A-Z_]*|PATH|LD_LIBRARY_PATH)=/CHILD &/p" | LC_ALL=C /usr/bin/sort
'

function die {
    printf '%s: %s\n' "${SCRIPT_NAME}" "$1" >&2
    exit 2
}

function cleanup {
    if [[ "${CHECKS_FAIL}" -eq 0 && -n "${WORK}" && -d "${WORK}" ]]; then
        rm -rf -- "${WORK}"
    fi
}
trap cleanup EXIT

function check {
    local label="$1"
    shift
    if "$@"; then
        printf 'PASS: %s\n' "${label}"
        CHECKS_OK=$((CHECKS_OK + 1))
    else
        printf 'FAIL: %s\n' "${label}" >&2
        CHECKS_FAIL=$((CHECKS_FAIL + 1))
    fi
}

# Makes one tree with the three scripts. The mode selects its EpicsHostArch.pl:
# ok prints ARCH, fail exits 1, no_arch has none.
function make_tree {
    local dir="$1"
    local mode="$2"

    mkdir -p "${dir}/base/startup" "${dir}/modules/pvxs/bin" "${dir}/modules/pmac/bin" || die "cannot create ${dir}"
    cp "${BASH_TARGET}" "${dir}/setEpicsEnv.bash" || die "cannot copy ${BASH_TARGET}"
    cp "${SH_TARGET}" "${dir}/setEpicsEnv.sh" || die "cannot copy ${SH_TARGET}"
    cp "${ZSH_TARGET}" "${dir}/setEpicsEnv.zsh" || die "cannot copy ${ZSH_TARGET}"
    case "${mode}" in
        ok) printf 'print "%s\\n";\n' "${ARCH}" > "${dir}/base/startup/EpicsHostArch.pl" ;;
        fail) printf 'exit 1;\n' > "${dir}/base/startup/EpicsHostArch.pl" ;;
        no_arch) ;;
        *) die "unknown tree mode: ${mode}" ;;
    esac
}

# Runs the commands in $3 with the shell $1 in a clean environment and keeps
# their output in the file $2 of the scratch directory.
function capture {
    local shell="$1"
    local out_file="${WORK}/$2"
    local commands="$3"
    local -a shell_command

    case "${shell}" in
        bash) shell_command=(bash -c) ;;
        posix) shell_command=(bash --posix -c) ;;
        dash) shell_command=(dash -c) ;;
        zsh) shell_command=(zsh -f -c) ;;
        *) die "unknown shell: ${shell}" ;;
    esac
    env -i PATH="/usr/bin:/bin" HOME="${WORK}" LINKS="${WORK}/links" \
        TREE1="${TREE1}" TREE2="${TREE2}" TREE_NOARCH="${TREE_NOARCH}" TREE_FAIL="${TREE_FAIL}" TREE_BYTES="${TREE_BYTES}" \
        "${shell_command[@]}" "${commands}" > "${out_file}" 2>&1
}

function normalize_output {
    LC_ALL=C sed -E 's/(setEpicsEnv|customEnv)\.(bash|sh|zsh)/\1.<ext>/g' "${WORK}/$1"
}

# Succeeds when two captures differ in nothing but the extension of the script.
function same_output {
    diff -u <(normalize_output "$1") <(normalize_output "$2")
}

# Succeeds when the capture $1 holds each further argument as a whole line.
function has_lines {
    local out_file="${WORK}/$1"
    local line=""

    shift
    for line in "$@"; do
        if ! LC_ALL=C grep -Fxq -- "${line}" "${out_file}"; then
            printf 'missing line: %s\n' "${line}" >&2
            return 1
        fi
    done
}

# Succeeds when the capture $1 holds the text $2.
function has_text {
    LC_ALL=C grep -Fq -- "$2" "${WORK}/$1"
}

# Succeeds when the capture $1 shows a complete setup of the first tree, in the
# shell and in a child process.
function shows_fresh_setup {
    local path="${TREE1}/modules/pmac/bin/${ARCH}:${TREE1}/modules/pvxs/bin/${ARCH}:${TREE1}/base/bin/${ARCH}:/usr/bin:/bin"
    local assignment=""

    has_lines "$1" "THIS Source NAME    : setEpicsEnv.sh" "RC=0" "EPICS_ENV_SCRIPT=UNSET" || return 1
    for assignment in "EPICS_PATH=${TREE1}" "EPICS_BASE=${TREE1}/base" "EPICS_MODULES=${TREE1}/modules" \
        "EPICS_HOST_ARCH=${ARCH}" "PATH=${path}" "LD_LIBRARY_PATH=${TREE1}/base/lib/${ARCH}"; do
        has_lines "$1" "${assignment}" "CHILD ${assignment}" || return 1
    done
}

# Succeeds when the capture $1 shows the second tree alone beside the entries
# that the caller had.
function shows_switched_tree {
    local path="${TREE2}/modules/pmac/bin/${ARCH}:${TREE2}/modules/pvxs/bin/${ARCH}:${TREE2}/base/bin/${ARCH}"

    has_lines "$1" "CA=10.0.0.1" "PATH=${path}:/usr/bin::/opt/a * b:/usr/bin:/bin:" \
        "LD_LIBRARY_PATH=${TREE2}/base/lib/${ARCH}::/opt/lib1:/opt/a * b:/opt/lib1:"
}

# Succeeds when the capture $1 shows a quiet setup and the arguments of the caller.
function shows_function_setup {
    has_lines "$1" "RC=0" "ARGS=a b c" "EPICS_BASE=${TREE1}/base" && ! has_text "$1" "THIS Source NAME"
}

function prepare {
    local item=""

    for item in "${BASH_TARGET}" "${SH_TARGET}" "${ZSH_TARGET}"; do
        [[ -f "${item}" ]] || die "script not found: ${item}"
    done
    for item in dash zsh perl; do
        command -v "${item}" > /dev/null 2>&1 || die "${item} not found"
    done
    WORK=$(mktemp -d "${TMPDIR:-/tmp}/verify_set_epics_env.XXXXXX") || die "cannot make scratch dir"
    WORK=$(cd -P -- "${WORK}" && pwd -P) || die "cannot resolve scratch dir"
    case "${WORK}" in
        *:*) die "the scratch path holds a colon, which separates the entries of PATH: ${WORK}" ;;
    esac
    TREE1="${WORK}/tree1"
    TREE2="${WORK}/tree2"
    TREE_NOARCH="${WORK}/tree_noarch"
    TREE_FAIL="${WORK}/tree_fail"
    TREE_BYTES="${WORK}/"$'tree_\303\251'
    make_tree "${TREE1}" ok
    make_tree "${TREE2}" ok
    make_tree "${TREE_NOARCH}" no_arch
    make_tree "${TREE_FAIL}" fail
    make_tree "${TREE_BYTES}" ok
    mkdir -p "${WORK}/links" || die "cannot create ${WORK}/links"
    for item in bash sh zsh; do
        ln -s "${TREE1}/setEpicsEnv.${item}" "${WORK}/links/customEnv.${item}" || die "cannot link customEnv.${item}"
    done
}

function check_syntax {
    check "bash -n syntax check (setEpicsEnv.bash)" bash -n "${BASH_TARGET}"
    check "bash --posix -n syntax check (setEpicsEnv.sh)" bash --posix -n "${SH_TARGET}"
    check "dash -n syntax check (setEpicsEnv.sh)" dash -n "${SH_TARGET}"
    check "sh -n syntax check (setEpicsEnv.sh)" sh -n "${SH_TARGET}"
    check "zsh -n syntax check (setEpicsEnv.zsh)" zsh -n "${ZSH_TARGET}"
}

# The commands below are expanded by the shell under test, not here.
# shellcheck disable=SC2016
function check_fresh_setup {
    local mode=""
    local shell=""

    for mode in "+u" "-u"; do
        capture bash "fresh_bash_${mode}" "set ${mode}"'
            . "${TREE1}/setEpicsEnv.bash"
            rc=$?'"${DUMP_ENV}"
        for shell in posix dash; do
            capture "${shell}" "fresh_${shell}_${mode}" "set ${mode}"'
                EPICS_ENV_SCRIPT="${TREE1}/setEpicsEnv.sh" . "${TREE1}/setEpicsEnv.sh"
                rc=$?'"${DUMP_ENV}"
        done
        capture zsh "fresh_zsh_${mode}" "set ${mode}"'
            . "${TREE1}/setEpicsEnv.zsh"
            rc=$?'"${DUMP_ENV}"
        check "fresh setup (${mode}): bash == bash --posix (setEpicsEnv.sh)" same_output "fresh_bash_${mode}" "fresh_posix_${mode}"
        check "fresh setup (${mode}): bash == dash (setEpicsEnv.sh)" same_output "fresh_bash_${mode}" "fresh_dash_${mode}"
        check "fresh setup (${mode}): dash sets and exports expected values and unsets EPICS_ENV_SCRIPT" shows_fresh_setup "fresh_dash_${mode}"
        check "fresh setup (${mode}): bash == zsh (setEpicsEnv.zsh)" same_output "fresh_bash_${mode}" "fresh_zsh_${mode}"
        check "fresh setup (${mode}): zsh reports setEpicsEnv.zsh" has_lines "fresh_zsh_${mode}" "THIS Source NAME    : setEpicsEnv.zsh"
    done

    capture dash envdir_dash '
        EPICS_ENV_SCRIPT="${TREE1}" . "${TREE1}/setEpicsEnv.sh"
        rc=$?'"${DUMP_ENV}"
    check "dash: EPICS_ENV_SCRIPT as tree directory matches bash" same_output "fresh_bash_+u" envdir_dash

    capture zsh chpwd_zsh '
        chpwd() { pwd; }
        . "${TREE1}/setEpicsEnv.zsh"
        rc=$?'"${DUMP_ENV}"
    check "zsh: a chpwd hook that prints does not change the setup" same_output "fresh_bash_+u" chpwd_zsh

    capture bash bytes_bash '
        LC_ALL=C; export LC_ALL
        . "${TREE_BYTES}/setEpicsEnv.bash"
        rc=$?'"${DUMP_ENV}"
    capture zsh bytes_zsh '
        LC_ALL=C; export LC_ALL
        . "${TREE_BYTES}/setEpicsEnv.zsh"
        rc=$?'"${DUMP_ENV}"
    check "tree path with non-ASCII bytes in the C locale: bash == zsh" same_output bytes_bash bytes_zsh
}

# shellcheck disable=SC2016
function check_arguments {
    capture bash disable_bash '
        . "${TREE1}/setEpicsEnv.bash" disable
        printf "RC1=%s\n" "$?"
        . "${TREE1}/setEpicsEnv.bash" disable
        rc=$?'"${DUMP_ENV}"
    capture dash disable_dash '
        set -- disable
        EPICS_ENV_SCRIPT="${TREE1}/setEpicsEnv.sh" . "${TREE1}/setEpicsEnv.sh"
        printf "RC1=%s\n" "$?"
        EPICS_ENV_SCRIPT="${TREE1}/setEpicsEnv.sh" . "${TREE1}/setEpicsEnv.sh"
        rc=$?'"${DUMP_ENV}"
    capture zsh disable_zsh '
        . "${TREE1}/setEpicsEnv.zsh" disable
        printf "RC1=%s\n" "$?"
        . "${TREE1}/setEpicsEnv.zsh" disable
        rc=$?'"${DUMP_ENV}"
    check "disable mode (fresh + repeat): bash == dash" same_output disable_bash disable_dash
    check "disable mode (fresh + repeat): bash == zsh" same_output disable_bash disable_zsh

    capture bash fallback_bash '
        . "${TREE_NOARCH}/setEpicsEnv.bash" custom-arm disable
        rc=$?'"${DUMP_ENV}"
    capture dash fallback_dash '
        set -- custom-arm disable
        EPICS_ENV_SCRIPT="${TREE_NOARCH}/setEpicsEnv.sh" . "${TREE_NOARCH}/setEpicsEnv.sh"
        rc=$?'"${DUMP_ENV}"
    capture zsh fallback_zsh '
        . "${TREE_NOARCH}/setEpicsEnv.zsh" custom-arm disable
        rc=$?'"${DUMP_ENV}"
    check "fallback arch + disable: bash == dash" same_output fallback_bash fallback_dash
    check "fallback arch + disable: bash == zsh" same_output fallback_bash fallback_zsh

    capture dash caller_dash '
        set -u
        set -- keep-arch disable
        cd /tmp
        before=$(pwd -P)
        EPICS_ENV_SCRIPT="${TREE1}/setEpicsEnv.sh" . "${TREE1}/setEpicsEnv.sh" > /dev/null 2>&1
        printf "RC=%s ARGS=%s|%s\n" "$?" "$1" "$2"
        [ "${before}" = "$(pwd -P)" ] && printf "SAME_PWD\n"'
    check "dash: preserves PWD and positional args under set -u" has_lines caller_dash "RC=0 ARGS=keep-arch|disable" "SAME_PWD"

    capture dash function_dash '
        set -- a b c
        epics_setup() { EPICS_ENV_SCRIPT="${TREE1}/setEpicsEnv.sh" . "${TREE1}/setEpicsEnv.sh"; }
        epics_setup disable
        rc=$?
        printf "ARGS=%s\n" "$*"'"${DUMP_ENV}"
    check "dash: sourced in a function, the script takes the arguments of the function" shows_function_setup function_dash
}

# shellcheck disable=SC2016
function check_trees {
    local switch_setup='
        set -u
        export EPICS_CA_ADDR_LIST="10.0.0.1"
        export PATH="/usr/bin::/opt/a * b:/usr/bin:/bin:"
        export LD_LIBRARY_PATH=":/opt/lib1:/opt/a * b:/opt/lib1:"'
    local libera_profile="${TREE1}/.libera_epics_modules_lib_path"

    capture bash symlink_bash '
        . "${LINKS}/customEnv.bash"
        rc=$?'"${DUMP_ENV}"
    capture dash symlink_dash '
        EPICS_ENV_SCRIPT="${LINKS}/customEnv.sh" . "${LINKS}/customEnv.sh"
        rc=$?'"${DUMP_ENV}"
    capture zsh symlink_zsh '
        . "${LINKS}/customEnv.zsh"
        rc=$?'"${DUMP_ENV}"
    check "symlinked script: bash == dash" same_output symlink_bash symlink_dash
    check "symlinked script: dash SRC_NAME is customEnv.sh" has_lines symlink_dash "THIS Source NAME    : customEnv.sh"
    check "symlinked script: bash == zsh" same_output symlink_bash symlink_zsh
    check "symlinked script: zsh SRC_NAME is customEnv.zsh" has_lines symlink_zsh "THIS Source NAME    : customEnv.zsh"

    capture bash switch_bash "${switch_setup}"'
        . "${TREE1}/setEpicsEnv.bash" disable
        . "${TREE1}/setEpicsEnv.bash" disable
        . "${TREE2}/setEpicsEnv.bash" disable
        rc=$?
        printf "CA=%s\n" "${EPICS_CA_ADDR_LIST}"'"${DUMP_ENV}"
    capture dash switch_dash "${switch_setup}"'
        set -- disable
        EPICS_ENV_SCRIPT="${TREE1}/setEpicsEnv.sh" . "${TREE1}/setEpicsEnv.sh"
        EPICS_ENV_SCRIPT="${TREE1}/setEpicsEnv.sh" . "${TREE1}/setEpicsEnv.sh"
        EPICS_ENV_SCRIPT="${TREE2}/setEpicsEnv.sh" . "${TREE2}/setEpicsEnv.sh"
        rc=$?
        printf "CA=%s\n" "${EPICS_CA_ADDR_LIST}"'"${DUMP_ENV}"
    capture zsh switch_zsh "${switch_setup}"'
        . "${TREE1}/setEpicsEnv.zsh" disable
        . "${TREE1}/setEpicsEnv.zsh" disable
        . "${TREE2}/setEpicsEnv.zsh" disable
        rc=$?
        printf "CA=%s\n" "${EPICS_CA_ADDR_LIST}"'"${DUMP_ENV}"
    check "tree switching + preservation (-u): bash == dash" same_output switch_bash switch_dash
    check "tree switching (dash): only tree2 and the entries of the caller remain" shows_switched_tree switch_dash
    check "tree switching + preservation (-u): bash == zsh" same_output switch_bash switch_zsh

    printf 'MOD_LD_LIBRARY_PATH="${EPICS_MODULES}/custom/lib"\n' > "${libera_profile}" || die "cannot write ${libera_profile}"
    capture bash libera_bash '
        . "${TREE1}/setEpicsEnv.bash" disable
        rc=$?'"${DUMP_ENV}"
    capture dash libera_dash '
        set -- disable
        EPICS_ENV_SCRIPT="${TREE1}/setEpicsEnv.sh" . "${TREE1}/setEpicsEnv.sh"
        rc=$?'"${DUMP_ENV}"
    capture zsh libera_zsh '
        . "${TREE1}/setEpicsEnv.zsh" disable
        rc=$?'"${DUMP_ENV}"
    rm -f -- "${libera_profile}"
    check "leftover .libera_epics_modules_lib_path is ignored: bash == dash" same_output libera_bash libera_dash
    check "leftover .libera_epics_modules_lib_path is ignored: bash == zsh" same_output libera_bash libera_zsh
}

# shellcheck disable=SC2016
function check_errors {
    capture bash args_bash '
        . "${TREE1}/setEpicsEnv.bash" a b c
        rc=$?'"${DUMP_ENV}"
    capture dash args_dash '
        set -- a b c
        EPICS_ENV_SCRIPT="${TREE1}/setEpicsEnv.sh" . "${TREE1}/setEpicsEnv.sh"
        rc=$?'"${DUMP_ENV}"
    capture zsh args_zsh '
        . "${TREE1}/setEpicsEnv.zsh" a b c
        rc=$?'"${DUMP_ENV}"
    check "invalid args returns 2 in dash" has_lines args_dash "RC=2" "EPICS_BASE=UNSET"
    check "invalid args: the usage in dash names the arguments" has_text args_dash "[<fallback_arch>] [disable]"
    check "invalid args (rc=2): bash == zsh" same_output args_bash args_zsh

    capture bash fail_bash '
        . "${TREE1}/setEpicsEnv.bash" disable
        . "${TREE_FAIL}/setEpicsEnv.bash"
        rc=$?'"${DUMP_ENV}"
    capture dash fail_dash '
        set -- disable
        EPICS_ENV_SCRIPT="${TREE1}/setEpicsEnv.sh" . "${TREE1}/setEpicsEnv.sh"
        set --
        EPICS_ENV_SCRIPT="${TREE_FAIL}/setEpicsEnv.sh" . "${TREE_FAIL}/setEpicsEnv.sh"
        rc=$?'"${DUMP_ENV}"
    capture zsh fail_zsh '
        . "${TREE1}/setEpicsEnv.zsh" disable
        . "${TREE_FAIL}/setEpicsEnv.zsh"
        rc=$?'"${DUMP_ENV}"
    check "failing EpicsHostArch.pl preserves previous env (rc=1): bash == dash" same_output fail_bash fail_dash
    check "failing EpicsHostArch.pl preserves previous env (rc=1): bash == zsh" same_output fail_bash fail_zsh

    capture dash novar_dash '
        . "${TREE1}/setEpicsEnv.sh"
        rc=$?
        printf "ALIVE=yes\n"'"${DUMP_ENV}"
    check "dash without EPICS_ENV_SCRIPT returns 1 and keeps shell alive" has_lines novar_dash "RC=1" "ALIVE=yes" "EPICS_BASE=UNSET"

    capture dash novar_args_dash '
        set -- a b c
        . "${TREE1}/setEpicsEnv.sh"
        rc=$?'"${DUMP_ENV}"
    check "dash without EPICS_ENV_SCRIPT returns 1 with invalid args too" has_lines novar_args_dash "RC=1" "EPICS_BASE=UNSET"

    capture dash novar_path_dash '
        EPICS_PATH="${TREE1}" . "${TREE2}/setEpicsEnv.sh"
        rc=$?'"${DUMP_ENV}"
    check "dash ignores EPICS_PATH when EPICS_ENV_SCRIPT is unset (rc=1)" has_lines novar_path_dash "RC=1" "EPICS_BASE=UNSET"

    capture dash novar_switch_dash '
        EPICS_ENV_SCRIPT="${TREE1}/setEpicsEnv.sh" . "${TREE1}/setEpicsEnv.sh" > /dev/null
        . "${TREE2}/setEpicsEnv.sh"
        rc=$?'"${DUMP_ENV}"
    check "dash switch without EPICS_ENV_SCRIPT does not silently reload TREE1" has_lines novar_switch_dash "RC=1" "EPICS_BASE=${TREE1}/base"
}

function main {
    prepare
    check_syntax
    check_fresh_setup
    check_arguments
    check_trees
    check_errors
    printf '\nSummary: %s passed, %s failed\n' "${CHECKS_OK}" "${CHECKS_FAIL}"
    if [[ "${CHECKS_FAIL}" -gt 0 ]]; then
        printf 'Scratch directory kept at: %s\n' "${WORK}" >&2
        return 1
    fi
    return 0
}

main "$@"
