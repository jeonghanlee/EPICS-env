#!/usr/bin/env bash
# Development loader dev_iocsh.bash of the installed tree against real
# builds outside that tree. The script builds its outside modules itself in
# its output directory and writes nothing in the checkout: each source is a
# clone of a module source directory of the checkout with the working state
# of that directory applied, and the support module devloaderDemo of this
# directory is the module that the tree lacks. The checkout must be the one
# that built the tree. Apart from the failed load named below,
# every start serves a record through Channel Access with the outside
# library in the memory map of the IOC; every refusal ends with status 78
# before an IOC starts. One more case is a library whose load fails inside
# the IOC, which must end with a failure before the rest of the startup
# runs. After each case the tree and the outside directories are compared
# with their content before the cases, and the directory for the written
# startup file must be empty.
# shellcheck source=common.bash disable=SC1091
source "$(dirname "${BASH_SOURCE[0]}")/common.bash"
iocsh_test_require
iocsh_test_env
T="${IOCSH_TEST_TREE}"; R="${IOCSH_TEST_REPO}"; A="${EPICS_HOST_ARCH}"
D="${IOCSH_TEST_OUT}/dev_loader"; iocsh_test_trash "${D}"
mkdir -p "${D}/src" "${D}/out/empty" "${D}/vendor/copy" "${D}/vendor/nosymbol" "${D}/tmp" "${D}/run"
D=$(readlink -e "${D}") || exit 2; cd "${D}/run" || exit 2
readonly TOOL_TMP="${D}/tmp"
readonly REFUSED=78
readonly USAGE=64
JOBS=$(nproc 2>/dev/null || printf '2')
TOOL=(dev_iocsh.bash)
N=0
IOC_PROCESSES=()

iocsh_test_section "context"
date -u +'%Y-%m-%dT%H:%M:%SZ'
printf 'tree %s\nrepo %s\narch %s\n' "${T}" "${R}" "${A}"
printf 'tool %s\n' "$(command -v dev_iocsh.bash)"
iocsh_test_check "the tree holds dev_iocsh.bash beside iocsh.bash" test -x "${T}/base/bin/${A}/dev_iocsh.bash"
iocsh_test_check "the installed tool equals the source" cmp "${R}/tools/dev_iocsh.bash" "${T}/base/bin/${A}/dev_iocsh.bash"

# Prints one digest of every file and link below the given directories.
function content {
    {
        find "$@" -type f -print0 2>/dev/null | LC_ALL=C sort -z | xargs -0 -r sha256sum 2>/dev/null
        find "$@" -type l -printf '%p %l\n' 2>/dev/null | LC_ALL=C sort
    } | sha256sum | cut -d' ' -f1
}

# clone_source LABEL SOURCE  clones a module source directory of the
# checkout and gives the clone the working state of that directory: the
# changes of its tracked files and the files that a patch added.
function clone_source {
    local source="${R}/$2"
    local clone="${D}/src/$1"
    local file=""

    git clone -q -- "${source}" "${clone}" 2> "${D}/clone-$1.err" || return 1
    if [[ -n "$(git -C "${source}" diff --binary)" ]]; then
        git -C "${source}" diff --binary | git -C "${clone}" apply || return 1
    fi
    while IFS= read -r -d '' file; do
        mkdir -p -- "${clone}/$(dirname -- "${file}")" || return 1
        cp -p -- "${source}/${file}" "${clone}/${file}" || return 1
    done < <(git -C "${source}" ls-files -z --others --exclude-standard)
}

# configure_clone LABEL SOURCE  writes the two configure files of a clone
# from the files that make conf wrote in the checkout, with the install
# location of the clone.
function configure_clone {
    local source="${R}/$2"
    local clone="${D}/src/$1"

    cat "${R}/RELEASE.local" "${source}/configure/RELEASE.local" > "${clone}/configure/RELEASE.local" || return 1
    {
        cat "${R}/CONFIG_SITE.local" || return 1
        sed "s|^INSTALL_LOCATION:=.*|INSTALL_LOCATION:=${D}/out/$1|" "${source}/configure/CONFIG_SITE.local" || return 1
    } > "${clone}/configure/CONFIG_SITE.local"
    grep -q -x "INSTALL_LOCATION:=${D}/out/$1" "${clone}/configure/CONFIG_SITE.local"
}

