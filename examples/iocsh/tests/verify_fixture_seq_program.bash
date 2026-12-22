#!/usr/bin/env bash
# Sequencer program fixture: an IOC of the installed tree runs the program
# delayDo of the std module (examples/iocsh/seq-program/st.cmd), and the
# checks read the state that the program writes. A program and a sequencer
# library that were not built together do not reach that state.
# shellcheck source=common.bash disable=SC1091
source "$(dirname "${BASH_SOURCE[0]}")/common.bash"
iocsh_test_require
iocsh_test_env
readonly F="${IOCSH_TEST_REPO}/examples/iocsh/seq-program"
readonly D="${IOCSH_TEST_OUT}/fixture_seq_program"
readonly STATE_PV="SEQPROG:delayDo1:state"
readonly ENABLE_PV="SEQPROG:delayDo1:enable"

# Prints the value of the state record once it equals the wanted state, or
# its last value after the time limit in seconds.
function wait_state {
    local wanted="$1"
    local limit="$2"
    local value=""
    local i=0

    for ((i = 0; i < limit * 4; i++)); do
        value=$(caget -t -w 1 "${STATE_PV}" 2>/dev/null) || value="unreadable"
        [[ "${value}" == "${wanted}" ]] && break
        iocsh_test_sleep 0.25
    done
    printf '%s' "${value}"
}

iocsh_test_trash "${D}"; mkdir -p "${D}"; cd "${D}" || exit 2
iocsh_test_section "context"; date -u +'%Y-%m-%dT%H:%M:%SZ'
seq_version=$(readlink "${EPICS_MODULES}/seq"); seq_version="${seq_version##*seq-}"
printf 'installed sequencer %s, std %s\n' "${seq_version}" "$(readlink "${EPICS_MODULES}/std")"

iocsh_test_section "start"
iocsh_test_ioc_start seqprog "${D}/ioc.log" "${F}/st.cmd"; s=$?
iocsh_test_check "startup: iocInit completed" iocsh_test_eq "${s}" 0
state=$(wait_state idle 15)
iocsh_test_plain "${D}/ioc.log" | grep -E 'Sequencer release|sequencer program|delayDo'
iocsh_test_check "library: the IOC runs the installed sequencer release" \
    iocsh_test_eq "$(iocsh_test_plain "${D}/ioc.log" | sed -n 's/.*Sequencer release \([^,]*\),.*/\1/p' | sort -u)" "${seq_version}"
iocsh_test_check "program: delayDo writes the state idle after its start" iocsh_test_eq "${state}" idle

iocsh_test_section "state changes"
caput -t "${ENABLE_PV}" 0; printf 'caput status %s\n' $?
state=$(wait_state disable 10)
iocsh_test_check "program: the state follows enable to disable" iocsh_test_eq "${state}" disable
caput -t "${ENABLE_PV}" 1; printf 'caput status %s\n' $?
state=$(wait_state idle 10)
iocsh_test_check "program: the state returns to idle" iocsh_test_eq "${state}" idle

iocsh_test_section "stop"
iocsh_test_ioc_cmd seqprog 'seqShow'
iocsh_test_sleep 1
iocsh_test_ioc_stop seqprog > "${D}/stop"; cat "${D}/stop"
iocsh_test_plain "${D}/ioc.log" > "${D}/ioc.plain"
# On macOS readline does not echo commands read from the FIFO of the test, so
# the output of seqShow is found by its own text and not by the command.
grep -E -A 3 'Program Name +Thread ID|No active state programs' "${D}/ioc.plain"
iocsh_test_check "program: seqShow lists delayDo with its state set" \
    grep -q '^delayDo .*delayDoMain' "${D}/ioc.plain"
iocsh_test_check "stop: the IOC ends with status 0" grep -q '^ioc seqprog exit status 0$' "${D}/stop"
printf 'suspicious lines:\n'; iocsh_test_suspicious "${D}/ioc.log" | head -n 20
iocsh_test_summary
