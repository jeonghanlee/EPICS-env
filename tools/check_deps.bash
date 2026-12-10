#!/usr/bin/env bash
#
#  Copyright (c) 2025 -         Jeong Han Lee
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
#
#
# Author  : Jeong Han Lee
# email   : jeonghan.lee@gmail.com
# Date    : 2026-07-21
# version : 1.1.0
#
#declare -g SC_RPATH;
#declare -g SC_NAME;
#declare -g SC_TOP;
#declare -g SC_TIME;

#SC_RPATH="$(realpath "$0")";
#SC_NAME=${0##*/};
#SC_TOP="${SC_RPATH%/*}"
#SC_TIME="$(date +%y%m%d%H%M)"

ulimit -c unlimited

# shellcheck disable=SC2317,SC2329
function pushdd { builtin pushd "$@" > /dev/null || exit; }
# shellcheck disable=SC2317,SC2329
function popdd  { builtin popd  > /dev/null || exit; }

declare -a bin_files;
declare -a so_files;
declare -g VERBOSE="NO"
declare -g REPORT_ONLY="NO"
declare -i bin_rpath_count=0
declare -i so_rpath_count=0
declare -i bin_abspath_count=0
declare -i so_abspath_count=0
declare -i so_lostrunpath_count=0
declare -A tree_libnames

while [[ "$1" =~ ^- ]]; do
  case $1 in
    -v | --verbose ) VERBOSE="YES" ;;
    --report-only ) REPORT_ONLY="YES" ;;
    * ) echo "Invalid option: $1" >&2; exit 1 ;;
  esac
  shift
done

## A missing readelf would leave every count at 0 and pass silently (a green gate
## that never ran). Fail closed instead of reporting a false clean tree.
if ! command -v readelf >/dev/null 2>&1; then
    echo ">> ERROR: readelf not found; cannot analyze dependencies." >&2
    exit 2
fi