# build LABEL  builds a clone and records the result as a check.
function build {
    local status=0

    make -C "${D}/src/$1" -j"${JOBS}" > "${D}/build-$1.log" 2>&1 || status=$?
    printf 'build %s status %s\n' "$1" "${status}"
    iocsh_test_check "the outside build $1 succeeds" iocsh_test_eq "${status}" 0
}

iocsh_test_section "content before the builds"
SOURCES_BEFORE=$(git -C "${R}/asyn-src" status --short | sha256sum; git -C "${R}/StreamDevice-src" status --short | sha256sum)
TREE_STATE=$(content "${T}"); printf 'tree %s\n' "${TREE_STATE}"

iocsh_test_section "outside builds"
clone_source asyn asyn-src && configure_clone asyn asyn-src; printf 'prepare asyn status %s\n' $?
build asyn
clone_source asyn-nosym asyn-src && configure_clone asyn-nosym asyn-src; printf 'prepare asyn-nosym status %s\n' $?
grep -r -l -Z -w 'pasynManager' --include='*.c' --include='*.h' --include='*.cpp' --include='*.st' "${D}/src/asyn-nosym" | xargs -0 sed -i 's/\bpasynManager\b/pasynManagerRenamed/g'
build asyn-nosym
clone_source stream-tree StreamDevice-src && configure_clone stream-tree StreamDevice-src; printf 'prepare stream-tree status %s\n' $?
build stream-tree
clone_source stream-out StreamDevice-src && configure_clone stream-out StreamDevice-src; printf 'prepare stream-out status %s\n' $?
sed -i "s|^ASYN=.*|ASYN=${D}/out/asyn|" "${D}/src/stream-out/configure/RELEASE.local"
iocsh_test_check "stream-out is configured against the outside asyn" grep -q -x "ASYN=${D}/out/asyn" "${D}/src/stream-out/configure/RELEASE.local"
build stream-out

cp -a -- "${R}/examples/iocsh/tests/devloaderDemo" "${D}/src/demo" || exit 2
cp -- "${R}/RELEASE.local" "${D}/src/demo/configure/RELEASE.local" || exit 2
{ cat "${R}/CONFIG_SITE.local"; printf 'INSTALL_LOCATION:=%s\n' "${D}/out/demo"; } > "${D}/src/demo/configure/CONFIG_SITE.local"
git -C "${D}/src/demo" init -q && git -C "${D}/src/demo" add -A && git -C "${D}/src/demo" -c user.name=verify -c user.email=verify@localhost commit -q -m 'Source of the outside build'
printf 'demo source commit status %s\n' $?
build demo
cp -a -- "${D}/out/demo" "${D}/out/demo-nocfg" || exit 2
META=(--module devloaderDemo --install "${D}/out/demo" --version dev --tag HEAD --base-version "${T##*/}" --base "${EPICS_BASE}")
bash "${R}/tools/iocsh_metadata.bash" record "${META[@]}" --source "${D}/src/demo" > "${D}/meta-record.log" 2>&1; s=$?; printf 'metadata record status %s\n' "${s}"
iocsh_test_check "the unchanged iocsh_metadata.bash writes the build record of the outside module" iocsh_test_eq "${s}" 0
bash "${R}/tools/iocsh_metadata.bash" generate "${META[@]}" --modules "${EPICS_MODULES}" --pvxs "$(readlink -e "${EPICS_MODULES}/pvxs")" --macro DEVLOADERDEMO > "${D}/meta-generate.log" 2>&1; s=$?; printf 'metadata generate status %s\n' "${s}"
iocsh_test_check "the unchanged iocsh_metadata.bash writes the loader metadata of the outside module" iocsh_test_eq "${s}" 0
cat "${D}/out/demo/cfg/iocsh.conf"
cp -a -- "${D}/out/demo" "${D}/out/demo-nodbd" || exit 2
iocsh_test_trash "${D}/out/demo-nodbd/dbd/devloaderDemo.dbd"

