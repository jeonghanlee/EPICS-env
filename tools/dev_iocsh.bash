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
# Start an IOC with modules and vendor libraries that are installed outside
# the selected tree. iocsh.bash is not changed and not sourced: this script
# writes a startup file and runs iocsh.bash on it as a separate process.
#
# A module named with --outside NAME=DIR is taken from DIR. Its entries
# come from DIR/cfg/iocsh.conf when that file exists, otherwise from the
# metadata of the installed module of the same name. Every module of the
# IOC that depends on an outside module is loaded by the commands this
# script writes; every other module stays a module directive, which
# iocsh.bash resolves, checks and loads as before.
#
# A vendor library named with --outside-vendor FILE is loaded in place of
# the vendor library of the same soname. A module whose library needs it is
# loaded by the commands this script writes, as is every module that depends
# on such a module.
#
# Before the start the script refuses, with exit status 78: an installed
# module that needs a symbol an outside module or outside vendor library
# does not define; an outside library that was built against another file
# than the one this start loads, the libraries of EPICS Base included; an
# outside module or vendor library that no selected module uses; a missing
# library or DBD file; an outside module without entries; and an installed
# module that this script loads itself whose library has another GNU
# build-id than its build record names. iocsh.bash does not see the modules
# that this script loads itself, so its own checks do not cover them. A
# usage error ends with exit status 64.

set -euo pipefail

readonly SCRIPT_NAME="${0##*/}"
readonly SCRIPT_DIR="${BASH_SOURCE[0]%/*}"
readonly CONF_FILE="cfg/iocsh.conf"
readonly RECORD_FILE="cfg/build-record"
readonly NATIVE_MODULE="pvxs"
readonly NAME_PATTERN='[A-Za-z][A-Za-z0-9_-]*'
readonly VERSION_PATTERN='[A-Za-z0-9][A-Za-z0-9._+-]*'
readonly ONERROR_PATTERN='^[[:space:]]*on[[:space:]]+error([[:space:]]|$)'
readonly EXIT_REFUSED=78
readonly EXIT_USAGE=64

declare -g LOADER=""
declare -g ELF_TOOL=""
declare -g STARTUP=""
declare -g ENVIRONMENT=""
declare -g SHOW="NO"
declare -g KEEP=""
declare -g OUT_FILE=""
declare -a PASS_ARGS=()
declare -a REQUESTS=()
declare -a BODY_LINES=()
declare -a ORDER=()
declare -A OUTSIDE=()
declare -A VENDOR=()
declare -a VENDOR_FILES=()
declare -A M_DIR=()
declare -A M_VERSION=()
declare -A M_LIBS=()
declare -A M_DBDS=()
declare -A M_MACRO=()
declare -A M_DEPS=()
declare -A M_STATE=()
declare -A M_AFFECTED=()

function die {
    printf '%s: %s\n' "${SCRIPT_NAME}" "$1" >&2
    exit "${EXIT_REFUSED}"
}

function die_usage {
    printf '%s: %s\n' "${SCRIPT_NAME}" "$1" >&2
    exit "${EXIT_USAGE}"
}

function usage {
    printf '%s\n' \
        "Usage: ${SCRIPT_NAME} [options] st.cmd" \
        '' \
        '  -o, --outside NAME=DIR  Take module NAME from DIR; repeat per module.' \
        '  -V, --outside-vendor FILE  Load vendor library FILE in place of the one' \
        '                          of that soname; repeat per library.' \
        '  -e, --environment TREE  Source TREE/setEpicsEnv.bash first.' \
        '  -n, --show              Print the startup this script writes and' \
        '                          what iocsh.bash generates from it; start nothing.' \
        '  -k, --keep FILE         Write the startup to FILE and keep it.' \
        '  -S, -v, -l              Passed to iocsh.bash.' \
        '  -h, --help              Print this help and exit.'
}

function quote_iocsh {
    local value="$1"

    value="${value//\\/\\\\}"
    value="${value//\$/\\\$}"
    value="${value//\"/\\\"}"
    printf -v "$2" '"%s"' "${value}"
}

