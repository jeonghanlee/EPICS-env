#!/usr/bin/env bash
# snmp3 module: an IOC of the installed tree reads one value over SNMP. The
# fixture agent of the module answers on the loopback address, and the worker
# program of the installed module does the network work outside the IOC, so
# the checks fail when the library, the worker or its libraries do not work
# together from the tree. No unit is contacted.
# shellcheck source=common.bash disable=SC1091
source "$(dirname "${BASH_SOURCE[0]}")/common.bash"
iocsh_test_require
iocsh_test_env
readonly D="${IOCSH_TEST_OUT}/snmp3"
readonly PORT=16161
readonly PV="SNMP3TEST:Value"
MODULE_TOP="$(readlink -f "${EPICS_MODULES}/snmp3")"
readonly MODULE_TOP
readonly BIN="${MODULE_TOP}/bin/${EPICS_HOST_ARCH}"
AGENT_PID=""

function stop_agent {
    [[ -n "${AGENT_PID}" ]] || return 0
    kill "${AGENT_PID}" 2>/dev/null
    wait "${AGENT_PID}" 2>/dev/null
    AGENT_PID=""
}
trap stop_agent EXIT

# Prints the value of a channel once it equals the wanted one, or its last
# value after the time limit in seconds.
function wait_value {
    local channel="$1"
    local wanted="$2"
    local limit="$3"
    local value=""
    local i=0

    for ((i = 0; i < limit * 4; i++)); do
        value=$(caget -t -w 1 "${channel}" 2>/dev/null) || value="unreadable"
        [[ "${value}" == "${wanted}" ]] && break
        iocsh_test_sleep 0.25
    done
    printf '%s' "${value}"
}

# Prints the process ids of the snmp3Worker programs that an IOC started.
function worker_pids {
    pgrep -P "$1" -x snmp3Worker
}

iocsh_test_trash "${D}"; mkdir -p "${D}"; mkdir -m 700 "${D}/private"; cd "${D}" || exit 2
iocsh_test_section "context"; date -u +'%Y-%m-%dT%H:%M:%SZ'
printf 'installed snmp3 %s\n' "${MODULE_TOP##*/}"
(umask 077
    printf 'rwcommunity fixture-community 127.0.0.1 .1.3.6.1.4.1.53864\n' > private/agent.conf
    printf 'fixture-community\n' > private/community.txt)
printf '%s\n' "record(longin, \"${PV}\") {" \
    '    field(DTYP, "snmp3")' \
    '    field(INP,  "@Fixture 1.3.6.1.4.1.53864.4.1.0 type=integer")' \
    '    field(SCAN, "1 second")' '}' > value.db
# The macros are for the IOC shell.
# shellcheck disable=SC2016
printf '%s\n' 'on error break' 'module snmp3' \
    'snmp3WorkerPath("$(SNMP3)/bin/$(EPICS_HOST_ARCH)/snmp3Worker")' \
    'snmp3ProbePath("$(SNMP3)/bin/$(EPICS_HOST_ARCH)/snmp3NativeProbe")' \
    "snmp3Session Fixture 127.0.0.1:${PORT} version=2c communityFile=${D}/private/community.txt" \
    "dbLoadRecords(\"${D}/value.db\")" 'iocInit()' > st.cmd

iocsh_test_section "start"
"${BIN}/snmp3NativeAgent" "${PORT}" 4 "${D}/private/agent.conf" > agent.log 2>&1 &
AGENT_PID=$!
iocsh_test_ioc_start snmp3 "${D}/ioc.log" "${D}/st.cmd"; s=$?
iocsh_test_check "startup: iocInit completed" iocsh_test_eq "${s}" 0
iocsh_test_check "data path: the record holds the value of the agent" \
    iocsh_test_eq "$(wait_value "${PV}" -123 15)" -123
iocsh_test_check "data path: the record has no alarm" \
    iocsh_test_eq "$(wait_value "${PV}.SEVR" NO_ALARM 5)" NO_ALARM

iocsh_test_section "processes"
ioc_pid="${IOCSH_TEST_IOC_PID[snmp3]}"
workers="$(worker_pids "${ioc_pid}")"; printf 'worker pids: %s\n' "${workers//$'\n'/ }"
iocsh_test_check "worker: one worker program of the installed module runs for the address" \
    iocsh_test_eq "$(for p in ${workers}; do readlink "/proc/${p}/exe"; done)" "${BIN}/snmp3Worker"
iocsh_test_maps "${ioc_pid}" > maps; grep -E 'snmp' maps
iocsh_test_check "library: the IOC maps libsnmp3 of the installed module" \
    grep -q -F "${MODULE_TOP}/lib/${EPICS_HOST_ARCH}/libsnmp3.so" maps
iocsh_test_check "library: the IOC does not map Net-SNMP" \
    iocsh_test_eq "$(grep -c 'libnetsnmp' maps)" 0

iocsh_test_section "loss of the agent"
stop_agent
iocsh_test_check "alarm: the record becomes INVALID when the agent stops" \
    iocsh_test_eq "$(wait_value "${PV}.SEVR" INVALID 30)" INVALID

iocsh_test_section "stop"
iocsh_test_ioc_stop snmp3 > stop; cat stop
iocsh_test_check "stop: the IOC ends with status 0" grep -q '^ioc snmp3 exit status 0$' stop
left=""
for p in ${workers}; do kill -0 "${p}" 2>/dev/null && left="${left}${p} "; done
iocsh_test_check "stop: no worker program is left" iocsh_test_eq "${left}" ""
printf 'suspicious lines:\n'; iocsh_test_suspicious "${D}/ioc.log" | head -n 20
iocsh_test_summary