iocsh_test_section "outside vendor libraries"
VENDOR_INSTALLED=$(readlink -e "${T}/vendor/lib/libuldaq.so.1"); printf 'installed %s\n' "${VENDOR_INSTALLED:-none}"
iocsh_test_check "the tree holds the vendor library libuldaq.so.1" test -n "${VENDOR_INSTALLED}"
VENDOR_COPY="${D}/vendor/copy/${VENDOR_INSTALLED##*/}"
cp -p -- "${VENDOR_INSTALLED}" "${VENDOR_COPY}"
VENDOR_NOSYMBOL="${D}/vendor/nosymbol/libuldaq.so.1"
gcc -shared -Wl,-soname,libuldaq.so.1 -o "${VENDOR_NOSYMBOL}" -x c /dev/null; printf 'library without symbols status %s\n' $?

if [[ "${IOCSH_TEST_FAIL}" -ne 0 ]]; then
    printf 'a build or a fixture failed; the cases are not run\n'
    iocsh_test_summary
    exit 1
fi

iocsh_test_section "content before the cases"
# An outside module whose library needs a library that no longer exists, so
# its load fails in the IOC although every check of the tool passes.
mkdir -p "${D}/out/broken/lib/${A}" "${D}/out/broken/cfg"
gcc -shared -Wl,-soname,libmissing.so -o "${D}/out/broken/libmissing.so" -x c /dev/null &&
    gcc -shared -o "${D}/out/broken/lib/${A}/libbroken.so" -x c /dev/null -Wl,--no-as-needed -L"${D}/out/broken" -lmissing
printf 'broken library status %s\n' $?
iocsh_test_trash "${D}/out/broken/libmissing.so"
printf 'format=1\nlib=lib/%s/libbroken.so\nmacro=BROKEN\n' "${A}" > "${D}/out/broken/cfg/iocsh.conf"
OUT_STATE=$(content "${D}/out" "${D}/vendor"); printf 'outside %s\n' "${OUT_STATE}"
iocsh_test_check "the outside builds left the tree unchanged" iocsh_test_eq "$(content "${T}")" "${TREE_STATE}"
iocsh_test_check "the outside builds left the module sources of the checkout unchanged" iocsh_test_eq "$(git -C "${R}/asyn-src" status --short | sha256sum; git -C "${R}/StreamDevice-src" status --short | sha256sum)" "${SOURCES_BEFORE}"

LIB_ASYN=$(readlink -e "${D}/out/asyn/lib/${A}/libasyn.so")
LIB_STREAM_OUT=$(readlink -e "${D}/out/stream-out/lib/${A}/libstream.so")
LIB_STREAM_TREE=$(readlink -e "${D}/out/stream-tree/lib/${A}/libstream.so")
LIB_DEMO=$(readlink -e "${D}/out/demo/lib/${A}/libdevloaderDemo.so")
INSTALLED_ASYN=$(readlink -e "${EPICS_MODULES}/asyn")
printf 'record(ai, "DEVLOADER:ai") { field(VAL, "7") }\n' > "${D}/run/test.db"
printf 'record(ai, "DEVLOADER:demo") { field(DTYP, "devloaderDemo") field(PINI, "YES") }\n' > "${D}/run/demo.db"
ST_STREAM="${D}/run/st-stream.cmd"; printf '%s\n' 'module StreamDevice' "dbLoadRecords(\"${D}/run/test.db\")" 'iocInit()' > "${ST_STREAM}"
ST_MEASCOMP="${D}/run/st-meascomp.cmd"; printf '%s\n' 'module measComp' "dbLoadRecords(\"${D}/run/test.db\")" 'iocInit()' > "${ST_MEASCOMP}"
ST_CALC="${D}/run/st-calc.cmd"; printf '%s\n' 'module calc' "dbLoadRecords(\"${D}/run/test.db\")" 'iocInit()' > "${ST_CALC}"
ST_DEMO="${D}/run/st-demo.cmd"; printf '%s\n' 'module devloaderDemo' "dbLoadRecords(\"${D}/run/demo.db\")" 'iocInit()' > "${ST_DEMO}"

# Checks that a case left no written startup file and changed neither the
# tree nor an outside directory.
function after_case {
    iocsh_test_check "$1: no written startup file is left" bash -c "[[ -z \"\$(ls -A '${TOOL_TMP}')\" ]]"
    iocsh_test_check "$1: the tree is unchanged" iocsh_test_eq "$(content "${T}")" "${TREE_STATE}"
    iocsh_test_check "$1: the outside directories are unchanged" iocsh_test_eq "$(content "${D}/out" "${D}/vendor")" "${OUT_STATE}"
}