# Sets the directory and version of one module: the outside directory when
# the name was given with --outside, otherwise the installed directory of
# the requested version or of the default link.
function locate_module {
    local name="$1"
    local version="$2"
    local link=""
    local directory=""

    if [[ -n "${OUTSIDE[${name}]:-}" ]]; then
        M_DIR["${name}"]="${OUTSIDE[${name}]}"
        M_VERSION["${name}"]="outside"
        return 0
    fi
    if [[ -n "${version}" ]]; then
        link="${EPICS_MODULES}/${name}-${version}"
    else
        link="${EPICS_MODULES}/${name}"
    fi
    directory=$(readlink -e -- "${link}") || die "Module ${name} ${version:-default} is not installed under ${EPICS_MODULES}"
    [[ "${directory##*/}" == "${name}-"* ]] || die "Unexpected directory for ${name}: ${directory}"
    M_DIR["${name}"]="${directory}"
    M_VERSION["${name}"]="${directory##*/"${name}"-}"
}

# Reads the entries of one module. An outside module without its own
# metadata takes the entry names of the installed module of that name.
function read_entries {
    local name="$1"
    local conf="${M_DIR[${name}]}/${CONF_FILE}"
    local line=""
    local key=""
    local value=""
    local libs=""
    local dbds=""
    local deps=""
    local macro=""

    if [[ -n "${OUTSIDE[${name}]:-}" && ! -s "${conf}" ]]; then
        conf="${EPICS_MODULES}/${name}/${CONF_FILE}"
        [[ -s "${conf}" ]] || die "Outside module ${name} has no ${CONF_FILE} in ${M_DIR[${name}]}, and no installed module of that name supplies one"
    fi
    [[ -s "${conf}" ]] || die "Module ${name} has no loader metadata: ${conf}"
    while IFS= read -r line || [[ -n "${line:-}" ]]; do
        line="${line//$'\r'/}"
        [[ "${line}" == *=* ]] || continue
        key="${line%%=*}"
        value="${line#*=}"
        case "${key}" in
            lib) libs="${libs}${libs:+ }${value}" ;;
            dbd) dbds="${dbds}${dbds:+ }${value}" ;;
            dep) deps="${deps}${deps:+;}${value}" ;;
            macro) macro="${value}" ;;
        esac
    done < "${conf}"
    [[ "${macro}" =~ ^[A-Z][A-Z0-9_]*$ ]] || die "Metadata ${conf} has no valid macro name"
    M_LIBS["${name}"]="${libs}"
    M_DBDS["${name}"]="${dbds}"
    M_DEPS["${name}"]="${deps}"
    M_MACRO["${name}"]="${macro}"
}

# Refuses a request for another version of a module that is already selected,
# as iocsh.bash does. A request without a version means the default link.
function require_same_version {
    local name="$1"
    local version="$2"
    local directory=""

    if [[ -z "${version}" ]]; then
        directory=$(readlink -e -- "${EPICS_MODULES}/${name}") || die "Module ${name} default is not installed under ${EPICS_MODULES}"
        version="${directory##*/"${name}"-}"
    fi
    [[ "${version}" == "${M_VERSION[${name}]}" ]] ||
        die "Module version conflict: ${name} ${version} is requested and ${M_VERSION[${name}]} is selected. Use one version of ${name} in this IOC."
}

# Walks one module and its dependencies, dependencies first. A module is
# affected when it is outside or when a dependency of it is affected.
function walk {
    local name="$1"
    local version="$2"
    local dep=""
    local -a deps=()

    case "${M_STATE[${name}]:-}" in
        loading) die "Dependency cycle at ${name}" ;;
        loaded)
            # An outside module is chosen by its name only.
            [[ -n "${OUTSIDE[${name}]:-}" ]] || require_same_version "${name}" "${version}"
            return 0
            ;;
    esac
    M_STATE["${name}"]=loading
    locate_module "${name}" "${version}"
    read_entries "${name}"
    M_AFFECTED["${name}"]="NO"
    [[ -z "${OUTSIDE[${name}]:-}" ]] || M_AFFECTED["${name}"]="YES"
    if [[ -n "${M_DEPS[${name}]}" ]]; then
        IFS=';' read -r -a deps <<< "${M_DEPS[${name}]}"
        for dep in "${deps[@]}"; do
            walk "${dep%% *}" "${dep#* }"
            [[ "${M_AFFECTED[${dep%% *}]}" == "NO" ]] || M_AFFECTED["${name}"]="YES"
        done
    fi
    M_STATE["${name}"]=loaded
    ORDER+=("${name}")
}

