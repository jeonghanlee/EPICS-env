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
# Verifies scripts/setEpicsEnv.bash in bash, bash --posix, and dash across
# fresh setup, disable mode, fallback architecture, symlinks, repeated setup,
# tree switching, path-preservation edge cases, and error paths.
#
# Usage: verify_set_epics_env.bash [<script>]
#
#   <script>  The setup script to check; default scripts/setEpicsEnv.bash
#             beside this repository.
#
# Exit status: 0 every check passes; 1 a check fails; 2 the test cannot run.

set -uo pipefail

SCRIPT_NAME="${0##*/}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_TOP="$(cd "${SCRIPT_DIR}/.." && pwd)"
TARGET="${1:-${REPO_TOP}/scripts/setEpicsEnv.bash}"

WORK=""
CHECKS_OK=0
CHECKS_FAIL=0

die() {
    printf '%s: %s\n' "${SCRIPT_NAME}" "$1" >&2
    exit 2
}

cleanup() {
    if [ "${CHECKS_FAIL}" -eq 0 ] && [ -n "${WORK}" ] && [ -d "${WORK}" ]; then
        rm -rf "${WORK}"
    fi
}
trap cleanup EXIT

check() {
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

make_tree() {
    local dir="$1"
    local mode="${2:-ok}"
    mkdir -p "${dir}/base/startup" "${dir}/modules/pvxs/bin" "${dir}/modules/pmac/bin" || die "cannot create ${dir}"
    cp "${TARGET}" "${dir}/setEpicsEnv.bash" || die "cannot copy ${TARGET}"
    case "${mode}" in
        ok)
            cat > "${dir}/base/startup/EpicsHostArch.pl" <<'EOF'
#!/usr/bin/env perl
print "test-arch-64\n";
EOF
            ;;
        fail)
            cat > "${dir}/base/startup/EpicsHostArch.pl" <<'EOF'
#!/usr/bin/env perl
exit 1;
EOF
            ;;
        no_arch)
            ;;
        *)
            die "unknown tree mode: ${mode}"
            ;;
    esac
}

run_bash_capture() {
    local out_file="$1"
    local body="$2"
    env -i PATH="/usr/bin:/bin" HOME="${WORK}" TREE1="${TREE1}" TREE2="${TREE2}" TREE_NOARCH="${TREE_NOARCH}" TREE_FAIL="${TREE_FAIL}" LINK_SCRIPT="${LINK_SCRIPT}" \
        bash -c "${body}" > "${out_file}" 2>&1
}

run_bash_posix_capture() {
    local out_file="$1"
    local body="$2"
    env -i PATH="/usr/bin:/bin" HOME="${WORK}" TREE1="${TREE1}" TREE2="${TREE2}" TREE_NOARCH="${TREE_NOARCH}" TREE_FAIL="${TREE_FAIL}" LINK_SCRIPT="${LINK_SCRIPT}" \
        bash --posix -c "${body}" > "${out_file}" 2>&1
}

run_dash_capture() {
    local out_file="$1"
    local body="$2"
    env -i PATH="/usr/bin:/bin" HOME="${WORK}" TREE1="${TREE1}" TREE2="${TREE2}" TREE_NOARCH="${TREE_NOARCH}" TREE_FAIL="${TREE_FAIL}" LINK_SCRIPT="${LINK_SCRIPT}" \
        dash -c "${body}" > "${out_file}" 2>&1
}

dump_env_Snippet='
printf "RC=%s\n" "${rc}"
printf "EPICS_PATH=%s\n" "${EPICS_PATH-UNSET}"
printf "EPICS_BASE=%s\n" "${EPICS_BASE-UNSET}"
printf "EPICS_MODULES=%s\n" "${EPICS_MODULES-UNSET}"
printf "EPICS_HOST_ARCH=%s\n" "${EPICS_HOST_ARCH-UNSET}"
printf "EPICS_ENV_SCRIPT=%s\n" "${EPICS_ENV_SCRIPT-UNSET}"
printf "PATH=%s\n" "${PATH-UNSET}"
printf "LD_LIBRARY_PATH=%s\n" "${LD_LIBRARY_PATH-UNSET}"
'