# Prints the process at the end of the chain of first children of a process:
# the IOC that iocsh.bash started for the tool.
function ioc_process {
    local pid="$1"
    local child=""

    while child=$(pgrep -P "${pid}" | head -n 1) && [[ -n "${child}" ]]; do
        pid="${child}"
    done
    printf '%s' "${pid}"
}

# started LABEL PV VALUE "LIBRARY ..." TOOL_ARGS...  starts an IOC through
# the tool with a FIFO as standard input, reads the record, and checks that
# each given library is in the memory map of the IOC.
function started {
    local label="$1"
    local pv="$2"
    local expect="$3"
    local libraries="$4"
    shift 4
    local log="${D}/${label}.log"
    local fifo="${IOCSH_TEST_OUT}/.${label}.in"
    local fd=""
    local ready=1
    local pid=""
    local value=""
    local library=""
    local mapped="YES"
    local stop=""
    local status=""
    local i=0

    N=$((N + 1))
    iocsh_test_trash "${fifo}"
    mkfifo -- "${fifo}"
    TMPDIR="${TOOL_TMP}" "${TOOL[@]}" "$@" < "${fifo}" > "${log}" 2>&1 &
    IOCSH_TEST_IOC_PID["${label}"]=$!
    exec {fd}> "${fifo}"
    # iocsh_test_ioc_stop of common.bash reads this entry.
    # shellcheck disable=SC2034
    IOCSH_TEST_IOC_FD["${label}"]="${fd}"
    for ((i = 0; i < 160; i++)); do
        if grep -q -- "${IOCSH_TEST_READY_TEXT}" "${log}" 2>/dev/null; then ready=0; break; fi
        kill -0 "${IOCSH_TEST_IOC_PID[${label}]}" 2>/dev/null || break
        iocsh_test_sleep 0.25
    done
    pid=$(ioc_process "${IOCSH_TEST_IOC_PID[${label}]}")
    [[ -z "${pid}" ]] || IOC_PROCESSES+=("${pid}")
    value=$(caget -t "${pv}" 2>&1)
    iocsh_test_maps "${pid}" > "${D}/${label}.maps" 2>/dev/null
    for library in ${libraries}; do
        grep -q -x -F -- "${library}" "${D}/${label}.maps" || mapped="NO"
    done
    iocsh_test_ioc_stop "${label}" > "${D}/${label}.stop"
    stop=$(tr "\n" " " < "${D}/${label}.stop")
    status="${stop% }"
    printf '%2d %-44s ready=%s %s=%s | %s\n' "${N}" "${label}" "${ready}" "${pv}" "${value}" "${stop}"
    iocsh_test_check "${label}: the IOC reaches iocInit" iocsh_test_eq "${ready}" 0
    iocsh_test_check "${label}: ${pv} reads ${expect}" iocsh_test_eq "${value}" "${expect}"
    iocsh_test_check "${label}: the outside libraries are in the memory map of the IOC" iocsh_test_eq "${mapped}" "YES"
    iocsh_test_check "${label}: the IOC ends with status 0" iocsh_test_eq "${status##* }" 0
    after_case "${label}"
}

# refused LABEL EXPECTED_REGEX TOOL_ARGS...  runs the show mode and a real
# start and checks status 78 in both, the expected message in both, no
# listing on standard output, and that no IOC was started.
function refused {
    local label="$1"
    local expect="$2"
    shift 2
    local show=0
    local run=0

    N=$((N + 1))
    TMPDIR="${TOOL_TMP}" "${TOOL[@]}" -n "$@" > "${D}/c${N}.show.out" 2> "${D}/c${N}.show.err" || show=$?
    TMPDIR="${TOOL_TMP}" "${TOOL[@]}" "$@" < /dev/null > "${D}/c${N}.run.out" 2>&1 || run=$?
    printf '%2d %-44s show=%s run=%s | %s\n' "${N}" "${label}" "${show}" "${run}" "$(tail -n 2 "${D}/c${N}.show.err" | tr '\n' '~' | sed "s|${D}|<out>|g; s|${T}|<tree>|g" | cut -c1-300)"
    iocsh_test_check "${label}: both modes end with status ${REFUSED}" bash -c "[[ ${show} -eq ${REFUSED} && ${run} -eq ${REFUSED} ]]"
    iocsh_test_check "${label}: both modes print the message" bash -c "grep -q -E -- \"\$1\" '${D}/c${N}.show.err' && grep -q -E -- \"\$1\" '${D}/c${N}.run.out'" _ "${expect}"
    iocsh_test_check "${label}: nothing is listed and no IOC starts" bash -c "[[ ! -s '${D}/c${N}.show.out' ]] && ! grep -q 'softIocPVX.dbd\|Starting iocInit' '${D}/c${N}.run.out'"
    after_case "${label}"
}

