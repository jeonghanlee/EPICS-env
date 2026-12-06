#!/usr/bin/env bash
#
# Run the loader verification scripts in their fixed order against one
# installed tree. The caller sets
#   IOCSH_TEST_TREE  installed distribution directory holding setEpicsEnv.bash
#   IOCSH_TEST_REPO  EPICS-env checkout that holds examples/iocsh and the
#                    configuration the tree was built from
#   IOCSH_TEST_OUT   directory for the logs of this run
# and may set IOCSH_TEST_SITE_REPO, the site module checkout whose modules are
# installed in the tree, which verify_install_metadata.bash reads.
# Each script writes IOCSH_TEST_OUT/<script>.log; the tree copies that six
# scripts make under IOCSH_TEST_OUT/copies move to IOCSH_TEST_OUT/trash when
# the run ends, whatever the results. Earlier copies and selected logs move
# there before a new run. Trash is retained for manual cleanup.
# With script names as arguments, only those run, in the
# order given. The order below is
# load-bearing: verify_resolved_paths needs the second versions that
# verify_multiple_versions installs.
#
# Exit status: 0 when every script exits 0 and reports no failed check, 1
# otherwise, 2 when a variable is missing or an output path cannot be prepared.

set -uo pipefail
# shellcheck source=../../../tools/test-trash.bash disable=SC1091
source "$(dirname "${BASH_SOURCE[0]}")/../../../tools/test-trash.bash" || exit 2

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
readonly ORDER=(
    verify_install_metadata
    verify_directives
    verify_dependency_graph
    verify_minimal_example
    verify_relocated_tree
    verify_fixture_tc32sim
    verify_fixture_ioc_demo
    verify_fixture_opcua
    verify_multiple_versions
    verify_resolved_paths
    verify_failure_diagnostics
    verify_build_ids
    verify_dev_loader
    verify_elf_inspection
    verify_docs_and_tools
    verify_shell_lifecycle
    verify_readme_update_command
    observe_truncated_library
    verify_make_rules
)

function main {
    local name=""
    local script=""
    local status=0
    local summary=""
    local failed=0
    local -a scripts=()

    for name in IOCSH_TEST_TREE IOCSH_TEST_REPO IOCSH_TEST_OUT; do
        if [[ -z "${!name:-}" ]]; then
            printf 'missing %s\n' "${name}" >&2
            return 2
        fi
    done
    if [[ $# -gt 0 ]]; then
        scripts=("$@")
    else
        scripts=("${ORDER[@]}")
    fi
    test_move_to_trash "${IOCSH_TEST_OUT}/trash" "${IOCSH_TEST_OUT}/copies" || return 2
    for script in "${scripts[@]}"; do
        test_move_to_trash "${IOCSH_TEST_OUT}/trash" "${IOCSH_TEST_OUT}/${script}.log" || return 2
    done
    mkdir -p -- "${IOCSH_TEST_OUT}" || return 2
    export IOCSH_TEST_TREE IOCSH_TEST_REPO IOCSH_TEST_OUT
    for script in "${scripts[@]}"; do
        if [[ ! -f "${SCRIPT_DIR}/${script}.bash" ]]; then
            printf '%s: no such script\n' "${script}" >&2
            failed=1
            continue
        fi
        status=0
        bash "${SCRIPT_DIR}/${script}.bash" > "${IOCSH_TEST_OUT}/${script}.log" 2>&1 || status=$?
        summary=$(grep -a '^SUMMARY ' "${IOCSH_TEST_OUT}/${script}.log" | tail -n 1)
        printf '%s exit %s%s\n' "${script}" "${status}" "${summary:+, ${summary}}"
        [[ "${status}" -eq 0 ]] || failed=1
        [[ -z "${summary}" || "${summary}" == *" fail=0" ]] || failed=1
    done
    test_move_to_trash "${IOCSH_TEST_OUT}/trash" "${IOCSH_TEST_OUT}/copies" || return 2
    date -u +'run done %Y-%m-%dT%H:%M:%SZ'
    return "${failed}"
}

main "$@"