# The six directive forms are those of parse_directive in iocsh.bash. Any other
# line stays in the startup file, where iocsh.bash accepts or refuses it.
function read_startup {
    local line=""
    local body=""
    local head='^(m|mod|module)'
    local tail='[[:space:]]*(#.*)?$'
    local open="${head}[[:space:]]*\\([[:space:]]*"
    local name="(${NAME_PATTERN})"
    local version="(${VERSION_PATTERN})"

    while IFS= read -r line || [[ -n "${line:-}" ]]; do
        line="${line//$'\r'/}"
        body="${line#"${line%%[![:space:]]*}"}"
        if [[ "${body}" =~ ${head}[[:space:]]+${name}${tail} ]] ||
            [[ "${body}" =~ ${head}[[:space:]]+\"${name}\"${tail} ]] ||
            [[ "${body}" =~ ${open}\"${name}\"[[:space:]]*\)${tail} ]]; then
            REQUESTS+=("${BASH_REMATCH[2]}|")
            BODY_LINES+=("# ${SCRIPT_NAME}: ${line}")
        elif [[ "${body}" =~ ${head}[[:space:]]+${name}[[:space:]]+${version}${tail} ]] ||
            [[ "${body}" =~ ${head}[[:space:]]+\"${name}\"[[:space:]]+\"${version}\"${tail} ]] ||
            [[ "${body}" =~ ${open}\"${name}\"[[:space:]]*,[[:space:]]*\"${version}\"[[:space:]]*\)${tail} ]]; then
            REQUESTS+=("${BASH_REMATCH[2]}|${BASH_REMATCH[3]}")
            BODY_LINES+=("# ${SCRIPT_NAME}: ${line}")
        else
            BODY_LINES+=("${line}")
        fi
    done < "${STARTUP}"
}

# Prints the dynamic symbols of a library, one per line, sorted: mode
# undefined gives the symbols it needs, mode defined those it provides. A
# library that readelf cannot read ends the run.
function symbols_of {
    local mode="$1"
    local file="$2"
    local table=""

    table=$(readelf --dyn-syms -W -- "${file}" 2>/dev/null) || die "Cannot read the symbols of ${file}"
    awk -v mode="${mode}" 'NR > 3 && $8 != "" { und = ($7 == "UND"); if ((mode == "undefined") == und) { sub(/@.*/, "", $8); print $8 } }' <<< "${table}" | LC_ALL=C sort -u
}

# Prints the dynamic section of a library; a library that readelf cannot
# read ends the run.
function dynamic_of {
    readelf -d -- "$1" 2>/dev/null || die "Cannot read the dynamic section of $1"
}

function require_command {
    command -v "$1" > /dev/null || die "Cannot find required command: $1"
}

# Prints the needed names of a library, one per line.
function needed_of {
    local dynamic=""

    dynamic=$(dynamic_of "$1")
    sed -n 's/.*(NEEDED).*\[\(.*\)\]/\1/p' <<< "${dynamic}"
}

# Prints the file that the run path of a library gives for a needed name:
# the file its build saw. Prints nothing when the run path does not give one.
function built_against {
    local library="$1"
    local needed="$2"
    local dynamic=""
    local runpath=""
    local dir=""
    local -a dirs=()

    dynamic=$(dynamic_of "${library}")
    runpath=$(sed -n 's/.*(RUNPATH).*\[\(.*\)\]/\1/p; s/.*(RPATH).*\[\(.*\)\]/\1/p' <<< "${dynamic}" | head -n 1)
    runpath="${runpath//\$ORIGIN/${library%/*}}"
    runpath="${runpath//\$\{ORIGIN\}/${library%/*}}"
    IFS=':' read -r -a dirs <<< "${runpath}"
    for dir in "${dirs[@]}"; do
        [[ -n "${dir}" && -e "${dir}/${needed}" ]] || continue
        readlink -e -- "${dir}/${needed}"
        return 0
    done
}

# Reads the soname of every outside vendor library, marks every module
# whose library needs one as affected, then every module that depends on
# such a module. ORDER lists dependencies first, so one pass is enough.
function mark_vendor_users {
    local file=""
    local soname=""
    local name=""
    local entry=""
    local needed=""
    local dep=""
    local dynamic=""
    local -a entries=()
    local -a deps=()
    local -A used=()

    for file in "${VENDOR_FILES[@]}"; do
        dynamic=$(dynamic_of "${file}")
        soname=$(sed -n 's/.*(SONAME).*\[\(.*\)\]/\1/p' <<< "${dynamic}")
        [[ -n "${soname}" ]] || die "Outside vendor library has no soname: ${file}"
        [[ -z "${VENDOR[${soname}]:-}" ]] || die "Two outside vendor libraries have the soname ${soname}"
        VENDOR["${soname}"]="${file}"
    done
    for name in "${ORDER[@]}"; do
        read -r -a entries <<< "${M_LIBS[${name}]}" || true
        for entry in "${entries[@]}"; do
            [[ -s "${M_DIR[${name}]}/${entry}" ]] || die "Library of ${name} is missing: ${M_DIR[${name}]}/${entry}"
            while IFS= read -r needed; do
                [[ -n "${needed}" && -n "${VENDOR[${needed}]:-}" ]] || continue
                M_AFFECTED["${name}"]="YES"
                used["${needed}"]=1
            done < <(needed_of "${M_DIR[${name}]}/${entry}")
        done
        [[ -n "${M_DEPS[${name}]}" ]] || continue
        IFS=';' read -r -a deps <<< "${M_DEPS[${name}]}"
        for dep in "${deps[@]}"; do
            [[ "${M_AFFECTED[${dep%% *}]}" == "NO" ]] || M_AFFECTED["${name}"]="YES"
        done
    done
    for soname in "${!VENDOR[@]}"; do
        [[ -n "${used[${soname}]:-}" ]] || die "Outside vendor library ${VENDOR[${soname}]} is not used by ${STARTUP}: no library of its modules needs ${soname}"
    done
}

# Refuses a start when an installed module takes a symbol from the vendor
# library its build saw, and the outside vendor library of the same soname
# does not define that symbol.
function check_vendor_symbols {
    local name=""
    local entry=""
    local needed=""
    local reference=""
    local needs=""
    local reference_has=""
    local outside_has=""
    local missing=""
    local symbol=""
    local found="NO"
    local -a entries=()

    [[ ${#VENDOR[@]} -gt 0 ]] || return 0
    for name in "${ORDER[@]}"; do
        [[ "${M_AFFECTED[${name}]}" == "YES" && -z "${OUTSIDE[${name}]:-}" ]] || continue
        read -r -a entries <<< "${M_LIBS[${name}]}" || true
        for entry in "${entries[@]}"; do
            while IFS= read -r needed; do
                [[ -n "${needed}" && -n "${VENDOR[${needed}]:-}" ]] || continue
                reference=$(built_against "${M_DIR[${name}]}/${entry}" "${needed}")
                [[ -n "${reference}" && "${reference}" != "${VENDOR[${needed}]}" ]] || continue
                needs=$(symbols_of undefined "${M_DIR[${name}]}/${entry}")
                reference_has=$(symbols_of defined "${reference}")
                outside_has=$(symbols_of defined "${VENDOR[${needed}]}")
                missing=$(LC_ALL=C comm -23 <(LC_ALL=C comm -12 <(printf '%s\n' "${needs}") <(printf '%s\n' "${reference_has}")) <(printf '%s\n' "${outside_has}"))
                [[ -n "${missing}" ]] || continue
                found="YES"
                while IFS= read -r symbol; do
                    printf '%s: %s %s needs %s, which %s does not define\n' "${SCRIPT_NAME}" "${name}" "${entry}" "${symbol}" "${VENDOR[${needed}]}" >&2
                done <<< "${missing}"
            done < <(needed_of "${M_DIR[${name}]}/${entry}")
        done
    done
    [[ "${found}" == "NO" ]] || die "An installed module needs symbols that an outside vendor library does not define; see the lines above."
}

# Refuses a start when an installed module takes a symbol from the
# installed build of a module that comes from outside, and the outside
# build does not define that symbol. The installed build is the reference
# only: it tells which symbols the installed module takes from it.
function check_symbols {
    local name=""
    local other=""
    local dep=""
    local version=""
    local reference=""
    local entry=""
    local user=""
    local missing=""
    local needs=""
    local reference_has=""
    local outside_has=""
    local found="NO"
    local -a deps=()
    local -a entries=()
    local -a users=()

    for name in "${ORDER[@]}"; do
        read -r -a entries <<< "${M_LIBS[${name}]}" || true
        for entry in "${entries[@]}"; do
            [[ -s "${M_DIR[${name}]}/${entry}" ]] || die "Library of ${name} is missing: ${M_DIR[${name}]}/${entry}"
        done
    done
    for name in "${ORDER[@]}"; do
        [[ "${M_AFFECTED[${name}]}" == "YES" && -z "${OUTSIDE[${name}]:-}" ]] || continue
        read -r -a users <<< "${M_LIBS[${name}]}" || true
        for other in "${!OUTSIDE[@]}"; do
            version=""
            if [[ -n "${M_DEPS[${name}]}" ]]; then
                IFS=';' read -r -a deps <<< "${M_DEPS[${name}]}"
                for dep in "${deps[@]}"; do
                    [[ "${dep%% *}" != "${other}" ]] || version="${dep#* }"
                done
            fi
            if [[ -n "${version}" ]]; then
                reference="${EPICS_MODULES}/${other}-${version}"
            else
                reference="${EPICS_MODULES}/${other}"
            fi
            [[ -d "${reference}" ]] || continue
            read -r -a entries <<< "${M_LIBS[${other}]}" || true
            for entry in "${entries[@]}"; do
                [[ -s "${reference}/${entry}" ]] || continue
                for user in "${users[@]}"; do
                    needs=$(symbols_of undefined "${M_DIR[${name}]}/${user}")
                    reference_has=$(symbols_of defined "${reference}/${entry}")
                    outside_has=$(symbols_of defined "${M_DIR[${other}]}/${entry}")
                    missing=$(LC_ALL=C comm -23 <(LC_ALL=C comm -12 <(printf '%s\n' "${needs}") <(printf '%s\n' "${reference_has}")) <(printf '%s\n' "${outside_has}"))
                    [[ -n "${missing}" ]] || continue
                    found="YES"
                    while IFS= read -r dep; do
                        printf '%s: %s %s needs %s, which %s does not define\n' "${SCRIPT_NAME}" "${name}" "${user}" "${dep}" "${M_DIR[${other}]}/${entry}" >&2
                    done <<< "${missing}"
                done
            done
        done
    done
    [[ "${found}" == "NO" ]] || die "An installed module needs symbols that an outside module does not define; see the lines above."
}

# Refuses a start when a library of an outside module was built against a
# file other than the one this IOC loads. The run path of the library
# names what the build saw; the load set names what the IOC loads.
function check_built_against {
    local name=""
    local entry=""
    local library=""
    local soname=""
    local needed=""
    local runpath=""
    local dir=""
    local resolved=""
    local base_lib=""
    local dynamic=""
    local found="NO"
    local -a entries=()
    local -a dirs=()
    local -A load_set=()

    base_lib=$(readlink -e -- "${EPICS_BASE}/lib/${EPICS_HOST_ARCH}") || die "Cannot resolve the Base library directory."
    for name in "${ORDER[@]}"; do
        read -r -a entries <<< "${M_LIBS[${name}]}" || true
        for entry in "${entries[@]}"; do
            library=$(readlink -e -- "${M_DIR[${name}]}/${entry}") || continue
            dynamic=$(dynamic_of "${library}")
            soname=$(sed -n 's/.*(SONAME).*\[\(.*\)\]/\1/p' <<< "${dynamic}")
            load_set["${soname:-${library##*/}}"]="${library}"
        done
    done
    for soname in "${!VENDOR[@]}"; do
        load_set["${soname}"]="${VENDOR[${soname}]}"
    done
    for name in "${!OUTSIDE[@]}"; do
        read -r -a entries <<< "${M_LIBS[${name}]}" || true
        for entry in "${entries[@]}"; do
            library="${M_DIR[${name}]}/${entry}"
            dynamic=$(dynamic_of "${library}")
            runpath=$(sed -n 's/.*(RUNPATH).*\[\(.*\)\]/\1/p; s/.*(RPATH).*\[\(.*\)\]/\1/p' <<< "${dynamic}" | head -n 1)
            runpath="${runpath//\$ORIGIN/${library%/*}}"
            runpath="${runpath//\$\{ORIGIN\}/${library%/*}}"
            IFS=':' read -r -a dirs <<< "${runpath}"
            while IFS= read -r needed; do
                [[ -n "${needed}" ]] || continue
                resolved=""
                for dir in "${dirs[@]}"; do
                    [[ -n "${dir}" && -e "${dir}/${needed}" ]] || continue
                    resolved=$(readlink -e -- "${dir}/${needed}")
                    break
                done
                [[ -n "${resolved}" ]] || continue
                if [[ -n "${load_set[${needed}]:-}" ]]; then
                    if [[ "${resolved}" != "${load_set[${needed}]}" ]]; then
                        printf '%s: %s was built against %s, but this IOC loads %s\n' "${SCRIPT_NAME}" "${library}" "${resolved}" "${load_set[${needed}]}" >&2
                        found="YES"
                    fi
                elif [[ -e "${base_lib}/${needed}" && "${resolved}" != "$(readlink -e -- "${base_lib}/${needed}")" ]]; then
                    printf '%s: %s was built against %s, but the selected Base has %s\n' "${SCRIPT_NAME}" "${library}" "${resolved}" "${base_lib}/${needed}" >&2
                    found="YES"
                fi
            done < <(sed -n 's/.*(NEEDED).*\[\(.*\)\]/\1/p' <<< "${dynamic}")
        done
    done
    [[ "${found}" == "NO" ]] || die "An outside module was built against other libraries than this IOC loads; see the lines above."
}

# Compares the GNU build-id of every library of an installed module that
# this script loads itself with the build record of that module, because
# iocsh.bash does not see those modules. A record of format 2 names the
# build-id of each library; a library with another build-id, or without a
# line in the record, is a difference and refuses the start. A record of
# format 1 holds no build-id: the module is reported and not refused.
function check_build_ids {
    local name=""
    local entry=""
    local record=""
    local line=""
    local format=""
    local recorded=""
    local output=""
    local id=""
    local found="NO"
    local -a entries=()

    for name in "${ORDER[@]}"; do
        [[ "${M_AFFECTED[${name}]}" == "YES" && -z "${OUTSIDE[${name}]:-}" ]] || continue
        record="${M_DIR[${name}]}/${RECORD_FILE}"
        [[ -s "${record}" ]] || die "Module ${name} ${M_VERSION[${name}]} has no build record: ${record}"
        format=""
        while IFS= read -r line || [[ -n "${line:-}" ]]; do
            line="${line//$'\r'/}"
            if [[ "${line}" == format=* ]]; then
                format="${line#format=}"
                break
            fi
        done < "${record}"
        case "${format}" in
            1)
                printf '%s: %s %s has a build record of format 1; its build-id is not compared\n' "${SCRIPT_NAME}" "${name}" "${M_VERSION[${name}]}" >&2
                continue
                ;;
            2) ;;
            *) die "Unsupported build record format in ${record}: ${format:-missing}" ;;
        esac
        read -r -a entries <<< "${M_LIBS[${name}]}" || true
        for entry in "${entries[@]}"; do
            recorded=""
            while IFS= read -r line || [[ -n "${line:-}" ]]; do
                line="${line//$'\r'/}"
                if [[ "${line}" == "buildid=${entry} "* ]]; then
                    recorded="${line#"buildid=${entry} "}"
                    break
                fi
            done < "${record}"
            output=$(bash "${ELF_TOOL}" buildid --object "${M_DIR[${name}]}/${entry}") || die "Cannot read the build-id of ${M_DIR[${name}]}/${entry}"
            id="${output%%$'\t'*}"
            if [[ -z "${recorded}" ]]; then
                printf '%s: %s %s %s has no build-id in %s\n' "${SCRIPT_NAME}" "${name}" "${M_VERSION[${name}]}" "${entry}" "${RECORD_FILE}" >&2
                found="YES"
            elif [[ "${recorded}" != "${id}" ]]; then
                printf '%s: %s %s %s build-id %s recorded %s\n' "${SCRIPT_NAME}" "${name}" "${M_VERSION[${name}]}" "${entry}" "${id}" "${recorded}" >&2
                found="YES"
            fi
        done
    done
    [[ "${found}" == "NO" ]] || die "An installed module that ${SCRIPT_NAME} loads itself differs from its build record; see the lines above."
}

function write_startup {
    local out="$1"
    local name=""
    local entry=""
    local quoted=""
    local quoted_includes=""
    local includes=""
    local native=""
    local has_onerror="NO"
    local line=""
    local -a entries=()
    local -a dbd_dirs=()

    native=$(readlink -e -- "${EPICS_MODULES}/${NATIVE_MODULE}") || die "Cannot resolve ${EPICS_MODULES}/${NATIVE_MODULE}"
    for line in "${BODY_LINES[@]}"; do
        [[ ! "${line}" =~ ${ONERROR_PATTERN} ]] || has_onerror="YES"
    done
    {
        # The loads below run in the scope of the startup copy, which starts
        # with "on error continue", so they need their own setting.
        printf 'on error break\n'
        for name in "${ORDER[@]}"; do
            [[ "${M_AFFECTED[${name}]}" == "NO" ]] || continue
            printf 'module %s %s\n' "${name}" "${M_VERSION[${name}]}"
        done
        for name in "${ORDER[@]}"; do
            [[ "${M_AFFECTED[${name}]}" == "NO" ]] || continue
            [[ -z "${M_DBDS[${name}]}" ]] || dbd_dirs+=("${M_DIR[${name}]}/dbd")
        done
        for name in "${!VENDOR[@]}"; do
            printf '# %s: vendor library %s from outside the tree\n' "${SCRIPT_NAME}" "${name}"
            quote_iocsh "${VENDOR[${name}]}" quoted
            printf 'dlload(%s)\n' "${quoted}"
        done
        for name in "${ORDER[@]}"; do
            [[ "${M_AFFECTED[${name}]}" == "YES" ]] || continue
            if [[ -n "${OUTSIDE[${name}]:-}" ]]; then
                printf '# %s: %s from outside the tree: %s\n' "${SCRIPT_NAME}" "${name}" "${M_DIR[${name}]}"
            else
                printf '# %s: %s %s is installed and depends on an outside module or library\n' "${SCRIPT_NAME}" "${name}" "${M_VERSION[${name}]}"
            fi
            read -r -a entries <<< "${M_LIBS[${name}]}" || true
            for entry in "${entries[@]}"; do
                quote_iocsh "${M_DIR[${name}]}/${entry}" quoted
                printf 'dlload(%s)\n' "${quoted}"
            done
            read -r -a entries <<< "${M_DBDS[${name}]}" || true
            if [[ ${#entries[@]} -gt 0 ]]; then
                includes="${M_DIR[${name}]}/dbd"
                for entry in "${dbd_dirs[@]}"; do
                    includes="${includes}:${entry}"
                done
                includes="${includes}:${EPICS_BASE}/dbd:${native}/dbd"
                quote_iocsh "${includes}" quoted_includes
                for entry in "${entries[@]}"; do
                    [[ -s "${M_DIR[${name}]}/${entry}" ]] || die "DBD of ${name} is missing: ${M_DIR[${name}]}/${entry}"
                    quote_iocsh "${M_DIR[${name}]}/${entry}" quoted
                    printf 'dbLoadDatabase(%s, %s, "")\n' "${quoted}" "${quoted_includes}"
                done
                dbd_dirs+=("${M_DIR[${name}]}/dbd")
            fi
            quote_iocsh "${M_DIR[${name}]}" quoted
            printf 'epicsEnvSet("%s", %s)\n' "${M_MACRO[${name}]}" "${quoted}"
        done
        printf 'registerAllRecordDeviceDrivers(pdbbase)\n'
        # A startup with its own setting starts as it does under iocsh.bash.
        [[ "${has_onerror}" == "NO" ]] || printf 'on error continue\n'
        printf '%s\n' "${BODY_LINES[@]}"
    } > "${out}"
}

function main {
    local out=""
    local request=""
    local setup_script=""
    local -a inputs=()

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -o|--outside)
                [[ $# -ge 2 && "$2" =~ ^(${NAME_PATTERN})=(/.+)$ ]] || die_usage '--outside needs NAME=ABSOLUTE-DIR.'
                [[ -d "${BASH_REMATCH[2]}" ]] || die "Outside directory of ${BASH_REMATCH[1]} does not exist: ${BASH_REMATCH[2]}"
                [[ "${BASH_REMATCH[1]}" != "${NATIVE_MODULE}" ]] || die "${NATIVE_MODULE} is part of the IOC executable and cannot come from outside."
                OUTSIDE["${BASH_REMATCH[1]}"]=$(readlink -e -- "${BASH_REMATCH[2]}")
                shift
                ;;
            -V|--outside-vendor)
                [[ $# -ge 2 && "$2" == /* ]] || die_usage '--outside-vendor needs an absolute library file.'
                [[ -f "$2" ]] || die "Outside vendor library does not exist: $2"
                VENDOR_FILES+=("$(readlink -e -- "$2")")
                shift
                ;;
            -e|--environment) [[ $# -ge 2 ]] || die_usage 'Missing tree.'; ENVIRONMENT="$2"; shift ;;
            -n|--show) SHOW="YES" ;;
            -k|--keep) [[ $# -ge 2 ]] || die_usage 'Missing file.'; KEEP="$2"; shift ;;
            -S|-v|-l) PASS_ARGS+=("$1") ;;
            -h|--help) usage; return 0 ;;
            -*) die_usage "Unknown option: $1" ;;
            *) inputs+=("$1") ;;
        esac
        shift
    done
    [[ ${#inputs[@]} -eq 1 ]] || die_usage 'Specify one IOC startup file.'
    STARTUP="${inputs[0]}"
    [[ -f "${STARTUP}" && -r "${STARTUP}" ]] || die "Cannot read startup file: ${STARTUP}"
    LOADER="${SCRIPT_DIR}/iocsh.bash"
    ELF_TOOL="${SCRIPT_DIR}/iocsh_elf.bash"
    [[ -s "${LOADER}" && -s "${ELF_TOOL}" ]] || die "Cannot find iocsh.bash and iocsh_elf.bash beside ${SCRIPT_NAME}"
    if [[ -n "${ENVIRONMENT}" ]]; then
        setup_script="${ENVIRONMENT}/setEpicsEnv.bash"
        [[ -r "${setup_script}" ]] || die "Cannot read environment setup: ${setup_script}"
        set +u
        # shellcheck source=/dev/null
        source "${setup_script}" disable > /dev/null
        set -u
    fi
    [[ -n "${EPICS_BASE:-}" && -n "${EPICS_MODULES:-}" ]] || die 'Source setEpicsEnv.bash first, or select a tree with --environment.'

    require_command readelf
    require_command readlink
    require_command awk
    require_command comm
    read_startup
    for request in "${REQUESTS[@]}"; do
        walk "${request%%|*}" "${request#*|}"
    done
    for request in "${!OUTSIDE[@]}"; do
        [[ -n "${M_STATE[${request}]:-}" ]] || die "Outside module ${request} is not used by ${STARTUP}: no module line names it or depends on it"
    done
    mark_vendor_users
    check_symbols
    check_vendor_symbols
    check_built_against
    check_build_ids

    if [[ -n "${KEEP}" ]]; then
        out="${KEEP}"
    else
        out=$(mktemp "${TMPDIR:-/tmp}/${SCRIPT_NAME}.XXXXXX")
        OUT_FILE="${out}"
        trap 'rm -f -- "${OUT_FILE}"' EXIT
    fi
    write_startup "${out}"
    if [[ "${SHOW}" == "YES" ]]; then
        printf '# %s: startup written for iocsh.bash\n' "${SCRIPT_NAME}"
        cat -- "${out}"
        printf '# %s: what iocsh.bash generates from it\n' "${SCRIPT_NAME}"
        bash "${LOADER}" -n "${out}"
        return 0
    fi
    bash "${LOADER}" "${PASS_ARGS[@]}" "${out}"
}

main "$@"