iocsh_test_section "starts"
started "an outside asyn under the installed StreamDevice" DEVLOADER:ai 7 "${LIB_ASYN}" -o "asyn=${D}/out/asyn" "${ST_STREAM}"
iocsh_test_check "the installed asyn is not in the memory map" bash -c "! grep -q -F -- '${INSTALLED_ASYN}/' '${D}/an outside asyn under the installed StreamDevice.maps'"
started "an outside StreamDevice on the installed asyn" DEVLOADER:ai 7 "${LIB_STREAM_TREE}" -o "StreamDevice=${D}/out/stream-tree" "${ST_STREAM}"
started "an outside StreamDevice on an outside asyn" DEVLOADER:ai 7 "${LIB_ASYN} ${LIB_STREAM_OUT}" -o "asyn=${D}/out/asyn" -o "StreamDevice=${D}/out/stream-out" "${ST_STREAM}"
started "a module that the tree lacks" DEVLOADER:demo 42 "${LIB_DEMO}" -o "devloaderDemo=${D}/out/demo" "${ST_DEMO}"
started "an outside vendor library under the installed measComp" DEVLOADER:ai 7 "${VENDOR_COPY}" -V "${VENDOR_COPY}" "${ST_MEASCOMP}"
iocsh_test_check "the installed vendor library is not in the memory map" bash -c "! grep -q -x -F -- '${VENDOR_INSTALLED}' '${D}/an outside vendor library under the installed measComp.maps'"

iocsh_test_section "a failed load of an outside module"
ST_BROKEN="${D}/run/st-broken.cmd"; printf '%s\n' 'on error break' 'module broken' 'echo USER-LINE-RAN' > "${ST_BROKEN}"
s=0; TMPDIR="${TOOL_TMP}" "${TOOL[@]}" -o "broken=${D}/out/broken" "${ST_BROKEN}" < /dev/null > "${D}/broken.out" 2>&1 || s=$?
printf 'status %s\n' "${s}"
iocsh_test_check "a failed outside load ends the start with a failure under a startup that sets on error" test "${s}" -ne 0
iocsh_test_check "no line of the startup runs after the failed load" bash -c "grep -q 'libmissing.so' '${D}/broken.out' && ! grep -q '^USER-LINE-RAN' '${D}/broken.out'"
after_case "a failed outside load"
# The lines of the startup still start with on error continue, as under iocsh.bash.
ST_LATE="${D}/run/st-late.cmd"; printf '%s\n' 'module devloaderDemo' "dbLoadRecords(\"${D}/run/no-such.db\")" 'on error break' "dbLoadRecords(\"${D}/run/demo.db\")" 'iocInit()' > "${ST_LATE}"
started "a startup that goes on before its own on error" DEVLOADER:demo 42 "${LIB_DEMO}" -o "devloaderDemo=${D}/out/demo" "${ST_LATE}"