compare_files() {
    local f1="$1"
    local f2="$2"
    diff -u "${f1}" "${f2}"
}

main() {
    [ -f "${TARGET}" ] || die "script not found: ${TARGET}"
    command -v bash >/dev/null 2>&1 || die "bash not found"
    command -v dash >/dev/null 2>&1 || die "dash not found"

    WORK=$(mktemp -d "${TMPDIR:-/tmp}/verify_set_epics_env.XXXXXX") || die "cannot make scratch dir"
    WORK=$(cd -P "${WORK}" && pwd -P) || die "cannot resolve scratch dir"
    TREE1="${WORK}/tree1"
    TREE2="${WORK}/tree2"
    TREE_NOARCH="${WORK}/tree_noarch"
    TREE_FAIL="${WORK}/tree_fail"
    make_tree "${TREE1}" ok
    make_tree "${TREE2}" ok
    make_tree "${TREE_NOARCH}" no_arch
    make_tree "${TREE_FAIL}" fail

    mkdir -p "${WORK}/links"
    LINK_SCRIPT="${WORK}/links/customEnv.bash"
    ln -s "${TREE1}/setEpicsEnv.bash" "${LINK_SCRIPT}"

    # 1. Syntax checks
    check "bash -n syntax check" bash -n "${TARGET}"
    check "bash --posix -n syntax check" bash --posix -n "${TARGET}"
    check "dash -n syntax check" dash -n "${TARGET}"
    check "sh -n syntax check" sh -n "${TARGET}"

    # 2. Fresh setup in +u and -u modes: bash, bash --posix, dash (EPICS_ENV_SCRIPT)
    for mode in "+u" "-u"; do
        run_bash_capture "${WORK}/fresh_bash_${mode}" "
            set ${mode}
            unset LD_LIBRARY_PATH
            . \"\${TREE1}/setEpicsEnv.bash\"
            rc=\$?
            ${dump_env_Snippet}
        "
        run_bash_posix_capture "${WORK}/fresh_bposix_${mode}" "
            set ${mode}
            unset LD_LIBRARY_PATH
            . \"\${TREE1}/setEpicsEnv.bash\"
            rc=\$?
            ${dump_env_Snippet}
        "
        run_dash_capture "${WORK}/fresh_dash_${mode}" "
            set ${mode}
            unset LD_LIBRARY_PATH
            EPICS_ENV_SCRIPT=\"\${TREE1}/setEpicsEnv.bash\" . \"\${TREE1}/setEpicsEnv.bash\"
            rc=\$?
            ${dump_env_Snippet}
        "
        check "fresh setup (${mode}): bash == bash --posix" compare_files "${WORK}/fresh_bash_${mode}" "${WORK}/fresh_bposix_${mode}"
        check "fresh setup (${mode}): bash == dash" compare_files "${WORK}/fresh_bash_${mode}" "${WORK}/fresh_dash_${mode}"
        check "fresh setup (${mode}): rc=0 and LD_LIBRARY_PATH has no trailing colon" bash -c "
            grep -q '^RC=0\$' '${WORK}/fresh_dash_${mode}' &&
            grep -q '^EPICS_PATH=${TREE1}\$' '${WORK}/fresh_dash_${mode}' &&
            grep -q '^EPICS_BASE=${TREE1}/base\$' '${WORK}/fresh_dash_${mode}' &&
            grep -q '^EPICS_MODULES=${TREE1}/modules\$' '${WORK}/fresh_dash_${mode}' &&
            grep -q '^EPICS_HOST_ARCH=test-arch-64\$' '${WORK}/fresh_dash_${mode}' &&
            grep -q '^EPICS_ENV_SCRIPT=UNSET\$' '${WORK}/fresh_dash_${mode}' &&
            grep -q '^LD_LIBRARY_PATH=${TREE1}/base/lib/test-arch-64\$' '${WORK}/fresh_dash_${mode}'
        "
    done

    # 3. dash with EPICS_ENV_SCRIPT set to tree directory, and with EPICS_PATH
    run_dash_capture "${WORK}/dash_envdir" "
        EPICS_ENV_SCRIPT=\"\${TREE1}\" . \"\${TREE1}/setEpicsEnv.bash\"
        rc=\$?
        ${dump_env_Snippet}
    "
    check "dash: EPICS_ENV_SCRIPT as tree directory matches bash" compare_files "${WORK}/fresh_bash_+u" "${WORK}/dash_envdir"

    run_dash_capture "${WORK}/dash_epics_path" "
        EPICS_PATH=\"\${TREE1}\" . \"\${TREE1}/setEpicsEnv.bash\"
        rc=\$?
        ${dump_env_Snippet}
    "
    check "dash: EPICS_PATH on fresh shell matches bash" compare_files "${WORK}/fresh_bash_+u" "${WORK}/dash_epics_path"

    # 4. disable mode (fresh and when EPICS_BASE is already set)
    run_bash_capture "${WORK}/disable_bash" "
        . \"\${TREE1}/setEpicsEnv.bash\" disable
        rc1=\$?
        . \"\${TREE1}/setEpicsEnv.bash\" disable
        rc=\$?
        printf 'RC1=%s\n' \"\${rc1}\"
        ${dump_env_Snippet}
    "
    run_dash_capture "${WORK}/disable_dash" "
        set -- disable
        EPICS_ENV_SCRIPT=\"\${TREE1}/setEpicsEnv.bash\" . \"\${TREE1}/setEpicsEnv.bash\"
        rc1=\$?
        EPICS_ENV_SCRIPT=\"\${TREE1}/setEpicsEnv.bash\" . \"\${TREE1}/setEpicsEnv.bash\"
        rc=\$?
        printf 'RC1=%s\n' \"\${rc1}\"
        ${dump_env_Snippet}
    "
    check "disable mode (fresh + repeat): bash == dash" compare_files "${WORK}/disable_bash" "${WORK}/disable_dash"

    # 5. Fallback arch when EpicsHostArch.pl is missing
    run_bash_capture "${WORK}/fb_bash" "
        . \"\${TREE_NOARCH}/setEpicsEnv.bash\" custom-arm disable
        rc=\$?
        ${dump_env_Snippet}
    "
    run_dash_capture "${WORK}/fb_dash" "
        set -- custom-arm disable
        EPICS_ENV_SCRIPT=\"\${TREE_NOARCH}/setEpicsEnv.bash\" . \"\${TREE_NOARCH}/setEpicsEnv.bash\"
        rc=\$?
        ${dump_env_Snippet}
    "
    check "fallback arch + disable: bash == dash" compare_files "${WORK}/fb_bash" "${WORK}/fb_dash"

    # 6. Symlinked setup script preserves SRC_NAME and resolves physical SRC_PATH
    run_bash_capture "${WORK}/sym_bash" "
        . \"\${LINK_SCRIPT}\"
        rc=\$?
        ${dump_env_Snippet}
    "
    run_dash_capture "${WORK}/sym_dash" "
        EPICS_ENV_SCRIPT=\"\${LINK_SCRIPT}\" . \"\${LINK_SCRIPT}\"
        rc=\$?
        ${dump_env_Snippet}
    "
    check "symlinked script: bash == dash" compare_files "${WORK}/sym_bash" "${WORK}/sym_dash"
    check "symlinked script: SRC_NAME is customEnv.bash" grep -q '^THIS Source NAME    : customEnv.bash$' "${WORK}/sym_dash"

    # 7. Tree switching preserves unrelated PATH/LD_LIBRARY_PATH entries, empty fields, duplicates, and glob chars
    local switch_setup='
        export EPICS_CA_ADDR_LIST="10.0.0.1"
        export PATH="/usr/bin::/opt/a * b:/usr/bin:/bin:"
        export LD_LIBRARY_PATH=":/opt/lib1:/opt/a * b:/opt/lib1:"
    '
    run_bash_capture "${WORK}/switch_bash" "
        set -u
        ${switch_setup}
        . \"\${TREE1}/setEpicsEnv.bash\" disable
        . \"\${TREE1}/setEpicsEnv.bash\" disable
        . \"\${TREE2}/setEpicsEnv.bash\" disable
        rc=\$?
        printf 'CA=%s\n' \"\${EPICS_CA_ADDR_LIST}\"
        ${dump_env_Snippet}
    "
    run_dash_capture "${WORK}/switch_dash" "
        set -u
        ${switch_setup}
        set -- disable
        EPICS_ENV_SCRIPT=\"\${TREE1}/setEpicsEnv.bash\" . \"\${TREE1}/setEpicsEnv.bash\"
        EPICS_ENV_SCRIPT=\"\${TREE1}/setEpicsEnv.bash\" . \"\${TREE1}/setEpicsEnv.bash\"
        EPICS_ENV_SCRIPT=\"\${TREE2}/setEpicsEnv.bash\" . \"\${TREE2}/setEpicsEnv.bash\"
        rc=\$?
        printf 'CA=%s\n' \"\${EPICS_CA_ADDR_LIST}\"
        ${dump_env_Snippet}
    "
    check "tree switching + preservation (-u): bash == dash" compare_files "${WORK}/switch_bash" "${WORK}/switch_dash"
    check "tree switching: no tree1 entries remain in PATH or LD_LIBRARY_PATH" bash -c "
        ! grep -E '^(PATH|LD_LIBRARY_PATH)=' '${WORK}/switch_dash' | grep -q '${TREE1}' &&
        grep -q '^CA=10.0.0.1\$' '${WORK}/switch_dash' &&
        grep -q '^PATH=${TREE2}/modules/pmac/bin/test-arch-64:${TREE2}/modules/pvxs/bin/test-arch-64:${TREE2}/base/bin/test-arch-64:/usr/bin::/opt/a \* b:/usr/bin:/bin:\$' '${WORK}/switch_dash' &&
        grep -q '^LD_LIBRARY_PATH=${TREE2}/base/lib/test-arch-64::/opt/lib1:/opt/a \* b:/opt/lib1:\$' '${WORK}/switch_dash'
    "

    # 8. .libera_epics_modules_lib_path support
    printf 'MOD_LD_LIBRARY_PATH="%s/modules/custom/lib/test-arch-64"\n' "${TREE1}" > "${TREE1}/.libera_epics_modules_lib_path"
    run_bash_capture "${WORK}/libera_bash" "
        unset LD_LIBRARY_PATH
        . \"\${TREE1}/setEpicsEnv.bash\" disable
        rc=\$?
        ${dump_env_Snippet}
    "
    run_dash_capture "${WORK}/libera_dash" "
        unset LD_LIBRARY_PATH
        set -- disable
        EPICS_ENV_SCRIPT=\"\${TREE1}/setEpicsEnv.bash\" . \"\${TREE1}/setEpicsEnv.bash\"
        rc=\$?
        ${dump_env_Snippet}
    "
    check ".libera_epics_modules_lib_path: bash == dash" compare_files "${WORK}/libera_bash" "${WORK}/libera_dash"
    rm -f "${TREE1}/.libera_epics_modules_lib_path"

    # 9. Caller state preservation: PWD, positional args, and set -u
    run_dash_capture "${WORK}/caller_dash" "
        set -u
        set -- keep-arch disable
        cd /tmp
        before_pwd=\$(pwd -P)
        EPICS_ENV_SCRIPT=\"\${TREE1}/setEpicsEnv.bash\" . \"\${TREE1}/setEpicsEnv.bash\" >/dev/null 2>&1
        rc=\$?
        after_pwd=\$(pwd -P)
        printf 'RC=%s SAME_PWD=%s ARGS=%s|%s\n' \"\${rc}\" \"\$([ \"\${before_pwd}\" = \"\${after_pwd}\" ] && echo yes || echo no)\" \"\$1\" \"\$2\"
    "
    check "dash: preserves PWD and positional args under set -u" grep -q '^RC=0 SAME_PWD=yes ARGS=keep-arch|disable$' "${WORK}/caller_dash"

    # 10. Error handling: invalid args (2), failing arch script (1), missing path in dash (1), stale EPICS_PATH in dash (1)
    run_bash_capture "${WORK}/err_args_bash" "
        . \"\${TREE1}/setEpicsEnv.bash\" a b c
        rc=\$?
        ${dump_env_Snippet}
    "
    run_dash_capture "${WORK}/err_args_dash" "
        set -- a b c
        EPICS_ENV_SCRIPT=\"\${TREE1}/setEpicsEnv.bash\" . \"\${TREE1}/setEpicsEnv.bash\"
        rc=\$?
        ${dump_env_Snippet}
    "
    check "invalid args (rc=2): bash == dash" compare_files "${WORK}/err_args_bash" "${WORK}/err_args_dash"
    check "invalid args returns 2" grep -q '^RC=2$' "${WORK}/err_args_dash"

    run_bash_capture "${WORK}/err_fail_bash" "
        . \"\${TREE1}/setEpicsEnv.bash\" disable
        . \"\${TREE_FAIL}/setEpicsEnv.bash\"
        rc=\$?
        ${dump_env_Snippet}
    "
    run_dash_capture "${WORK}/err_fail_dash" "
        set -- disable
        EPICS_ENV_SCRIPT=\"\${TREE1}/setEpicsEnv.bash\" . \"\${TREE1}/setEpicsEnv.bash\"
        set --
        EPICS_ENV_SCRIPT=\"\${TREE_FAIL}/setEpicsEnv.bash\" . \"\${TREE_FAIL}/setEpicsEnv.bash\"
        rc=\$?
        ${dump_env_Snippet}
    "
    check "failing EpicsHostArch.pl preserves previous env (rc=1): bash == dash" compare_files "${WORK}/err_fail_bash" "${WORK}/err_fail_dash"
    check "failing EpicsHostArch.pl returns 1 and keeps TREE1" bash -c "grep -q '^RC=1\$' '${WORK}/err_fail_dash' && grep -q '^EPICS_BASE=${TREE1}/base\$' '${WORK}/err_fail_dash'"

    run_dash_capture "${WORK}/err_nopath_dash" "
        . \"\${TREE1}/setEpicsEnv.bash\"
        rc=\$?
        printf 'ALIVE=yes\n'
        ${dump_env_Snippet}
    "
    check "dash without EPICS_ENV_SCRIPT returns 1 and keeps shell alive" bash -c "
        grep -q '^RC=1\$' '${WORK}/err_nopath_dash' &&
        grep -q '^ALIVE=yes\$' '${WORK}/err_nopath_dash' &&
        grep -q '^EPICS_BASE=UNSET\$' '${WORK}/err_nopath_dash'
    "

    run_dash_capture "${WORK}/err_stale_dash" "
        EPICS_ENV_SCRIPT=\"\${TREE1}/setEpicsEnv.bash\" . \"\${TREE1}/setEpicsEnv.bash\" >/dev/null
        . \"\${TREE2}/setEpicsEnv.bash\"
        rc=\$?
        ${dump_env_Snippet}
    "
    check "dash switch without EPICS_ENV_SCRIPT does not silently reload TREE1" bash -c "
        grep -q '^RC=1\$' '${WORK}/err_stale_dash' &&
        grep -q '^EPICS_BASE=${TREE1}/base\$' '${WORK}/err_stale_dash'
    "

    # 11. Direct execution in dash (script path in $0)
    run_bash_capture "${WORK}/exec_bash" "
        bash \"\${TREE1}/setEpicsEnv.bash\" disable
    "
    run_dash_capture "${WORK}/exec_dash" "
        dash \"\${TREE1}/setEpicsEnv.bash\" disable
    "
    check "dash direct execution resolves script from \$0" compare_files "${WORK}/exec_bash" "${WORK}/exec_dash"

    printf '\nSummary: %s passed, %s failed\n' "${CHECKS_OK}" "${CHECKS_FAIL}"
    if [ "${CHECKS_FAIL}" -gt 0 ]; then
        printf 'Scratch directory kept at: %s\n' "${WORK}" >&2
        return 1
    fi
    return 0
}

main "$@"