TARGET="${1:-}";
## Without a positional argument, resolve the installed tree through make.
if (( $# == 0 )); then
    ## Nested make read runs with the caller's MAKEFLAGS cleared so an
    ## outer "make -C" cannot pollute the captured value (issue #35).
    if ! TARGET=$(MAKEFLAGS='' make -s --no-print-directory print-INSTALL_LOCATION_EPICS); then
        printf '%s\n' '>> ERROR: cannot resolve INSTALL_LOCATION_EPICS; set INSTALL_LOCATION_EPICS or pass a valid <installed_tree>.' >&2
        exit 2
    fi
fi

if [[ -z "$TARGET" ]]; then
    printf '%s\n' '>> ERROR: installed-tree path is empty; set INSTALL_LOCATION_EPICS or pass a valid <installed_tree>.' >&2
    exit 2
fi
if [[ ! -d "$TARGET" ]]; then
    printf '>> ERROR: installed-tree path is not a directory: %s; set INSTALL_LOCATION_EPICS or pass a valid <installed_tree>.\n' "$TARGET" >&2
    exit 2
fi

BASE_TARGET=${TARGET}/base
MODS_TARGET=${TARGET}/modules
VEND_TARGET=${TARGET}/vendor

## Host architecture of the installed tree: EPICS_HOST_ARCH when set, otherwise
## the value the tree's Base reports, as Base's configure/CONFIG resolves it.
HOST_ARCH="${EPICS_HOST_ARCH:-}"
if [[ -z "$HOST_ARCH" ]]; then
    if ! HOST_ARCH=$(perl "${BASE_TARGET}/lib/perl/EpicsHostArch.pl") || [[ -z "$HOST_ARCH" ]]; then
        printf '>> ERROR: cannot resolve the host architecture of %s; set EPICS_HOST_ARCH.\n' "$BASE_TARGET" >&2
        exit 2
    fi
fi
BIN_FOLDER="bin/${HOST_ARCH}"
SO_FOLDER="lib/${HOST_ARCH}"

if [[ "$VERBOSE" == "YES" ]]; then
    printf "%s\n" "${BASE_TARGET}"
    printf "%s\n" "${MODS_TARGET}"
    printf "%s\n" "${VEND_TARGET}"
fi

## BASE bin and lib folders
BASE_BIN_PATH=${BASE_TARGET}/${BIN_FOLDER}
BASE_SO_PATH=${BASE_TARGET}/${SO_FOLDER}

## MODULES bin folders
declare -a MODS_BIN_PATHS=( "${MODS_TARGET}"/*/"${BIN_FOLDER}" )
## exclude symlinks
# declare -a MODS_SO_PATHS=( ${MODS_TARGET}/*/${SO_FOLDER} )
## MODULES lib folders
mapfile -t MODS_SO_PATHS < <(find -P "${MODS_TARGET}" -type d -wholename "*/${SO_FOLDER}")
if [[ "$VERBOSE" == "YES" ]]; then
    printf '%s\n' "${MODS_SO_PATHS[@]}"
fi
## VENDOR lib folder
VEND_SO_PATH=${VEND_TARGET}/lib

## BASE : exec files, exclude symlinks
if [ -d "$BASE_BIN_PATH" ]; then
    mapfile -t bin_files < <(find "${BASE_BIN_PATH}" -type f -print0 |xargs -0 --no-run-if-empty grep -IL .)
else
    ## Without the Base folder of the host architecture nothing is checked;
    ## stop instead of reporting a clean tree.
    printf ">> ERROR: Directory '%s' does not exist.\n" "$BASE_BIN_PATH" >&2
    exit 2
fi
## MODULES : exec files, exclude symlinks
for path in "${MODS_BIN_PATHS[@]}"; do
    if [ -d "$path" ]; then
        mapfile -t -O "${#bin_files[@]}" bin_files < <(find "$path" -type f -print0 |xargs -0 --no-run-if-empty grep -IL .)
    else
        echo ">> Directory '$path' does not exist."
    fi
done
## Versioned module directories and unversioned links share canonical files.
declare -A seen_bin_paths=()
declare -a canonical_bin_files=()
for exec_file in "${bin_files[@]}"; do
    if ! canonical_bin_path=$(realpath -e -- "$exec_file"); then
        printf '>> ERROR: cannot resolve executable path: %s.\n' "$exec_file" >&2
        exit 2
    fi
    if [[ -z "${seen_bin_paths[$canonical_bin_path]:-}" ]]; then
        seen_bin_paths["$canonical_bin_path"]=1
        canonical_bin_files+=("$canonical_bin_path")
    fi
done
bin_files=( "${canonical_bin_files[@]}" )

## BASE : so files
if [ -d "$BASE_SO_PATH" ]; then
    mapfile -t so_files  < <(find -P "${BASE_SO_PATH}" -type f -name "*.so*")
else
    printf ">> ERROR: Directory '%s' does not exist.\n" "$BASE_SO_PATH" >&2
    exit 2
fi
## MODULES : so files
for path in "${MODS_SO_PATHS[@]}"; do
    if [ -d "$path" ]; then
        mapfile -t -O "${#so_files[@]}" so_files < <(find -P "${path}" -type f -name "*.so*")
    else
        echo ">> Directory '$path' does not exist."
    fi
done
## VENDOR : so files
if [ -d "$VEND_SO_PATH" ]; then
    mapfile -t -O "${#so_files[@]}" so_files < <(find -P "${VEND_SO_PATH}" -type f -name "*.so*")
else
    echo ">> Directory '$VEND_SO_PATH' does not exist."
fi

## Build a name set of every library (real file and symlink) in the installed
## tree, used to classify each NEEDED entry as tree-local or system. The probe
## matches symlinks (no -type f), so an unversioned soname that resolves only to
## a ".so" symlink is still recognized as a tree dependency.
for _lib_dir in "${BASE_SO_PATH}" "${MODS_SO_PATHS[@]}" "${VEND_SO_PATH}"; do
    [[ -d "$_lib_dir" ]] || continue
    while IFS= read -r _libname; do
        tree_libnames["$_libname"]=1
    done < <(find "$_lib_dir" \( -type f -o -type l \) -printf '%f\n' 2>/dev/null)
done

if [[ "$VERBOSE" == "YES" ]]; then
	echo ">> Binary Files"
fi
for exec_file in "${bin_files[@]}"; do
    readelf_output=$(readelf -d "$exec_file")
	if [[ "$VERBOSE" == "YES" ]]; then
		echo ">> BIN : $exec_file"
		echo "$readelf_output" | grep "NEEDED\|RUNPATH\|RPATH"
	fi
    if echo "$readelf_output" | grep -q "RPATH"; then
        echo -e ">> \033[31mWARNING: RPATH detected in $exec_file. This can cause portability issues.\033[0m" >&2
        ((bin_rpath_count++))
    fi
    bin_runpath_string=$(echo "$readelf_output" | grep -E 'R(UN)?PATH' | awk '{print $NF}' | tr -d '[]' | paste -sd: )
    IFS=':' read -ra bin_paths <<< "$bin_runpath_string"
    for bin_entry in "${bin_paths[@]}"; do
        if [[ "$bin_entry" =~ ^/usr/lib(|64|32|/[^/]+-linux-gnu) ]]; then
            echo -e ">> \033[33mNOTE: R(UN)PATH in $exec_file includes a standard system library path (e.g., /usr/lib, /usr/lib64, etc.).\033[0m" >&2
        elif [[ "$bin_entry" =~ ^/ ]]; then
            echo -e ">> \033[31mWARNING: R(UN)PATH contains an absolute path in $exec_file. This can cause portability issues.\033[0m" >&2
            ((bin_abspath_count++))
        fi
    done
done

if [[ "$VERBOSE" == "YES" ]]; then
	echo ">> Shared Library Files"
fi
for so_file in "${so_files[@]}"; do
    readelf_output=$(readelf -d "$so_file")
	if [[ "$VERBOSE" == "YES" ]]; then
	    echo ">> SO  : $so_file "
		echo "$readelf_output" | grep "NEEDED\|RUNPATH\|RPATH"
	fi
    if echo "$readelf_output" | grep -q "RPATH"; then
        echo -e ">> \033[31mWARNING: RPATH detected in $so_file. This can cause portability issues.\033[0m" >&2
        ((so_rpath_count++))
    fi
    so_runpath_string=$(echo "$readelf_output" | grep -E 'R(UN)?PATH' | awk '{print $NF}' | tr -d '[]' | paste -sd: )
    IFS=':' read -ra so_paths <<< "$so_runpath_string"
    for so_entry in "${so_paths[@]}"; do
        if [[ "$so_entry" =~ ^/usr/lib(|64|32|/[^/]+-linux-gnu) ]]; then
            echo -e ">> \033[33mNOTE: R(UN)PATH in $so_file includes a standard system library path (e.g., /usr/lib, /usr/lib64, etc.).\033[0m" >&2
        elif [[ "$so_entry" =~ ^/ ]]; then
            echo -e ">> \033[31mWARNING: $so_file R(UN)PATH contains an absolute path :$so_entry. This can cause portability issues.\033[0m" >&2
            ((so_abspath_count++))
        fi
    done
    ## Lost-runpath check: an object whose R(UN)PATH lacks $ORIGIN cannot locate a
    ## tree-local dependency reliably. Exempt a self-contained prebuilt blob whose
    ## NEEDED entries are all system libraries (e.g. the ADVimba Vimba SDK).
    # shellcheck disable=SC2016
    if [[ "$so_runpath_string" != *'$ORIGIN'* ]]; then
        so_has_tree_dep="NO"
        while IFS= read -r so_needed; do
            [[ -n "$so_needed" ]] || continue
            if [[ -n "${tree_libnames[$so_needed]:-}" ]]; then
                so_has_tree_dep="YES"
                break
            fi
        done < <(echo "$readelf_output" | grep 'NEEDED' | sed -e 's/.*\[\(.*\)\].*/\1/')
        if [[ "$so_has_tree_dep" == "YES" ]]; then
            echo -e ">> \033[31mWARNING: $so_file R(UN)PATH lacks \$ORIGIN but needs a tree library (lost runpath).\033[0m" >&2
            ((so_lostrunpath_count++))
        fi
    fi
done

# Print the final count at the end of the script
echo "--------------------------------------------------------"
printf " >> BIN: Total Files with   RPATH / ALL: \033[31m%3s\033[0m / %3s\n" "$bin_rpath_count" "${#bin_files[@]}"
printf " >>  SO: Total Files with   RPATH / ALL: \033[31m%3s\033[0m / %3s\n" "$so_rpath_count" "${#so_files[@]}"
printf " >> BIN: Total Files with ABSPATH / ALL: \033[31m%3s\033[0m / %3s\n" "$bin_abspath_count" "${#bin_files[@]}"
printf " >>  SO: Total Files with ABSPATH / ALL: \033[31m%3s\033[0m / %3s\n" "$so_abspath_count" "${#so_files[@]}"
printf " >>  SO: Total Files with LOSTORG / ALL: \033[31m%3s\033[0m / %3s\n" "$so_lostrunpath_count" "${#so_files[@]}"
echo "--------------------------------------------------------"

## Strict gate (default): fail when any dependency violation was found.
## --report-only downgrades to the historical print-and-pass behavior.
if [[ "$REPORT_ONLY" != "YES" ]]; then
    total_violations=$(( bin_rpath_count + so_rpath_count + bin_abspath_count + so_abspath_count + so_lostrunpath_count ))
    if (( total_violations > 0 )); then
        echo -e ">> \033[31mSTRICT: ${total_violations} dependency violation(s) found; failing.\033[0m" >&2
        exit 2
    fi
fi
exit 0