iocsh_test_section "show mode and kept startup"
TMPDIR="${TOOL_TMP}" dev_iocsh.bash -n -o "asyn=${D}/out/asyn" "${ST_STREAM}" > "${D}/show.out" 2> "${D}/show.err"; s=$?; printf 'show status %s\n' "${s}"
grep '^# dev_iocsh.bash' "${D}/show.out" | sed "s|${D}|<out>|g"
iocsh_test_check "the show mode ends with 0 and starts nothing" bash -c "[[ ${s} -eq 0 ]] && ! grep -q 'Starting iocInit' '${D}/show.out' '${D}/show.err'"
iocsh_test_check "the written startup names the outside module" grep -q -x -F "# dev_iocsh.bash: asyn from outside the tree: ${D}/out/asyn" "${D}/show.out"
iocsh_test_check "the written startup names the installed module that the tool loads itself" grep -q -E '^# dev_iocsh.bash: StreamDevice [^ ]+ is installed and depends on an outside module or library$' "${D}/show.out"
iocsh_test_check "the written startup registers the drivers a second time" grep -q -x -F 'registerAllRecordDeviceDrivers(pdbbase)' "${D}/show.out"
iocsh_test_check "the show mode prints what iocsh.bash generates" grep -q -x -F '# dev_iocsh.bash: what iocsh.bash generates from it' "${D}/show.out"
after_case "show mode"
TMPDIR="${TOOL_TMP}" dev_iocsh.bash -n -V "${VENDOR_COPY}" "${ST_MEASCOMP}" > "${D}/show-vendor.out" 2> "${D}/show-vendor.err"; s=$?; printf 'show status %s\n' "${s}"
iocsh_test_check "the written startup names the outside vendor library" bash -c "[[ ${s} -eq 0 ]] && grep -q -x -F '# dev_iocsh.bash: vendor library libuldaq.so.1 from outside the tree' '${D}/show-vendor.out'"
after_case "show mode with a vendor library"
TMPDIR="${TOOL_TMP}" dev_iocsh.bash -n -k "${D}/run/kept.cmd" -o "asyn=${D}/out/asyn" "${ST_STREAM}" > "${D}/keep.out" 2> "${D}/keep.err"; s=$?; printf 'keep status %s\n' "${s}"
iocsh_test_check "the kept startup holds the load of the outside library" bash -c "[[ ${s} -eq 0 ]] && grep -q -x -F 'dlload(\"${D}/out/asyn/lib/${A}/libasyn.so\")' '${D}/run/kept.cmd'"
after_case "kept startup"

iocsh_test_section "refused starts"
refused "an installed dependent needs a symbol the outside module lacks" "libstream.so needs pasynManager, which ${D}/out/asyn-nosym/lib/${A}/libasyn.so does not define" -o "asyn=${D}/out/asyn-nosym" "${ST_STREAM}"
refused "an installed dependent needs a symbol the outside vendor library lacks" "libmeasComp.so needs [A-Za-z_0-9]+, which ${VENDOR_NOSYMBOL} does not define" -V "${VENDOR_NOSYMBOL}" "${ST_MEASCOMP}"
refused "an outside library built against another file" "libstream.so was built against ${D}/out/asyn/lib/${A}/libasyn.so[^ ]*, but this IOC loads ${INSTALLED_ASYN}/lib/" -o "StreamDevice=${D}/out/stream-out" "${ST_STREAM}"
refused "an outside module that no selected module uses" "Outside module asyn is not used by ${ST_CALC}" -o "asyn=${D}/out/asyn" "${ST_CALC}"
refused "an outside vendor library that no selected module uses" "Outside vendor library ${VENDOR_COPY} is not used by ${ST_STREAM}" -V "${VENDOR_COPY}" "${ST_STREAM}"
ST_VERSION="${D}/run/st-version.cmd"; printf '%s\n' 'module devloaderDemo' 'module StreamDevice' 'module asyn 9.9.9' 'iocInit()' > "${ST_VERSION}"
refused "a second version of a selected module" "Module version conflict: asyn 9.9.9 is requested" -o "devloaderDemo=${D}/out/demo" "${ST_VERSION}"
refused "a missing library" "Library of asyn is missing: ${D}/out/empty/lib/${A}/libasyn.so" -o "asyn=${D}/out/empty" "${ST_STREAM}"
refused "a missing DBD file" "DBD of devloaderDemo is missing: ${D}/out/demo-nodbd/dbd/devloaderDemo.dbd" -o "devloaderDemo=${D}/out/demo-nodbd" "${ST_DEMO}"
refused "an outside module without entries" "Outside module devloaderDemo has no cfg/iocsh.conf in ${D}/out/demo-nocfg" -o "devloaderDemo=${D}/out/demo-nocfg" "${ST_DEMO}"

iocsh_test_section "refused starts without a working readelf"
mkdir -p "${D}/path"; ln -s /usr/bin/* "${D}/path/" 2>/dev/null; iocsh_test_trash "${D}/path/readelf"
TOOL=(env "PATH=${D}/path" bash "${T}/base/bin/${A}/dev_iocsh.bash" -e "${T}")
refused "a missing readelf" "Cannot find required command: readelf" -o "asyn=${D}/out/asyn" "${ST_STREAM}"
printf '#!/bin/bash\nexit 1\n' > "${D}/path/readelf"; chmod 755 "${D}/path/readelf"
refused "a failing readelf" "Cannot read the (symbols|dynamic section) of " -o "asyn=${D}/out/asyn" "${ST_STREAM}"
TOOL=(dev_iocsh.bash)

iocsh_test_section "build-id of an installed module that the tool loads itself"
FC=$(iocsh_test_copy_tree "${IOCSH_TEST_OUT}/copies/dev_loader") || exit 2; printf 'fault copy %s\n' "${FC}"
MOD=$(readlink -e "${FC}/modules/measComp") || exit 2
LIBREL=$(sed -n 's/^lib=//p' "${MOD}/cfg/iocsh.conf" | head -n 1)
ID=$(readelf -n "${MOD}/${LIBREL}" | sed -n 's/.*Build ID: *//p')
printf 'module %s library %s build-id %s\n' "${MOD##*/}" "${LIBREL}" "${ID}"
iocsh_test_check "the build record of the copy is format 2" grep -q -x 'format=2' "${MOD}/cfg/build-record"
TOOL=(bash "${FC}/base/bin/${A}/dev_iocsh.bash" -e "${FC}")
TMPDIR="${TOOL_TMP}" "${TOOL[@]}" -n -V "${VENDOR_COPY}" "${ST_MEASCOMP}" > "${D}/copy.show.out" 2> "${D}/copy.show.err"; s=$?; printf 'show status in the copy %s\n' "${s}"
iocsh_test_check "the copy passes the build-id comparison before the fault" bash -c "[[ ${s} -eq 0 ]] && ! grep -q 'build-id' '${D}/copy.show.err'"
cp -p -- "${MOD}/${LIBREL}" "${D}/library.saved"; chmod u+w "${MOD}/${LIBREL}"
# The same library with one bit of its build-id note changed is another build at the recorded path.
perl -0777 -pe 'BEGIN { $id = pack("H*", shift @ARGV) } my $i = index($_, $id); die "no build-id note\n" if $i < 0; substr($_, $i, 1) = chr(ord(substr($_, $i, 1)) ^ 1)' "${ID}" "${D}/library.saved" > "${MOD}/${LIBREL}" || exit 2
OTHER=$(readelf -n "${MOD}/${LIBREL}" | sed -n 's/.*Build ID: *//p'); printf 'library with build-id %s at the recorded path\n' "${OTHER}"
refused "an installed library of another build" "measComp [^ ]+ ${LIBREL} build-id ${OTHER} recorded ${ID}" -V "${VENDOR_COPY}" "${ST_MEASCOMP}"
cp -p -- "${D}/library.saved" "${MOD}/${LIBREL}"
TOOL=(dev_iocsh.bash)

iocsh_test_section "usage errors"
TMPDIR="${TOOL_TMP}" dev_iocsh.bash > "${D}/usage1.out" 2>&1; s1=$?
TMPDIR="${TOOL_TMP}" dev_iocsh.bash --no-such-option "${ST_STREAM}" > "${D}/usage2.out" 2>&1; s2=$?
TMPDIR="${TOOL_TMP}" dev_iocsh.bash -o asyn "${ST_STREAM}" > "${D}/usage3.out" 2>&1; s3=$?
printf 'no startup %s, unknown option %s, outside without directory %s\n' "${s1}" "${s2}" "${s3}"
iocsh_test_check "a usage error ends with status ${USAGE}" bash -c "[[ ${s1} -eq ${USAGE} && ${s2} -eq ${USAGE} && ${s3} -eq ${USAGE} ]]"
after_case "usage errors"

iocsh_test_section "no IOC left"
function none_left {
    local pid=""
    local left=0

    [[ ${#IOC_PROCESSES[@]} -gt 0 ]] || { printf '      no IOC process was recorded\n'; return 1; }
    for pid in "${IOC_PROCESSES[@]}"; do
        if kill -0 "${pid}" 2>/dev/null; then printf '      left: %s\n' "${pid}"; left=1; fi
    done
    return "${left}"
}
iocsh_test_check "every IOC that the cases started has ended" none_left
iocsh_test_summary
