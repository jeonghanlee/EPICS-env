# Work Register

Release line: master
Milestone index: 441e2e0
Canonical path: `docs/milestone-441e2e0.md`
Canonical branch or ref: master
Git upstream: origin/master
Remote tracker: jeonghanlee/EPICS-env; the open issues are in the GitHub milestone Backlog

Next session entry point: no item is In progress or Not started. Next action: the owner starts the release 1.6.0 at step 1 of `docs/procedures/release-procedure.md`; the added modules snmp3 and reccaster raise the minor number by the rule of that step. The release surveys every pin again in its steps 3 and 4.

- The results on the real TC32 that the release might have waited for are reported. The cause of the lost thermocouple type writes is known (the unit refuses a write that follows another one too closely), and M50 brought the fix. The run of 24 h of `LAB-tcmd` with `2a4d74f` passed. A second run of 24 h, with the pins of M52 on the real TC-32 and on the E-TC and on EPICS Base 7.0.10, ran from 2026-12-30T03:09Z (2026-12-29 19:09 PST) to 2026-12-31T03:16Z (2026-12-30 19:16 PST). `LAB-tcmd` reported no restart of an IOC, no channel alarm, no error line in a log, and unchanged settings of the units. 11 polls of the TC-32 and 211 of the E-TC, of about 1.6 million each, took over 100 ms, each at a request that the host sent again over TCP. Connection loss and power-off were not tried. No run on the real units is left to wait for.
- For the release: the entry of PCAS in `ChangeLog.md` should say that a CA gateway needs a clean build. The library keeps the name `libcas.so.4.13.0`, so a plain `make build` in the same tree path can rebuild nothing. The session of `epics-gateway-env` reported this on 2026-12-30, with 65 checks of ca-gateway `ccc4f84` and no failure on Debian 13 (EPICS Base 7.0.11, `pcas-4.13.4`) and on Rocky Linux 8.10 (EPICS Base 7.0.10, PCAS `v4.13.4` with the patch).
- For the owner to decide, stopping no row: the removal of the old files under `work/` and `~/sandbox`, and the removal of the two older test machines, which are shut down since 2026-12-26 (M46, Closure Evidence).
- The two test machines of M47 to M52 were returned and created again under the same names on 2026-12-30: Debian 13 and Rocky Linux 8.10, with 2 vCPU, 8 GiB of memory and 80 GiB of disk each. They hold the tree of `edbc606` (M54), serve the release, and are requested until 2027-01-06T22:00Z (14:00 PST).
- Deferred: M17, until a real cross-build with nine modules is needed (D4).

The results of the completed items are in their details below.

This document carries unfinished work after release 1.5.0. Completed results remain in the prior state named in History. Work continues on master with no release branch (D2), and the rows are taken in table order.

## Milestone

### Work

| ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| M1 | Port Python utilities to Perl | Milestone | Complete | No | D2, D5, D6, D7, D12 | The scoped tools, the two embedded helpers and their callers run without Python and match the existing results; [detail](#m1---port-python-utilities-to-perl) |
| M2 | Replace makeRPath.py in EPICS Base with Perl | Carry-forward | Complete | No | D2, D5, D8, D9, D10 | Base builds without Python through the Perl makeRPath and the rpath values match; [detail](#m2---replace-makerpathpy-in-epics-base-with-perl) |
| M3 | Minimal-example record counting | Carry-forward | Complete | No | D2, D13 | [Completion criteria](#m3---minimal-example-record-counting) |
| M4 | opcua-server-sim as the OPC UA example default | Carry-forward | Complete | No | D2, D14, D15, D36, G1 | The OPC UA loader example runs against `opcua-server-sim` built from source, with real example verification; [detail](#m4---opcua-server-sim-as-the-opc-ua-example-default) |
| M5 | Global IOC startup for common services | Carry-forward | Complete | No | D2, D16 | A global startup file loads the intended common services with a switch for each and passes their integrated verification; [detail](#m5---global-ioc-startup-for-common-services) |
| M6 | Lua database loading without macros | Carry-forward | Complete | No | D2, D17 | The real IOC with lua loaded survives a database load without macros, with a carried patch and verification evidence; [detail](#m6---lua-database-loading-without-macros) |
| M7 | Move EPICS Base to R7.0.11 | Milestone | Complete | No | D2, D3, D39, D40, D48, D49, D50, D68, D69 | Each Base patch is settled for the new pin with the skill `patch`, the use of the skill is recorded with its commit, and Base builds from it; [detail](#m7---move-epics-base-to-r7011) |
| M8 | Re-examine pvxs with the Base move | Milestone | Complete | No | D3, D39, D40, D48, D49, D50, D68, D69, M7 | The pvxs pin and patches are settled with the skill `patch`, the differences of its patch work are recorded, and pvxs builds on the new Base; [detail](#m8---re-examine-pvxs-with-the-base-move) |
| M9 | Update modbus to R3-5 | Milestone | Complete | No | D2, D3, D39, D40, D49, D50 | The module cycle passes on both test machines; [detail](#m9---update-modbus-to-r3-5) |
| M10 | Carry the uldaq-env timeout patch | Milestone | Complete | No | D2, D3, D39, D46, D47, G4 | The pin of the vendor library names the tag of uldaq-env that carries the timeout patch, and both test machines build and load it and pass the measComp reconnection test and the module cycle with it; [detail](#m10---carry-the-uldaq-env-timeout-patch) |
| M11 | Move measComp to the jeonghanlee fork | Milestone | Complete | No | D2, D3, D39, D44, D46, D55, G5 | The measComp cycle and the TC32 reconnection checks pass; the hardware check T8 passed on a real TC32 on 2026-12-04 with the limits that M35 carries; [detail](#m11---move-meascomp-to-the-jeonghanlee-fork) |
| M12 | Shared-library version identification | Carry-forward | Complete | No | D2, D18, D19 | [Completion criteria](#m12---shared-library-version-identification) |
| M13 | Migrate recsync to reccaster | Carry-forward | Complete | No | D1, D2, D22, D24 | [Completion criteria](#m13---migrate-recsync-to-reccaster) |
| M14 | Load pyDevSup through the IOC loader | Carry-forward | Complete | No | D4, D39, D41, D42 | Retired by D42: the loader does not support pyDevSup, since that would need a general extension or a fragment of its own, and the Python work goes on separately; [detail](#m14---load-pydevsup-through-the-ioc-loader) |
| M15 | Patch revert on macOS | Carry-forward | Complete | No | D4, D66 | [Completion criteria](#m15---patch-revert-on-macos) |
| M16 | Original OPC UA demo startup data | Carry-forward | Complete | No | D4, D39 | Retired by D39: the original startup files are removed and `opcua-server-sim` is the example default, so no original startup is left to verify; [detail](#m16---original-opc-ua-demo-startup-data) |
| M17 | Libera cross-build and run paths | Carry-forward | Deferred | No | D4 | [Completion criteria](#m17---libera-cross-build-and-run-paths) |
| M18 | Insert `on error break` in `iocsh.bash` when the startup file has none | Carry-forward | Complete | No | D2, D35 | `iocsh.bash` inserts `on error break` in place of the first directive line of a startup file that has a directive and no `on error` line, as D35 states, with tests on both test machines; [detail](#m18---insert-on-error-break-in-iocshbash-when-the-startup-file-has-none) |
| M19 | Base unit test of makeRPath.pl | Milestone | Complete | No | D2, D8, D11, M2 | `test/tools/makeRPath.plt` runs under `make runtests` of the patched Base on Perl 5.10.1, 5.26.3 and 5.40.1 and each case is shown able to fail; [detail](#m19---base-unit-test-of-makerpathpl) |
| M20 | Record library fingerprints in the loader metadata and check them at start | Milestone | Complete | No | D18, D19, D25, D26, D27, M12 | `cfg/build-record` carries a build-id for each library (format 2, with a digest), `iocsh.bash` refuses a start whose module libraries differ from it, and the tests pass on both test machines; [detail](#m20---record-library-fingerprints-in-the-loader-metadata-and-check-them-at-start) |
| M21 | Pin the vendor library sources by tag | Milestone | Complete | No | D20, D21, G2 | The OS workflows and the scripts that install the vendor libraries use `uldaq-env` and `open62541-env` at pinned tags, with a pin variable for each and verification on both test machines; [detail](#m21---pin-the-vendor-library-sources-by-tag) |
| M22 | Container-based test server for IOC checks that need a server | Milestone | Complete | No | D23, D39, D45, G3 | The IOC check of the reccaster fragment runs against a recceiver in the published Debian 13 container image on both test machines: the recceiver reaches the IOC, the IOC connects, and the recceiver receives its channel list; [detail](#m22---container-based-test-server-for-ioc-checks-that-need-a-server) |
| M23 | Use the patch skill for the patch work of the next release | Milestone | Complete | No | D28, D29, D39, D40, M7, M8 | Retired by D48: its work moves into M7 and M8; [detail](#m23---use-the-patch-skill-for-the-patch-work-of-the-next-release) |
| M24 | Take the revert tool from the patch skill | Milestone | Complete | No | D28, D30 | `tools/revert_patch.bash` is the revert tool of the skill `patch` with a record of its origin beside it, the documents state its exit statuses, and the round trip of the patch set passes on both test machines and in CI; [detail](#m24---take-the-revert-tool-from-the-patch-skill) |
| M25 | Compare the vendor libraries with their record before an IOC starts | Milestone | Complete | No | D18, D25, D26, D31, D32, D34, M20, M21 | `iocsh.bash` reads the vendor records and treats a vendor library that a selected module needs as the accepted plan states, with tests on both test machines; [detail](#m25---compare-the-vendor-libraries-with-their-record-before-an-ioc-starts) |
| M26 | Fix the exit crash of the `opcua` module after a server restart | Milestone | Complete | No | D36, D37, D38, M4 | Retired by D38: the fix is in upstream `master` and this repository takes it with the module bump of the release, so no patch of its own is written; [detail](#m26---fix-the-exit-crash-of-the-opcua-module-after-a-server-restart) |
| M27 | Move the `opcua` module to upstream master with the module bump | Carry-forward | Complete | No | D38, D39, D40, D49, D50, D51, D52, M31 | The `opcua` module is pinned to a commit of the upstream `master`, `opcua-anon-ns-export` is retired, `opcua-CONFIG_OPCUA` still applies, and the repeated runs of the opcua fixture test end with status 0; [detail](#m27---move-the-opcua-module-to-upstream-master-with-the-module-bump) |
| M28 | Add a development loader for modules outside the installed tree | Milestone | Complete | No | D43, D56 | `tools/dev_iocsh.bash` starts an IOC with modules and vendor libraries taken from directories outside the installed tree by running the unchanged `iocsh.bash` on a startup file that it writes, refuses the starts of its checks with status 78, and the new test file and the documents are in place; [detail](#m28---add-a-development-loader-for-modules-outside-the-installed-tree) |
| M29 | Check the ULDAQ timeout patch on a real TC32 | Milestone | Complete | No | D2, D3, D39, D46, D47, D55, M10, G5 | In one session on a real TC32 without EXP-32, a failed command of the library in the lab tree, whose commit equals that of the tag that M10 pins, ends after the command timeout with error 7, and the times of the attempts are recorded with the identity of the library; [detail](#m29---check-the-uldaq-timeout-patch-on-a-real-tc32) |
| M30 | Move the reconnection test and the vendor library update into tools/module-check | Milestone | Complete | No | D2, D3 | `tools/module-check/guest-meascomp-reconnect.bash` runs the cases and the exit loop of the measComp fork at the pin of `configure/RELEASE` with no value of a machine in the file, `tools/module-check/guest-vendor-update.bash` installs `uldaq-env` at its pin and rebuilds measComp, both pass on the two test machines with the results of the checks of M10, and the tools reference lists them; [detail](#m30---move-the-reconnection-test-and-the-vendor-library-update-into-toolsmodule-check) |
| M31 | Carry a patch for the use after free of the `opcua` module at session disconnect | Milestone | Complete | No | D51, D52 | `patch/opcua-disconnect-type-order.p0.patch` moves `clearCustomTypeDictionaries()` in `SessionOpen62541::disconnect()` after the subscriptions are deleted and the session is closed, its rules and its rows in the patch inventory and the documents are in place, and 30 consecutive runs of the opcua fixture test on each test machine end with status 0 and without a core dump; [detail](#m31---carry-a-patch-for-the-use-after-free-of-the-opcua-module-at-session-disconnect) |
| M32 | Report the use after free of the `opcua` module at session disconnect to the upstream project | Milestone | Complete | No | M31, D53, D54 | 100 runs of the opcua fixture test under Valgrind on each test machine with the patch report no error of the module, 100 runs without the patch on Debian 13 are read, both machines are put back, and the issue with the code path, the Valgrind report and the run numbers exists in `epics-modules/opcua`; [detail](#m32---report-the-use-after-free-of-the-opcua-module-at-session-disconnect-to-the-upstream-project) |
| M33 | Clear the cached item data of the opcua module before its custom types are freed | Milestone | Complete | No | M31 | `patch/opcua-type-reload-cache.p0.patch` makes every item clear its cached data before `clearCustomTypeDictionaries()` frees the custom types, the reconnections to a server with changed types report no Valgrind error of the module, and the module cycle and 30 runs of the opcua fixture test pass on both test machines; [detail](#m33---clear-the-cached-item-data-of-the-opcua-module-before-its-custom-types-are-freed) |
| M34 | Move the opcua module to the upstream commit 62e4918 | Milestone | Complete | No | M31, M33 | `SRC_TAG_OPCUA` and `SRC_VER_OPCUA` name `62e4918`, the three patches of `opcua` apply and revert at that pin, the fault of M33 is reported under Valgrind without its patch and not with all three patches, and the module cycle and 30 runs of the opcua fixture test pass on both test machines; [detail](#m34---move-the-opcua-module-to-the-upstream-commit-62e4918) |
| M35 | Check the offline start and the open items of the TC32 session | Milestone | Complete | No | D55, D61, D64, D76, M11, M29, M40, M44, G6 | A second session on the real TC32, run on the measComp pin that carries the fix of the offline start (D61), records the offline start (the rejected initial writes and the device information records), a power-off outage of hours, the held values and the diagnostics values of more than channel 0, the duration of several failed commands matched to their packets, the build records and the IOC exit status, the settings that the unit holds after an offline start with other stored settings, the memory of the IOC process through the outage, and the number of writes of the thermocouple type and of the open detection at a start and at a recovery with PINI NO; [detail](#m35---check-the-offline-start-and-the-open-items-of-the-tc32-session) |
| M36 | Move pvxs to 1.5.4 on EPICS Base R7.0.11 | Milestone | Complete | No | M7, M8, D57, D58, D59, D62, D67, D71, D75 | `SRC_TAG_PVXS` names `tags/1.5.4`, the two `1.5.3` carry patches are retired, the upstream commits `70e3c0a`, `1db6f24` and `340fecb` are carried on 1.5.4, no run of `pvxget` or `softIocPVX` aborts or crashes on a malformed name server token or an address list without a valid entry, and the module cycle and the loader suite pass on both test machines; [detail](#m36---move-pvxs-to-154-on-epics-base-r7011) |
| M37 | Move measComp to the head of the fork branch site | Milestone | Complete | No | M11, D50, D60 | `SRC_TAG_MEASCOMP` and `SRC_VER_MEASCOMP` name `f95e8a3`, the carry patch of measComp applies and reverts at the new pin, the module cycle, the measComp reconnection check and the whole loader suite pass on both test machines, and the book and the six CI systems pass; [detail](#m37---move-meascomp-to-the-head-of-the-fork-branch-site) |
| M38 | Real-unit check of measComp f95e8a3 on the lab TC32 and E-TC | Milestone | Complete | No | M37, D60, D61, G6 | The plan M4 of the `tcmd` repository (T1 to T13) ran on the lab TC32 and E-TC against `measComp-f95e8a3` of the lab tree, and the result of each item, the item not run and the findings are recorded; [detail](#m38---real-unit-check-of-meascomp-f95e8a3-on-the-lab-tc32-and-e-tc) |
| M39 | Build and check the distribution on ARM in CI | Milestone | Complete | No | D63 | The six OS workflows build on `ubuntu-latest` and on `ubuntu-24.04-arm` through one matrix, the ARM entries run once a month and by manual run, the host architecture is no longer fixed to `linux-x86_64` in `configure/RULES_BASE` and `tools/check_deps.bash`, and the checks T1 to T7 pass; [detail](#m39---build-and-check-the-distribution-on-arm-in-ci) |
| M40 | Move measComp to c5f4c30 with the fix of the offline start | Milestone | Complete | No | M37, D50, D61, D64 | `SRC_TAG_MEASCOMP` and `SRC_VER_MEASCOMP` name `c5f4c30`, the carry patch of measComp applies and reverts at the new pin, the module cycle, the measComp reconnection check with the cases that the fork adds at the pin and the whole loader suite pass on both test machines, and the book and the six CI systems pass; [detail](#m40---move-meascomp-to-c5f4c30-with-the-fix-of-the-offline-start) |
| M41 | Move the opcua module to the upstream commit 1fe8fb6 and retire its two site patches | Milestone | Complete | No | M32, M34, D65 | `SRC_TAG_OPCUA` and `SRC_VER_OPCUA` name `1fe8fb6`, the rules and files of `opcua-disconnect-type-order` and `opcua-type-reload-cache` are removed, the fault cases report no error of the module under Valgrind without them, and the module cycle and the six CI systems pass; [detail](#m41---move-the-opcua-module-to-the-upstream-commit-1fe8fb6-and-retire-its-two-site-patches) |
| M42 | Move sequencer to R2-2-10 | Milestone | Complete | No | M7, M8, D68, D70 | `SRC_TAG_SNCSEQ` names `tags/R2-2-10`, the documents name the new version, the module cycle passes on both test machines with the dependents of sequencer rebuilt, and the six OS workflows pass; [detail](#m42---move-sequencer-to-r2-2-10) |
| M43 | Survey the upstream fixes after R7.0.11 for the Base carry | Milestone | Complete | No | M7, M8, D69, D72, D73, D74, D75 | The range from `R7.0.11` to the head of the upstream branch `7.0` is surveyed by `docs/procedures/upstream-fix-carry-procedure.md` together with the refresh of pvxs, the owner has decided the carried set, and the decision records and every adopted Base patch with its row of `patch/README.md` are committed (the adopted pvxs commits are carried by M36, D75); [detail](#m43---survey-the-upstream-fixes-after-r7011-for-the-base-carry) |
| M44 | Move measComp to the next pin of the fork | Milestone | Complete | No | M40, D69, D76 | `SRC_TAG_MEASCOMP` and `SRC_VER_MEASCOMP` name `1f3d7ad`, the carry patch of measComp applies and reverts at it, the module cycle, the measComp reconnection check with its 49 cases and the whole loader suite pass on both test machines, and the book and the six OS workflows pass; [detail](#m44---move-meascomp-to-the-next-pin-of-the-fork) |
| M45 | Add snmp3 as a module beside snmp | Milestone | Complete | No | D69, D77 | `configure/RELEASE` pins snmp3 at the release 0.2.0 beside `snmp`, which stays, the module builds, loads and reads a value through its worker on both test machines, and the six OS workflows pass; [detail](#m45---add-snmp3-as-a-module-beside-snmp) |
| M46 | Move measComp to the fix of PollTimeMS | Milestone | Complete | No | M44, D78, G7 | `SRC_TAG_MEASCOMP` and `SRC_VER_MEASCOMP` name the fork commit that holds the fix, the module cycle, the measComp reconnection check and the whole loader suite pass on both test machines, and the six OS workflows pass; [detail](#m46---move-meascomp-to-the-fix-of-polltimems) |
| M47 | Apply every downstream patch through the apply tool of the skill | Milestone | Complete | No | D79 | Every apply rule calls an unchanged copy of `apply_patch.bash`, the first `make patch` gives the same sources as before, a second apply skips every applied patch except the one of linStat that M48 removes, and the make rule checks pass on both test machines and in the workflows; [detail](#m47---apply-every-downstream-patch-through-the-apply-tool-of-the-skill) |
| M48 | Move linStat to df0f547 and retire its five carry patches | Milestone | Complete | No | M47, D80 | `SRC_TAG_LINSTAT` and `SRC_VER_LINSTAT` name `df0f547`, one site patch is left, `make patch` runs twice with status 0, and the module cycle, the record check and the whole loader suite pass on both test machines and the workflows pass; [detail](#m48---move-linstat-to-df0f547-and-retire-its-five-carry-patches) |
| M49 | Add a PCAS site patch so that access rules can check the client IP | Milestone | Complete | No | D81 | `patch/pcas-check-client-ip.p0.patch` with its three targets applies and reverts, the tree with EPICS Base 7.0.11 and PCAS builds on Debian 13, and the change is committed and pushed, with the workflows passing on a pushed commit that holds the patch and named in `patch/README.md`; [detail](#m49---add-a-pcas-site-patch-so-that-access-rules-can-check-the-client-ip) |
| M50 | Move measComp to 4.4-1 and ULDAQ to 1.2.2-3 | Milestone | Complete | No | M46, D82 | `SRC_TAG_MEASCOMP` is `tags/4.4-1` and `VENDOR_ULDAQ_TAG` is `1.2.2-3`, the installed library has the vendor record of that tag, and the module cycle, the reconnection check with 52 cases and the whole loader suite pass on both test machines and the six OS workflows pass; [detail](#m50---move-meascomp-to-44-1-and-uldaq-to-122-3) |
| M51 | Move PCAS to v4.13.4 and write its site patch again | Milestone | Complete | No | M49, D84, D86 | `SRC_TAG_PCAS` is `tags/v4.13.4`, the site patch applies to it and keeps its effect through a gateway, the upstream tests pass with it, and the module cycle and the whole loader suite pass on both test machines and the six OS workflows and the macOS checks (D86) pass; [detail](#m51---move-pcas-to-v4134-and-write-its-site-patch-again) |
| M52 | Move measComp to 4.4-2 and ULDAQ to 1.2.2-4 | Milestone | Complete | No | M50, D85 | `SRC_TAG_MEASCOMP` is `tags/4.4-2` and `VENDOR_ULDAQ_TAG` is `1.2.2-4`, the installed library has the vendor record of that tag, and the module cycle, the reconnection check with 53 cases and the whole loader suite pass on both test machines and the six OS workflows pass; [detail](#m52---move-meascomp-to-44-2-and-uldaq-to-122-4) |
| M53 | Move snmp3 to 0.2.1 and retire its site patch | Milestone | Complete | No | M45, D77, D87 | `SRC_TAG_SNMP3` is `tags/0.2.1`, the site patch and its targets are gone, `make patch` runs twice with 26 patches, and the module cycle, the whole loader suite and the tests of snmp3 on Rocky Linux 8.10 pass and the six OS workflows pass; [detail](#m53---move-snmp3-to-021-and-retire-its-site-patch) |
| M54 | Move opcua to v0.12.0 | Milestone | Complete | No | M41, D88, D89 | `SRC_TAG_OPCUA` is `tags/v0.12.0`, the site patch of D89 and both build patches of opcua apply, `make patch` runs twice with 27 patches, and the module cycle, the repeated fixture runs, the check with a changed structure and the whole loader suite pass and the six OS workflows and the macOS check pass; [detail](#m54---move-opcua-to-v0120) |
| G1 | open62541-env changes committed | External gate | Complete | No | | The changes that `opcua-server-sim` needs in `open62541-env` (`CMAKE_EXTRA_OPTIONS` support and `patch/1.5.10.p0.patch`) are committed in that repository; [detail](#g1---open62541-env-changes-committed) |
| G2 | uldaq-env and open62541-env pin tags | External gate | Complete | No | | Each of the two repositories has a tag that names the source of the vendor library version that EPICS-env pins, with the commit recorded by its owner; [detail](#g2---uldaq-env-and-open62541-env-pin-tags) |
| G3 | recceiver test image available | External gate | Complete | No | | The image `jeonghanlee/debian13-epics-recceiver-test:1.5.0.1` holds the recsync server at `9834b94` with its packages pinned by version and is published on Docker Hub at the digest recorded in the detail; [detail](#g3---recceiver-test-image-available) |
| G4 | uldaq-env tag with the timeout patch | External gate | Complete | No | | `uldaq-env` has a tag of the form `<upstream version>-<N>` (`1.2.2-2`) on a commit that holds `patch/1.2.2-net-timeout.p0.patch`, and its owner has recorded the commit; [detail](#g4---uldaq-env-tag-with-the-timeout-patch) |
| G5 | Real TC32 session and its permission | External gate | Complete | No | | The owner of the TC32 has given the permission and the time for one session that cuts its power, pulls its network cable and stops the IOC that normally runs on it; [detail](#g5---real-tc32-session-and-its-permission) |
| G6 | Second TC32 session and its permission | External gate | Complete | No | | The owner of the TC32 has given the permission and the time for a second session in the week of 2026-12-07 or later, with the list of items agreed; [detail](#g6---second-tc32-session-and-its-permission) |
| G7 | measComp fork merges the fix of PollTimeMS | External gate | Complete | No | | The branch `site` of `jeonghanlee/measComp` holds the fix of issue 19 of the fork, and the fork has reported the commit; [detail](#g7---meascomp-fork-merges-the-fix-of-polltimems) |

Tally: 61 items, 60 Complete (M1, M2, M3, M4, M5, M6, M7, M8, M9, M10, M11, M12, M13, M14, M15, M16, M18, M19, M20, M21, M22, M23, M24, M25, M26, M27, M28, M29, M30, M31, M32, M33, M34, M35, M36, M37, M38, M39, M40, M41, M42, M43, M44, M45, M46, M47, M48, M49, M50, M51, M52, M53, M54 and the gates G1, G2, G3, G4, G5, G6 and G7) and 1 Deferred (M17). M36 returned to Not started on 2026-12-21 (D71) and is Complete since 2026-12-22. M49, added on 2026-12-28 (D81), is Complete since 2026-12-29. M50, added on 2026-12-29 (D82), is Complete since that day. M51 and M52, added on 2026-12-29 (D84 and D85), are Complete since 2026-12-30 (2026-12-29 PST). M53, added on 2026-12-30 (D87), is Complete since that day. M54, added on that day (D88), is Complete since 2026-12-31. No item is In progress or Not started. M7 and M8 returned to Not started on 2026-12-16 (D68): M7 and M8 are Complete since 2026-12-19, and M42 (move sequencer to R2-2-10), added on 2026-12-15, is Complete since 2026-12-22. M43, M44 and M45 were added on 2026-12-17 (D69): M43, In progress since 2026-12-21, is Complete since 2026-12-22 (2026-12-21 PST), M44 returned to Not started on 2026-12-23 (D76) and is Complete since 2026-12-24 (2026-12-23 PST), and M45 returned to Not started on 2026-12-25 (2026-12-24 PST) (D77) and is Complete since 2026-12-25. M46 and G7 were added on that day (D78), and both are Complete since 2026-12-26. G6, the permission and the time for the second TC32 session, is complete; M35, In progress since 2026-12-14, is Complete since 2026-12-25 (2026-12-24 PST): its session ran on the measComp pin of M44 (D76). The Backlog holds no item.

### Decisions

| ID | Decision | Decision Date |
| --- | --- | --- |
| D1 | Keep recsync at 9834b94edc63eece42712b8355a4703d4286dd8f until the separately scoped client migration. From 1.10.0 the recsync repository contains a stub client Makefile that exits 1; the client moved to ChannelFinder/reccaster, whose 1.9.7 commit bebf91f54faf93a59eb4538d3594a687a8823963 has no shared history with the pin. The repository switch is module source work tracked by #101. | 2026-11-11 |
| D2 | Continue on master with no release branch and no release. Take the rows in table order, the lightest first and one at a time, and hand the work over when enough of it is complete. The release number and the tie of the Base pin to a publication date, recorded in the prior state, are not carried. Partly replaced by D39. | 2026-11-11 |
| D3 | Move EPICS Base from `tags/R7.0.10` to `tags/R7.0.11` as a work item (M7) and examine the pvxs pin and patches together with it (M8). | 2026-11-11 |
| D4 | Defer M14 through M17 and place them after the other rows: they need a pyDevSup exploration that is not yet scoped, a macOS machine, a registered download of the Unified Automation example server, or a real nine-module cross-build. A new dated decision returns one of them to Not started. D39 returns M14 to Not started and retires M16; M15 and M17 stay deferred. | 2026-11-11 |
| D5 | Convert every Python script that this repository authors (M1) and the one Python script of EPICS Base, makeRPath (M2), to Perl first. Start the Base work on the pin `R7.0.10`, because the files it touches are identical in `R7.0.11`. Keep the Python environment requirements of the build configuration until a later decision, because pyDevSup (M14) needs them. | 2026-11-11 |
| D6 | Fix every robustness finding (a), (e), (f) and (g) of M1 step 7, each with a check that fails on the unfixed code. Finding (b) is removed by the port, (c) is covered by the Perl test, and (d) is applied. | 2026-11-12 |
| D7 | Start and stop the IOC of the caPutLog verifiers with `ioc-runner --local` instead of launching it directly. | 2026-11-12 |
| D8 | Carry `makeRPath.pl` only inside `patch/7.0.10-site04-makerpath-perl.p0.patch` as a new file of the Base source, keep its tests in `tools/makerpath`, and remove the copy and the shell driver of `docs/design/makeRPath-perl-port`. Test the script against `makeRPath.py` and, beyond it, by linking and loading real libraries, on Perl 5.10.1, the minimum of EPICS Base. | 2026-11-12 |
| D9 | Where `makeRPath.pl` differs from `makeRPath.py` it is stricter, and `patch/README.md` records each difference with its reason: bytes written unchanged whatever `-C` options `PERL` carries, a non-zero status when writing fails, bytes that are not UTF-8 passed through, a relative entry for a directory directly below a root whose name starts with `..`, a warning for a symbolic link that changes the depth of an entry, and messages that name the consequence and the command line. The options, the path functions, the stdout text, and the exit statuses of the reference are otherwise kept. | 2026-11-12 |
| D10 | Check the inputs of a real build of modules by building the same commit twice, once with `makeRPath.py` and once with the patched `makeRPath.pl`, in the fixed install location of the flow with side-by-side release directories, starting with the Rocky Linux 8.10 test machine and a subset of modules (base, sequencer, sscan, calc, asyn, autosave, busy); keep the trees and sources on the machine until the owner decides. | 2026-11-13 |
| D11 | Write the unit test of `makeRPath.pl` that the upstream review asked for as `test/tools/makeRPath.plt` in the form Base runs under `make runtests`, carry it inside `patch/7.0.10-site04-makerpath-perl.p0.patch` so that every Base build of this repository runs it, include the cases that pin the deliberate differences from `makeRPath.py` under their own names, and track it as a row of its own (M19) that depends on M2. The upstream PR stays outside M19. | 2026-11-13 |
| D12 | Accept that `tools/site-dependency-audit.pl` prints a sentence after `SITE-DEPENDENCY-STOP:` where the Python original printed the text of its Python exception, for a report with a missing key, a path that is a number, a report that is not an object, or invalid or empty JSON; exit status and the prefix are equal, and every refusal of a well-formed report prints the same text. | 2026-11-13 |
| D13 | Count the records of the minimal example from a file that the `dbl` command of the running IOC writes by redirection, not from the prefix of the log lines, and change the README line and the procedure sentence that promise a larger count on a machine without hwmon devices in the same commit. | 2026-11-14 |
| D14 | Make `opcua-server-sim` the default server of the OPC UA loader example, built from source at recorded revisions of it and of `open62541-env`; change the existing directory `examples/iocsh/opcua-IOC-demo` in place and keep its name; remove the Milo variant; remove the Unified Automation startup file and its no-server checks from the suite, because the server-stop case covers them; leave the container image and an application image to later changes. | 2026-11-14 |
| D15 | Defer M4 until the development of `opcua-server-sim` is finished (the owner reported on 2026-11-14 that the server is not yet at the level of an IOC); a new dated decision returns the row to Not started, and its plan and the gate G1 are then taken again. | 2026-11-14 |
| D16 | Ship `commonIocsh/iocsh/global.iocsh` for the common services with a switch token for each of `caPutLog`, `autosave`, `reccaster`, `linStatProc`, `linStatHost`, `linStatNIC` and `linStatFS`, on by default for `reccaster` and `linStatProc` (the services that describe this IOC alone) and off for the others; load the four parts of linStat directly because the aggregate `linStat.iocsh` cannot switch the host records off; leave `iocLog` (it loads before the device setup), `iocStatsAdmin` (it collides with linStat) and the serial fragments outside the file; the example IOC is the tc32sim IOC of the integrated verification. | 2026-11-14 |
| D17 | Fix the lua crash on a database load without macros by carrying the patch `01aa7a1-site01-database-hook-null-macros.p0.patch` applied by a `patch.lua.commit.apply` rule, in which `myDatabaseHook` skips `macParseDefns` when the macros are NULL (`dbLexRoutines.c`, `asLibRoutines.c` and `iocsh.cpp` in Base guard NULL before calling it, so the fix belongs to the caller); prepare a report for epics-modules/lua as a file and leave sending it to the owner. | 2026-11-14 |
| D18 | Identify an installed shared library by its module directory and release, its relative path and the GNU build-id that the linker already writes into it; keep the `SONAME` of the modules and change no module repository; identify Base by its own `SONAME`, with the two copies of `libCap5.so` (bare `SONAME`) as the documented exception identified by path and build-id; keep the `RUNPATH` rule of exact versioned module directories; record the build-id in the loader metadata with `format=2` (a `buildid=<relative path> <hex>` line for every library, `none` with a notice when a library has none); the vendor record is written by the wrapper repositories, whose owners are told, and not by this repository; the rules go on the new page `docs/src/concepts/shared-library-identity.md`. | 2026-11-14 |
| D19 | Stop the identity of shared libraries (M12) at the rules page, the inventory, the definition of the mapping and the scratch trial, and do the recording in the loader metadata (`format=2` with `buildid=` lines in `iocsh_metadata.bash`, its parser, `check` and tests) and the runtime check of `iocsh.bash` in a separate row M20 that starts when M12 is complete. | 2026-11-14 |
| D20 | Pin the vendor library sources by tag from the next release, as the module pins are: the wrapper repositories carry a tag for the exact source of the installed libraries (libuldaq 1.2.2 and libopen62541 1.3.15 for 1.5.0; `uldaq-env` has the tags 1.2.1 and 1.2.2, and `open62541-env` has had the tag 1.0.0 since 2026-11-14), and EPICS-env clones each at a pin variable instead of the default branch. The vendor libraries that the sandboxes of the test machines built earlier stay as built. | 2026-11-14 |
| D21 | Every installation of the vendor libraries names the tag of the wrapper repository: the CI workflows, `tools/prep-vendors.bash` and the sandboxes of the test machines whenever they are rebuilt. Close the gate G2 only when each wrapper owner has delivered the complete solution, the tag rule for later versions and the place and format of the build-id record, not when the first tags exist. | 2026-11-14 |
| D22 | Add `ChannelFinder/reccaster` at the tag `1.9.7` (`bebf91f`) as a completely new module `reccaster` of the module set (M13), next to the unchanged module `recsync`: the key and the loader macro are `RECCASTER`, and the module name, the source directory, the installed directory and the loader name are `reccaster`, the two modules exist side by side, the demo IOC of reccaster is not built (`SKIPDEMO=YES`), and the removal of `recsync` is a later decision. The first form of this decision (keep the key `recsync` and replace its source) was dropped on 2026-11-14 because the module name follows the source directory name in about twenty places of the module set. Check the status records of the fragment as for `recsync`; delivery to a recceiver is not checked here, and a container-based test server is the backlog item M22. | 2026-11-14 |
| D23 | Keep a backlog item M22 for a container-based test server, or a program, for the IOC checks that need a server, the recceiver first, built the way `opcua-server-sim` serves OPC UA, so that the IOC verification can use it besides the static and dynamic load checks; the owner gives the program and the examples of earlier work later. | 2026-11-14 |
| D24 | Fix the strict audit of module dependencies (`tools/audit_module_deps.bash`) for DB and DBD file names only: a module that owns a DB or DBD file is not given the finding `unknown` for that name when another module owns the same name, because the modules `recsync` and `reccaster` both own `reccaster.dbd` and the CI of the commit that added `reccaster` failed on all six systems with that finding. C sources, headers and libraries are not changed. | 2026-11-15 |
| D25 | Give the row M20 the form of one means per job: the GNU build-id of each installed shared object is recorded in `cfg/build-record` only; `iocsh.bash` compares, before it starts the IOC, the build-id of each module library it will load with that record and shows it in the `-n` listing; and the option `-l, --loader-debug` sets `LD_DEBUG=libs` for the `exec` of the IOC to show what the loader loads. `cfg/build-record` and `cfg/iocsh.conf` are two formats with their own format numbers, readers and writers: the record goes to format 2 and gets the digest file `cfg/build-record.sha256`, the conf stays at format 1 and is not changed, and a reader holds the list of format numbers it reads. This replaces the form of M12 in which both files got `buildid=` lines, a running IOC was read through `/proc/<pid>/maps`, and a tree of format 1 was refused; a tree of release 1.5.0 keeps starting. Only objects under `modules/` are judged; the treatment of vendor objects is discussed again when the wrapper repositories have finished their record. | 2026-11-16 |
| D26 | A start that names a module with a `module` directive is refused by `iocsh.bash` when a compared build-id differs from the record, when a record of format 2 does not match its digest, or when a module directory has no `cfg/build-record`; a record of format 1 is passed in silence. A startup file without a directive, and a start without a startup file, are passed to `softIocPVX` as today and are not compared. The wrapper ends with status 64 when its command line is wrong and with 78 when it refuses a start, the statuses of `softIocPVX` are not changed, and `-n` ends with the status a start would have. The handling of a refused start under `procServ` belongs to jeonghanlee/epics-ioc-runner#169. | 2026-11-16 |
| D27 | The build tool reads a build record of format 1 as well as of format 2: `generate` and `check` treat a record of format 1 as the tools of release 1.5.0 did and compare no build-id for it, and `record` always writes format 2. A refusal of format 1 would damage a working tree of that release, because `generate` removes `cfg/iocsh.conf` before its checks and `symlink.<module>` removes the unversioned link before `check` runs. The loader also refuses a record that claims format 1 beside a digest file, and the build tool refuses a record line with an empty key. The output of the option `-l` is not filtered; the loader prints the process number of the IOC first. | 2026-11-16 |
| D28 | The skill `patch` of the `dev-env` repository is the original for applying and reverting patches: its rules and its revert tool `scripts/revert_patch.bash`. From 2026-11-16 a change is made in the skill first, and every holder of a copy, this repository included, takes the change from the skill. On the morning of that date `tools/revert_patch.bash` of this repository and the skill file were byte for byte equal (sha256 `d99690bb8c7b5b87dfde842d53b6b5ffbd8c990e2f9e34d8a5f78bcde2823285`; the skill at `dev-env` commit `9603b9d`). The skill changed its file later that day (`dev-env` commits `fae340b` and `2ef69e7`: one set of exit statuses for both tools and the licence header of the owner; sha256 `a327a96e6a567e1189c8c5b492b7299816457d598cc44e1caa0f6d6222ae5276`), and this repository holds the earlier file until M24 takes the new one (D30). The skill also holds an apply tool, `scripts/apply_patch.bash`, which classifies a patch before it applies it; this repository does not use it (K21). The apply side of this repository stays the direct `patch` calls of the helpers in `configure/RULES_FUNC` and of the recipes in `configure/RULES_PATCH`, as `patch/README.md` describes them, and gets no tool that skips an applied patch (`docs/CLOSED_DOORS.md`, K21); the skill `makefile-modular` of the `dev-env` repository holds the general shape of these rules and shows the code of this repository as one instance, and the code of this repository is not replaced by a copy of that shape. Known holders of a copy of the revert tool on this date: this repository and the wrapper repository `open62541-env`. The procedure for selecting and carrying upstream fixes, `docs/procedures/upstream-fix-carry-procedure.md`, stays in this repository unchanged, because the releases verified it; its general stages are copied into the skill, with this document as the source of that copy. When real use of the skill shows that a part is served by the skill alone, that part leaves the repository document in a change of its own, part by part. | 2026-11-16 |
| D29 | The next release uses the skill `patch` of the `dev-env` repository for its patch work: selecting and carrying upstream fixes, applying and reverting the patch set, and the recovery after a second apply (M23). The apply stays the direct `patch` calls of this repository and not the apply tool of the skill (D28, `docs/CLOSED_DOORS.md` K21). The EPICS-env session reviewed the skill against this repository on 2026-11-16 and found the text in agreement; the reviews of that day covered the revisions up to `dev-env` commit `82443c1`, and the later commits `fae340b` and `2ef69e7` were read only for the facts about this repository and for their revert tool (M24). That review read the skill and did not run a carry with it, so the release is its first real use. For the rules and the revert tool the skill is the original (D28). The procedure document of this repository stays as it is, and where the skill's copy of that procedure and the document differ the document wins. | 2026-11-16 |
| D30 | This repository takes the changed revert tool of the skill `patch` now, in a row of its own (M24), instead of waiting for the next release: the tool is first run beside the present one on the patch families in scratch copies, and the change is verified on both test machines and in CI. The apply side stays as it is (D28). | 2026-11-16 |
| D31 | The vendor record has the form of the module record: each wrapper writes `vendor/cfg/<library name>/build-record` and its digest `vendor/cfg/<library name>/build-record.sha256` (`uldaq`, `open62541`), so that two wrappers never write one file. The keys, in this order, are `format`, `name`, `version`, `tag`, `source`, `upstream`, `patch` (one line per patch file), `arch`, and for each installed shared object `artifact=<path> <sha256>` followed by `buildid=<path> <hex or none>`, with paths relative to `vendor`; `name` and `version` are the library and its upstream version, `tag` and `source` the tag and the commit of the wrapper repository, and the module keys `base` and `dep` are left out. The vendor directory gets no `iocsh.conf`: the loader does not load a vendor library with `dlload`, the dynamic loader brings it in through the `NEEDED` entry and the `RUNPATH` of a module library (observed for `libuldaq.so.1` under measComp and `libopen62541.so.1` under opcua). The wrappers set no file mode (it follows the umask, as for the modules), create `vendor/cfg` and their own directory only when absent, write their record completely at each install through a temporary file that is renamed, and remove only their own directory at an uninstall. The record is a format of its own with its own number and starts at `format=1`; the number of the module record does not apply to it. Not decided here: the tag rule for later versions, what the loader does with a vendor record, and the values for an untagged or changed wrapper checkout. | 2026-11-17 |
| D32 | Values of the vendor record (D31) and the tag rule of the wrapper repositories. `tag` is the highest tag in version order that points at the checked-out commit of the wrapper repository, or `untagged`; `source` is that commit, followed by `+dirty` when a tracked file of the checkout is changed; both read `unknown` when git gives no answer. The file `configure/CONFIG_SITE.local` that this repository writes into a wrapper checkout is ignored by git there and does not make the checkout `+dirty`. Only a real shared object file gets an `artifact` and a `buildid` line; a symbolic link gets none, because the loader resolves a needed name to the real file. A `patch` line names one patch file that is applied to the upstream source; a source without an applied patch has no `patch` line, and `patch=unknown` stands for a state that cannot be determined. From the next tag on, a wrapper tag has the form `<upstream version>-<N>` (`1.2.2-1`, `1.3.15-2`); the existing tags `1.2.1` and `1.2.2` of `uldaq-env` and `1.0.0` of `open62541-env` stay. Still not decided: what the loader of this repository does with a vendor record. | 2026-11-18 |
| D33 | Form of the vendor tag pin (M21). The pinned tags are the new ones, `1.2.2-1` of `uldaq-env` and `1.3.15-2` of `open62541-env`, whose install steps write the vendor record. The pin variables are `VENDOR_ULDAQ_TAG` and `VENDOR_OPEN62541_TAG` in `configure/RELEASE`, each beside the path line of its library, with the plain tag name as value. One helper, `tools/vendor-checkout.bash <wrapper> <directory>`, takes the pin for every caller: it clones the tag when the directory is absent and checks an existing directory, and the six OS workflows and the scripts call it. An existing checkout that is not at the commit of the pinned tag, or that has a changed tracked file, stops the helper with a message; the helper never changes an existing checkout. The option `--any-commit` skips that check for work on a wrapper together with this repository, and the helper says so. The verification rebuilds the vendor libraries of the sandboxes on both test machines from the pinned tags and runs the whole loader suite there. The row gets a GitHub issue. | 2026-11-18 |
| D34 | What the loader does with a vendor record (M25). `iocsh.bash` compares the build-id of each vendor library that its static inspection resolves for the selected modules with the vendor record, by the same means as for a module library, and refuses the start with status 78 when they differ. A resolved vendor library that no record names is passed and is marked `not recorded` in the show mode, so that a tree of release 1.5.0 and a vendor directory installed before the wrapper tags `1.2.2-1` and `1.3.15-2` keep starting. A vendor record that differs from its digest file, or that has a format number the loader does not read, refuses the start with status 78. The loader reads every `vendor/cfg/*/build-record` and finds the line of a file by its path relative to `vendor`; two records that name the same path are an error. A check at build time of the vendor record against the pinned tag is not part of this row. | 2026-11-18 |
| D35 | `iocsh.bash` inserts `on error break` into a startup file that has none (M18). When a startup file has at least one directive and no line whose first two words are `on error` (leading blanks allowed, any mode), the loader writes `on error break # added by iocsh.bash` in place of the copy line of the first directive, so that no line moves and the line numbers of IOC messages keep matching the original file; the mode applies from that line on. A file that has an `on error` line, a file without a directive and a start without a startup file are unchanged. The way to keep the old behaviour is the line `on error continue` in the file; no option or variable is added. The loader says that it added the line, and at which line, by appending `; on error break added at line <line>` to the start message (`iocsh.bash: <file> runs as /dev/fd/4; generated startup runs as /dev/fd/3`) and to the last line of the output of `-n` (`# iocsh.bash: <file> runs as /dev/fd/4 with <n> lines, directives replaced by comments`); the text of the directive is not copied into the inserted line, because iocsh expands macros in a trailing comment. A startup file that relied on an error that does not stop the start now stops at its first error, and the IOC ends with a non-zero status. | 2026-11-20 |
| D36 | The development of `opcua-server-sim` is finished (owner, 2026-11-21), which is the condition of D15: M4 returns to Not started and then starts under its accepted plan. The fixture takes the simulator `master` at `899bc67c798effe35c2e02e7540c96c4e05b1620` and the branch `1.5` of `open62541-env` at `fc8cc33897c84dca699a3e1a7d998ce3e2748dfe`, pinned by commit id; the owner moves the pin by a later instruction. It runs the IOC files `ioc/st.cmd` and `ioc/composite.db` of the simulator unchanged through `iocsh.bash` of the tree under test, and it does not run the simulator's own tests. No container tool is needed anywhere in the suite, its guard or its documents, because the simulator replaces the Milo container: the guard of `tools/module-check/guest-suite.bash` and the lists and install commands of six documents lose that requirement. | 2026-11-21 |
| D37 | The exit crash of the `opcua` module after a server restart (M26) is fixed first with a patch that this repository carries, and the report to the upstream repository `epics-modules/opcua` is written only after the patch is verified (owner, 2026-11-22). Replaced by D38. | 2026-11-22 |
| D38 | The exit crash of the `opcua` module after a server restart (M26) is already fixed in the upstream `master` of `epics-modules/opcua`: the commits `608ba37` ("Fix crash/hang when exiting the IOC while a session (re)connects") and `454525f` ("open62541: serialize all client accesses under clientlock") of 2026-11-03 follow the release v0.11.2, which has the crash and is the latest release. This repository therefore carries no patch for it and writes no report to the upstream repository. It takes the fix when the module is moved to upstream `master` with the module bump of the release, which also handles the upstream patches and the carried patches: the patch `opcua-anon-ns-export` is then retired, because the upstream code already holds its change, and the patch `opcua-CONFIG_OPCUA` stays, because it applies to `master` (`eb098d6`, checked 2026-11-22 with a dry run; upstream builds `master` with open62541 1.3.15, the version of the vendor library). Until then the README of the opcua fixture states the limitation. D38 replaces D37. | 2026-11-22 |
| D39 | The next release is planned. The Base move (M7), the pvxs examination (M8), the modbus update (M9) and the move of the `opcua` module to upstream `master` (M27) are release work, and the patch work of the release is done with the skill `patch` and recorded by M23 (D29), which therefore waits for M7 and M8. The rows M10, M11, M14 and M22 run on the Base pin `tags/R7.0.10` and do not wait for M7 or M8. M22, M23 and M27 move from the Backlog to the Milestone. M14 returns to Not started, and its first step is to find the scope of the exploration. M16 is retired because the original startup files of the opcua example are gone and `opcua-server-sim` is its default (D36, commit `b4eb90f`); the row is Complete since its issue #135 was closed on 2026-11-23. M15 and M17 stay Deferred (D4). D39 replaces D2 where it says that there is no release, and D4 for M14 and M16. | 2026-11-23 |
| D40 | The release rows M7, M8, M9, M23 and M27 are Deferred until the release starts; none of them is started before. A new dated decision at the start of the release returns them to Not started. D40 keeps what D39 says about them: they are release work with their dependencies and order. | 2026-11-23 |
| D41 | The loader loads pyDevSup into a plain IOC (M14, #139). The library stem is computed where `pyDevSup_IOCSH_LIBS` is declared, from `PY_LD_VER` of the build and not from `PY_VER`, so the written metadata names the exact library (`libpyDevSup3.13.so` on Debian 13, `libpyDevSup3.6m.so` on Rocky Linux 8.10); the loader parser does not change. The Python package path is set in the metadata of the module if the check M14 / T2 shows that a plain IOC needs it. The real record of the check is chosen from the examples of the module after M14 / T3. The Keep verdict of `docs/CLOSED_DOORS.md` that the loader needs no DBD list for pyDevSup gets a new dated entry in the commit that carries the change (owner, 2026-11-23). Replaced by D42. | 2026-11-23 |
| D42 | M14 (load pyDevSup through the loader, #139) is not carried out. The check M14 / T2 of 2026-11-23 showed that a plain IOC needs more than the plan declared: the three device DBD files that sit in the Python package tree of the module and not in its `dbd` directory, the command `import devsup` after the registration of the library, and the variable `PYDEV_BASE`, without which the IOC imports `devsup` from the install path that the build recorded. That needs a general extension of the loader metadata or a fragment of its own for one module, and the owner decided that this is too much work for the item: the loader does not support pyDevSup, and the Python work goes on separately from this register. The implementation authorization of the same day ends with this decision. D42 replaces D41. | 2026-11-23 |
| D43 | The development loader of issue #143 (`tools/dev_iocsh.bash`, an IOC through the installed `softIocPVX` with modules from directories outside the installed tree) is only tracked, as M28 with the status Deferred, so that the idea is not lost. The owner recalls that the earlier work stopped because the loader needed too many changes, and that the work went on with a new iocsh instead. The draft plan of the snmp3 session of the lab host (revision 9, based on `62599f0`, never accepted) is not taken over, and no work starts on the item (owner, 2026-11-23). | 2026-11-23 |
| D44 | M11 (move measComp to the jeonghanlee fork, #120): the pin is `SRC_BASE_MEASCOMP=$(SRC_URL_JEONGHANLEE)` with the commit id of the head of `origin/site` of the fork read at the start of the work, not a branch name. The patch `measComp-tc32-chan-count` is retired because the pinned source, the fork, holds its change as the commit `f69e794`; its rule, its entries in the `patch` and `patch.revert` lists and its section of `patch/README.md` are removed in the same change as the pin move. The patch `measComp-CONFIG_MEASCOMP` stays. The reconnection test of the fork is a separate check on the sources of the pinned fork commit with the Base, asyn and ULDAQ of the installed tree, and is not part of the loader suite; no further reconnection check of the installed library is planned beyond the module cycle, the loader suite and the hardware check. The hardware check on a real TC32 without EXP-32 stays open until a device is available, and the row is not Complete before it unless the owner records a dated exception. The check that the fork test can fail (T5) runs its nine original-behavior controls and four mutation controls of the reconnect core, thirteen scratch builds, not all 52 mutations; the halving of the temperature channel count, which the fork test cannot detect, is read in the pinned source and shown on the hardware (owner, 2026-11-24). | 2026-11-24 |
| D45 | M22 (container-based test server): the scope is that a recceiver reaches the IOC, the IOC connects to it, and the recceiver receives the channel list of the IOC, with no ChannelFinder. The image lives in the `Dockerfiles` repository, whose session builds it, and the check pulls a ready-made image and does not build it at each run. There is one image, for Debian 13: `jeonghanlee/debian13-epics-recceiver-test:1.5.0.1` on Docker Hub, built from `jeonghanlee/debian13-epics-runner:1.5.0.1` with the recsync server at `9834b94` and the recceiver as a second `s6` service; there is no Rocky Linux image, and the same image runs on both test machines under `podman`. The IOC of the check is the `demo` binary of the image tree with the fragment `reccaster.iocsh` of this repository mounted read-only, and the delivery check is a new script beside `verify_reccaster.sh`, which stays unchanged. | 2026-11-26 |
| D46 | The remaining work on the ULDAQ patch and on the real TC32 (M10, M11): (1) the alarm configuration write (`uldaq-env#4`, closed as not planned on 2026-11-26 because no write command is known) is not part of M10, which carries the timeout patch `1.2.2-net-timeout.p0.patch` of `uldaq-env#3` and `#5` through a new tag of `uldaq-env` that `VENDOR_ULDAQ_TAG` pins (the gate G4); (2) measComp `1612c38` and the patched ULDAQ are checked as one pair on a real TC32, in one session that covers the hardware check M11 / T8 and the real-device check M10 / T3, and the result is recorded in both rows with the identity of the library (the build record: tag, source commit, patch); a result on an untagged build holds when the tag is later put on the same commit and is repeated when it is put on another; (3) the session needs the permission and the time of the owner of the TC32 (the gate G5). | 2026-11-26 |
| D47 | The real-device check of the timeout patch is a row of its own, M29, and the gate G4 is complete. (1) M10 carries the pin, the documents and the checks on both test machines (T1 and T2) and no longer depends on G5; its former real-device check T3 is M29 / T1, which depends on M10 and on G5 and is done in the one session of D46 together with M11 / T8, so D46 reads M29 / T1 where it says M10 / T3. (2) The second completion criterion of G4, that the build record of a build from the tag names the tag and the patch, moves to M10 / T1, because a gate that M10 waits for cannot hold a result of M10; G4 is complete by its tag, the commit that holds the patch and the record of the owner of `uldaq-env`. (3) M10 can be started and finished while G5 is open; the real-device result is then the work of M29, and the issue #142 keeps the real-device criterion, so it stays open when M10 is complete and is closed when M29 is complete. (4) The library of the real-device session is the one in the lab tree of the unit, and M29 compares its commit with the commit of the tag that M10 pins before the session. | 2026-11-27 |
| D48 | M23 (use the skill `patch` for the patch work of the release) is retired and its content moves into M7 and M8, so that the register has one row fewer; nothing of it is waived. The release still does its patch work with the skill `patch` (D29), which stays the original for the rules and the revert tool (D28), and the apply stays the direct `patch` calls of this repository (`docs/CLOSED_DOORS.md` K21). M7 records the use of the skill with the commit of the skill that was used, each difference found between the skill and the repository with its outcome, and the list of the parts of `docs/procedures/upstream-fix-carry-procedure.md` that the skill alone served, for the owner's decision; M8 records the use of the skill and the differences of its own patch work. D48 replaces D29, D39 and D40 where they name M23 as the row that records the patch work or as a Deferred row; those decisions stay as they were written. | 2026-11-27 |
| D49 | The next release starts. M7, M8, M9 and M27, which D40 defers until the release starts, return to Not started: M7 is Ready, M8 waits for M7, and M9 and M27 wait for M7 and M8. D49 replaces D40 where it says that the rows are Deferred; D40 stays as it was written, and it keeps what D39 says about the rows. No version number of the release is set here. Each of the four rows starts its work only after its own implementation plan is accepted and authorized. | 2026-11-28 |
| D50 | The Base move stays out of this release for now. M7 (Base to R7.0.11) and M8 (the pvxs examination with the Base move) return to Deferred, in the way of D4: a new dated decision returns either of them to Not started. The reason is that EPICS Base 7.0.12 may be released before the end of the year, so the release keeps EPICS Base at `tags/R7.0.10` with its 18 carry patches and 4 site patches as they are; M8 has no work without the Base move. M9 and M27 no longer wait for M7 or M8: the module cycle of each runs on the tree of the Base pin `tags/R7.0.10`, as the cycle of M10 did (D39), and both are Ready. The record of the use of the skill `patch` that D48 places in M7 and M8 stays there while they are Deferred; where it is kept in the meantime is decided when M27 is planned. D50 replaces D49 where it says that M7 is Ready and that M9 and M27 wait for M7 and M8, and D48 and D39 where they say that the patch work of the release is done in M7 and M8; those decisions stay as they were written. | 2026-11-28 |
| D51 | The `opcua` module moves to the commit `fe20f08` of the upstream `master`, which was its head on 2026-12-01 (M27). The 97 commits since `v0.11.2` add support for open62541 1.4 and 1.5, fix X.509 user authentication, discard OPC UA activity while the IOC shuts down, and carry the exit crash fixes `608ba37` and `454525f` of D38. The judgement found no module outside `opcua` that uses its library or includes its headers, no use of asyn by `opcua`, and no documented minimum of EPICS Base; the open62541 library `1.3.15-2` of the pin is still supported by that code (v1.2 to v1.5, with no X.509 user authentication up to v1.3). The patch `opcua-anon-ns-export` is retired because the upstream code holds both of its changes, and `opcua-CONFIG_OPCUA` still applies. | 2026-12-01 |
| D52 | The segmentation fault that M27 / T2 found on Rocky Linux 8.10 is a fault of its own, not that of D38: `SessionOpen62541::disconnect()` frees the custom type descriptions before it deletes the subscriptions, an order that came with the upstream commit `4b7954f` inside the range of D51, and a data notification that arrives in between reads the freed description. This repository carries a patch for it. The patch is a row of its own, M31, with the issue #147, and not part of M27, whose scope keeps a patch for the exit crash out; M27 depends on M31 and runs its T2 again on the tree that holds the patch. | 2026-12-02 |
| D53 | The fault of D52 is reported to the upstream project `epics-modules/opcua` as an issue, after further tests whose size the owner sets before they run. The tests are 100 runs of the opcua fixture test under Valgrind on Rocky Linux 8.10 with the IOC of the tree that holds the patch of M31, after M31 / T3; without the patch 1 of 100 such runs had a data notification for the structure item in the window, so 100 runs without an error are weak evidence, and the report says so. D53 replaces D38 where it says that no report goes to the upstream project; D38 stays as it was written. The report is not part of M31 or M27. | 2026-12-02 |
| D54 | The tests of D53 are widened and the report becomes a row of its own, M32. Besides the 100 runs on Rocky Linux 8.10, the opcua fixture test runs 100 times under Valgrind on Debian 13 with the tree that holds the patch, and 100 times on Debian 13 without the patch, so that the fault is observed there and not only inferred from the code path. D54 replaces D53 where it names Rocky Linux 8.10 as the only system of the tests; D53 stays as it was written. | 2026-12-03 |
| D55 | The real TC32 session of 2026-12-04 closes M11 / T8, M29 / T1 and G5 with the limits recorded in their details, and the open items become one row of their own, M35, behind a new gate G6 for a second session in the week of 2026-12-07: the offline start (the initial writes rejected with "port not connected" and the device information records empty until an IOC restart), the power-off outage of hours, the held values of channels other than channel 0, the diagnostics values, the durations of several failed commands, and the recording of the build records and the IOC exit status. The last item of the G5 criteria, the normal IOC of the unit started again, is not applicable: this repository runs no IOC on the unit, and the test IOCs were removed. | 2026-12-04 |
| D56 | M28 is taken up again and leaves Deferred (D43). Its design is the one of the trial of 2026-12-05, not the one of issue #143: `iocsh.bash`, `iocsh_elf.bash` and `iocsh_metadata.bash` are not changed, and `tools/dev_iocsh.bash` is a separate front end that takes the directories of the outside modules and outside vendor libraries as input, resolves the dependencies, writes a startup file and runs `iocsh.bash` on it. No symbolic link is made, and a replacement of EPICS Base or of `pvxs` is not a case of the tool. For the installed modules that the front end loads itself because they depend on an outside module or library, the front end compares the build-id of their libraries with their build records, since `iocsh.bash` does not see them. | 2026-12-05 |
| D57 | pvxs moves from `tags/1.5.3` to `tags/1.5.4`, which the upstream tagged on 2026-12-06 and released on 2026-12-07, while EPICS Base stays at `tags/R7.0.10` (D50); the move is M36. M8 stays Deferred, because it is the examination of pvxs with the Base move. The move retires the two pvxs carry patches, because their upstream commits `7176098` and `96345dd` are in 1.5.4. | 2026-12-07 |
| D58 | Stage 5 of the module bump procedure for pvxs 1.5.4 decides IN, and the owner authorizes the edit of the pin. The findings of stages 1 to 4: the diff `1.5.3..1.5.4` changes no header; the two carry patches have the same effect as their upstream commits; `split_addr_into` is local to `src/config.cpp`; the bundled libevent 2.2.2 is not used, because the builds link the system libevent; the only consumer is ADCore (the example of linStat is not built). The commits `a9f8b7b` (defer the parsing of addresses) and `d23de00` (reject an address list without a valid entry) of 1.5.4 are the pair that the carry review of release 1.5.0 deferred (`docs/archive/pvxs-carry-1.5.0.md`) for two risks: the policy for a list of valid and invalid entries is not the baseline one, and a malformed name server token of the environment now reaches `ContextImpl` in `src/client.cpp`, which logs the failure of `setAddress` and still adds the `AF_UNSPEC` address to the name servers; the 1.5.4 code holds that path, which the review did not reproduce at runtime. This repository sets no name server, and every PVA address variable of its tests and documents is `127.0.0.1`. The decision IN holds on the condition that the runtime check T6 passes. | 2026-12-07 |
| D59 | M36 is deferred and the pin of pvxs stays `tags/1.5.3` with its two carry patches. The runtime check T6, run on 2026-12-07 on the local Debian 13 host with pvxs 1.5.4 built outside the installed tree against the Base of the released tree, failed the condition of D58. `pvxget` neither crashed nor hung, but `softIocPVX` of 1.5.4 aborts (status 134, `std::system_error` "Address family not supported by protocol") when `EPICS_PVA_NAME_SERVERS` holds a malformed token, also beside a valid server and also in an IOC without a pva link record, and `softIocPVX` ends with a segmentation fault (status 139) when `EPICS_PVA_ADDR_LIST` holds no valid entry and the IOC has a pva link record (without the link record it logs `Error in pvxsBaseRegistrar` and keeps running); pvxs 1.5.3 starts in every case. The owner chose HOLD. The row returns to Not started by a new dated decision when an upstream pvxs release fixes both cases; the upstream project is not told until the owner decides. | 2026-12-07 |
| D60 | The pin of measComp moves from `1612c38` to the head of the branch `site` of the fork `jeonghanlee/measComp`, `f95e8a3`, which holds 11 commits after the pin (`git ls-remote https://github.com/jeonghanlee/measComp.git refs/heads/site` and `gh api repos/jeonghanlee/measComp/compare/1612c38...f95e8a3`, observed 2026-12-07), and the item is M37. The commits that change the driver or the templates are `8729a11` (the sensor write sends the saved thermocouple type again), `322bc8e` (a template that processes the type and the open detection records again at a connection) and `250828a` (the temperature read of the TC32 serves the E-TC as well); according to the work register of the fork they passed their fixture cases and have not run on a real unit. The real TC32 session of 2026-12-07 runs with `1612c38` and is therefore no evidence for the new pin. The vendor library stays at the tag `1.2.2-2` of `uldaq-env`: the head of `origin/master` of `uldaq-env` is the same commit `5bf26d9` (`git ls-remote`, observed 2026-12-07). Whether the new pin needs a rerun on the real TC32 is not decided. | 2026-12-07 |
| D61 | The open items of the TC32 session (M35) are checked on the measComp pin that carries the fix of the offline start, not on `1612c38` and not on `f95e8a3`. The real-unit run of `f95e8a3` on the lab TC32 and E-TC (`tcmd` `543f4cd` and `428cf3d`, plan M4 of `docs/milestone-543f4cd.md`, reported by `LAB-tcmd` on 2026-12-08) showed that after an IOC start with the unit off, Scale, Filter, PollSleepMS and the device information stay INVALID or empty until a restart, and `LAB-measComp` designs a fix of the templates and the driver that moves the pin again, so a check of an outage of hours on `f95e8a3` would run again. M35 is Deferred until `LAB-measComp` reports a head with that fix verified on its fixture and the owner of EPICS-env pins it; the run of 2026-12-08 is the baseline of the session. The E-TC checks are not part of M35, whose scope excludes E-TC devices. | 2026-12-09 |
| D62 | The owner decides to report the crash that M36 / T6 found with an address list without a valid entry to the upstream project; it is `epics-base/pvxs#239`, filed by the owner on 2026-12-09 local time (2026-12-10T07:51Z). Read before filing on 2026-12-09: the abort on a malformed name server token of the same T6 is fixed on the upstream `master` by `70e3c0a` (`epics-base/pvxs#238`, merged 2026-12-09, in no release yet); the crash with the address list is present at `70e3c0a`, and a search of the issues and pull requests found no earlier report of it. M36 stays Deferred and returns to Not started by a new dated decision when an upstream release fixes both cases. This decision replaces the clause of D59 that the upstream project is not told until the owner decides. | 2026-12-09 |
| D63 | The ARM builds of pull request #149 (`rfgunion`, branch `arm-build`, head `6bcc641`) are taken through the branch `arm-build` of this repository. `master` is merged into that head with a merge commit, so the four commits of the contributor keep their hashes and the pull request shows as merged when they reach `master`. The six ARM workflow files of the pull request are replaced by a runner matrix in the six existing OS workflows. The ARM entries run once a month by schedule and by manual run, not on every push to `master` or on a pull request. | 2026-12-10 |
| D64 | M40 opens the move of the measComp pin from `f95e8a3` to `c5f4c30` of the branch `site` of the fork `jeonghanlee/measComp`, the first commit of that branch that holds the fix of the offline start (the merge `a174f28` of the branch `fix-cold-start-records`), the link of the support library to ULDAQ (the merge `8963799` of the branch `fix-uldaq-needed`) and the start values of the thermocouple settings from the database (`a4c356b`, the merge `c5f4c30` of the branch `fix-tc-type-default`), as `LAB-measComp` reported on 2026-12-10 and 2026-12-11; the owner chose `c5f4c30` over `8963799`, which `LAB-measComp` had named first. The move itself is decided at stage 5 of the bump procedure (M40 / T1) and with the acceptance of the plan of M40. M35 returns to Not started and depends on M40, so its session runs on the pin of M40 (D61). | 2026-12-10 |
| D65 | M41 opens the move of the `opcua` pin from `62e4918` to the upstream commit `1fe8fb6`, the fix that the upstream project merged for `epics-modules/opcua#230`, and the retirement of the site patches `opcua-disconnect-type-order` (M31) and `opcua-type-reload-cache` (M33), after the runs of 2026-12-11 and 2026-12-12 on `1fe8fb6` without the two patches reported no error of the module. No comment is posted on `epics-modules/opcua#231`. | 2026-12-12 |
| D66 | M15 returns to Not started. The reason that D4 gives for it, a macOS machine, is met: `master` holds the native macOS installation (merge `6f438e8`), and the workflow `.github/workflows/macos-base.yml` runs it on a `macos-15` runner. The work of M15 is done on macOS, by a session that works there. D66 replaces D4 where it says that M15 stays deferred; M17 stays Deferred. | 2026-12-13 |
| D67 | The owner leaves to the upstream maintainer the observation that the re-test for `epics-base/pvxs#239` reported (after a failed server setup, a record with a `pva` link holds the value 0 without an alarm), and files no report of it in `epics-base/epics-base`. The course in `epics-base/pvxs#239`: the maintainer confirmed the crash on 2026-12-10 and committed `1db6f24` ("Demote empty address list from error to warning") on the upstream `master` the same day; the owner posted the re-test of `1db6f24` on 2026-12-11 (the crash is gone on Debian 13 and Rocky Linux 8.10) with the observation and the question whether that state is intended; the maintainer answered on 2026-12-14 that an incomplete `iocInit()` is not an intended state, that his immediate goal is no crash, and that a failure that is visible remotely is better done in epics-base, where it applies to all link supports; the owner answered on 2026-12-14 (https://github.com/epics-base/pvxs/issues/239#issuecomment-7715654886) that the purpose of the issue, no crash, is met and that the observation is left to the maintainer. Read at 2026-12-14T22:15Z with `gh`: the issue is open, the latest pvxs release is 1.5.4 (2026-12-07), and the upstream `master` is four commits after it (`70e3c0a`, `d81ca89`, `340fecb`, `1db6f24`), so both stops of M36 / T6 are fixed on `master` and in no release. M36 stays Deferred under the condition of D62. | 2026-12-14 |
| D68 | EPICS Base moves to `tags/R7.0.11`. M7 (Base to R7.0.11) and M8 (the pvxs examination with the Base move) return to Not started: M7 is Ready and M8 waits for M7. M42 (sequencer to `tags/R2-2-10`) follows M8, so the order is M7, M8, M42, and the module cycle of M42 runs on the tree of the Base pin that M7 lands. Each of the three rows starts its work only after its own implementation plan is accepted and authorized. D68 replaces D50 where it says that M7 and M8 are Deferred, and D57 where it says that M8 stays Deferred; those decisions stay as they were written. | 2026-12-16 |
| D69 | The work that follows D68 is arranged. In M7 the four site patches of EPICS Base stay site patches and move to the names of the new pin, and the 18 carry patches are examined for removal, because `R7.0.11` contains the pull request or the commit of each. The upstream fixes merged after `R7.0.11` are not examined in M7: M43 surveys them after M7 and M8, in the same pass as the refresh of pvxs that `docs/procedures/upstream-fix-carry-procedure.md` requires. M7 is pushed and verified on its own and becomes Complete first; M8 then runs its checks on the tree that the build of M7 leaves on the test machines and commits its record. M44 (measComp to the next pin of the fork) and M45 (snmp3 as a new module beside `snmp`, which stays) are added as Deferred: M44 until the owner of the fork names a commit of the branch `site` after `c5f4c30` as the next pin, and M45 until `jeonghanlee/snmp3` publishes a release 0.2.x; a new dated decision returns either of them to Not started, and M45 is the last of the order. M43 follows M42, so the order of the rows that can run is M7, M8, M42, M43. The session of M35 runs on a tree of the Base pin `tags/R7.0.10`, as its baseline M38 did, also when M7 lands before the session: the tree of the session is not rebuilt from a commit that holds M7 before it. D69 replaces D50 where it says that EPICS Base stays at `tags/R7.0.10`; D50 stays as it was written. | 2026-12-17 |
| D70 | The cause of the failed macOS check of M42 (`program: seqShow lists delayDo with its state set` of `verify_fixture_seq_program` in the workflow `macOS installed IOC` for `cfb4f54`) is looked for by a run of that script on the owner's Mac, where the output of `seqShow` is read from the loader log; no diagnostic change is pushed to read it from CI. The owner starts that run. Until its output is read, the fixture is not changed, no run of the failed workflow is started by hand, and M42 stays In progress. A push of another row that matches the path filter of `.github/workflows/macos-base.yml` (for example `patch/**` or `configure/**`) starts that workflow by itself, and its failure of this one check is the known result and not a new one. D70 relaxes the order of D69 (M43 follows M42): M43 may start before the run and before M42 is Complete, because no check of M43 needs the result of M42 (D69). | 2026-12-21 |
| D71 | M36 returns to Not started and moves pvxs to `tags/1.5.4` on EPICS Base R7.0.11, with the two upstream commits `70e3c0a` and `1db6f24` carried on it as patches. D59 deferred the row until an upstream pvxs release fixes the two stops of its T6; the owner decides instead to carry the two fixes, because the repeat of T6 on the Base of the 7.0.11 tree (2026-12-21) showed the same two stops on 1.5.4 (an abort on a malformed name server token and a segmentation fault on an address list without a valid entry) and showed neither of them on 1.5.4 with those two commits applied. The two `1.5.3` carry patches are in 1.5.4 and are retired. The carry patches retire at the first pvxs release that holds them. The plan of M36 is revised and needs a new acceptance and a new implementation authorization; D59 stays as it was written. | 2026-12-21 |
| D72 | Where an upstream commit that M43 adopts carries the same fix as a site patch of this repository, the site patch is the one that changes (retired, or kept as it is when the upstream commit does not cover all of it), and the upstream carry patch stays as the upstream commit wrote it. The first cases are `a25ba58` (adopted by the owner on 2026-12-21) beside `7.0.11-site01-dbyacc-eof`, and `8f182c0` (adopted the same day) beside `7.0.11-site02-dbstatic-device-menu`: both apply on top of the site patches and are redundant while those stay. The owner decided the same day that `7.0.11-site02-dbstatic-device-menu` is retired, because `8f182c0` guards the same pointer earlier and a run of the reproduction on a build with the carry patches ends without a crash, and that `7.0.11-site01-dbyacc-eof` stays: the run of its reproduction on a build with `a25ba58` and without site01 prints garbage bytes after ` at or before` from the freed scanner buffer, which the early return of site01 avoids. `site03` and `site04` stay too. | 2026-12-21 |
| D73 | The owner expects a problem at the next Base release from the upstream commit `473509a` (fix of `-rpath` when `FINAL_LOCATION` is used with `LINKER_USE_RPATH=YES`), which M43 does not adopt on 2026-12-21 because this environment builds with `LINKER_USE_RPATH=ORIGIN` and the commit changes only the `YES` branch. The commit edits `configure/os/CONFIG.Common.linuxCommon`, which runs `$(MAKERPATH)`, the tool that `7.0.11-site04-makerpath-perl` replaces through `configure/CONFIG_BASE`; the two change no common file; on `R7.0.11` it applies over site04 by a dry-run, and no build of the combination was run. At the Base bump that brings the commit, site04 is therefore re-examined against that file (re-based or retired) and `make check.deps` is run on a real tree, as the Bump obligation of `docs/procedures/upstream-fix-carry-procedure.md` and the clause on site04 in the skill `patch` require. | 2026-12-21 |
| D74 | The numbers of the site patches are not reused and not renumbered: a site patch that M43 or a later item retires leaves its number unused, a new site patch takes the next number above the highest one given so far (`7.0.11-site06` for EPICS base, since `site05` is the Darwin patch and `site02` is retired), and a site patch that stays keeps its number when the pin moves. The owner decides this on 2026-12-21 after M43 retired `7.0.11-site02-dbstatic-device-menu`; the rule is written in `docs/procedures/upstream-fix-carry-procedure.md`, and the copy of that procedure in the skill `patch` is changed by its owner on a message. The numbers of the carry patches stay the sequence in upstream merge order, and each pin starts its own sequence. | 2026-12-21 |
| D75 | M36 carries `340fecb`, the pvxs commit that M43 adopted, together with `70e3c0a` and `1db6f24`, as `patch/1.5.4-03-340fecb-pvalink-null-lset.p0.patch`, because a patch on 1.5.4 applies only after M36 moves the pin and the plan of M36 is still a draft. The completion criterion of M43 on the adopted patches therefore covers the Base patches, and the three pvxs patches are checked in M36. The number 03 departs from the upstream merge order, in which `340fecb` comes before `1db6f24`, because D71 fixed 01 and 02 first. | 2026-12-22 |
| D76 | measComp moves to `1f3d7ad`, the head of the branch `site` of the fork `jeonghanlee/measComp` on 2026-12-23, before the second session on the real TC32 (M35), and that session runs on it and not on `c5f4c30`. M44 returns to Not started for the move, and M35 depends on it. The reason is that `1f3d7ad` changes the writes of the thermocouple type and of the open detection at a connection, which the items 1 and 8 of the session observe, so those items might have to be run again on the real unit after the move if the session ran on `c5f4c30`. The session stays on a tree of the Base pin `tags/R7.0.10` (D69). D76 replaces the pin `c5f4c30` that D64 gives to the session of M35. | 2026-12-23 |
| D77 | snmp3 is added now at its release 0.2.0, and a later release such as 0.2.1 changes the pin, and removes the patch of the Base version check with its rules when that release accepts the pinned Base. M45 returns to Not started. The condition of D69, a release 0.2.x of `jeonghanlee/snmp3`, holds since 2026-12-18 (release 0.2.0). `snmp` stays beside it, as D69 states. | 2026-12-25 |
| D78 | measComp moves again when its fork has fixed `PollTimeMS`, which keeps its last value without an alarm while the unit is off (issue 19 of the fork, found in the session of M35). The move is the new item M46; M44 stays Complete, because its pin and its results are those of `1f3d7ad`. | 2026-12-25 |
| D79 | `make patch` applies every downstream patch through the apply tool of the skill `patch`, `scripts/apply_patch.bash`, held as an unchanged copy in `tools/`, as `make patch.revert` already does with the revert tool. This replaces the verdict of K21 of `docs/CLOSED_DOORS.md` (2026-11-16; the entry is removed by M47, and `59ad1c2` still holds it), which kept the direct `patch` calls because the tool could not classify two EPICS Base patches and one linStat patch on a second apply. The two Base patches were retired with the pin R7.0.10, and D80 removes the one of linStat. The tool of the skill is not changed for this. | 2026-12-27 |
| D80 | linStat moves from the tag `1.2.1` to the upstream commit `df0f547`, the head of `master`, which holds the five commits that this repository carries as patches. The five patches retire; the site patch of the RTC parse stays under the name of the new pin. The move also brings `8e6d08a`, which the carry decision of release 1.5.0 left for a later version. It is a row of its own after M47. The move itself is decided at stage 5 of the bump procedure. | 2026-12-27 |
| D81 | PCAS gets a site patch that makes it follow `asCheckClientIP` of libCom, as the IOC server does: with the switch set, the access rules see the peer address of the connection and not the host name that the client claims. The request comes from the session of `epics-gateway-env`, for a pair of CA gateways that lets every host read and only named IOC addresses write. The version and the date of a distribution that holds the patch are not decided. | 2026-12-28 |
| D82 | measComp and ULDAQ move together before the release, to the tags `4.4-1` of `jeonghanlee/measComp` and `1.2.2-3` of `jeonghanlee/uldaq-env`. The new library reports a thermocouple type write that a TC-32 refuses, and the new driver sends it again; each alone leaves the lost write in place. The pin of measComp is a tag from now on and not a commit. | 2026-12-29 |
| D83 | The macOS workflow `macOS installed IOC` runs on a schedule (Tuesday and Friday at 09:00 UTC on `master`) and by hand, and no push or pull request starts it (`a1a7264`), because GitHub often gave its job no hosted runner. A change that touches only macOS files therefore starts no build, which is intended. A release confirms macOS at the tested source by a manual run on the release branch or by the installation and `scripts/install-macos.bash verify` on a local Mac (`docs/procedures/release-procedure.md`, step 7h). D70 and the checks of closed items that describe a run of this workflow at a push stay as they were written. | 2026-12-29 |
| D84 | PCAS moves from `e075fd4` to the release `v4.13.4` before the release of this environment. The release makes the server robust against malformed client messages, and the upstream project recommends it for production systems. The site patch of D81 stays and is written again on the new source. | 2026-12-29 |
| D85 | measComp and ULDAQ move together once more before the release, to the tags `4.4-2` of `jeonghanlee/measComp` and `1.2.2-4` of `jeonghanlee/uldaq-env`. Both changes concern the E-TC. Neither pin moves alone, because the test `etc-calibration` of the fork then fails. | 2026-12-29 |
| D86 | The macOS criterion of M51 is met by a run on a local Mac in place of the GitHub workflow: the installation of `docs/src/procedures/install-macos.md`, `scripts/install-macos.bash verify` and the whole loader suite on a commit that holds the change. The run by hand on 2026-12-29 got no hosted runner, and the release procedure accepts a local Mac in the same way (step 7h, D83). | 2026-12-30 |
| D87 | snmp3 moves to its release `0.2.1` before the release of this environment, and the site patch of the Base version check goes, as D77 provides. The tag builds on EPICS Base 7.0.11 without it, and snmp3 is new in that release of this environment. | 2026-12-30 |
| D88 | opcua moves from the commit `1fe8fb6` to its release `v0.12.0` before the release of this environment, and is part of release 1.6.0. | 2026-12-30 |
| D89 | opcua stays at `v0.12.0` and gets a site patch for structure members that the server no longer has. The run M54 / T4 showed that a record of such a member keeps reading its earlier position and shows the value found there without an alarm. The rule of K23, that a fault confirmed by a run goes to the upstream project and not into a site patch, does not apply to this fault: it is reported and patched. The patch goes when a release of opcua holds the fix. Partly replaced by D90. | 2026-12-31 |
| D90 | M54 closes without the report of the missing structure member fault to the upstream project, which leaves the scope of that item. No report was written or sent, and no work item tracks it. The site patch of D89 stays until a release of opcua holds the fix. | 2026-12-31 |

### ID Migration

| Old ID | Current ID | Reason | Updated References |
| --- | --- | --- | --- |
| M6 | M2 | The row was moved to the second position so that both Python removals come first. | work table row, detail heading, detail links |
| M2 | M3 | Shifted by the move of M6. | work table row, detail heading, detail links |
| M3 | M4 | Shifted by the move of M6. | work table row, detail heading, detail links |
| M4 | M5 | Shifted by the move of M6. | work table row, detail heading, detail links |
| M5 | M6 | Shifted by the move of M6. | work table row, detail heading, detail links |

### Assignment History

| Work Identity | From Canonical | To Canonical | Target Commit | Authority Moved At |
| --- | --- | --- | --- | --- |
| 441e2e0 / M22 | docs/milestone-441e2e0.md, Backlog | docs/milestone-441e2e0.md, Milestone | this synchronization commit | this synchronization commit |
| 441e2e0 / M23 | docs/milestone-441e2e0.md, Backlog | docs/milestone-441e2e0.md, Milestone | this synchronization commit | this synchronization commit |
| 441e2e0 / M27 | docs/milestone-441e2e0.md, Backlog | docs/milestone-441e2e0.md, Milestone | this synchronization commit | this synchronization commit |

### Milestone Details

#### M1 - Port Python utilities to Perl

Origin: 441e2e0 / M1
Identity History: none
GitHub Issue: #140 (https://github.com/jeonghanlee/EPICS-env/issues/140)
Related issue: #25 (https://github.com/jeonghanlee/EPICS-env/issues/25), carried by M2. Both issues are worked together.
Status: Complete

##### Summary

Replace the Python scripts that this repository authors with Perl, so that its tools, its verification, and its installer need no Python runtime. The repository tracked seven Python files (1278 lines in all) and two Python helpers embedded in Bash tools. The Python environment that the build configuration requires stays until a later decision, because pyDevSup (M14) still needs it.

##### Scope

Replace `tools/tree-manifest.py`, `tools/verify_tree_manifest.py`, `tools/verify_test_trash.py`, `tools/linstat-carry/verify.py`, `tools/distribution-report.py`, `tools/verify_distribution_report.py` and `examples/commonIocsh/verify_caputlog.py`. Replace the JSON helper embedded in `tools/install-distribution.bash` (the site dependency audit) and the TCP port selection embedded in `examples/commonIocsh/tests/verify_caputlog.sh`. Keep the Bash entrypoints. Update callers, documentation, and the distribution skill instructions.

After a Perl tool matches its Python original, examine it for robustness defects. The owner decides which findings are fixed, tool by tool, in steps of their own.

Out of scope: `makeRPath.py` of EPICS Base (M2), pyDevSup (M14), the Python environment requirements that stay (the `python` and `python3` check of `tools/install-distribution.bash`, the `python3` check in `configure/CONFIG_MODS`, `PYTHON = python3` in `configure/RULES_BASE`, and `python3-pip` in `.github/workflows/rocky8.yml`), and the build requirements of upstream modules.

##### Completion Criteria

- The oldest supported Perl interpreter (5.26.3 on Rocky Linux 8.10) and the modules the tools load are confirmed on both test machines.
- Each Perl tool keeps the arguments, exit status, output contract, and recorded data format of its Python original, and existing manifest records stay readable.
- A real run of each Perl tool and of its Python original on the same fixtures gives the same observable results, and the failure-path coverage and the real IOC verification are retained.
- The site-enabled and site-disabled installer paths pass, including accepted source findings and rejected dependency failures.
- No Python invocation remains in the scoped tools, the two embedded helpers, and their callers, except the environment requirements listed above, and the documentation and prerequisites say so.
- Each robustness finding that the owner accepts is fixed, with a check that fails on the unfixed code.

##### Dependencies And Decisions

D2, D5, D6, D7 and D12 apply. M1 and M2 are the first two rows and do not wait for each other.

The distribution skill instructions outside this repository are updated: the `epics-env-pipeline` skill of the dev-env repository named the removed tools (`tools/tree-manifest.py`, `tools/distribution-report.py`, `python3 <report_tool>` and `python3 <manifest_tool>` calls, and the Python 3.7 note for `verify_caputlog.py`) in `SKILL.md`, `references/distribution.md` and `references/distribution-troubleshooting.md`, and since the dev-env commit f821412 (pushed 2026-11-13) it names the Perl tools, runs them with `perl`, and states that the caPutLog verifier needs `ioc-runner`, `procServ` and a user systemd session; the requirement of the installer for Python 3 stays. The owner of the dev-env repository ran the old and the new tools on the same installed tree before the change: the manifests and the debug reports are byte-identical. `verify_caputlog.pl` was not run end to end there; M1 / T5 covers it.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-11, revision with steps 7 and 8 and T7 accepted by the owner in chat; 2026-11-13, revision with steps 9 to 11 accepted by the owner in chat
Implementation Authorization: 2026-11-11, authorized by the owner in chat for the revised plan; 2026-11-13, authorized by the owner in chat for steps 9 to 11
Superseded Plan Artifacts: the plan of steps 1 to 6, accepted and authorized on 2026-11-11, before steps 7 and 8 and T7 were added; the plan of steps 1 to 8 before steps 9 to 11 were added

1. Measure the Perl version and the installed modules on both test machines with the probe of the `perl-coding` skill, and record the oldest interpreter.
2. Run each of the seven Python tools on real fixtures and keep its arguments, exit status, stdout, stderr, and written files as the reference.
3. Write each Perl replacement next to its original under the same base name with the suffix `.pl`, following the `perl-coding` rules, and replace the two embedded helpers.
4. Compare each Perl tool with the reference of step 2, then update the callers, the documentation, and the distribution skill instructions.
5. Remove each Python file with `git rm` only after its Perl replacement passes T2.
6. Run T3 to T6 and the unfiltered search for Python invocations.
7. For each Perl tool that matches its original, record robustness findings with their evidence and obtain the owner's decision on each finding before changing anything. Findings so far: (a) the tests of `tools/test-trash.bash` do not cover a failure of the bucket creation after the trash directory exists, and do not tell apart the refusal of `..` by name from its refusal by the nested-trash rule; (b) the Python verifier of the linStat carries reads its probe source through `Path(__file__)`, which is relative on Python before 3.9 and breaks after the working directory changes, and the manifest verifier and the linStat verifier need Python 3.7 and 3.9, which Rocky Linux 8.10 does not ship by default; (c) the Python manifest test did not detect a changed mode format, sort order, string escaping or size, which the Perl test detects; (d) the caPutLog verifiers needed a built example IOC, which the installed `iocsh.bash` replaces, a decision of the owner that is applied; (e) the caPutLog verifiers choose a free port and release it before the IOC uses it, so another process can take it in between and the IOC fails to start; (f) no test rejects a manifest mode with more or fewer octal digits than `distribution-report` accepts; (g) the linStat verifier does not check the C++ sanitizer runtime it needs before compiling, so a machine without it ends with a linker error.
8. For each accepted finding, add a check, show by a scratch mutation that it fails on the unfixed code for the intended reason, then fix the code and run the check again.
9. For T4, on the Debian 13 test machine, install a fresh clone of this repository at the current commit with `tools/install-distribution.bash` and the site checkout (the owner chose one real installation with the site modules, and the refusal cases through the audit helper), keep the existing checkout and tree untouched, and record the audit output, the phase times and the hashes; the Rocky Linux 8.10 machine follows after the Debian result.
10. Run the audit helper and the Python original (from `27c0725^`) on one-change variations of the real strict report and compare exit status and messages; run `--plan` with and without the site checkout.
11. Record the result as T4 and its unresolved coverage in this detail and in the text of #140; each commit and push waits for its own trigger.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Baseline | the `perl-coding` probe of the interpreter and the modules | Debian 13 and Rocky Linux 8.10 test machines | the oldest interpreter is 5.26.3 and every module the tools load is present |
| T2 | Comparison | each Perl tool and its Python original on the same real fixtures | Debian 13 and Rocky Linux 8.10 test machines | stdout, exit status, and written files are identical |
| T3 | Compatibility | an existing manifest record read by the Perl `tree-manifest` and a Perl record read by the Python original | Debian 13 and Rocky Linux 8.10 test machines | the records round trip without change |
| T4 | Installer | `tools/install-distribution.bash` with the site modules enabled and disabled, with an accepted source finding and a rejected dependency failure | Debian 13 and Rocky Linux 8.10 test machines | exit status and messages match the Python helper |
| T5 | IOC | `examples/commonIocsh/verify_caputlog.py` replacement with real EPICS processes | Debian 13 and Rocky Linux 8.10 test machines | the same checks pass as with the original |
| T6 | Absence | a search without extension filters of the scoped files for Python invocations, and T2, T3 and T5 with `python` removed from `PATH` | Debian 13 and Rocky Linux 8.10 test machines | no Python invocation remains outside the listed requirements, and the three checks pass |
| T7 | Robustness | the check of each accepted finding, first on the unfixed code through a scratch mutation and then on the fixed code | Debian 13 and Rocky Linux 8.10 test machines | the check fails on the unfixed code and passes after the fix |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-12 07:05 to 16:51 UTC | Debian 13 and Rocky Linux 8.10 test machines | Passed | The `perl-coding` probe of the 21 modules that the shipped tools load found all of them on both machines; a first probe of a wider list found only `Time::Piece` absent on Rocky Linux 8.10, which no tool uses. The oldest interpreter is Perl 5.26.3. The Python of Rocky Linux 8.10 is 3.6.8. |
| T2 | 2026-11-12 07:47 to 08:28 UTC | local Debian 13 with Python 3.13.5, and both test machines | Passed, with the limits named in Evidence | `tree-manifest`: stdout and exit status equal to the Python original in 11 cases on all three hosts, byte for byte including invalid UTF-8 names. `distribution-report`: 204 cases equal on real manifests, a real debug scan, and 14 evidence sets locally (the first 188 held no invalid mode; the 3 invalid-mode cases that T7 added found a defect, now fixed), and 27 cases equal on each machine. The linStat `verify` report equals the original in all 72 commands once ASLR addresses, build identifiers and live network counters are masked, and the Perl verifier passes on both machines (its report holds 73 commands after T7; the added probe of the C++ sanitizer runtime is left out of the comparison). The caPutLog summary equals the original byte for byte with a built example IOC. The two Perl test suites pass on both machines (49 and 73 tests). Scratch mutations of the code under test: the Python and Perl tests catch the same mutants for `test-trash` (7 of 9), the caPutLog fragment (4 of 4) and `distribution-report` (6 of 7), and the Perl manifest test catches 12 of 12 where the Python test catches 6 of 10. For linStat the changes were made to the expected values of the verifier itself (7 changes), and the Python and Perl verifiers fail at the same command in all 7. Limits: the Python original of the linStat verifier, the distribution verifier and the caPutLog verifier ran only locally, because Rocky Linux 8.10 ships Python 3.6.8 and the distribution evidence is bound to the local tree; `verify_distribution_report.pl` (88 tests after T7) ran only locally. |
| T3 | 2026-11-12 08:01 UTC | local Debian 13 | Passed | The Perl manifest of a real 722828-byte installed tree equals the Python manifest byte for byte, and both `distribution-report` implementations report no difference between the recorded Python manifest and the Perl manifest. |
| T4 | 2026-11-13 | Debian 13 (Perl 5.40.1) and Rocky Linux 8.10 (Perl 5.26.3) test machines | Passed, with the limits named in Evidence | On each machine a fresh clone of this repository at commit 71e3a61efcf8 ran `tools/install-distribution.bash` with the vendor checkouts and the site checkout (site modules unidrv and siteApps) to the end, `INSTALLED` and `INSTALL-END rc=0`, in about 20 minutes (the whole `make build` of EPICS-env 12 and 11 minutes); the installer is sha256 e96b9826028fbdef and the helper `tools/site-dependency-audit.pl` 2b804c11ca003c00. The `check.module-deps` step of the site checkout ran for real and passed with status 0 and no findings, so the helper was not called by the real runs; the 3 installed ELF files of the site modules resolve in the loader without `not found` and `make exist.modules` lists the site modules. `--plan` prints 22 steps with the site checkout and 15 without it, none of them a site step. The helper and the Python original (extracted from `27c0725^`) were run on 22 one-change variations of the real strict report (4 accepted, 18 refused, `work/makerpath/t4/variations.py`), the expected status of each written before the run: all 22 give the expected exit status, equal for both, and 16 give equal output. The other 6 differ only in the text after `SITE-DEPENDENCY-STOP:`, where the original prints the text of its Python exception (a missing key name, the type error for a number, the error for a report that is a list, the JSON parser text for truncated or empty input) and the helper prints a sentence (decision D12). Limits: the real runs did not exercise the helper; a site-disabled installation was not run, only its `--plan`; a refusal was not triggered through the installer itself; on Rocky Linux the original ran under Python 3.12 because the system Python 3.6.8 lacks `subprocess.run(capture_output=...)` of the comparison script. Three earlier attempts on Debian 13 stopped before the audit for reasons of the preparation (checkouts copied with sources that `make init` refuses, then a site checkout whose module sources had been cleaned and cannot be cloned on the machine), not of the installer. |
| T5 | 2026-11-12 08:28 to 19:00 UTC | local Debian 13 (ioc-runner 1.4.1), a new Debian 13 machine (ioc-runner 1.4.2, EPICS-env 1.5.0), and, before the ioc-runner change, both test machines | Passed, with the limit named in Evidence | `verify_caputlog.pl` passes all six cases and `verify_caputlog.sh` passes its three checks, locally and on the new Debian 13 machine, with each IOC started and stopped by `ioc-runner --local` through the installed `iocsh.bash` and no IOC built. The cases and received-message counts equal those of the Python original run against a built example IOC. Limit: Rocky Linux 8.10 has no `ioc-runner` and no `procServ`, so the ioc-runner version did not run there; the direct-launch version passed on both machines before D7. |
| T6 | 2026-11-12 08:29 and 19:00 UTC | local Debian 13 | Passed | No tracked `.py` file remains. A search of the scoped files without extension filters finds `python` only in the kept environment checks of `tools/install-distribution.bash` and in compatibility notes of comments. Ten checks ran with a `python` that records every call and fails, again after the ioc-runner change; all exited 0 and the call log holds no entry. The run was not repeated on the machines. |
| T7 | 2026-11-12, up to 19:00 UTC | local Debian 13, a new Debian 13 machine, and Rocky Linux 8.10 (before D7) | Passed, with the limits named in Evidence | (a) `verify_test_trash.pl` gained a case for an unwritable trash and a case that refuses `.` and `..` by name with the trash outside the source (85 tests); two scratch mutations are caught. (e) A held-port test makes the first IOC start fail and checks the restart on a new port, the kept log of the failed start, and, after the ioc-runner change, that no IOC configuration or unit is left (12 tests); the unmutated baseline passed first, and 4 Perl and 4 shell scratch mutations each fail for the intended reason. (f) `verify_distribution_report.pl` rejects 7 invalid mode forms and accepts `0o0` and `0o7777` (88 tests); the new check found that `distribution-report.pl` accepted invalid modes through a list-context defect, which is fixed, and 2 scratch mutations are caught. (g) `check_sanitizer_runtime` stops `linstat-carry/verify.pl` with a named prerequisite before compiling (6 tests in `verify_prerequisites.pl`); 3 scratch mutations are caught. Limits: the ioc-runner version of (e) ran locally and on the new Debian 13 machine only; the checks of (a) and (g) also passed on both Debian 13 and Rocky Linux 8.10 machines before D7; the check of (f) ran only locally. |

##### Closure Evidence

Observed 2026-11-14 at 01:50 UTC: every change of this detail is on `origin/master` (the last one is commit c538a3c, and the local HEAD equals `origin/master`, with no differing path); issue #140 is CLOSED as completed (closed 2026-11-14 at 01:49 UTC), its body has every criterion checked, and the distribution skill instructions of the dev-env repository name the Perl tools (dev-env commit f821412). Recheck with `gh issue view 140 -R jeonghanlee/EPICS-env --json state,closedAt`.

#### M2 - Replace makeRPath.py in EPICS Base with Perl

Origin: 441e2e0 / M6
Identity History: M6 -> M2
GitHub Issue: #25 (https://github.com/jeonghanlee/EPICS-env/issues/25)
Related issue: #140 (https://github.com/jeonghanlee/EPICS-env/issues/140), carried by M1. Both issues are worked together.
Status: Complete

GitHub state observed: CLOSED as completed on 2026-11-14 at 01:49 UTC. Recheck with `gh issue view 25 -R jeonghanlee/EPICS-env --json state,closedAt`.

##### Summary

The only Python script of EPICS Base is `src/tools/makeRPath.py`. `configure/CONFIG_BASE` runs it as `MAKERPATH = $(PYTHON) $(TOOLS)/makeRPath.py`, and `PYTHON = python` in `configure/CONFIG_COMMON` is the only other Python reference in `configure` and `src/tools`. On 2026-11-12 UTC, `src/tools/makeRPath.py`, `src/tools/Makefile` and `configure/CONFIG_BASE` are identical in `R7.0.10` and `R7.0.11`. `docs/design/makeRPath-perl-port` holds the issue text and the test plan; the Perl port is carried by `patch/7.0.10-site04-makerpath-perl.p0.patch` and its tests are in `tools/makerpath`.

##### Scope

Create an independent `makeRPath.pl` carried by this repository, starting from the port in `docs/design/makeRPath-perl-port`, and a Base patch for the pin `R7.0.10` that points `MAKERPATH` at it, so that Base is built without Python. The Base move (M7) renames the patch for `R7.0.11`. The first plan step settles where the file lives and how the patch reaches it.

Out of scope: the upstream submission, the `EPICS::Path` primitives, the Python requirements of the build configuration that pyDevSup (M14) still needs, and the Base move itself (M7).

##### Completion Criteria

- `makeRPath.pl` gives the same stdout and exit status as `makeRPath.py` for the cases of `docs/design/makeRPath-perl-port/test-plan-makeRPath.md`.
- Base builds from the pin `R7.0.10` with the patch and without running Python, and the installed libraries carry the same rpath and runpath as a build with `makeRPath.py`.
- The patch applies and reverts on a fresh clone.

##### Dependencies And Decisions

D2, D5, D8, D9 and D10 apply. M1 and M2 are the first two rows and do not wait for each other. The patch is named for `R7.0.10` and M7 renames it.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-13, revisions with steps 6 to 8 and T4, and with steps 9 to 11 and T5, accepted by the owner in chat
Implementation Authorization: 2026-11-13, authorized by the owner in chat for the revisions with steps 6 to 8 and with steps 9 to 11
Superseded Plan Artifacts: the plan of steps 1 to 5, accepted and authorized on 2026-11-11, before steps 6 to 8 and T4 were added

1. Read `docs/design/makeRPath-perl-port` (the issue text lists the regressions of the earlier port, and the test plan lists the cases) and carry the corrected port forward.
2. Settle where `makeRPath.pl` lives in this repository and how the Base patch points `MAKERPATH` at it.
3. Write `makeRPath.pl` following the `perl-coding` rules, and write the Base patch for `R7.0.10` following the patch naming rules.
4. Run the comparison driver, then build Base and compare the installed rpath and runpath values.
5. Run the patch round trip on a fresh clone.
6. Write the input and output test `tools/makerpath/scenario_makeRPath.pl`: the scenarios of the build (the expected text derived by hand from the rules of the Base build and from the example in the comment of `makeRPath.py`) and the optional check of an installed tree built with `makeRPath.py`; run it under every Perl on both machines.
7. Prove each check of that test, and of the comparison and link tests, by a scratch mutation whose intended failing checks are written before the series is run, with the unchanged script run first.
8. Update the test plan, the program list, and this detail; each commit and push waits for its own trigger.
9. On the Rocky Linux 8.10 test machine, in the install location that the flow uses, build base and the modules sequencer, sscan, calc, asyn, autosave, and busy from one commit of this repository into two trees that differ only in the release directory: variant A with `makeRPath.py` (the patch `7.0.10-site04-makerpath-perl.p0.patch` left out of a scratch clone) and variant B with the patch and a failing `python` first on `PATH`. Run the flow as it is (`make init`, `patch`, `conf`, `build.<module>`, `install`, `symlinks`) and replace the installed `makeRPath` of each tree after base is installed by a stub that records the working directory, the argument count, and the arguments of every call and runs the original. Measure the time of the first variant and report before the second if it is long.
10. Compare the dynamic sections of every installed ELF file of the two trees, the recorded calls of the two builds, the replay of the calls through both scripts, the resolution of each installed file of variant B by the loader without `LD_LIBRARY_PATH`, and the assignment of each distinct call to a class of the input and output test; repeat on the Debian 13 machine after the first result.
11. Record the result as T5 and its unresolved coverage in this detail and in the text of #25; each commit and push waits for its own trigger.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Comparison | `tools/makerpath/compare_makeRPath.pl` with the real `makeRPath.py` of the pin and `makeRPath.pl`, and `tools/makerpath/link_makeRPath.pl` with real libraries, under Perl 5.10.1 and the Perl of each machine | Debian 13 and Rocky Linux 8.10 test machines | stdout and exit status are identical for every chosen and generated command line, every printed entry reaches its dependency, and the loader resolves the linked program in place and after a copy |
| T2 | Build | a clean Base build with the patch and a failing `python` first on `PATH`, then `readelf` on the installed files against a build with `makeRPath.py`; and the `makeRPath` calls of a real build replayed through both scripts | Debian 13 and Rocky Linux 8.10 test machines | the build succeeds, no Python call is recorded, and the rpath and runpath values are identical |
| T3 | Patch round trip | the patch apply and revert legs on a fresh clone | Debian 13 and Rocky Linux 8.10 test machines | both legs exit 0 and the tree returns to its original state |
| T4 | Input and output | `tools/makerpath/scenario_makeRPath.pl`: the scenarios of the build with expected text derived from the rules, and the optional check of the `RUNPATH` of every ELF file of an installed tree built with `makeRPath.py` | Debian 13 and Rocky Linux 8.10 test machines, under Perl 5.10.1, 5.26 and 5.40 | every scenario prints its expected text with the expected message, and each recorded `RUNPATH` is printed again |
| T5 | Build of modules | one commit of this repository built twice by the flow in the install location of the machine (releases `1.5.0-makerpath-py` and `1.5.0-makerpath-pl`): the dynamic sections of all installed ELF files, the recorded calls of `makeRPath` replayed through both scripts, the resolution by the loader without `LD_LIBRARY_PATH`, and the class of each distinct call | Rocky Linux 8.10 test machine, then the Debian 13 test machine | the file lists and dynamic sections are equal apart from `makeRPath.py` against `makeRPath.pl`, every call is answered alike, no file is unresolved, and every distinct call belongs to a class of the input and output test or is listed |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-12 | local Debian 13 (Perl 5.40.1 and 5.10.1, Python 3.13.5) and the Rocky Linux 8.10 test machine (Perl 5.26.3, Python 3.9.25) | Passed, with the limits named in Evidence | `compare_makeRPath.pl`: 118 chosen and 3000 generated command lines (seeds 1, 777, 5, 31337, 20261112) give the same exit status and stdout bytes as `makeRPath.py` under Perl 5.40.1 and 5.10.1, each with and without `-CSD`, apart from the differences recorded in `patch/README.md` (600 more generated lines carry names that start with `..`); on the Rocky machine the same set passes under Perl 5.26.3 (seed 20261112). The comparison also checks that every entry reaches its dependency, that a write error exits non-zero, that the build log shows the error with the command line or the warning with its consequence when the script is called by the `make` statements of the build, and that a temporary directory that cannot take 1 MB stops the run before any result is judged. Of 31 scratch mutations of `makeRPath.pl`, 30 fail the checks intended for them, written before the series was run (comparison, or `link_makeRPath.pl` with 38 checks over 6 layouts, linking and loading real libraries in place, by build name, and after the whole tree is moved), and 1 changes no output because the code cannot run. For two mutations the intended checks were first predicted wrongly and were corrected after the failing checks were examined, one needed Perl 5.10.1 in the series, and one (a dropped empty part of the root list) failed only generated command lines until the chosen cases `empty-root-*` were added. Limits: the comparison does not cover a help flag bundled with other letters (Python 3.13 and 3.6 differ), a directory name that starts with `..` for the entry check, and the text of usage errors; `link_makeRPath.pl` ran on the Rocky machine under Perl 5.26.3 (38 checks) and locally under Perl 5.40.1 and 5.10.1 (64 checks). |
| T2 | 2026-11-12 | local Debian 13 and the Rocky Linux 8.10 test machine | Passed | Base R7.0.10 with all `patch/7.0.10-*` patches built into the same install path twice. Python build and Perl build both finished; the Perl build recorded no `python` or `python3` call; the dynamic sections of the 24 installed ELF files (Debian 13) and 40 (Rocky Linux 8.10) are equal; the file lists differ only by `makeRPath.py` against `makeRPath.pl`. With a failing `python`, the build with `makeRPath.py` stops. The 139 `makeRPath` calls of a Base build (19 distinct) give identical stdout under Perl 5.40.1 and 5.10.1, the same warnings about the final directory, and no error or symbolic link warning. The build logs of Python and Perl builds hold the same number of warnings about the final directory: 116 on Debian 13 and 221 on Rocky Linux 8.10. The installed Python-built tree of 1.5.0 holds 171 ELF files with 359 relative and 6 absolute run paths; all relative entries reach existing directories inside the tree and the loader resolves every needed library without `LD_LIBRARY_PATH`. The build of modules was not repeated. |
| T3 | 2026-11-12 and 2026-11-13 | local Debian 13 and the Rocky Linux 8.10 test machine | Passed | All 22 `patch/7.0.10-*` patches apply in name order to a fresh Base source, and `tools/revert_patch.bash` reverts them in reverse order: on Debian 13 the clone is clean and `makeRPath.pl` is gone; on the Rocky machine `diff -r` finds the tree identical to the original. |
| T4 | 2026-11-13 | local Debian 13 (Perl 5.40.1 and 5.10.1), and the Debian 13 and Rocky Linux 8.10 test machines (Perl 5.40.1 and 5.26.3, Python 3.13.5 and 3.6.8) with the built tree of each | Passed, with the limits named in Evidence | The 14 scenarios (S1 to S13 and S10b) print the text derived by hand from the rules of the Base build and from the example in the comment of `makeRPath.py`, with the expected message: 113 checks locally under both Perls, 57 on each machine. The expected texts were written before the first run and all agreed; the original differs only on the directory named `..data`, which is the intended difference. The installed-tree group reproduces the recorded `RUNPATH` of every ELF file that has one: 167 files of the local tree and 198 files of the tree of each machine (4 vendor files have none). 12 scratch mutations of the script fail the checks intended for them, written before the series with the unchanged script run first and the run bound to the hash of the mutated file; for 4 of them (the one on `relpath`, the one on absolute directories, the one on the first root, and the one on the join) the prediction was wrong or incomplete, the failing checks were examined and the mutations were run again after the correction. Limits: the directory lists that a build of modules computes are not covered; the installed-tree group reads the text that `makeRPath.py` recorded and inverts the formula between a relative entry and its directory, so it does not show that the recorded text is right; the group is optional and runs only where a built tree exists. |
| T5 | 2026-11-13 | Rocky Linux 8.10 test machine (Perl 5.26.3, Python 3.6.8) and Debian 13 test machine (Perl 5.40.1, Python 3.13.5) | Passed, with the limits named in Evidence | One clone of this repository at commit 07b62438efc4 was built twice on each machine by the flow (`make init`, `patch`, `conf`, `build`) for Base R7.0.10 with sequencer, sscan, calc, asyn, autosave and busy, in the install location of the machine, as releases `1.5.0-makerpath-py` (patch `7.0.10-site04-makerpath-perl` left out) and `1.5.0-makerpath-pl` (patch applied, failing `python` and `python3` first on `PATH`). On both machines the dynamic-section dumps of the two trees are byte-identical (1001 lines on Rocky Linux, 898 on Debian), the file lists (1441 entries each) differ only by `makeRPath.py` against `makeRPath.pl`, the Perl build made 0 calls of `python` or `python3`, the recorded module calls of both builds are the same 50 distinct calls, and `replay_makeRPath.pl` reports every recorded call identical (107 recorded calls of each variant on Debian, 0 mismatches). Every distinct call belongs to a class of the input and output test: installed shared library 21, installed program 21, test product 8 as the final directory; Base library directory 48, own directory 42, sibling module library directory 22 as dependency; none of no class. Limits: the loader check is not clean, because `libCap5.so` (Perl binding of Base) lists `libca.so` and `libCom.so` as not found in both variants on both machines, equal in the Python-built and the Perl-built tree and so a property of Base and not of the script; the completion criterion that no file is unresolved is therefore not met literally, and the equality of the unresolved lists is what the result rests on; no vendor library, no system directory and no directory outside the root appeared among the dependencies of the subset, so those classes were not exercised by a build; the whole `make build`, other operating systems, static builds and cross toolchains were not run. The sources (about 1.5 GB) and the trees (about 0.5 GB) of both variants stay on both machines until the owner decides (OD4). |

##### Closure Evidence

Observed 2026-11-14 at 01:50 UTC: every change of this detail is on `origin/master` (the patch `7.0.10-site04-makerpath-perl.p0.patch` with its unit test, the tests in `tools/makerpath`, and the results; the last commit is c538a3c, and the local HEAD equals `origin/master`, with no differing path); issue #25 is CLOSED as completed (closed 2026-11-14 at 01:49 UTC) with every criterion of its body checked. The coverage that the module build did not reach (vendor libraries, system directories and directories outside the root, the whole `make build`, other operating systems, static builds and cross toolchains) is listed in T5 and in the test plan.

#### M3 - Minimal-example record counting

Origin: 441e2e0 / M2
Identity History: M2 -> M3
GitHub Issue: #136 (https://github.com/jeonghanlee/EPICS-env/issues/136)
Status: Complete

##### Summary

A guest without `/sys/class/hwmon` adds linStat error lines to the count

##### Scope

Make the line `records listed` of `examples/iocsh/tests/verify_minimal_example.bash` count the records of the IOC only. The verifier counts every line of the normalized IOC log that begins with `EPICSENV:`, and linStat diagnostic lines can share that prefix; the README of the suite expects five more on a machine without hwmon devices. Change the verifier, the README line and the sentence of the loader verification procedure that refers to it.

Out of scope: implementation beyond this retained item, the linStat fragment, the wrapper, the other verifiers, and changes to published release tags.

##### Completion Criteria

- The minimal-example count includes records only, including on a machine without hwmon devices: it equals the number of names that `dbl` lists, with and without them.
- The linStat diagnostic lines stay in the log and under `suspicious lines`, and every other check of the verifier behaves as before.
- The README and the procedure page no longer promise a larger count on a machine without hwmon devices.

##### Dependencies And Decisions

D2 and D13 apply.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-14, accepted by the owner in chat with the recommended decisions
Implementation Authorization: 2026-11-14, authorized by the owner in chat
Superseded Plan Artifacts: none

1. Run the unchanged verifier on the local Debian 13 machine (hwmon devices present) and on one test machine (the directory `/sys/class/hwmon` holds no entry), keep output and log, read the shape of the diagnostic lines, and stop and report if the count is not wrong on the second machine.
2. Check in the IOC of the verifier that the redirection `dbl > <file>` writes exactly the record inventory.
3. Change the verifier to count that file (D13), and change the README line and the procedure sentence.
4. Run the changed verifier on both machines and compare with step 1 after masking times, process ids and live values.
5. Run a scratch copy of the changed verifier without the redirection and require that the check on the machine without hwmon devices detects it.
6. Record the results here and in the text of #136; each commit and push waits for its own trigger.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Before, with devices | the unchanged verifier, real IOC and clients | local Debian 13 | `records listed` equals the number of names in the `dbl` output |
| T2 | Before, without devices | the unchanged verifier | one test machine | the observed count and the shape of the diagnostic lines; the count differs from the `dbl` names when the issue is real |
| T3 | After, without devices | the changed verifier | the same test machine | `records listed` equals the `dbl` names; the diagnostic lines remain in the log and under `suspicious lines` |
| T4 | After, with devices | the changed verifier | local Debian 13 | the number of T1 |
| T5 | Nothing else moved | output of the changed verifier against the unchanged one, times, process ids and live values masked | both machines | only the line `records listed` differs, and only without devices |
| T6 | Check can fail | a scratch copy of the changed verifier without the redirection | the test machine | the count is wrong again and T3 detects it |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-14 | local Debian 13 (hwmon devices present, 9 entries) | Passed | The unchanged verifier (sha256 8d5387b004e8fe66) with the real IOC and clients prints `records listed: 322`; the normalized log holds 322 `EPICSENV:` lines, all of them names without a space, and `suspicious lines` is `none`. |
| T2 | 2026-11-14 | local Debian 13 in a private mount namespace without `/sys/class/hwmon` (`work/makerpath/m3-nohwmon.bash`) | Passed (the issue is reproduced) | The unchanged verifier prints `records listed: 327`: 322 names and 5 lines with a space (`EPICSENV:T_MAX ERROR operator() : Not param temp_max` and four like it for `T_LOC_MAX`, `FAN_CNT`, `FAN_NRUN`, `FAN_NFAIL`), and `suspicious lines` lists those 5 and one `Tbl hwmon:localhost ERROR first : filesystem error ... [/sys/class/hwmon]` line. The test machines and a freshly created Debian 13 guest all have the directory with 0 entries and give 322, so the namespace stands in for a machine where the directory does not exist; only the filesystem view changes, the IOC and the clients are the real ones. |
| T3 | 2026-11-14 | local Debian 13 in the mount namespace; Debian 13 test machine in the namespace and with the empty directory | Passed | The changed verifier (sha256 0808c329fb452744) prints `records listed: 322` in each case; the file written by `dbl` holds 322 lines and none with a space; the `suspicious lines` section (6 error lines) is identical to that of the unchanged verifier and the log still holds them. |
| T4 | 2026-11-14 | local Debian 13 (hwmon devices present) | Passed | The changed verifier prints `records listed: 322` and the file written by `dbl` holds 322 lines. |
| T5 | 2026-11-14 | local Debian 13 with and without the namespace | Passed, with the limit named in Evidence | Times, process ids and live values masked, the full output of the changed verifier differs from that of the unchanged one in 3 lines in each environment: the trash timestamp, the echo of the added `dbl > <file>` command on the IOC console, and the masked values; the line `records listed` changes from 327 to 322 without the directory and stays 322 with it, and the `suspicious lines` section is identical. Limit: on the Debian 13 test machine only the changed verifier ran, so the comparison with the unchanged one was made locally. |
| T6 | 2026-11-14 | local Debian 13 in the mount namespace | Passed | A scratch copy of the changed verifier without the redirection (sha256 e26e20398ccbd8c2) prints `records listed:` with no number and a `No such file` error, so the expected `322` of T3 is not met. The verifier itself does not assert the count; the reference is the README line. |

##### Closure Evidence

Observed 2026-11-14 at 05:03 UTC: every change of this detail is on `origin/master` (the verifier, the README line and the procedure sentence in commit 18c4645, the results in commit a0472df; the local HEAD equals `origin/master`, with no differing path); issue #136 is CLOSED as completed (closed 2026-11-14 at 05:03 UTC) with every criterion of its body checked. The environment without `/sys/class/hwmon` was a private mount namespace, as T2 records. Recheck with `gh issue view 136 -R jeonghanlee/EPICS-env --json state,closedAt`.

#### M4 - opcua-server-sim as the OPC UA example default

Origin: 441e2e0 / M3
Identity History: M3 -> M4
GitHub Issue: #99 (https://github.com/jeonghanlee/EPICS-env/issues/99)
Status: Complete

GitHub state observed: CLOSED (reason completed) at 2026-11-23T01:59:48Z; its body was rewritten before with D36 and the removal of the container requirement, and at the close all six criteria were checked with a result each, and a closing comment names the commits. Recheck with `gh issue view 99 -R jeonghanlee/EPICS-env --json state,url`.

##### Summary

The OPC UA loader example runs against an open-source server so that the documented example needs no proprietary server file and no container tool. The owner decided on 2026-11-14 that the server is `opcua-server-sim` (https://github.com/jeonghanlee/opcua-server-sim, Apache-2.0, a C server on open62541 with the model `s7-1500-composite` and an IOC startup and databases of its own), built from source; the client is the installed distribution, the IOC with the `opcua` device support module. The example today has a startup file for the Unified Automation demo server and one for the Eclipse Milo demo server, and its verification starts the Milo container. The planning detail is `work/plan-opcua-sim-default.md` of the working copy; the decisions that matter are in D14.

##### Scope

Change the existing directory `examples/iocsh/opcua-IOC-demo` in place, keeping its name, so that it holds the example for `opcua-server-sim`: a preparation script that places the server and `open62541-env` at recorded revisions with `examples/iocsh/checkout_application.bash` and builds them, the README, the test in `examples/iocsh/tests/verify_fixture_opcua.bash`, the book page and the expected output of the suite; the IOC runs the startup file and the database of the simulator unchanged (D36). Remove the Milo variant (`st-milo.cmd`, the container steps, the README section) and the Unified Automation startup file and its no-server checks. Observe IOC restart without a server restart, and server stop and start, and document the observed behavior. Remove the requirement of a container tool (`docker` or `podman`, the Milo image, access to `docker.io`) from the guard of `tools/module-check/guest-suite.bash` and from the documents that state it (D36).

Out of scope: the container image of the simulator (the move to it is a later change), the idea of one binary in an application image, an imitation of Unified Automation nodes, an implicit upgrade of the `opcua` or open62541 modules, Alarms and Conditions events and method calls (the module does not use them), and the original Unified Automation startup data (M16).

##### Completion Criteria

- The documented default example prepares, builds the server and connects without a proprietary server file or a container tool on Debian 13 and Rocky Linux 8.10.
- Server identity, device support, subscription updates, values, timestamps, alarms and bounded reads are checked through the real installed module and IOC.
- IOC restart and server restart have observed results, and a limitation that remains is accepted and documented.
- Startup path, preparation, documentation and the shipped suite agree, and no unexecuted check of another server is presented as a result of this one.
- No container tool is required by the suite, its guard or its documents.

##### Dependencies And Decisions

D2, D14 and D36 apply. D15 deferred the row until the development of the simulator was finished; D36 (2026-11-21) records that it is finished and returns the row to Not started, and the row then ran under the accepted plan. G1 is Complete (the `open62541-env` changes are committed on the branch `1.5`, observed 2026-11-22T06:22Z), so the recorded pair of revisions names a reproducible build.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-21, accepted by the owner after three third-person and two second-person passes on `work/plan-opcua-sim-default.md`
Implementation Authorization: 2026-11-21, authorized by the owner
Superseded Plan Artifacts: `work/scratch/plan-opcua-sim-default-2026-11-13.md` (the draft of 2026-11-13, replaced after the simulator was finished and the owner decided that no container tool is needed)

The plan is `work/plan-opcua-sim-default.md` (2026-11-21); its steps follow D36. Its local labels T0 to T11 are T1 to T12 here.

1. T1 on both test machines before any file of the repository is changed: the tools of the plan, the build of the simulator at the pinned commits and the tests `t/ioc.t` of the simulator against the installed tree; record revisions, times and free disk. A missing tool or a failing step stops the plan.
2. Write the fixture in place: `prepare.bash` (two checkouts at the pinned commits through `checkout_application.bash` with two run directories, the build of open62541 and the server, `make certificate`, the PKI and identity files), the README and `examples/iocsh/tests/verify_fixture_opcua.bash`; remove `st.cmd`, `st-milo.cmd` and the Milo and Unified Automation steps.
3. Remove the container requirement from the guard of `tools/module-check/guest-suite.bash` and from `run-loader-verification-suite.md`, `tools-and-scripts.md`, `module-bump-procedure.md`, `release-procedure.md`, `examples/iocsh/tests/README.md` and the book page that names the example.
4. T2 to T6 on both machines, T7 and T8 locally, T9 on one machine, T11 on one machine and locally, then T10; fix what the runs show.
5. Record the results here and in the text of #99, whose title changes from Milo to the simulator; each commit, push and issue operation waits for its own trigger; T12 follows the push.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Premise | check the tools with `command -v` and `pkg-config`; build the simulator at `899bc67` with `open62541-env` at `fc8cc33` and run its `t/ioc.t` against the tree; record times and free disk | both test machines | every tool is found, the build exits 0 and `t/ioc.t` passes; a missing tool or a failing step stops the plan and is reported |
| T2 | Preparation | `prepare.bash` on a clean run directory | both machines | exits 0 without a proprietary file or a container tool; both checkouts at the pinned commits, unmodified |
| T3 | Data path | server and IOC; `caget SIM:Static:Int SIM:Mode`, a structure member, an array, a clock record, one subscription update, the secured session value | both machines | `42` and `8`; the other values equal what the model gives; the update arrives within a stated bound |
| T4 | Two libraries | memory maps of the server and the IOC | both machines | the server maps `libopen62541` 1.5.10 from its prefix, the IOC maps 1.3.15 from the tree `vendor`; neither maps the other |
| T5 | IOC restart | stop the IOC and start it again without restarting the server | both machines | the second session connects, no `INVALID` and no `COMM` |
| T6 | Server restart | stop the server, observe the records, start it, observe | both machines | the recovery behavior is recorded; a limitation is stated in the README |
| T7 | Agreement | startup path, preparation, README, book page and the expected output of the suite compared | local checkout | they name the same files, variables, pins and results |
| T8 | No false claim | search of README, book pages, the test and the documents named in the plan for statements about Unified Automation or Milo | local checkout | none presents an unexecuted check of another server as a result of this one |
| T9 | Checks can fail | scratch mutations: a wrong node id in a database copy, a stopped server, a wrong pinned commit | one test machine | each fails the intended check |
| T10 | Suite | `examples/iocsh/tests/run_all.bash` through `tools/module-check/guest-suite.bash` | both machines | the suite passes with the new fixture |
| T11 | No container tool | the changed `guest-suite.bash` on a machine or with a scratch `PATH` where `command -v docker podman` finds nothing, up to its preflight; a case-insensitive search of the repository for `docker`, `podman`, `milo` and `digitalpetri`, leaving out `.git`, `work/`, `epics-base-src`, `docs/archive/`, `ChangeLog.md`, `docs/README.md` and this register | one test machine, local checkout | the preflight does not refuse for a missing container tool; the search finds no line |
| T12 | CI | the pushed change | six systems | pass (the CI does not run the loader suite) |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-22T06:26Z | sandboxes of Debian 13 and Rocky Linux 8.10, a new run directory on each; the simulator `899bc67c798effe35c2e02e7540c96c4e05b1620` and `open62541-env` `fc8cc33897c84dca699a3e1a7d998ce3e2748dfe` cloned and checked out | Pass on both: every tool and the development files were found; `make open62541` exited 0 (119 s on Debian 13, 167 s on Rocky Linux 8.10), `make check-open62541` and `make build probe certificate` exited 0, and `t/ioc.t` of the simulator passed 28 checks (13 s and 23 s); the run directory used about 0.48 GB | `work/scratch/m4/t1-log-debian13.txt`, `t1-log-rocky8.txt`; `~/sandbox/m4-t1/` on each machine |
| T2 | 2026-11-22T06:37Z | both machines, `verify_fixture_opcua` through `guest-suite.bash`, test script `b7aabaa7d2a84e4a`, `prepare.bash` `9445f2d9c8e39dd8`; the 28-check test script ran ten times in all, six on Debian 13 and four on Rocky Linux 8.10 (two direct runs, the repeated runs and the first whole suite of T10), after two earlier runs with a script that had one wrong check; the 31-check script `d9775d7edc33f2e6` then ran once on each machine (2026-11-23T00:13Z) and in the second whole suite of T10 | Pass on both in every run of the 28-check script: `prepare.bash` exits 0, prints the two pinned revisions that equal the heads of the checkouts, and both checkouts have no modified tracked file; the Rocky Linux 8.10 runs used the free-space limit of `guest-suite.bash` lowered to 2000000 KB for that one script, because 5.0 GB were free | `work/scratch/m4/f2-debian13.out`, `f2-rocky8.out`, `loop-debian13.out`, `loop-rocky8.out` |
| T3 | 2026-11-22T06:37Z | as T2 | Pass on both in all ten runs of the 28-check script (28 checks, no failure): the server listens on 4840; the IOC reaches `iocInit` and both sessions connect, the secured one as the user of the simulation file with mode `SignAndEncrypt` and policy `Basic256Sha256`; `SIM:Mode` is 8; the start values are Bool true, Byte 171, Word 52719, Int 42; `SIM:Udt:Int` is 42; the array record holds 38 elements; `SIM:Secure:Byte` is 171; device support is `OPCUA` on `I/O Intr`; `SIM:Clock:Byte` took 21 to 25 distinct values in 6 s in the runs whose count was read; `SIM:Static:Int` has no alarm. The criterion of this row also names the server identity, the timestamps and bounded reads, which the first version of the script did not check; on 2026-11-22 three checks were added (31 checks in all) and passed on both machines: the module reports through `opcuaShowSecurity OPC1` the application name and URI that `server.json5` configures, the timestamp of `SIM:Clock:Byte` advances between two reads 1.2 s apart, and a read of `SIM:Static:Int` returns 42 in 47 ms on Debian 13 and 40 ms on Rocky Linux 8.10 (limit 2 s) | as T2, and `work/scratch/m4/g1-debian13.out`, `g1-rocky8.out` |
| T4 | 2026-11-22T06:37Z | as T2 | Pass on both in all ten runs of the 28-check script: the server maps `libopen62541.so` from the install prefix of the run, whose `config.h` names 1.5.10 (the library is one file, because the 1.5.10 patch removes the SONAME); the IOC maps `libopcua.so.0.11` of the `opcua` module of the tree and `libopen62541.so.1.3.15` from the `vendor` directory, and nothing from the prefix of the run | as T2 |
| T5 | 2026-11-22T06:37Z | as T2 | Pass on both in all ten runs of the 28-check script: a second IOC session started while the server keeps running reaches `iocInit`, reads `SIM:Mode` 8 and has no alarm on `SIM:Static:Int` | as T2 |
| T6 | 2026-11-22T06:37Z | as T2 | Pass on both in all ten runs of the 28-check script: after the server stops, `SIM:Static:Int` is `INVALID` with `COMM` at once; after the server starts again it returns to no alarm without an IOC restart, which took 5 s in every run whose time was read, and `SIM:Mode` and `SIM:Static:Int` have their values again. Limitation: the IOC that lived through that stop and start ended with exit status 139 (SIGSEGV) in four of nine runs on Debian 13 (two direct runs and both whole suites of T10) after it printed `OPC UA session OPC2: disconnected`, and with status 0 in the other five and in all seven runs on Rocky Linux 8.10; an IOC without a server restart ended with 0 in every run; the cause is not investigated, the test prints that status and does not fail on it, and the README states it | as T2 |
| T7 | 2026-11-22T07:27Z | local checkout | Pass: the two pins in `prepare.bash` equal the two in the README; the test has 28 checks, as the tests README and the README of the fixture state; the files that the README names exist | `work/scratch/m4/local-checks.log` |
| T8 | 2026-11-22T07:27Z | local checkout | Pass: a search of `examples`, `docs/src`, `docs/procedures` and `tools` for `unified automation`, `UaDemo`, `st-milo` and `milo` finds no line, so no statement about another server remains | `work/scratch/m4/local-checks.log` |
| T9 | 2026-11-22T06:53Z | Debian 13 sandbox, a scratch repository holding the real test script, the real `prepare.bash`, the real simulator build and the real installed tree, with one change each | Pass: a wrong node id in the database that the IOC loads (`myInt` to `myIntX`) fails the check of the start values and four more (23 passed, 5 failed); the server stopped before the IOC starts fails the checks of the sessions, the mode and the values (18 passed, 10 failed); the simulator revision with its last digit changed fails `prepare: exits 0` and the checks that depend on it (8 passed, 20 failed). The three checks added on 2026-11-22 fail one each on a changed copy of the test (preparation skipped, which is why the unchanged copy shows 28): the expected application URI with a letter added fails the identity check, the second timestamp set equal to the first fails the timestamp check, and the read limit set to 1 ms fails the read check | `work/scratch/m4/mut-debian13.out`, `mut3-debian13.out`; `~/sandbox/m4-t9-065342/` |
| T10 | 2026-11-23T00:23Z | both machines, the whole suite through `guest-suite.bash`, checkout `30c6919` with the files of the change laid over it, loader `3268bc2fce587c00`, test script `d9775d7edc33f2e6`, `guest-suite.bash` `c80281f02c787698` | Pass on both: status 0, 18 scripts with exit 0, 349 checks passed on Debian 13 and the same per-script counts on Rocky Linux 8.10, none failed (1163 s and 1029 s), `verify_fixture_opcua` 31 and `verify_shell_lifecycle` 45. The same suite had passed on 2026-11-22T07:07Z with the 28-check script (346 checks, 1131 s and 1012 s) | `work/scratch/m4/suite2-debian13.out`, `suite2-rocky8.out`; the first run `suite-debian13.out`, `suite-rocky8.out` |
| T11 | 2026-11-22T07:27Z | Debian 13 sandbox with a scratch `PATH` of 1495 links that leaves out `docker` and `podman`, and the local checkout | Pass: with that `PATH` `command -v docker podman` finds nothing, and the changed `guest-suite.bash` (no `docker-or-podman` line) ran `verify_directives` with status 0 and 15 checks; a case-insensitive search of the repository for `docker`, `podman`, `milo` and `digitalpetri`, leaving out the paths of the plan, finds no line; `bash -n` and shellcheck are clean on the three changed scripts | `work/scratch/m4/guard-debian13.log`, `local-checks.log` |
| T12 | 2026-11-23T01:51Z | CI of commit `ac94cca0c48d62001ade86c6ff4e941090ec5e77` on `origin/master`, which holds the three added checks and the READMEs (`4c41136`) and the register (`ac94cca`) on top of the fixture (`b4eb90f`), the removal of the container requirement (`8b9e2fd`) and the register (`8687282`) | Pass: the six OS workflows and the linter ended with success (7 runs: Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04, Linter Run); `Deploy Docs` did not run, because it starts only for a change under `docs/src`, `docs/book.toml` or its own file, and this push changed none of them. The same six OS workflows, the linter and the documentation deployment had passed on `8687282` (2026-11-22T19:32Z) | `gh run list --repo jeonghanlee/EPICS-env --commit ac94cca0c48d62001ade86c6ff4e941090ec5e77`; run ids 45092852982, 45092852971, 45092853064, 45092853018, 45092852996, 45092852986, 45092853005; for `8687282` the run ids 45048870773, 45048870784, 45048870709, 45048870686, 45048870683, 45048870726, 45048870735, 45048870765. The CI does not run the loader suite, so T12 shows that the build and the existing checks still pass |

The plan lists the Channel Access port of the fixture as 5164; the suite gives every script its own loopback ports (55064 and the others of `iocsh_test_env`), so the test runs on 55064 and only the server uses the fixed port 4840. The owner approved the removal of directories of the sandbox trash, all of them copies or logs of earlier runs: five on the Debian 13 machine before T1, six on the Rocky Linux 8.10 machine before the first whole suite of T10, and seven on the Debian 13 machine and two on the Rocky Linux 8.10 machine before the second whole suite; `rt-review-20261104T060500Z` was left. The sandboxes keep the stale files `st.cmd` and `st-milo.cmd` of the fixture in their trash, moved there before the first whole suite. `gdb` 16.3 with seven library packages was installed on the Debian 13 machine at 2026-11-22T07:51Z for the analysis of the crash of M26, with the owner's approval, and is still installed.

##### Closure Evidence

The fixture, its preparation script and its test are commit `b4eb90f` ("Run the OPC UA loader example against opcua-server-sim"), the removal of the container requirement from the guard of `guest-suite.bash` and from the documents is `8b9e2fd` ("Drop the container tool requirement from the loader suite"), and the checks of the server identity, the timestamps and the read time with the counts of the READMEs are `4c41136` ("Check identity, timestamps and read time in the opcua example"); the decisions D36 and D37, the results T1 to T12 as they stood and the rows M26 and G1 are in `8687282` and `ac94cca`; this closure and the T12 row for `ac94cca` are in the commit that carries this text. All five commits were pushed on 2026-11-22, and a fetch at 2026-11-23T02:00Z showed `origin/master` at `ac94cca` with no difference to the local branch. The files of the whole suite of T10 (test script `d9775d7edc33f2e6`, `guest-suite.bash` `c80281f02c787698`, `prepare.bash` `9445f2d9c8e39dd8`) equal the committed files. The six OS workflows passed on `8687282` and on `ac94cca` (T12). The issue #99 was closed as completed at 2026-11-23T01:59:48Z. The limitation that remains, the exit crash of the `opcua` module after a server restart, is accepted and documented in the README of the fixture and is the row M26 (#146).

#### M5 - Global IOC startup for common services

Origin: 441e2e0 / M4
Identity History: M4 -> M5
GitHub Issue: #79 (https://github.com/jeonghanlee/EPICS-env/issues/79)
Status: Complete

GitHub state observed: CLOSED as completed on 2026-11-14 at 09:35 UTC. Recheck with `gh issue view 79 -R jeonghanlee/EPICS-env --json state,closedAt`.

##### Summary

The fragment set of `commonIocsh` ships without a global startup file, and the common services are verified loading together by the integrated suite (`examples/commonIocsh/tests/verify_integrated.sh`). An IOC loads each fragment by its own `iocshLoad` today. The owner decided on 2026-11-14 that one global file offers the services that are used most, with a switch for each, and that it leaves out `iocLog`, `iocStatsAdmin` and the serial fragments. The planning detail is `work/plan-global-iocsh.md` of the working copy; the decisions are in D16.

##### Scope

Add `commonIocsh/iocsh/global.iocsh`, which loads `caPutLog`, `autosave`, `reccaster` and the four parts of `linStat` (`linStatProc`, `linStatHost`, `linStatNIC`, `linStatFS`) in the verified order after the IOC's device setup, with a switch token for each (`CAPUTLOG_ENABLE`, `AUTOSAVE_ENABLE`, `RECCASTER_ENABLE`, `LINSTATPROC_ENABLE`, `LINSTATHOST_ENABLE`, `LINSTATNIC_ENABLE`, `LINSTATFS_ENABLE`); `reccaster` and `linStatProc` are on by default, the others are options. Change the integrated verification so that the example IOC (the tc32sim IOC of that verification) loads the services only through the global file, add the cases of the plan, and update the book page, the macro reference, the example README and the text of #79.

Out of scope: `iocLog`, `iocStatsAdmin` and the serial fragments (an IOC loads them itself), changes to the individual fragments, the `caPutLog-shell.cmd` example, the move of `commonIocsh` to its own repository (#76), and changes to published release tags.

##### Completion Criteria

- An IOC that loads the services only through `global.iocsh` boots with each switched-on service working, loads nothing for a switched-off one, and has no duplicate records, on Debian 13 and Rocky Linux 8.10.
- The defaults load only the `reccaster` and `linStatProc` records.
- The process part of `linStat` works without the host records.
- The book page, the macro reference, the example README and the file header agree, and state that `iocLog`, `iocStatsAdmin` and serial are outside the file.

##### Dependencies And Decisions

D2 and D16 apply.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-14, accepted by the owner in chat
Implementation Authorization: 2026-11-14, authorized by the owner in chat
Superseded Plan Artifacts: none

1. Run the unchanged `verify_integrated.sh` on both test machines and keep the evidence (T1).
2. Settle with scratch startup files that a switch token per service turns a service on when passed empty and off otherwise (H1), that the service macros pass through the global file (H2), and that `linStatProc` boots without the host records (H3). Settled on 2026-11-14: a local `softIoc` with scratch fragments showed that a token with the default `#--` is off until passed empty, that a token with an empty default is on until passed `#--`, and that the macros given to the outer `iocshLoad` and the environment are visible in the nested one (H1, H2); the process-only boot of T5 settled H3.
3. Write `global.iocsh` with a header that states the order, the switches and defaults, the macros each service needs, and that `iocLog`, `iocStatsAdmin` and serial are outside it.
4. Change the integrated verification to load the services only through the global file and add the cases of T3 to T6.
5. Run T2 to T6 on both machines and compare with T1.
6. Update the book page, the macro reference and the example README (T7), and run the scratch mutations (T8).
7. Record the results here and in the text of #79, whose body changes because the serial part falls away; each commit and push waits for its own trigger.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Baseline | the unchanged `verify_integrated.sh` | Debian 13 and Rocky Linux 8.10 test machines | the existing assertions pass before the change |
| T2 | All on | boot with every switch on | both machines | `iocInit` completes; linStat, reccaster, autosave (save and restart restore) and caPutLog work as in T1; no duplicate records |
| T3 | Defaults | boot with only the defaults | both machines | only the `reccaster` and `linStatProc` records load; the other services leave no record and no command |
| T4 | Each off | for each service, a boot with that switch off and the others on | both machines | that service's records and commands are absent; the others work |
| T5 | linStat parts | the process, host, NIC and filesystem switches on and off, including a boot with only the process switch on | both machines | each part's records appear exactly when its switch is on; the process records work without the host records |
| T6 | No duplicates | `dbl` of each boot sorted and compared for repeated names | both machines | no name appears twice |
| T7 | Documentation | the book page, the macro reference, the example README and the file header compared | local checkout | they name the same file, switches, defaults and order, and state what is outside the file |
| T8 | Checks can fail | scratch mutations of the global file: a service left out, a switch inverted, a service always on | one machine | each makes the intended check fail |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-14 | Debian 13 and Rocky Linux 8.10 test machines, Perl and Bash of the machines | Passed | The unchanged `verify_integrated.sh` (sha256 50378e9fe465f0da) from a scratch clone of this repository at commit 0a889c6753ee, with a scratch clone of tc32sim at 61645aeb78f9 and the installed tree of each machine (autosave 6.0.0, caPutLog 4.2.0, iocStats 4.0.1, linStat 1.2.1, recsync 9834b94): 13 of 13 checks pass on each machine. |
| T2 | 2026-11-14 | both machines | Passed | The changed `verify_integrated.sh` (sha256 af698fec45401e4a) with `global.iocsh` (sha256 5e5b240f3daf18fc) in the aggregate boot, all seven switches on and `iocLog` and serial loaded by the IOC: `iocInit` completes, the linStat host, process, NIC and filesystem records and the reccaster records are present, record names resolve, no collision, the log server receives the boot messages, caPutLog initializes, autosave writes `values_pass1.sav`, and the restart restores the autosave set; 22 of 22 checks pass on each machine. |
| T3 | 2026-11-14 | both machines | Passed | The boots with no switch set (the minimal boot and the boot `defaults`) leave only the `reccaster` and the `linStatProc` markers: `State-Sts` and `IOC_` records present, no `SYS_`, `NET:lo`, `ROOT:` or autosave record, no caPutLog line. |
| T4 | 2026-11-14 | both machines | Passed | For each of the seven services a boot with that switch off and the other six on: exactly the other six leave their markers (a record name pattern, or the caPutLog success line for caPutLog) and that one does not, `iocInit` completes. |
| T5 | 2026-11-14 | both machines | Passed | The boot with only the process part on (`reccaster` switched off) completes and leaves only the `IOC_` records, so the process records work without the host records; each linStat part's records appear exactly when its switch is on (T4 covers the host, NIC and filesystem switches). |
| T6 | 2026-11-14 | both machines | Passed | In each of the nine boots of case D the sorted record list holds no repeated name and the log holds no `already exists` or `duplicate record` text. |
| T7 | 2026-11-14 | local checkout | Passed | A script compared the seven switch names, defaults and the file each loads between the lines of `global.iocsh`, its header, the concept page, and the macro reference: all agree, and the order sentence of the concept page matches the file. The procedure page names every switch and says that `iocLog.iocsh` and `serial.iocsh` are not loaded by the file; the header and the concept page state that `iocLog`, `iocStatsAdmin` and the serial fragments are outside it. The expected output and the prose of the verification suite page and of the verification procedure were brought to the new output (22 checks). The integrated script stops with one FAIL line that names the missing file when `global.iocsh` is absent from the `commonIocsh` directory it uses (checked with an installed tree that predates the file), and the documents state that the two default services need their modules and that the tree must hold `global.iocsh`. |
| T8 | 2026-11-14 | Debian 13 test machine | Passed | Six scratch mutations of `global.iocsh` (the caPutLog line removed, the autosave line removed, `RECCASTER_ENABLE` defaulting to off, `LINSTATHOST_ENABLE` defaulting to on, the NIC switch ignored, the process line removed), the failing checks of each written before the series (`work/scratch/m5/mutations.json`), the unmutated file run first (22 of 22) and each run bound to the hash of the file it used: each mutation fails the checks intended for it. The first table named the checks by the text of their PASS lines, which a failing check does not print; the same checks were named by their FAIL text and the series was run again with the same mutations. |

##### Closure Evidence

Observed 2026-11-14 at 09:57 UTC: every change of this detail is on `origin/master` (the file, the integrated verification and the documents in commit 1c829b2, the results in commit 6162138; the local HEAD equals `origin/master`, with no differing path); issue #79 is CLOSED as completed (closed 2026-11-14 at 09:35 UTC) with every criterion of its body checked; its body states that serial settings are outside the file. Recheck with `gh issue view 79 -R jeonghanlee/EPICS-env --json state,closedAt`.

#### M6 - Lua database loading without macros

Origin: 441e2e0 / M5
Identity History: M5 -> M6
GitHub Issue: #137 (https://github.com/jeonghanlee/EPICS-env/issues/137)
Status: Complete

##### Summary

An IOC that loads the lua module ends with a segmentation fault when the lua database hook receives NULL as the macros of a database load. Base passes NULL for an omitted argument (`dbLoadRecords "file"` in iocsh), `myDatabaseHook` in `luaApp/src/libs/ldatabaselib.cpp` hands it unchanged to `macParseDefns`, which calls `strlen` on it. Lua code reaches the same hook with NULL through `db.loadRecords` without macros or with an empty table and through `db.loadTemplate` with an empty entry. Observed on 2026-11-14 with the installed lua `01aa7a1`; the lua revision of the 1.4.0 release is affected as well, according to the issue. The planning detail is `work/plan-lua-null-macros.md` of the working copy; the decisions are in D17.

##### Scope

Stop `myDatabaseHook` from calling `macParseDefns` when the macros are NULL, carry that change as a patch of the pinned lua source with its provenance recorded, and verify with the real IOC that the four calls above complete and that loads with an explicit empty string and with macros still work. Prepare, but do not send, a report for epics-modules/lua.

Out of scope: a change of `macParseDefns` in Base, the upstream message itself, other lua hooks or macro callers beyond `myDatabaseHook`, lua revisions other than `01aa7a1`, and changes to published release tags.

##### Completion Criteria

- The real IOC with lua loaded survives `dbLoadRecords` without macros and the Lua calls `loadRecords` without macros, `loadRecords` with an empty table and `loadTemplate` with an empty entry, with the patch applied; the records are usable.
- Loads with an explicit empty string and with non-empty macros work with and without the patch.
- The patch applies and reverts through `make patch` and `make patch.revert`, and `patch/README.md` records its case, effect, reproduction, change, result, and upstream status.

##### Dependencies And Decisions

D2 and D17 apply.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-14, accepted by the owner in chat
Implementation Authorization: 2026-11-14, authorized by the owner in chat
Superseded Plan Artifacts: none

1. Run T1 on both test machines with scratch startup files and a one-record database file, and settle H1 and H3; stop and report if no crash is observed or the hook is not reached. Use `luaRunString` for the Lua calls.
2. Write the patch `01aa7a1-site01-database-hook-null-macros.p0.patch` and a `patch.lua.commit.apply` rule modelled on the autosave and linStat rules.
3. Build lua from the patched source in a scratch checkout and run T2 and T3 on both machines.
4. Run T4, T5 and T6.
5. Prepare the upstream report as a file; record the results here and in the text of #137; each commit, push and any upstream message waits for its own trigger.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Reproduction | the IOC with the installed unpatched lua and, one IOC start each, `dbLoadRecords "<db>"` without macros and `luaRunString` with `loadRecords("<db>")`, `loadRecords("<db>", {})` and `loadTemplate("<db>", {{}})` | Debian 13 and Rocky Linux 8.10 test machines | each IOC ends with a segmentation fault in the hook, before `iocInit` |
| T2 | Fix | the same four startup files with lua built from the patched source | both machines | each call completes, `iocInit` completes, `caget` of the record of the database answers |
| T3 | Macros paths | loads with `dbLoadRecords "<db>", ""` and with `"<db>", "P=x:"`, and from Lua with `loadRecords("<db>", {P="x:"})` and `loadTemplate("<db>", {{P="x:"}})`, with and without the patch | both machines | each completes and the records carry the macro values |
| T4 | Patch flow | `make patch` and `make patch.revert` on a fresh checkout of lua | local and one machine | the patch applies, builds, and reverts to the pinned source |
| T5 | Checks can fail | a scratch copy of the patched source with the guard removed | local | T2 fails with the crash of T1 |
| T6 | Documentation | the `patch/README.md` row and entry, the list of patches in the docs, and the report text for upstream name the same revision and files | local checkout | they agree |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-14 | Debian 13 and Rocky Linux 8.10 test machines | Passed | With the installed unpatched `lua-01aa7a1` and a one-record database file, through `iocsh.bash` (`module lua`), one IOC start each: `dbLoadRecords "t.db"` without macros, and `luaRunString` with `loadRecords("t.db")`, `loadRecords("t.db", {})` and `loadTemplate("t.db", {{}})` each end with a segmentation fault (exit 139) before `iocInit`; the four controls (`dbLoadRecords` with `""` and with `"P=x:"`, `loadRecords` and `loadTemplate` with a macros table) complete with the record loaded. The reproduction was first made locally on the installed tree. |
| T2 | 2026-11-14 | both machines | Passed | Lua built from the patched source (`ldatabaselib.cpp` sha256 e5b40165c417d202, a `configure/RELEASE.local` that names the installed Base, support directory and asyn, then `make CHECK_RELEASE=NO`; the `CONFIG_SITE.local` that the flow writes, with `INSTALL_LOCATION` and, when it is set, the C17 bridge flags, was not reproduced) and placed in an overlay tree in which only `modules/lua-01aa7a1` differs from the installed tree (the loaded path was the overlay's): the same four calls complete with exit 0, `iocInit` completes and the real `caget` reads the record (42). Libraries: Debian built acbe38f90075a560 against installed d863a95c7355c8a9, Rocky built e5cc28a241dc65dc against installed ecf32159dfb1c72e. The first run of the eight loads stopped before `iocInit` and was repeated with `iocInit` and `caget` to meet the check. |
| T3 | 2026-11-14 | both machines | Passed | With a database whose record name uses the macro (`$(P=none:)TEST`), against the unpatched installed tree and the patched overlay: `dbLoadRecords` with `""` gives `none:TEST`, with `"P=x:"` gives `x:TEST`, `loadRecords` with `{P="x:"}` and `loadTemplate` with `{{P="x:"}}` give `x:TEST`, identically in both trees; the patched tree also loads `dbLoadRecords "t3.db"` without macros as `none:TEST`. The clause of the plan about the table that a registered Lua hook receives was removed: no call form tried (`luaRunString`, `luaLoadFile`, `luaSpawn`, `luaRunFile` with async) made a registered hook run on the unpatched module, so it could not be checked. |
| T4 | 2026-11-14 | local Debian 13 and the Debian 13 test machine | Passed | In a copy of `configure`, `patch` and `tools` of this working tree with a fresh clone of lua at `01aa7a1` (locally from `lua-src`, on the machine from GitHub): `make patch.lua.commit.apply` applies `01aa7a1-site01-database-hook-null-macros.p0.patch` (sha256 6ffd0841dbefd62b; 4 insertions, 2 deletions of `ldatabaselib.cpp`) and `make patch.lua.commit.revert` leaves the source unchanged (no status line, empty diff); the runs were repeated on both with the final patch, whose only difference from the one used in T2, T3 and T5 is a comment above the hook that lost its last clause (the code lines are the same); `make -pn patch` and `patch.revert` list the new targets in the reverse order of each other. |
| T5 | 2026-11-14 | Debian 13 test machine | Passed | The expected result was written before the run: with the guard removed (the call to `macParseDefns` made unconditionally; source sha256 3b9a90ff7bdab67d, library be3c799f4870a55f) the four calls without macros end with exit 139 and the four controls with exit 0. Observed exactly that; the patched library was restored and its hash checked. Done on the test machine, where the build was set up, instead of locally. |
| T6 | 2026-11-14 | local checkout | Passed | `patch/README.md` (kind table row, the list of rules that pass `--no-backup-if-mismatch`, and the section for the patch), `docs/src/concepts/upstream-patch-carry.md` (family row, pattern row, the order of the aggregate), `docs/src/reference/make-targets.md` and the prepared report for upstream (`work/lua-upstream-report.md`, not sent) name the same revision `01aa7a1`, file `luaApp/src/libs/ldatabaselib.cpp` and function `myDatabaseHook`; every file of `patch/` is named in `patch/README.md`; `mdbook build` succeeds. |

##### Closure Evidence

Observed 2026-11-14 at 19:25 UTC: every change of this detail is on `origin/master` (the patch, the `patch.lua` rules and the documents in commit bd1d395, the results in commit 16a9675; the local HEAD equals `origin/master`, with no differing path); issue #137 is CLOSED as completed (closed 2026-11-14 at 19:18 UTC) with every criterion of its body checked. The report for epics-modules/lua stays unsent in `work/lua-upstream-report.md` by the owner's decision. Recheck with `gh issue view 137 -R jeonghanlee/EPICS-env --json state,closedAt`.

#### M7 - Move EPICS Base to R7.0.11

Origin: 441e2e0 / M7
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The pin of EPICS Base is `tags/R7.0.10`. On 2026-11-11 the tag `R7.0.11` exists (released 2026-10-27, 185 commits after `R7.0.10`). Patches are named for the pinned version and the patch rule applies only `patch/<SRC_VER>-*.p0.patch`, so moving the pin drops the set unless each patch is renamed, re-based, or dropped (`docs/procedures/upstream-fix-carry-procedure.md`, Bump obligation).

##### Scope

Move `SRC_TAG_BASE` and `SRC_VER_BASE` in `configure/RELEASE` to `tags/R7.0.11` and `7.0.11`, and settle each of the 23 Base patches named `7.0.10-*` (18 upstream fixes, 4 site patches under `patch/`, and the Darwin site patch `patch/darwin/7.0.10-site05-dylib-runpath.p0.patch`) under the Bump obligation. Before the first use of the skill `patch`, confirm that `tools/revert_patch.bash` equals the revert tool of the skill, and take the skill file when they differ (D28).

Out of scope: a move to any tag after `R7.0.11`, the pvxs pin (M8), and module updates.

##### Completion Criteria

- Each downstream Base patch is renamed, re-based, or dropped for `tags/R7.0.11` under the Bump obligation.
- EPICS Base builds from the new pin.
- The patch work of the release was done with the skill `patch`, and the record names the commit of the skill that was used.
- Each difference found between the skill and the repository is recorded with its outcome, and the `dev-env` session was told.
- The parts of `docs/procedures/upstream-fix-carry-procedure.md` that the skill alone served are listed for the owner's decision.

##### Dependencies And Decisions

D2, D3, D39 and D40 apply; D39 replaces D2 where it says that there is no release. The patch work is done with the skill `patch` and recorded in this row (D48). D40 defers the item until the release starts, and a new dated decision then returns it to Not started. D49 started the release on 2026-11-28 and returned the item to Not started. D50 defers the item again on 2026-11-28, in the way of D4, because the release keeps EPICS Base at `tags/R7.0.10`; a new dated decision returns it to Not started. On that day the dry run of the 22 patches against the source of `R7.0.11` showed 14 carry patches that reverse-apply, 4 carry patches that differ in some hunks (`pr0837`, `pr0870`, `pr0919` and `pr0934`), and 4 site patches that apply forward: the upstream fixes of the issues 1033 and 1034 are on the branch `7.0` after the tag `R7.0.11`, and the issues 1031 and 879 have no fix in it. D68 returns the item to Not started on 2026-12-16; it is the first of the order M7, M8, M42. D69 (2026-12-17): the four site patches stay site patches under the names of the new pin, the upstream fixes merged after `R7.0.11` are surveyed by M43 and not here, and the item is pushed and verified on its own before M8 starts. Observed on 2026-12-16 on a scratch copy of the source of `R7.0.11` (`patch --dry-run` with the options of the Base apply rule, and `gh api repos/epics-base/epics-base/compare/R7.0.11...<merge commit>` for each pull request and for `b2d2758`): `R7.0.11` contains the 17 pull requests and the commit of the 18 carry patches (every compare reports `behind`); taken in the reverse of the apply order, 15 of the 18 reverse without a failed hunk, and `pr0837`, `pr0870` and `pr0934` each stop at one hunk, whose cause is not read yet; `pr0919` reverses and also applies forward at an offset of 72 lines in `modules/database/src/ioc/db/dbConvert.c`, so its hunk matches a second place of that file, which is not read yet either; the four site patches apply forward without an offset. Of the issues of the site patches, 1034 and 879 are closed and 1033 and 1031 are open. Read on 2026-12-17 on the same scratch copy (the patch hunks beside the source of `R7.0.11`): the source holds the fix of each of the four carry patches, so none of the 18 is re-based. The hunk of `pr0870` does not reverse because the release replaced `UNRELEASED` with `7.0.11` in a comment of `epicsString.h`; that of `pr0837` because a comment of `macCore.c` was reworded later; that of `pr0934` because a context line of `camessage.c` changed later; and the second place where the hunk of `pr0919` applies is `putUlongString`, which keeps `cvtUlongToString`, while `putUInt64String` holds the fix. A fifth site patch acts only on Darwin, `patch/darwin/7.0.10-site05-dylib-runpath.p0.patch`, which the same version-anchored glob applies (`configure/RULES_FUNC`, `base_patches`): on `R7.0.11` it applies in neither direction, because the lines around `SHRLIB_LDFLAGS` in `configure/os/CONFIG.darwinCommon.darwinCommon` changed (`FLAT_NAMESPACE`) and the source does not hold its fix. The workflow `.github/workflows/macos-base.yml` runs on a push that changes `configure/**` or `patch/**`, so it runs on the push of this item. The owner decided on 2026-12-17: the Darwin patch is re-based in this item and the macOS workflow is one of its checks; the trees of this item are installed at `<sandbox>/epics` on both test machines, as `docs/procedures/release-procedure.md` (Test machines) says; and the site-fix checks T3 to T5 also run on the patched build of the scratch clone, so that a case and its control differ in the patches and in the blocked `python` alone; and the worked example of `docs/maintainer/procedures/carry-upstream-fix.md` is separated from the files under `patch/` and compares its result with the file of the tag `1.5.0`, because every carry that stays is dropped when its own pin moves, so a move to another carry would have to be repeated. The row is In progress since 2026-12-18. Change to steps 1 and 7 (owner, 2026-12-18): the retained Rocky Linux 8.10 test machine is not started again, because its record names the earlier session of this repository as its requester and the owner of the providing session could not be reached; on the owner's instruction `OFFICE-cloud-provision` created a new Rocky Linux 8.10 guest for this session on 2026-12-18T09:30Z (2 vCPU, 8 GiB memory, 60 GiB disk, valid until 2026-12-20T08:00Z; the provisioner fixes the vCPU count at 2), and the line `rocky8` of `work/guest-hosts.env` names it. Step 7 therefore starts with the preparation of a new guest of `docs/procedures/release-procedure.md` (Test machines): the host packages of the step `Install required packages` of `.github/workflows/rocky8.yml` with one reboot after its system update, then the tools of the loader suite; no earlier checkout exists there, so nothing is moved aside. The guest is also the Rocky Linux 8.10 test machine of M8, M42 and M43, which run on the tree that this item leaves. Step 3, observed on 2026-12-18 (logs `work/base-bump/stage2-pin.log`, `stage4-diff.log` and `stage4-removed-identifiers.log`): the pin is the two lines of `configure/RELEASE` and nothing overrides it (`make print-SRC_TAG_BASE` prints `tags/R7.0.10`); 12 tracked files outside `docs/archive` name `R7.0.10` and 36 name `7.0.10`, which step 4 and T11 go through. `R7.0.10..R7.0.11` holds 185 commits and 389 files, 60 of them headers. No identifier of a removed header line is missing from the headers of `R7.0.11`, apart from three words of a documentation example. Three declarations changed: `ca_repeater(void)` became `ca_repeater(int setDebug = 0)` in the client-internal header `udpiiu.h`, which no module source outside EPICS Base calls; the macro `callbackSetUser` of `callback.h` lost its `(void *)` cast, and 28 module source files use the macro, which the whole build of T7 and T8 compiles; and `epicsMutexMustLock` calls `cantProceed` in place of `assert`. `configure/RULES.Db` changed its rule for `.dbd.d` files, which the patch `StreamDevice-dbd-tab` already answers (`patch/README.md`). `tools/revert_patch.bash` equals the revert tool of the skill `patch` (`check-copy.bash`: `same a327a96e6a567e11`), and the skill is used at `dev-env` commit `71d5b6c`, with no uncommitted change in the skill directory. Step 4, Bump obligation, 2026-12-18: dropped, because `R7.0.11` holds the fix, are the 18 carry patches `01-b2d2758`, `pr0817`, `pr0837`, `pr0870`, `pr0890`, `pr0904`, `pr0913`, `pr0914`, `pr0915`, `pr0918`, `pr0919`, `pr0920`, `pr0922`, `pr0932`, `pr0934`, `pr0935`, `pr0948`, `pr0949`; kept under the names of the new pin are `site01-dbyacc-eof`, `site02-dbstatic-device-menu`, `site03-lsi-udf` and `site04-makerpath-perl`, which apply to `R7.0.11` without an offset; re-based is the Darwin patch `site05-dylib-runpath`. The two fixes that were deferred at `R7.0.10` for lack of target code, `epics-base/epics-base#917` and `#856`, are in `R7.0.11` (compare `behind`, 2026-12-18). Change of the expected value of T5 (owner, 2026-12-18): `LEN` is 64 and not 63. The first run of T5 on the scratch builds read `LEN` 64 for the string of 63 characters, with the site patches and without them, and the same reproduction on the installed Base 7.0.10 tree of the release 1.5.0 read 64 as well. These three runs wrote the string with `dbpf`; a write with `caput -S` was run on the scratch build with the site patches alone and also read 64. The reason is in the source: `LEN` counts the terminating NUL, because `dbGetLinkLS()` in `modules/database/src/ioc/db/dbLink.c` sets it to `strlen(pbuffer) + 1` for the record that reads the link (line 522 in `R7.0.11`, line 520 in `R7.0.10`, a line of 2016), and `special()` in `modules/database/src/std/rec/lsiRecord.c` sets it to `strlen(prec->val) + 1` after a put (line 196 in both tags); `lsiRecord.c` and `devLsiSoft.c` do not differ between the two tags. So the number does not come from the move of the pin or from the patch `site03`, and `patch/README.md` said 63 in error; its site03 section is corrected with this reason. How the run of 2026-10-27 arrived at 63 is not recorded in the repository and was not found. Failure of T9 and its correction (owner, 2026-12-18): the two failed checks of `verify_docs_and_tools` are corrected in this item, because a suite that fails would stay with M8, M42 and M43. The page `docs/src/procedures/set-up-shell.md` is right as it stands and is not changed; the script reads it again as it is written since `2ecde17`: the observed tool locations take `<arch>` in place of the value of `EPICS_HOST_ARCH` before the comparison, and the second check looks for the sentence "For the Linux statistics example the output is as follows". Observed on 2026-12-18T21:18Z with the changed script (sha256 `460e169823f8dd9a`) laid over the checkout, on the tree of T7: `run_all rc=0` and `SUMMARY ok=6 fail=0`; and with `IOCSH_TEST_SRC` on a scratch copy of the sources in which two lines of the page are changed (`pvxs/bin` to `pvxs/sbin`, and `on error break` to `on error continue` in the documented output), both checks fail and no other (`SUMMARY ok=4 fail=2`), so each of the two checks can fail. Log: `work/base-bump/t9-docs-and-tools-fix.log`. T9 is run again for this script from the sandbox checkout at the commit that holds the change.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-18, the owner in chat, for the plan and the checks as commit `1bdbf90` holds them, after the plan review and a second-person loop that ended without a finding above the floor
Implementation Authorization: 2026-12-18, the owner in chat, for the plan as accepted; each commit and each push needs its own delegation, and the owner is asked before a path of a test machine is moved aside (steps 1 and 7)
Superseded Plan Artifacts: none

The steps run in this order, from the cheapest to the most expensive, and the push comes after the local verification. A failed check stops the plan at its step: the cause is found, and the check is not run again until it passes. Before the push (step 6) a stop leaves `origin/master` unchanged. After the push a stop is reported to the owner, who decides whether the pin is put back; nothing is reverted without that decision. An expected value of the loader suite is changed only when the pin or the number and the names of the Base patch files give the new value; any other difference that the suite shows is a finding and is reported, not written into the expected values.

1. Prepare. Read `work/guest-hosts.env` for the Rocky Linux 8.10 test machine and how it is reached. The machine is the new guest that the peer session `OFFICE-cloud-provision` created for this session on 2026-12-18 (Dependencies And Decisions); when it is shut off or its time has passed, ask that session to start it again, with a use time that covers one whole build and one whole loader suite with their waits, and step 7 does not start before that answer. The local host runs Debian 13 and is the Debian 13 test machine of this item (`docs/procedures/release-procedure.md`, Test machines), so the Debian 13 guest is not used. Read `ls ~/sandbox` and ask the owner before moving an existing `~/sandbox/EPICS-env`, `~/sandbox/epics`, `~/sandbox/uldaq-env` or `~/sandbox/open62541-env` aside.
2. Static check, which changes no file of the repository (T1). For each carry patch confirm that `R7.0.11` contains its pull request or commit, and confirm the reading of 2026-12-17 (Dependencies And Decisions) of the hunks of `pr0837`, `pr0870` and `pr0934` that do not reverse and of the second place of `dbConvert.c` where the hunk of `pr0919` applies forward. Record the outcome of each of the 23 patches (dropped, re-based, or kept under the new name) in this row.
3. Run stages 2 and 4 of `docs/procedures/module-bump-procedure.md` for EPICS Base: the places that hold the pin, and the changes of `R7.0.11` read for a break of an interface that a module of the distribution uses. Record what they show. The other stages are answered: stage 1 by the reading of 2026-12-16 (Dependencies And Decisions), stage 3 because every module depends on EPICS Base, and stage 5 by D68. Compare `tools/revert_patch.bash` with the revert tool of the skill `patch` (D28) and record the commit of the skill that is used.
4. Change the working tree. Edit `SRC_TAG_BASE` and `SRC_VER_BASE` in `configure/RELEASE`; remove the files of the dropped carry patches with `git rm`; move the files of the patches that stay to the names of the new pin with `git mv`. Re-base the Darwin patch: move it with `git mv` to `patch/darwin/7.0.11-site05-dylib-runpath.p0.patch` and write its hunk again on `configure/os/CONFIG.darwinCommon.darwinCommon` of `R7.0.11`, which keeps the `FLAT_NAMESPACE` lines of upstream. Bring `patch/README.md` to the new set: the carry section of EPICS Base goes when no carry patch stays, and the site section takes the new names and its count. Bring to `7.0.11` the files that name `7.0.10` as the pinned or installed version of EPICS Base: `docs/src/reference/module-pins.md` and the other documents outside `docs/archive`, the scripts of `examples/iocsh/tests`. An example path that names the tree of an earlier release (`1.4.0`, `1.5.0`) keeps `7.0.10`, the Base version of that release; this holds for the two scripts of `examples/commonIocsh/tests` and for `tools/makerpath/scenario_makeRPath.pl`, which are not changed. Remove every sentence of the documents that names a dropped carry patch, bring the sample output of `docs/src/tutorial/first-environment.md` to the `Patching` lines that the new set prints, and separate the worked example of `docs/maintainer/procedures/carry-upstream-fix.md` from the files under `patch/` (owner, 2026-12-17): the page keeps the commit `b2d2758` and says that it is the case of the release `1.5.0` on EPICS Base `R7.0.10`, its step 6 writes the regenerated file to a scratch path and compares it with the file of the tag (`git show 1.5.0:patch/7.0.10-01-b2d2758-putnotify-type-check.p0.patch`), and its step 7 describes the apply and its output for that release in place of a command to run, because the source of the new pin holds the fix. Bring the sentence of the Bump obligation in `docs/procedures/upstream-fix-carry-procedure.md` about a book example to this form. In `examples/iocsh/tests/verify_make_rules.bash` bring the check "22 Base patches apply" to the number of Base patch files that `make patch` applies on Linux, and the names of the site patches in the check that follows it to the names of the new pin. Add one entry to `ChangeLog.md`. Record the outcome of the Bump obligation for each patch in this row: the decision record of the next release (`docs/base-carry-<release>.md`) takes it from here, because the number of that release is not set (D49). The checks that close the step are T11, T12 and T14.
5. Verify on the local host, before the push. Commit under the owner's delegation. Run T2. Clone the local commit to `~/sandbox/EPICS-env`, write the line `INSTALL_LOCATION=<sandbox>/epics` to its `configure/CONFIG_SITE.local`, with `<sandbox>` as `readlink -f ~/sandbox` prints it (`docs/procedures/release-procedure.md`, Test machines), and build the whole distribution there with `tools/module-check/guest-baseline.bash`, without `--rebuild` (`GUEST_CHECKOUT` names the clone). Write the log to `work/base-bump/<label>-debian13.log` (`docs/procedures/module-bump-procedure.md`, The checks). Then run T7, the four site-fix checks T3 to T6 with their controls, T9, and the two proofs T16 and T17, in this order. The site-fix checks need three builds of EPICS Base alone in a scratch clone of the source of `R7.0.11` under `work/tmp/m7-control`, each from a clean tree and with the make variables of T6: (a) the site patches applied and `python` blocked, (b) the site patches reverted and `python` blocked, which stops at the first link, and (c) the site patches reverted and `python` not blocked. Build (a) is the case of T6 and the second case of T3 to T5, (b) is the control of T6, and (c) is the control of T3 to T5; (a) and (c) differ in the patches and in the blocked `python`, which the build without the patches needs.
6. Tell `LAB-EPICS-env` that the build of measComp `c5f4c30` for the session of M35 is made from a commit of this repository that does not hold this move, so that it stays on Base 7.0.10 (M35, Dependencies And Decisions), or read there that it was told. After telling it, write the date of the notice in that paragraph of M35 and in the entry point, in place of the sentences that say it has not been told. Then push under the owner's delegation. The pushed tip is the candidate: the test machines fetch it from origin (`docs/procedures/release-procedure.md`, step 6).
7. Verify on the Rocky Linux 8.10 test machine. The guest is new, and its preparation is done (2026-12-18T09:34Z to 09:45Z, logs `work/base-bump/prepare-packages-rocky8.log` and `prepare-tools-rocky8.log`): the host packages of the step `Install required packages` of `.github/workflows/rocky8.yml` with `pkg_automation` at `b693893`, one reboot into the kernel `4.18.0-553.200.1.el8_10`, and the tools of the suite (`gawk`, `expect`, `strace`, `socat`, `shellcheck`); it is not repeated. Read `ls <sandbox>` there (`<sandbox>` is `~/sandbox` unless the owner names another place); the home of the guest held no checkout on 2026-12-18, and the owner is asked before an `EPICS-env`, `uldaq-env` or `open62541-env` checkout that exists by then is moved aside, because `make init` skips a source directory that exists. Check the free inodes of `/tmp` with `df -i /tmp`. Clone the candidate to `<sandbox>/EPICS-env`, write `INSTALL_LOCATION=<sandbox>/epics` to its `configure/CONFIG_SITE.local`, build with `tools/module-check/guest-baseline.bash conf.rocky8`, without `--rebuild`, write the log to `work/base-bump/<label>-rocky8.log`, and run T8, T10 and the site-fix checks T3 to T5 on the installed Base, without their controls.
8. Read the six OS workflows, the workflows `Linter Run` and `Deploy Docs`, and the macOS workflow on the pushed candidate (T13, T15).
9. Record. Write the result of each claim as Passed, Failed or Incomplete in Verification Results, each number and identifier read from the retained output when it is written. Copy into the Evidence cells of T7 and T8 the last line of the build log and its `Patching` lines of `pvxs-src`: `work/` is not tracked, and M8 reads these lines from this row (D69). Leave both trees in place for M8. Record each difference found between the skill `patch` and the repository with its outcome, tell the `dev-env` session, and list for the owner the parts of `docs/procedures/upstream-fix-carry-procedure.md` that the skill alone served.

##### Test Plan

Objective: the move of the Base pin to `tags/R7.0.11` leaves a distribution that builds on Debian 13 and on Rocky Linux 8.10, keeps the behaviour that the loader suite accepted before the move, and keeps the fixes of the five site patches.

Claims, each judged by itself as Passed (all of its evidence is present and agrees), Failed (a violation is observed) or Incomplete (evidence is missing or unusable); a confirmed violation stays when other evidence is missing:

- C1: the patch set fits `R7.0.11`: every dropped carry fix is in its source, and every patch that stays applies, reverts and applies again (T1, T2, T14).
- C2: the four fixes of the site patches that act on Linux still hold on `R7.0.11` (T3 to T6). T3 to T5 run on the installed Base and on build (a) of step 5, and T6 on build (a); each has a control on EPICS Base built without the site patches, which must show the defect that `patch/README.md` records for the patch.
- C3: the whole distribution builds against EPICS Base 7.0.11 and the installed tree is sound (T7, T8).
- C4: the behaviour that the loader suite accepted before the move still holds (T9, T10).
- C5: the documents and the version texts agree with the pin (T11, T12).
- C6: the six OS workflows pass on `x86_64`, the workflows `Linter Run` and `Deploy Docs` pass, and the macOS workflow passes with the re-based Darwin patch (T13, T15).

Identity of each built tree, recorded when its run starts and read from the object itself: the commit of this repository (`git rev-parse HEAD` in the checkout), the commit of `epics-base-src`, the names and the SHA-256 of the Base patch files applied, the two vendor tags of `configure/RELEASE`, and the facts that `docs/procedures/release-procedure.md` (Test machines) names for a baseline: the OS point release, the kernel, the compiler version, the number of entries of the installed `modules` directory, and the `ALL` count of the first `SO` line of `make check.deps`.

Not run by this plan, and so not claimed: the `aarch64` entries of the workflows, which run once a month and on a manual run; a Debian 13 guest, because the local host takes its place; a run of the Darwin patch on a macOS machine, because there is none, so its fix is shown by the macOS workflow alone.

Size: 15 checks (T1 to T15), 4 controls (T3 to T6), 2 proofs that a changed check can fail (T16, T17), 2 builds of the whole distribution (the local host and the Rocky Linux 8.10 machine), and 3 builds of EPICS Base alone in the scratch clone (step 5). T16 ends with one more run of one suite script; no other rerun is planned.

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Patch premise | `gh api repos/epics-base/epics-base/compare/R7.0.11...<merge commit>` for each of the 17 pull requests and for `b2d2758`; for each of the 22 files `patch/7.0.10-*.p0.patch`, `patch --dry-run` forward and in reverse with the options of the Base apply rule on a clean copy of the source of `R7.0.11`, the 18 carry patches also in the reverse of the apply order on one copy; and the upstream diff of the lines of each hunk that does not reverse or that applies in both directions | local checkout | every compare reports `behind` or `identical`; every carry patch is shown as contained in `R7.0.11` or is named as re-based with its reason; and every site patch applies forward without a failed hunk |
| T2 | Patch round trip | `tools/module-check/guest-roundtrip.bash <local commit> "" ~/sandbox` with `EPICS_ENV_REPO` set to the path of the local checkout, so that the clone is made before the push; then, in the clone `~/sandbox/EPICS-env-roundtrip`, `make patch` once more with the `INSTALL_LOCATION` that the script gave its make calls (`<clone>/roundtrip-install`) | local Debian 13 host | the script prints `init rc=0`, `patch rc=0`, `revert rc=0` and `status lines in all trees: 0` and ends with status 0; its `roundtrip-patch.log` has one `Patching epics-base-src` line for every Base patch file that `make patch` applies on Linux, in name order; the second `make patch` ends with status 0; no `.orig` or `.rej` file exists in `epics-base-src` |
| T3 | Site fix | the reproduction of `7.0.11-site01-dbyacc-eof` in `patch/README.md` (a `.dbd` that ends inside an open construct, loaded by `softIoc`), on the installed Base and on build (a) of step 5; control: the same commands on build (c) | Debian 13 host, both cases and the control; Rocky Linux 8.10 machine, the installed Base only | with the patch `softIoc` prints `ERROR: syntax error` and ` at end of input` and does not end with status 139; the control ends with status 139 |
| T4 | Site fix | the reproduction of `7.0.11-site02-dbstatic-device-menu` in `patch/README.md` (a field that a record type without `device()` entries does not have); cases and control as in T3 | Debian 13 host, both cases and the control; Rocky Linux 8.10 machine, the installed Base only | with the patch the loader errors and `Failed to load` are printed and the run ends without a fault; the control ends with status 139 |
| T5 | Site fix | the reproduction of `7.0.11-site03-lsi-udf` in `patch/README.md` (a `lsi` with `DTYP="Soft Channel"` that reads from a link that is not a constant, then a read of its `UDF`); cases and control as in T3 | Debian 13 host, both cases and the control; Rocky Linux 8.10 machine, the installed Base only | with the patch `UDF` is 0 after the read, `LEN` is 64 (the 63 characters and the terminating NUL) and `STAT` is `NO_ALARM`; the control reads `UDF` 1 and the same `LEN` and `STAT` |
| T6 | Site fix | build (a) of step 5: the reproduction of `7.0.11-site04-makerpath-perl` in `patch/README.md` (a `python` and a `python3` that exit with status 99 first on `PATH`, and `make LINKER_USE_RPATH=ORIGIN LINKER_ORIGIN_ROOT=<root>` with `INSTALL_LOCATION=<root>/base` in the Base source, `<root>` under `work/tmp/m7-control`) with the four site patches applied, then `make -C test/tools runtests`; control: build (b), the same build with the site patches reverted | Debian 13 host | with the patches Base builds and the test file `makeRPath.plt` passes; the control stops at the first link |
| T7 | Build, identity and installed tree | `tools/module-check/guest-baseline.bash` without `--rebuild` in `~/sandbox/EPICS-env` at the local commit, with the install location of step 5; the identity values of the tree; then `LC_ALL=C make exist LEVEL=1`, `make check.deps` and `make check.env` in that checkout | Debian 13 host | the last line of the build is `BUILD-END rc=0`, the install location lies under `<sandbox>/epics` and ends in `7.0.11`, `epics-base-src` is at the commit of the tag `R7.0.11`, the patch files applied are the Base patch files that stay for Linux (step 2), and the three checks end with status 0 |
| T8 | Build, identity and installed tree | the method of T7 on the pushed candidate, with `conf.rocky8` | Rocky Linux 8.10 test machine | the expected result of T7 |
| T9 | Loader suite | `tools/module-check/guest-suite.bash` with every script on the tree of T7 | Debian 13 host | `minimal IOC exit=0`, `iocRun lines: 1`, `run_all rc=0` and `FAIL lines: 0`, with the counts of the Expected results table of `examples/iocsh/tests/README.md`; its script `verify_install_metadata` finds `base=7.0.11` for every installed module |
| T10 | Loader suite | `tools/module-check/guest-suite.bash` with every script on the tree of T8 | Rocky Linux 8.10 test machine | the expected result of T9 |
| T11 | Documents | `git grep -n -F '7.0.10'` over the tracked files outside `docs/archive`, `docs/source-inventory-1.5.0.tsv` and this register; a list of every name of the form `<version>-...p0.patch` in the tracked documents outside `docs/archive`, `docs/CLOSED_DOORS.md` and this register, compared with the files under `patch/`; the command of step 6 of `docs/maintainer/procedures/carry-upstream-fix.md` run in `epics-base-src` of the local checkout, which holds the commit `b2d2758` whatever revision is checked out there, with its output compared by `cmp` with the output of `git show 1.5.0:patch/7.0.10-01-b2d2758-putnotify-type-check.p0.patch`; and `mdbook build docs` | local checkout | every remaining line records history and none names `7.0.10` as the pinned or installed version; every listed name is a file under `patch/`, is named as an example of the naming form, or is the file of the tag `1.5.0` in the worked example; `cmp` ends with status 0; the book builds without a warning |
| T12 | Summary agreement | the three counts of the Verification section of `docs/procedures/upstream-fix-carry-procedure.md` for the carry track and for the site patches of EPICS Base | local checkout | the three numbers of each agree, and no file, row or subsection named `7.0.10-` remains |
| T13 | CI | the pushed candidate | the six OS workflows, `x86_64` entries, the workflow `Linter Run` (`.github/workflows/linter.yml`), which checks the changed Bash scripts, and the workflow `Deploy Docs` (`.github/workflows/docs.yml`), which publishes the changed book | all end with success |
| T14 | Darwin patch, static | on a clean copy of the source of `R7.0.11`: the SHA-256 of `configure/os/CONFIG.darwinCommon.darwinCommon`, then `patch/darwin/7.0.11-site05-dylib-runpath.p0.patch` applied, reverted with `tools/revert_patch.bash` and applied again, with the options of the Base apply rule; and the added and removed lines of the new file compared with those of the file of the old pin | local checkout | each step ends with status 0 without a failed hunk or an offset; after the revert the SHA-256 is the recorded one; no `.orig` or `.rej` file exists; the added lines are those of the old file, and the one removed line is the `-install_name` line of `R7.0.11` |
| T15 | CI, macOS | the pushed candidate | the workflow `macOS installed IOC` (`.github/workflows/macos-base.yml`) | the run ends with success, and its log has the `Patching epics-base-src` line of `7.0.11-site05-dylib-runpath.p0.patch` |
| T16 | Proof that a check can fail | after T9: `examples/iocsh/tests/run_all.bash verify_install_metadata` with `IOCSH_TEST_REPO` as `~/sandbox/EPICS-env`, `IOCSH_TEST_TREE` as the installed tree of Base 7.0.10 under `~/epics` of the local host, `IOCSH_TEST_OUT` as `~/sandbox/m7-t16/logs`, and the environment of that tree sourced from its `setEpicsEnv.bash` as `guest-suite.bash` does; then `tools/module-check/guest-suite.bash` with the log directory `~/sandbox/m7-t16/after` and the one script name `verify_install_metadata` on the tree of T7 | Debian 13 host | the first run fails, and the line of every module in its `modules.txt` names `record:base=7.0.11` and `conf:base=7.0.11`; other pairs may fail with them, because that tree was built from the tag `1.5.0`; a pass means the check cannot tell the two Base versions apart, and C4 is then Incomplete. The second run prints `run_all rc=0` and `FAIL lines: 0`: the script runs `make install` in the checkout, and the tree of T7 must be as T9 left it |
| T17 | Proof that a check can fail | in `~/sandbox/EPICS-env`, after T16: record the SHA-256 of the output of `git -C epics-base-src diff --no-prefix`; move the file of `7.0.11-site04-makerpath-perl` from `patch/` to `~/sandbox/m7-t17/`; run `tools/module-check/guest-suite.bash` with the log directory `~/sandbox/m7-t17/logs` and the one script name `verify_make_rules` (`run_all.bash` adds `.bash`); move the file back; record the SHA-256 again | Debian 13 host | the check that counts the Base patches fails with the number it read, one less than the number of files that stay for Linux; the checks of the reverted Base source and of the site patch names may fail with it, and no check outside the section of the patch round trip fails; the two SHA-256 values are the same and `git status --short -- patch` prints nothing after the file is back |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-18T09:16Z to 09:17Z | local Debian 13 host, `gh api` and a scratch clone of `epics-base` at `9d60f8d` (tag `R7.0.11`) | Passed | The compare of each of the 17 merge commits and of `b2d2758` with `R7.0.11` reports `behind`. On the clean source 14 carry patches reverse and fail forward; `pr0837`, `pr0870` and `pr0934` fail in both directions; `pr0919` succeeds in both; each of the four site patches applies forward and fails in reverse. In the reverse of the apply order on one copy 15 of 18 reverse, and `pr0934` stops at hunk 4 (line 294), `pr0870` at hunk 1 (line 119) and `pr0837` at hunk 2 (line 788). The source holds the fix at each of these places: `epicsString.c` line 237 has the changed condition and `epicsString.h` line 124 says `until 7.0.11` where the patch says `until UNRELEASED`; `macCore.c` lines 795 to 799 hold the block that hunk 2 adds, below a comment that was reworded; `camessage.c` has no `Wrote string` line, and its line 305 reads `pciu->dbch` where the patch context reads `(void *)&pciu->dbch`; in `dbConvert.c` `putUInt64String` (lines 1531 and 1536) calls `cvtUInt64ToString`, and the place where the hunk of `pr0919` also applies is `putUlongString` (lines 1459 and 1464). Outcome of the 23 patches: the 18 carry patches are dropped; `site01` to `site04` are kept under the names of the new pin; the Darwin patch `site05` is re-based (T14). Logs: `work/base-bump/t1-compare.log`, `t1-dryrun.log`, `t1-hunks.log` |
| T2 | 2026-12-18T16:25Z to 16:30Z | local Debian 13 host, fresh clone `~/sandbox/EPICS-env-roundtrip` of the local commit `21ef507` (`EPICS_ENV_REPO` set to the local checkout) | Passed | `guest-roundtrip.bash` printed `init rc=0`, `src trees: 38`, `patch rc=0`, `Patching lines: 26`, `revert rc=0`, `status lines in all trees: 0` and `ROUNDTRIP-DONE 21ef50710c77ce6a4e4cc2b72cbdb91fcd71da7d`, and ended with status 0. Its `roundtrip-patch.log` has four `Patching epics-base-src` lines, `7.0.11-site01-dbyacc-eof`, `site02-dbstatic-device-menu`, `site03-lsi-udf` and `site04-makerpath-perl`, in that order. The second `make patch` with the install location of the script ended with status 0 and printed the same four lines; `epics-base-src` is at the tag `R7.0.11` and holds no `.orig` or `.rej` file. The first six lines of `roundtrip-patch.log` are the sample output of step 3 of `docs/src/tutorial/first-environment.md`. Log: `work/base-bump/patch-round-trip-debian13.log` |
| T3 | 2026-12-18T16:37Z (scratch builds) and 17:00Z (installed Base) | Debian 13 host; Rocky Linux 8.10 test machine (2026-12-18T23:55Z, the installed Base only) | Passed | On the installed Base and on build (a) `softIoc` prints `ERROR: syntax error` and ` at end of input` and ends with status 0; on build (c) it ends with status 139. The IOC shell colours its output, so the lines are read with the colour codes removed; the first run of the driver did not remove them and counted no `ERROR: syntax error` line (log kept as `site-fix-a-debian13-run1-driver-defect.log`). Logs: `work/base-bump/site-fix-installed-debian13.log`, `site-fix-a-debian13.log`, `site-fix-c-debian13.log` Rocky Linux 8.10 test machine, installed Base of T8, 2026-12-18T23:55Z, log `work/base-bump/r7.0.11/site-fix-installed-rocky8.log`: `softIoc` prints one `ERROR: syntax error` line and one ` at end of input` line and ends with status 0. |
| T4 | 2026-12-18T16:37Z and 17:00Z | Debian 13 host; Rocky Linux 8.10 test machine (2026-12-18T23:55Z, the installed Base only) | Passed | On the installed Base and on build (a) the loader errors and `Failed to load` are printed and `softIoc` ends with status 2, without a fault; on build (c) it ends with status 139. Logs as for T3 Rocky Linux 8.10 test machine, installed Base of T8, 2026-12-18T23:55Z, log `work/base-bump/r7.0.11/site-fix-installed-rocky8.log`: the loader errors and one `Failed to load` line are printed and `softIoc` ends with status 2, without a fault. |
| T5 | 2026-12-18T16:37Z and 17:00Z | Debian 13 host; Rocky Linux 8.10 test machine (2026-12-18T23:55Z, the installed Base only) | Passed, with the expected `LEN` of 64 (Dependencies And Decisions) | On the installed Base and on build (a) `public.UDF` is 0, `LEN` is 64 and `STAT` is `NO_ALARM`; on build (c) `UDF` is 1, `LEN` is 64 and `STAT` is `NO_ALARM`. Logs as for T3 Rocky Linux 8.10 test machine, installed Base of T8, 2026-12-18T23:55Z, log `work/base-bump/r7.0.11/site-fix-installed-rocky8.log`: `public.UDF` is 0, `LEN` is 64 and `STAT` is `NO_ALARM`. |
| T6 | 2026-12-18T16:30Z to 16:35Z | Debian 13 host, three scratch clones of `epics-base` at `9d60f8d` under `work/tmp/m7-control` | Passed | Build (a), with the four site patches and a `python` and `python3` that exit with status 99 first on `PATH`, ends with status 0, installs `makeRPath.pl`, and `make -C test/tools runtests` prints `makeRPath.t .. ok` and `Result: PASS` (101 tests in 2 files). Build (b), without the patches and with the same block, stops with status 2 at `python .../makeRPath.py failed.  Stop.` in the first link of libcom. Build (c), without the patches and without the block, ends with status 0. Logs: `work/base-bump/control-builds.log`, `control-a-build.log`, `control-a-runtests.log`, `control-b-build.log`, `control-c-build.log` |
| T7 | 2026-12-18T16:30Z to 17:00Z | Debian 13 host (Debian 13.8, kernel `6.12.111+deb13-amd64`, GCC 14.2.0), `~/sandbox/EPICS-env` at `21ef507` | Passed | The last line of the build log is `BUILD-END rc=0`. The install location is `<sandbox>/epics/1.5.0/debian-13/7.0.11`; `epics-base-src` is at `9d60f8d` (tag `R7.0.11`); the Base patch files applied are `7.0.11-site01` to `site04` (sha256 `2872c8e7e0488b33`, `8c222924b5bef553`, `5be99750f78e0ee7`, `d9bd017ec6618ec2`); the vendor tags are `1.2.2-2` and `1.3.15-2`. `LC_ALL=C make exist LEVEL=1`, `make check.deps` and `make check.env` end with status 0; the installed `modules` directory has 75 entries, and the first `SO` line of `check.deps` reads 0 of 80. The build log has no `error:` line. The `Patching` lines of `pvxs-src` in the build log, for M8: `Patching pvxs-src with the file : <checkout>/patch/1.5.3-01-7176098-single-put-marked-value.p0.patch` and `Patching pvxs-src with the file : <checkout>/patch/1.5.3-02-96345dd-tcp-listener-backlog.p0.patch`. The tree was built at `21ef507`; the later commit `175b55c` changes `patch/README.md` and this register alone. Logs: `work/base-bump/build-debian13.log`, `installed-tree-exist-debian13.log`, `installed-tree-deps-debian13.log`, `installed-tree-env-debian13.log` |
| T8 | 2026-12-18T23:34Z to 23:55Z | Rocky Linux 8.10 test machine (Rocky Linux 8.10, kernel `4.18.0-553.200.1.el8_10.x86_64`, GCC 8.5.0, 2 processors), `~/sandbox/EPICS-env` at the pushed candidate `ffefbf0` | Passed | The build with `conf.rocky8` ends with `BUILD-END rc=0` (the build line of the log; the `END=` line of the caller and the `rc=0` line of `guest-run.bash` follow it), and the log has no `error:` line. The install location is `<sandbox>/epics/1.5.0/rocky-8.10/7.0.11`; `epics-base-src` is at `9d60f8d` (tag `R7.0.11`); the Base patch files applied are `7.0.11-site01` to `site04`, with the sha256 values of T7; the vendor tags are `1.2.2-2` and `1.3.15-2`. `LC_ALL=C make exist LEVEL=1`, `make check.deps` and `make check.env` end with status 0; the installed `modules` directory has 75 entries, and the first `SO` line of `check.deps` reads 0 of 80. The `Patching` lines of `pvxs-src` in the build log, for M8: `Patching pvxs-src with the file : <checkout>/patch/1.5.3-01-7176098-single-put-marked-value.p0.patch` and `Patching pvxs-src with the file : <checkout>/patch/1.5.3-02-96345dd-tcp-listener-backlog.p0.patch`. Deviations: the logs are in `work/base-bump/r7.0.11/` and not in `work/base-bump/`, which holds logs of earlier work under the same names; the first clone of 2026-12-18T22:00Z failed because the name server of the guest network did not answer the guest (`checkout-rocky8.log`), and the guest resolved names again at 23:33Z, by a cause that this session did not observe, with the guest unchanged. Logs: `probe-rocky8.log`, `checkout-run2-rocky8.log`, `build-rocky8.log` and `installed-tree-rocky8.log` in that directory |
| T9 | 2026-12-18T17:01Z to 17:20Z (first run) | Debian 13 host, the tree of T7, log directory `~/sandbox/iocsh-tests/base` | Failed | `minimal IOC exit=0`, `iocRun lines: 1`, `run_all rc=1` and `FAIL lines: 2`. The two failed checks are in `verify_docs_and_tools` (`SUMMARY ok=4 fail=2`): "the five tools resolve where the page says" and "the show-mode output equals the documented output"; the other 15 scripts with a count end with `fail=0`, and `verify_install_metadata` (13 of 13) finds `base=7.0.11`. Cause, read on 2026-12-18: both checks compare the output with text of `docs/src/procedures/set-up-shell.md`, and the commit `2ecde17` of 2026-12-11 (the macOS installation pages) replaced `linux-x86_64` in that text with `<arch>` and reworded the sentence that the second check looks for, from "For the minimal example of the repository the output is as follows" to "For the Linux statistics example the output is as follows"; the paragraph and its output block are still on the page, and the script was not changed with it. The text of the page at `1bdbf90`, before the Base move, gives the same two differences, so the failure does not come from the move. Log: `work/base-bump/consumers-debian13.log` |
| T9 | 2026-12-18T21:53Z (second run, the corrected script alone) | Debian 13 host, the tree of T7, sandbox checkout at `ffefbf0`, log directory `~/sandbox/iocsh-tests/base-docs-run2` | Passed | `guest-suite.bash` with the one script `verify_docs_and_tools`: `minimal IOC exit=0`, `iocRun lines: 1`, `SUMMARY ok=6 fail=0`, `run_all rc=0` and `FAIL lines: 0`. With the first run, in which the other scripts ended with `fail=0`, every script of the suite has passed on this tree; the scripts other than this one were not run again, because the commits after the first run change this script, `patch/README.md` and this register alone. After the first run the installed `modules` directory has 77 entries: the suite leaves the two version directories `asyn-66bafcd` and `linStat-1.1.1` beside the 75 of T7. Log: `work/base-bump/consumers-debian13-run2-docs-and-tools.log` |
| T10 | 2026-12-18T23:55Z to 2026-12-19T00:10Z | Rocky Linux 8.10 test machine, the tree of T8, sandbox checkout at `ffefbf0`, log directory `~/sandbox/iocsh-tests` | Passed | `guest-suite.bash` with every script: `minimal IOC exit=0`, `iocRun lines: 1`, `run_all rc=0` and `FAIL lines: 0`. The 16 scripts with a count end with `fail=0` (488 checks pass), `verify_install_metadata` with 13 of 13 and `verify_docs_and_tools` with 6 of 6 among them, and the three scripts without a count end with status 0. After the run the installed `modules` directory has 77 entries, as on the Debian 13 host. Log: `work/base-bump/r7.0.11/consumers-rocky8.log` |
| T11 | 2026-12-18T09:51Z (second run, after the second-person pass changed five pages; the first run of 09:40Z passed with 44 lines in 10 files) | local checkout with the changes of step 4, `mdbook` of the local host | Passed | 48 lines in 14 tracked files outside `docs/archive`, `docs/source-inventory-1.5.0.tsv` and this register still name `7.0.10`: `ChangeLog.md`, `configure/RULES_PATCH`, `docs/CLOSED_DOORS.md`, one design document of the `makeRPath` port, `upstream-patch-carry.md`, `carry-upstream-fix.md`, the measComp fix record, `upstream-fix-carry-procedure.md` and `patch/README.md`, which record a release, a test or a behaviour of that version, and five example paths that name the tree of a release that shipped Base 7.0.10 (`1.4.0` or `1.5.0`) in `examples/commonIocsh/tests/common.sh` and `t3_run.sh`, `examples/iocsh/tests/README.md`, `run-loader-verification-suite.md` and `tools/makerpath/scenario_makeRPath.pl`. None names it as the pin or the installed version of this tree. Of the 23 patch file names in the documents and scripts, 20 are files under `patch/`, two are examples of the naming form in `upstream-fix-carry-procedure.md` (`7.0.10-pr0817-mbbi-cosv-aftc`, `1.5.2-03-7490286-pvalink-seq-point`), and one is the file of the tag `1.5.0` in the worked example. The command of step 6 of `carry-upstream-fix.md` gives the bytes of that file (`cmp` status 0). `mdbook build docs` ends with status 0 and no warning line. Logs: `work/base-bump/t11-documents.log`, `t11-mdbook.log` |
| T12 | 2026-12-18T09:51Z (second run, same numbers as the run of 09:40Z) | local checkout with the changes of step 4 | Passed | Carry track of EPICS Base: 0 files, 0 table rows and no section. Site patches: 4 files, 4 subsections and the heading `epics-base 7.0.11 site patches (4)`. No file under `patch/` or `patch/darwin/` and no row or subsection of `patch/README.md` is named `7.0.10-`. Log: `work/base-bump/t12-summary.log` |
| T13 | 2026-12-18T23:31Z (first reading) and 2026-12-19T02:01Z (after the second attempt of Debian 12) | the six OS workflows and the workflows `Linter Run` and `Deploy Docs`, runs of `ffefbf0` | Passed | Seven of the eight ended with `success`: Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04, `Linter Run` and `Deploy Docs`. The run of Debian 12 (50397084771) ended with `failure` in the step `Install required packages`, before any step of this repository built: the clone of `open62541-env` stopped with `SSL connection timeout`. The run shows nothing about the change. The owner started the failed job again (second attempt, 2026-12-19T01:41Z), and it ended with `success` at 01:59Z (read at 02:01Z), so the eight workflows have ended with `success` for `ffefbf0`. Read with `gh run list --commit ffefbf0cf8f8b040bc76154201297e897172eb85` and the log of the job |
| T14 | 2026-12-18T09:37Z | local Debian 13 host, scratch clone of `epics-base` at `9d60f8d` (tag `R7.0.11`) | Passed | The re-based file (sha256 `c1b256d756a436f1`) applies, is reverted by `tools/revert_patch.bash` and applies again, each with status 0 and without an offset or a failed hunk; the SHA-256 of `configure/os/CONFIG.darwinCommon.darwinCommon` after the revert is the one recorded before (`607b0e73...`); no `.orig` or `.rej` file. Its nine added lines and its changed `-install_name` line are those of the file of the old pin; the hunk now lies below the two `FLAT_NAMESPACE` lines of `R7.0.11`. Log: `work/base-bump/t14-darwin-static.log` |
| T15 | 2026-12-18T23:31Z (first reading) and 2026-12-19T09:11Z (after the second attempt) | the workflow `macOS installed IOC`, run 50397084897 of `ffefbf0` | Passed | The job was cancelled after 15 minutes with the annotation `The job was not acquired by Runner of type hosted even after multiple attempts`; no step ran. The owner started the job again (second attempt, 2026-12-19T01:42Z), and it ended with `success` at 02:06Z (read at 09:11Z) on the runner image `macos-15-arm64`. Its log holds five `Patching epics-base-src` lines, for `7.0.11-site01` to `site04` and for `patch/darwin/7.0.11-site05-dylib-runpath.p0.patch`, and every script of the step `Run installed loader and simulator tests` ends with `fail=0`. Read from the log of the job 155590669455 |
| T16 | 2026-12-18T21:53Z to 21:57Z | Debian 13 host, sandbox checkout at `ffefbf0`; the installed tree of Base 7.0.10 of the release 1.5.0 (installed from `0752183b`), then the tree of T7 | Passed | Against the Base 7.0.10 tree `run_all rc=1` and `SUMMARY ok=8 fail=5`: the script prints `Base 7.0.11 arch linux-x86_64`, and each of the 38 lines of its `modules.txt` names `record:base=7.0.11` and `conf:base=7.0.11`, none ends with `ok`, so the check "37 modules agree with the effective configuration" fails for the Base version. The other four failed checks are "37 modules inspected" (that tree holds 38) and three that compare installed loader tools with the source of the checkout, which differ because that tree was built from the tag `1.5.0`. The run on the tree of T7 afterwards prints `SUMMARY ok=13 fail=0`, `run_all rc=0` and `FAIL lines: 0`, and `make check.deps` ends with status 0. Logs: `work/base-bump/t16-metadata-proof.log`, `t16-metadata-after.log` |
| T17 | 2026-12-18T21:58Z | Debian 13 host, sandbox checkout at `ffefbf0`, log directory `~/sandbox/m7-t17/logs` | Passed | With the file of `7.0.11-site04-makerpath-perl` held out of the glob, `verify_make_rules` ends with `SUMMARY ok=30 fail=3` and `run_all rc=1`: "4 Base patches apply" fails with `got [3] expected [4]`, and the two checks named beforehand fail with it ("the reverted Base source differs only in the two files of make conf" and "the site patches apply last, in name order"); no check outside the section of the patch round trip fails. The SHA-256 of `git -C epics-base-src diff --no-prefix` is `8adc51f3...` before and after, and `git status --short -- patch` prints nothing after the file is back. Deviation in the method: the file was not moved to `~/sandbox/m7-t17/` but renamed inside the sandbox clone with `git mv` to a name that the glob does not match, and renamed back, because the session may not move a file out of that clone; the effect on the glob is the same. Log: `work/base-bump/t17-count-proof.log` |

Claims, from the rows above (2026-12-19):

- C1: Passed (T1, T2, T14).
- C2: Passed (T3 to T6, each with its control on the Debian 13 host; T3 to T5 also on the installed Base of the Rocky Linux 8.10 test machine).
- C3: Passed (T7, T8).
- C4: Passed (T9 with its second run of the corrected script, T10).
- C5: Passed (T11, T12).
- C6: Passed (T13, T15, the Debian 12 and the macOS runs in their second attempt).

Use of the skill `patch` (D48). The skill was used at `dev-env` commit `71d5b6c`; its directory is unchanged up to `571d84e`, read on 2026-12-19, and `check-copy.bash` reports `same a327a96e6a567e11` for `tools/revert_patch.bash` on that day. Three differences between the skill and the repository were found; each is in the page of the skill for this repository (`references/epics-env.md`), the repository is correct in each, and the `dev-env` session `OFFICE-dev-env` was told on 2026-12-19:

1. The page says that the Base family holds patches that touch the same lines. After the move the family is the four site patches and the Darwin patch, and the five files change nine different source files, none in common.
2. The page names `patch/7.0.10-pr0890-makerpath-failhard.p0.patch` and `patch/7.0.10-site04-makerpath-perl.p0.patch` in its clause on a new Base version. The first is dropped, because `R7.0.11` holds its fix, and the second is `patch/7.0.11-site04-makerpath-perl.p0.patch`. The check that the clause asks for was done: T6, and `make check.deps` in T7 and T8.
3. The page gives the glob of the Base family as `patch/$(SRC_VER_BASE)-*.p0.patch` alone. `base_patches` in `configure/RULES_FUNC` adds `patch/darwin/$(SRC_VER_BASE)-*.p0.patch` on Darwin, since the commit `5142e65` of 2026-12-10.

The condensed copy of the carry procedure in the skill was last compared with the document at `30c6919`. Since then the document changed in two places, both in the commit `21ef507`: the example file name of the site patch row of its naming table (`7.0.11-site01-dbyacc-eof.p0.patch`), a part that the copy holds with the old name, and the sentence of the Bump obligation, a part that the copy does not hold. `OFFICE-dev-env` was told with the differences.

The premise of `docs/CLOSED_DOORS.md` K21 names the EPICS Base family as the one that the apply tool of the skill cannot serve, on the evidence of two patches of the 7.0.10 carry set that are dropped now. The apply tool was not run on the patches of the new pin, and K21 is unchanged; whether it is examined again is the owner's decision.

The parts of `docs/procedures/upstream-fix-carry-procedure.md`, for the owner's decision:

- Served by the skill alone in this item: none. The skill served with its own procedure (the dry run of each patch against the new pin, the revert through the tool, the checks after a patch change, the retirement when the pin moves), with its page for this repository and with the check of the copy of the revert tool; its condensed copy of the document was not opened.
- Read in the document and applied: Patch generation (the naming table, whose site patch example was changed), Verification (T2, T14, and the three counts of T12) and Bump obligation (whose sentence on a book example was changed). The skill holds a copy of the first and of the first four rules of the second, and no copy of the third.
- Read with the whole document and not applied in this item: Roles, Working layout, the Stages 1 to 6, Wiring, Record discipline, the Patch-set summary table and Completion review. The stages select a carry set, which is the work of M43.

##### Closure Evidence

- Landing: the commits `21ef507` (the pin, the 18 removed carry files, the four renamed site patches, the re-based Darwin patch, the documents and `ChangeLog.md`), `175b55c` (the `LEN` value in `patch/README.md`), `ffefbf0` (the two checks of `verify_docs_and_tools.bash`) and `79ec9c8` (the record of the results) are on `origin/master`. After `git fetch` at 2026-12-19T09:49Z, `origin/master` is `79ec9c8b87496993db2378172bee55cfe2bb8f26`, and `git merge-base --is-ancestor` holds for each of the four. The assistant committed and pushed them under the commit and push delegations of the owner; the first three reached `origin/master` at 2026-12-18T21:59Z and the fourth at 2026-12-19T09:48Z.
- Completion criteria: the 18 carry patches are dropped, the four site patches renamed and the Darwin patch re-based (T1, T2, T14); EPICS Base and the whole distribution build from the new pin (T7, T8, T13, T15); the use of the skill `patch`, its commit, the three differences and the notice to `OFFICE-dev-env`, and the list of the parts of the carry procedure are in Verification Results.
- Open for the owner, outside the completion of this row: the decision on the parts of `docs/procedures/upstream-fix-carry-procedure.md`, and whether `docs/CLOSED_DOORS.md` K21 is examined again.
- Not covered: the `aarch64` jobs of the OS workflows, which a push to `master` does not start; T6 and the controls of T3 to T5 on Rocky Linux 8.10; the `Tested` rows of `7.0.11-site01`, `site02` and `site04` in `patch/README.md`, which name the tests on `R7.0.10` (the results on `R7.0.11` are in T3, T4 and T6 of this row).
- Test machines: the Debian 13 machine is the local host. The Rocky Linux 8.10 guest stays for M8, and no finished notice was sent; it is valid until 2026-12-20T08:00Z.
- Told: `LAB-EPICS-env` before the push of 2026-12-18 (M35, Dependencies And Decisions), and `OFFICE-dev-env` on 2026-12-19.

#### M8 - Re-examine pvxs with the Base move

Origin: 441e2e0 / M8
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

pvxs is pinned at `tags/1.5.3` with two patches, `1.5.3-01-7176098-single-put-marked-value` and `1.5.3-02-96345dd-tcp-listener-backlog`. The pin does not move with the Base move of M7 (D59), and the source of `R7.0.11` holds no pvxs, so neither patch file changes; the survey of the upstream fixes of pvxs, which `docs/procedures/upstream-fix-carry-procedure.md` joins to that of Base, is the work of M43 (D69). What the Base move can change for pvxs is whether it builds and runs on the new Base, and that is what this item checks.

##### Scope

Show that the two patches of the unchanged pin apply and revert in the repository after the Base move, and that the pvxs of the two trees that M7 built is the pinned version on the new Base and serves a PV.

Out of scope: module updates, a pvxs version change (M36), the survey of the upstream fixes of pvxs (M43), and the unit tests of pvxs itself.

##### Completion Criteria

- The pin stays `tags/1.5.3`, and each of its two patches applies, reverts and applies again in the repository after the Base move.
- pvxs builds on the Base of the new pin.
- Its patch work was done with the skill `patch`, the record names the commit of the skill that was used, and each difference found between the skill and the repository in this work is recorded with its outcome.

##### Dependencies And Decisions

D3, D39 and D40 apply. It waits for M7, and its patch work is recorded in this row (D48). D40 defers the item until the release starts, and a new dated decision then returns it to Not started. D49 started the release on 2026-11-28 and returned the item to Not started. D50 defers the item again on 2026-11-28, in the way of D4, together with M7, because the release keeps EPICS Base at `tags/R7.0.10` and the item has no work without the Base move; a new dated decision returns it to Not started. D68 returns the item to Not started on 2026-12-16; it waits for M7 and comes before M42. D69 (2026-12-17): the item starts when M7 is Complete and runs its checks on the trees that the builds of M7 / T7 and M7 / T8 leave on the Debian 13 host and on the Rocky Linux 8.10 test machine; it has no build of its own while the pin and the two patches stay. The pin stays `tags/1.5.3`, because the move to 1.5.4 is M36, which stays Deferred (D59).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-19, the owner in chat, for the plan and the checks of this detail as rewritten on that day after the plan review; the owner chose to run T1 to T3 again and not to read the results of M7 in their place
Implementation Authorization: 2026-12-19, the owner in chat, for the plan as accepted; each commit and each push needs its own delegation
Superseded Plan Artifacts: none

1. Prepare. Run `bash <skill directory>/scripts/check-copy.bash` of the skill `patch` in the repository root and record its line for `tools/revert_patch.bash` and the commit of the skill. Run `git fetch` and take `origin/master` as the candidate; record its commit. Read `work/guest-hosts.env` and check that the Rocky Linux 8.10 guest of M7 answers; it is valid until 2026-12-20T08:00Z, and when it is shut off or its time has passed, ask `OFFICE-cloud-provision` to start it again, and the run of step 3 on that machine does not start before the answer. Read `ls ~/sandbox` on both machines: the checkout `EPICS-env` and the tree under `epics` of M7 must be there, and they are not rebuilt.
2. Run T1 on the local host. The tool moves the clone `~/sandbox/EPICS-env-roundtrip` that M7 / T2 left into `~/sandbox/trash` before it makes its own.
3. Run T2 and T3 on each of the two machines, in one run of `tools/module-check/guest-suite.bash` with the two scripts. Write the output to `work/base-bump/pvxs/suite-debian13.log` and, through `tools/module-check/guest-run.bash`, to `work/base-bump/pvxs/suite-rocky8.log`.
4. Record. Write the result of each check and of each claim in Verification Results, each number and identifier read from the retained output when it is written, and record each difference found between the skill `patch` and the repository in this work with its outcome.
5. Commit under the owner's delegation and push. While the pin and the two patches stay, the commit holds this register only. Then record the landing in Closure Evidence.

##### Test Plan

Objective: after the move of the Base pin, the two patches of the unchanged pvxs pin still apply and revert in the repository, and the pvxs that M7 built on each test machine is the pinned version on EPICS Base 7.0.11 and serves a PV to its own client.

Claims:

- C1: the two pvxs patches apply, revert and apply again on the pinned source, from a fresh clone of the candidate (T1).
- C2: the installed pvxs of each tree is `1.5.3`, built against Base 7.0.11 with both patches applied (T2, with the `Patching` lines of `pvxs-src` that the Evidence cells of M7 / T7 and M7 / T8 hold; those lines are a premise read from that row, not a check of this item).
- C3: the minimal example IOC of each tree starts, and `pvxget` reads a PV from it (T3).

Size: 3 checks, 1 patch round trip on a fresh clone (about 5 minutes, 38 source trees), and 1 run of the loader suite with two scripts on each of the two machines. No build and no rerun is planned. M7 ran the same round trip at `21ef507` (M7 / T2) and the same two scripts on the same trees (M7 / T9, M7 / T10); the owner chose on 2026-12-19 to run them again in this item, as D69 words it.

Proof that a check can fail: no check is new or changed in this item. `verify_install_metadata` was seen failing on a tree of another Base version in M7 / T16, and the count of the `Patching` lines failed with one patch file held out in M7 / T17, there for the Base family.

Stop conditions: a check that fails is reported with its output and not run again; a guest that does not answer stops the run on that machine (step 1).

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Patch set | `tools/module-check/guest-roundtrip.bash <candidate> pvxs`, which clones the candidate to `~/sandbox/EPICS-env-roundtrip` and runs `make init`, `make patch` and `make patch.revert`; then, in that clone, `make INSTALL_LOCATION=<clone>/roundtrip-install patch.pvxs.commit.apply`. Output to `work/base-bump/pvxs/roundtrip-debian13.log` | local Debian 13 host | the tool ends with status 0 and prints `init rc=0`, `patch rc=0`, `Patching pvxs-src lines: 2`, `revert rc=0`, `pvxs-src 0`, `status lines in all trees: 0` and `ROUNDTRIP-DONE <candidate>`; `roundtrip-patch.log` names the two patch files in name order, and `roundtrip-revert.log` has one `Reverting applied patch` line for each; the apply after the revert ends with status 0 and names both files, and `pvxs-src` holds no `.orig` or `.rej` file |
| T2 | Installed pvxs | `tools/module-check/guest-suite.bash ~/sandbox/EPICS-env ~/sandbox/m8-suite/logs "" "verify_install_metadata verify_minimal_example"` (one run for T2 and T3); T2 reads the line of `verify_install_metadata`, and the `pvxs` line of `~/sandbox/m8-suite/logs/install_metadata/modules.txt` | Debian 13 host and Rocky Linux 8.10 test machine, the checkout and the tree of M7 / T7 and of M7 / T8 | `verify_install_metadata exit 0, SUMMARY ok=13 fail=0`, as in M7 / T9 and M7 / T10; the `pvxs` line names `1.5.3` and ends with `ok`, which the script writes only when the recorded version and Base version of the module equal the pins of the checkout (Base 7.0.11) |
| T3 | Runtime | the same run; T3 reads the lines of the minimal IOC and of `verify_minimal_example`, and `~/sandbox/m8-suite/logs/verify_minimal_example.log`, in which the script starts the minimal example IOC and runs `pvxget EPICSENV:MEM_FREE` | Debian 13 host and Rocky Linux 8.10 test machine, as T2 | `minimal IOC exit=0`, `iocRun lines: 1`, `verify_minimal_example exit 0`, one line `pvxget status 0` in `verify_minimal_example.log`, and the run ends with `run_all rc=0` and `FAIL lines: 0` |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-19T10:38Z to 10:43Z | local Debian 13 host, fresh clone `~/sandbox/EPICS-env-roundtrip` of the candidate `8324687` | Passed | `guest-roundtrip.bash` ended with status 0 and printed `init rc=0`, `src trees: 38`, `patch rc=0`, `Patching lines: 26`, `Patching pvxs-src lines: 2`, `revert rc=0`, `pvxs-src 0`, `status lines in all trees: 0` and `ROUNDTRIP-DONE 8324687a59edbc72127f6190442cb79ef571261b`. `roundtrip-patch.log` names `1.5.3-01-7176098-single-put-marked-value` and then `1.5.3-02-96345dd-tcp-listener-backlog`, and `roundtrip-revert.log` has one `Reverting applied patch` line for each, the second file first. The apply after the revert ended with status 0 and named both files (`ioc/iocsource.cpp`, `test/testqsingle.cpp` and `test/testqsingle.db` for the first, `src/serverconn.cpp` for the second); `pvxs-src` is at the tag `1.5.3` and holds no `.orig` or `.rej` file. Log: `work/base-bump/pvxs/roundtrip-debian13.log` |
| T2 | 2026-12-19T10:43Z to 10:46Z | Debian 13 host and Rocky Linux 8.10 test machine, the checkout (at `ffefbf0`) and the tree of M7 / T7 and of M7 / T8, log directory `~/sandbox/m8-suite/logs` | Passed | On each machine `verify_install_metadata exit 0, SUMMARY ok=13 fail=0`, and the `pvxs` line of `modules.txt` reads `pvxs 1.5.3 deps=0 libs=2 dbds=0 artifacts=6 buildids=4 record-format=2 ok`. The premise of C2 holds: the Evidence cells of M7 / T7 and M7 / T8 each hold `BUILD-END rc=0` and the two `Patching pvxs-src` lines. Logs: `work/base-bump/pvxs/suite-debian13.log`, `suite-rocky8.log` |
| T3 | 2026-12-19T10:43Z to 10:46Z | Debian 13 host and Rocky Linux 8.10 test machine, as T2 | Passed | On each machine `minimal IOC exit=0`, `iocRun lines: 1`, `verify_minimal_example exit 0`, one line `pvxget status 0` in `verify_minimal_example.log`, `run_all rc=0` and `FAIL lines: 0`. Logs as for T2 |

Claims, from the rows above (2026-12-19): C1 Passed (T1), C2 Passed (T2), C3 Passed (T3).

Use of the skill `patch` (D48). On 2026-12-19T10:38Z `check-copy.bash` reports `same a327a96e6a567e11` for `tools/revert_patch.bash`; `dev-env` is at `7f4cf45`, and the directory of the skill has no uncommitted change and was last changed in `a9ade15`, as in M7. The work used the check of the skill after a patch change (apply, revert without a leftover file, apply again) through `guest-roundtrip.bash`. No difference between the skill and the repository was found in this work; the three differences that M7 records concern the EPICS Base family. Prepared with `work/base-bump/pvxs/prepare-debian13.log` and `prepare-rocky8.log`: both machines hold the checkout and the tree of M7, and the Rocky Linux 8.10 guest answered.

##### Closure Evidence

- Landing: the commit `45813a5` (the plan as run, its acceptance and the results of T1 to T3; this register only, because the pin and the two patch files stay) is on `origin/master`. After `git fetch` at 2026-12-19T11:20Z, `origin/master` is `45813a531d1370e57e93d8bda0fc812219525098`. The assistant committed and pushed it under the commit and push delegations of the owner at 2026-12-19T11:03Z.
- Completion criteria: the pin stays `tags/1.5.3` and both patches apply, revert and apply again (T1); pvxs builds on the Base of the new pin in the two builds of M7 (M7 / T7, M7 / T8, and CI in M7 / T13), and the installed pvxs is the pinned version on Base 7.0.11 and serves a PV (T2, T3); the use of the skill `patch` and its commit are in Verification Results, and no difference was found.
- Not covered: the unit tests of pvxs itself on Base 7.0.11 (Scope), and the upstream fixes of pvxs after `1.5.3`, which M43 surveys.
- Test machines: the Rocky Linux 8.10 guest stays for M42 and M43, and no finished notice was sent; it is valid until 2026-12-20T08:00Z.

#### M9 - Update modbus to R3-5

Origin: 441e2e0 / M9
Identity History: none
GitHub Issue: #141 (https://github.com/jeonghanlee/EPICS-env/issues/141)
Status: Complete

##### Summary

The pin of modbus is `tags/R3-4` (version 3.4.0, `4a1276b`). The tag `R3-5` (`47d9c40`), the head of the upstream `master` on 2026-11-11, is 17 commits ahead. They add a `ResetStatistics` record, an optional `PINI`, `DESC` fields with empty defaults in the templates, and output of the expected and actual values of a CRC error, print the debug address in decimal, fix `std::min` on Windows, and update the asyn and base entries of the module's `configure/RELEASE`. modbus carries one downstream patch, `patch/3.4.0-01-4e39e7a-readfloat64array-debug-loop.p0.patch`, whose subject is the upstream commit `4e39e7a`. R3-5 contains that commit (observed 2026-11-29: the patch reverses on an export of R3-5 and no longer applies forward), so the bump retires the patch. The module `motor` names `build.modbus` in its `_DEPS` line and is rebuilt with it, and it is the only dependent in the source. The survey of the module bump procedure (stages 1 to 4, 2026-11-29) finds R3-5 equal to the upstream `master`, additions only in the public header `drvModbusAsyn.h` and no change of a symbol or signature, and the asyn and base entries of its `configure/RELEASE` equal to the asyn pin `tags/R4-46` and the Base pin `tags/R7.0.10` of this repository. Stage 5 is decided: IN, on 2026-11-30.

##### Scope

Judge the compatibility of R3-5 with the asyn and the Base pin `tags/R7.0.10` (D50), record the decision IN (2026-11-30), move the pin and its version value, and run the module cycle.

Out of scope: other module updates and a change of the asyn pin.

##### Completion Criteria

- The module cycle of modbus passes on the Debian 13 and Rocky Linux 8.10 test machines: the clean rebuild of modbus and of motor, the patch round trip on a fresh clone, the module scripts of the loader verification suite with the site modules counted, `make check.deps`, `make check.env`, and the reverse-dependency search.

##### Dependencies And Decisions

D2, D3, D39 and D40 apply. It is release work, and the cycle runs on the tree of the Base pin of the release, which D50 keeps at `tags/R7.0.10` on 2026-11-28, so it does not wait for M7 or M8. D40 defers the item until the release starts, and a new dated decision then returns it to Not started. D49 started the release on 2026-11-28 and returned the item to Not started.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-30
Implementation Authorization: 2026-11-30
Superseded Plan Artifacts: none

1. Verify the repository-side claims: the pin, the version value, the dependents, and the library stems.
2. Judge the 17 commits against the asyn and the Base pin `tags/R7.0.10` (D50) and record the decision IN (2026-11-30).
3. Edit the pin and version value in `configure/RELEASE`, retire the carry patch and bring the documents that name the old pin or the patch to the new state, as stage 2 and stage 6 of `docs/procedures/module-bump-procedure.md` say, and run the cycle with `tools/module-check/cycle.bash`.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Module cycle | `tools/module-check/cycle.bash modbus MODBUS <candidate> <site checkout>` | Debian 13 and Rocky Linux 8.10 test machines | every row passes with `rc=0`, the dependent `motor` rebuilds, and no installed library outside the dependents needs a library of modbus |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-30T19:07Z | Debian 13 and Rocky Linux 8.10 test machines, `cycle.bash modbus MODBUS 5e53a8bf472fa4dcb9659a744e45c59576f4d1d8 '~/sandbox/alsu-site-modules'` (first run) | Fail on both machines at the step `checkout` | The sandbox checkouts held two untracked files, `tools/module-check/guest-meascomp-reconnect.bash` and `tools/module-check/guest-vendor-update.bash`, which the candidate tracks, and git refused the checkout; the copy of the first differed from the tracked file, and both files were moved into the `work/trash` of each sandbox checkout |
| T1 | 2026-11-30T19:15Z | the same command, second run from `checkout` | Fail on Debian 13 at the step `consumers`; the steps before it passed on both machines, and Rocky Linux 8.10 passed `consumers` | `guest-suite.bash` refused to start with status 2: 4469668 KB were free, below the `GUEST_SUITE_MIN_FREE_KB` of 6291456 KB; the old `trash` directories of the sandbox were removed, and 16221164 KB were free before the third run |
| T1 | 2026-11-30T19:35Z | the same command, third run from `checkout` | Pass on both machines | Every row `rc=0` and the last line `CYCLE-DONE modbus 5e53a8bf472fa4dcb9659a744e45c59576f4d1d8`: the link `modules/modbus -> ./modbus-3.5.0` and `UPDATE-DONE` on both, `Patching modbus-src lines: 0`; `motor` rebuilt from `distclean` on both; the patch round trip on Debian 13: `init rc=0`, `patch rc=0`, `revert rc=0`, `status lines in all trees: 0`; `guest-suite.bash` with the site checkout: `FAIL lines: 0`, `records listed: 322`, 39 modules inspected and 39 in agreement, on both; `make check.deps` `rc=0` with 0 of 106 programs and 0 of 101 libraries carrying an RPATH, and `make check.env` `rc=0` with `findings: 0`; the search of the installed tree names `motor` only, through `dep=modbus` in its `cfg/iocsh.conf`, and `motor` is the build-order dependent (`outside the dependents: none`); the old version `3.4.0` and the tag `R3-4` are in none of the files that the pin commit rewrote. The logs are in `work/modbus-bump` |

##### Closure Evidence

- The pin `SRC_TAG_MODBUS:=tags/R3-5`, the version value `SRC_VER_MODBUS:=3.5.0`, the removal of the carry patch and the documents that name them are commit `5e53a8b`; `git rev-parse HEAD '@{upstream}'` printed `5e53a8bf472fa4dcb9659a744e45c59576f4d1d8` twice after the push at 2026-11-30.
- T1 passed on both test machines in its third run.
- Not covered by this row: the continuous integration of the six systems on the pushed pin, which the accepted plan leaves out.
- The issue #141 is closed as completed (observed 2026-12-01T04:01Z, `gh issue view 141 --json state,closedAt`), after its acceptance criteria were checked against the results of T1.

##### GitHub Projection

Title: Update modbus to R3-5
Labels: enhancement
GitHub Milestone: Backlog
Observed State: closed
Observed Labels: enhancement
Observed Milestone: Backlog
Last Compared: 2026-12-01 04:01 UTC, #141 closed

#### M10 - Carry the uldaq-env timeout patch

Origin: 441e2e0 / M10
Identity History: none
GitHub Issue: #142 (https://github.com/jeonghanlee/EPICS-env/issues/142); the related issues are jeonghanlee/uldaq-env#3, #4 and #5
Status: Complete

##### Summary

The vendor library ULDAQ stays at 1.2.2. The timeout patch of `jeonghanlee/uldaq-env` (issue #3, with #5) adds device configuration items for the network connection timeout and the command timeout, set with `ulDevSetConfig()` and read with `ulDevGetConfig()`, with the default of 3000 ms, and makes a failed command of the TC32 and E-TC end after the command timeout. The patch file is `patch/1.2.2-net-timeout.p0.patch`, which replaced `1.2.2-tcp-receive.p0.patch`; it is on `master` of `uldaq-env` at `5bf26d9`, and the tag `1.2.2-2` is on that commit (observed 2026-11-27T08:02Z; it had no tag on 2026-11-26). Measured in measComp, a silent second TC32 stalls a healthy one for 6.1 to 6.3 seconds and then 3.1 seconds in every 5.5 seconds, and its request count over 20 seconds falls from 481 to 512 to 240 to 243. The second patch of the first plan, the alarm configuration write for the network TC32 and E-TC (#4), is closed as not planned because no write command is known (D46). EPICS-env carries no ULDAQ patch file: it pins a tag of `uldaq-env` in `VENDOR_ULDAQ_TAG`, which was `1.2.2-1`, whose build record named the old patch, and is `1.2.2-2` since commit `90eb845`. The upstream version string stays 1.2.0 in ULDAQ 1.2.2, so the build is identified by its source commit, patch state and library hash.

##### Scope

Move the pin `VENDOR_ULDAQ_TAG` to the tag of `uldaq-env` that carries the timeout patch (G4), update the configuration variable reference, which is the only document that names the tag (no document names the old patch), and check the installed tree: the vendor build on both test machines, the installed IOC that loads the patched library, and the measComp checks with it. The real-device session on the TC32 is the row M29 (D47).

Out of scope: the real-device session (M29), the alarm configuration write (`uldaq-env#4`), the E-TC device check of the owner of `uldaq-env`, the lock on the device registry `DaqDeviceManager::mCreatedDevicesMap`, the broadcast discovery wait, USB devices, TCP keepalive tuning, and changes to the protocol.

##### Completion Criteria

- `VENDOR_ULDAQ_TAG` names a tag of `uldaq-env` that carries `patch/1.2.2-net-timeout.p0.patch` (G4), and the configuration variable reference names it.
- Both test machines build the vendor library from that tag and install it, the installed IOC loads it, and the vendor record of the installed tree names the tag and the patch `1.2.2-net-timeout.p0.patch` (the second criterion of G4, moved here by D47).
- The reconnection test of the fork of M11 and the module cycle pass with that library on both test machines.

##### Dependencies And Decisions

D2, D3, D39, D46 and D47 apply. G4 is complete (observed 2026-11-27T08:02Z), so the row was Not started and Ready until its plan was accepted and authorized on 2026-11-27, and it is Complete (2026-11-27); the plan was revised once, after the first run of T1, and accepted and authorized again the same day. The real-device check of the library is M29, which depends on this row and on G5; this row does not wait for G5 (D47). The issue #142 carries the real-device criterion of M29 and stays open when this row is complete (D47). The cycle runs on the tree of the Base pin `tags/R7.0.10` and does not wait for M7 or M8 (D39).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-27, the plan as revised after the first run of T1, which adds the rebuild of measComp as step 4, with the choices of the owner of the earlier acceptance unchanged (the pin is the tag `1.2.2-2`, the install takes the route of the build and installation page, and neither a check of the six CI systems nor a ChangeLog entry is part of this row)
Implementation Authorization: 2026-11-27, the owner, for the plan as accepted above
Superseded Plan Artifacts: the first draft of this detail (two patches, timeout and alarm configuration), which was never accepted; the draft of 2026-11-27, whose step 2 listed documents that do not name the tag and whose step 3 rebuilt the vendor library through `tools/prep-vendors.bash`; the plan of commit `e07ab5d`, accepted and authorized on 2026-11-27 with the choices of the owner (the pin is the tag `1.2.2-2`, the install takes the route of the build and installation page and not `tools/prep-vendors.bash`, and neither a check of the six CI systems nor a ChangeLog entry is part of this row), which had no rebuild of measComp after the install of the library, so that its first run of T1 failed

1. The tag to pin is `1.2.2-2` (G4); the owner of EPICS-env confirms it when the plan is accepted, because the owner of `uldaq-env` may add a later tag after the check of the E-TC command, which is not part of this row.
2. Set `VENDOR_ULDAQ_TAG:=1.2.2-2` in `configure/RELEASE` and change the default and the description of `VENDOR_ULDAQ_TAG` in `docs/src/reference/configuration-variables.md`, which read `1.2.2-1` and "this tag builds libuldaq 1.2.2"; the description adds that the tag carries the timeout patch. No other file of the tree, the workflows and the tools included, names the tag or the old patch (searched 2026-11-27): `tools/vendor-checkout.bash`, the build and installation page and the tools reference read the pin from `configure/RELEASE`.
3. On each test machine, put the edited `configure/RELEASE` into the sandbox checkout and take a new checkout of `uldaq-env` at the pin, because `tools/vendor-checkout.bash` never changes an existing checkout and refuses one that is at another commit, so the old `../uldaq-env` is moved aside first. Install the library again as in step 1 and step 3 of the build and installation page, in one shell from the top of the EPICS-env clone: `VENDOR_PATH="$(make print-INSTALL_LOCATION_EPICS)/vendor"`, `bash tools/vendor-checkout.bash uldaq-env ../uldaq-env`, `echo "INSTALL_LOCATION=${VENDOR_PATH}" > ../uldaq-env/configure/CONFIG_SITE.local`, and `make -C ../uldaq-env init conf build install`, with `conf.rocky8` in place of `conf` on Rocky Linux; step 2, which writes `configure/RELEASE.local`, and step 4, which builds open62541, are not repeated, and `tools/prep-vendors.bash`, which clones into a folder of its own, is the other route and is not used here.
4. On each test machine, rebuild measComp with `make build.measComp` from the top of the sandbox checkout. The install of the library gives `vendor/include/uldaq.h` and `libuldaq.so` a new time, so the next `make install` recompiles the sources of measComp whose dependency files name `uldaq.h` (four in the first run of T1) and relinks `libmeasComp.so`, whose hash then differs from its build record, and `iocsh.bash` refuses the module (the first run of T1). The rule builds the module, writes its build record and generates its loader metadata.
5. On each test machine, run the loader suite `examples/iocsh/tests/run_all.bash` through `tools/module-check/guest-suite.bash`, which takes the site checkout as its third argument: `bash tools/module-check/guest-suite.bash "$HOME/sandbox/EPICS-env" "$HOME/sandbox/iocsh-tests" "$HOME/sandbox/alsu-site-modules"`; without it `verify_install_metadata` expects 37 modules and finds 39. The suite compares the installed vendor library with `vendor/cfg/uldaq/build-record` (T1).
6. Run the reconnection test of measComp `1612c38` and the module cycle against the patched library on both test machines (T2).

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Vendor build | a new checkout of `uldaq-env` at the pin, step 1 and step 3 of the build and installation page, `make build.measComp`, `vendor/cfg/uldaq/build-record` of the installed tree, and `examples/iocsh/tests/run_all.bash` through `tools/module-check/guest-suite.bash` | Debian 13 and Rocky Linux 8.10 test machines | the library builds and installs, the record has `tag=1.2.2-2`, a `source` that begins with `5bf26d9` and `patch=1.2.2-net-timeout.p0.patch`, and the suite passes |
| T2 | Pair, simulated | all cases and the exit loop of the reconnection test of the fork at `1612c38`, and the module cycle, with the patched library of the installed tree | Debian 13 and Rocky Linux 8.10 test machines | the same results as with the library of `1.2.2-1`: every case passes |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-27T16:23Z | Debian 13 and Rocky Linux 8.10 test machines, sandbox at `15b5549` with the edited `configure/RELEASE` | Fail on both machines (first run, before the rebuild of measComp): the install and the vendor record passed, the suite did not | The record of the installed library has `tag=1.2.2-2`, `source=5bf26d9a87095b2beb8ac6d981fe9db24dcf2a13` and `patch=1.2.2-net-timeout.p0.patch`, and the checkout is at that commit. `guest-suite.bash` with the site checkout ran until 16:40Z and reported 12 failed checks on each machine: `verify_install_metadata` 3, `verify_dependency_graph` 1, `verify_multiple_versions` 1, `verify_build_ids` 1 and `verify_elf_inspection` 6. One cause: the repeated `make install` of `verify_install_metadata` recompiled four sources of measComp whose dependency files name `uldaq.h` and relinked `libmeasComp.so`, whose hash differed from its build record (`Installed artifact differs from the build record`), so measComp lost its loader metadata and the later scripts stopped with status 78. The logs are not kept as evidence |
| T1 | 2026-11-27T17:31Z | Debian 13 and Rocky Linux 8.10 test machines, sandbox at `15b5549` with the edited pin, after `make build.measComp` on both (status 0) | Pass on both machines (second run, after the rebuild of measComp) | `guest-suite.bash` with the site checkout ran 17:31Z to 17:50Z: the 15 scripts with a `SUMMARY` line gave 349 ok and 0 fail on each machine, `FAIL lines: 0`, and the minimal IOC reached `iocRun` with no ERROR line; the five scripts that failed in the first run (`verify_install_metadata`, `verify_dependency_graph`, `verify_multiple_versions`, `verify_build_ids`, `verify_elf_inspection`) gave fail=0. The vendor record is the one of the first run. On Rocky Linux the first `make build.measComp` stopped with a full disk (`No space left on device`) and left `seq` without loader metadata; after old logs and backups of the test machines were removed it ran again with status 0. The logs are not kept as evidence |
| T2 | 2026-11-27T17:52Z (reconnection) and 2026-11-27T18:31Z (cycle) | Debian 13 and Rocky Linux 8.10 test machines: the fork checkout at `1612c38` with the Base, asyn 4.46.0 and the patched ULDAQ of each sandbox tree, in a user and network namespace; and `cycle.bash measComp MEASCOMP 3a646d915133933f8511eb8be22cfa5c2f715376 '~/sandbox/alsu-site-modules'` | Pass on both; one case needed a second attempt on Debian 13 | Reconnection: the 30 cases and the exit loop passed on both, and the loop reported 150 runs, 150 passed, 0 failed; on Debian 13 `bounds-e1608-online` failed at the first attempt (`polling stopped before no-sample check`) and passed at the second, a case that M11 / T4 records as intermittent on that machine before the patch; on Rocky Linux every case passed at the first attempt (12 minutes). Cycle (18:31Z to 18:41Z): every row `rc=0` on both machines (build, consumers, installed tree), and the patch round trip, which the cycle runs on the first machine only, `rc=0` on Debian 13, `verify_install_metadata` ok=12 fail=0, `verify_dependency_graph` ok=18 fail=0, `run_all` rc=0, `FAIL lines: 0`, 39 modules inspected and agreeing, installed-tree RPATH 0 of 100, findings 0, no dependent module, and the pin `1612c38` did not move. The logs are not kept as evidence |

##### Closure Evidence

- The pin and its reference line are commit `90eb845` (`VENDOR_ULDAQ_TAG:=1.2.2-2` in `configure/RELEASE` and the default and the description in `docs/src/reference/configuration-variables.md`); `git branch -r --contains 90eb845` printed `origin/master` after `git fetch` at 2026-11-27T18:42Z, where `origin/master` was `3a646d915133933f8511eb8be22cfa5c2f715376`.
- T1 and T2 passed on both test machines, with the rebuild of measComp that the first run of T1 showed to be necessary (the fourth step of the plan).
- Not covered by this row: the failed command of the library on a real TC32 (M29), the E-TC device, and the continuous integration of the six systems on the pushed pin, which the accepted plan leaves out. The issue #142 was closed as completed at 2026-12-05T03:17Z, after M29 was complete (D47).

##### GitHub Projection

Title: Carry the uldaq-env timeout patch
Labels: enhancement
GitHub Milestone: Backlog
Observed State: closed (completed, 2026-12-05T03:17Z)
Observed Labels: enhancement
Observed Milestone: Backlog
Last Compared: 2026-12-05 UTC, #142 closed; title, label and milestone as above, the body edited to the implemented state and one close comment added at 2026-12-05T03:17Z

#### M11 - Move measComp to the jeonghanlee fork

Origin: 441e2e0 / M11
Identity History: none
GitHub Issue: #120 (https://github.com/jeonghanlee/EPICS-env/issues/120)
Status: Complete

##### Summary

TC32 reconnection (#120) is carried by moving the measComp pin from `c38974e` of `epics-modules/measComp` to the branch `site` of `jeonghanlee/measComp` (`1612c38`, observed 2026-11-11), which is 70 commits ahead and holds the reconnection work, its tests and documents. The clone URL changes with `SRC_BASE_MEASCOMP=$(SRC_URL_JEONGHANLEE)`, the way `SRC_BASE_SNMP` does. This replaces the method of #120, which keeps the old pin with three patches. Of the two current patches, `patch/measComp-CONFIG_MEASCOMP.p0.patch` applies to the fork (checked with `git apply --check` on 2026-11-11), and `patch/measComp-tc32-chan-count.p0.patch` neither applies nor reverses on it, so the plan keeps the first and drops the second, because the fork holds its change as the commit `f69e794` (D44). The reconnect patch held outside the repository is not applied.

##### Scope

Move the pin to the commit id of the head of `origin/site` and the URL to the fork, drop `measComp-tc32-chan-count` with its rule, list entries and `patch/README.md` section, keep `measComp-CONFIG_MEASCOMP`, rebuild measComp and its consumers, and verify TC32 reconnection with the reconnection test of the fork on the sources of the pinned fork commit and, later, on a real TC32.

Out of scope: real-hardware endurance beyond the checks listed here, EXP-32, USB, Windows and other models.

##### Completion Criteria

- The module cycle of measComp passes on both test machines at the fork pin with the patches the plan keeps.
- The patch set applies, reverts and applies again cleanly at the new pin, and the retired patch file, its rule, its list entries and its `patch/README.md` section are gone.
- The reconnection test of the fork passes with the sources of the pinned fork commit against the Base, asyn and ULDAQ of the installed tree on both test machines, and its nine original-behavior controls and four chosen mutation controls fail as the fork README states.
- On a real TC32 without EXP-32: the IOC log holds no `Calling TIn channel N` error for N from 32 to 63; offline IOC startup, repeated power cycles and network loss do not restart the IOC or replace valid samples, the input records carry INVALID alarms during the loss, and valid updates resume after recovery.

##### Dependencies And Decisions

D2, D3, D39 and D44 apply. M10 supplies the configurable timeouts that remove the remaining three-second stall; M11 does not wait for it. D46 applies: the hardware check T8 is one real-device session with M29 / T1 (D47), on the pair of measComp `1612c38` and the patched ULDAQ. G5 blocked T8 (resume as In progress). G5 is complete since 2026-12-04, T8 ran in its session, and the row is Complete; the limits of T8 are carried by M35 (D55). The cycle runs on the tree of the Base pin `tags/R7.0.10` and does not wait for M7 or M8 (D39).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-24, accepted by the owner in chat after the third-person passes on `work/plan-meascomp-fork.md` and the second-person passes on this detail, with the revisions of 2026-11-24
Implementation Authorization: 2026-11-24, authorized by the owner in chat
Superseded Plan Artifacts: none

1. Read the 70 commits for changes of installed files and the `docs/reconnection.md` of the fork, and read `drvMultiFunction.cpp` of the pinned commit for the halving of the temperature channel count that the fork test does not detect (T1); the installed library, DBD and templates of the build of step 5 are compared with the loader entries there.
2. Run the nine original-behavior controls and the four mutation controls `no-reconnect`, `ignore-auto`, `ignore-enable` and `silent-retry-unspaced` of the fork README with its runner before any change (T5).
3. Set `SRC_BASE_MEASCOMP`, `SRC_TAG_MEASCOMP` and `SRC_VER_MEASCOMP` in `configure/RELEASE`; remove the rule `patch.measComp.tc32.*` from `configure/RULES_PATCH`, its entries from the `patch` and `patch.revert` lists of `configure/RULES_SRC`, the file `patch/measComp-tc32-chan-count.p0.patch` with `git rm` and its section of `patch/README.md`; update `docs/src/reference/module-pins.md`, the other documents that name the old pin or the patch, and the pin name in `examples/iocsh/tests/verify_elf_inspection.bash`.
4. Commit the change and push it, each on its own trigger of the owner, because `cycle.bash` takes a commit on origin.
5. Run the patch round trip (T2, its local part before the push), the module cycle with `tools/module-check/cycle.bash` on that commit (T3) and the reconnection test of the fork on a checkout at the pinned commit with the tree of each machine (T4).
6. Run the whole suite through `guest-suite.bash` on both machines with the final files (T6), record the results in this detail and in #120, and read the CI of the pushed commit (T7).
7. The hardware check (T8) is one session on a real TC32 without EXP-32 together with M29 / T1 (the gate G5, D46, D47).

##### Test Plan

Objective: the installed `measComp` is the fork build, the module cycle passes on both machines, the reconnection test of the fork passes with the sources of the pinned fork commit, and the carried patch set applies and reverts cleanly. Real target: for T1 to T3 and T6, the installed tree of each test machine rebuilt by the repository rules at the new pin; for T4 and T5, a checkout of the fork at the pinned commit, its `tests/` as shipped, and the Base, asyn and ULDAQ of that installed tree (`BASE`, `ASYN`, `ULDAQ_INCLUDE`, `ULDAQ_LIB` from the vendor build of the tree, and a `BUILD` directory that does not exist); the installed `measComp` is not an input of T4 and T5.

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Premises | read the 70 commits for changes of installed files and `docs/reconnection.md` of the fork; read `drvMultiFunction.cpp` of the pinned commit for the halving of the temperature channel count when `DEV_CFG_HAS_EXP` reports no expansion, which the fork test does not detect; at T3, compare the installed library, DBD and templates of the cycle build with the loader entries (the metadata and dependency-graph rows) | local reading of the fork checkout; both test machines at T3 | the halving code is present in the pinned commit; the entries `measCompSupport.dbd` and the library stem stay valid, or the differences are listed |
| T2 | Patch set | `make patch.apply`, `make patch.revert` and `make patch.apply` again on the source at the new pin, with the retired rule removed | local checkout and one test machine | each step clean; the second apply gives the same files; the retired patch file is absent |
| T3 | Module cycle | `tools/module-check/cycle.bash measComp MEASCOMP <candidate> '~/sandbox/alsu-site-modules'`, where the candidate is the commit of the change on origin and the last argument is the site checkout whose modules are installed in the trees of the machines (without it `verify_install_metadata` expects 37 modules and finds 39); its consumers row runs `verify_install_metadata`, `verify_dependency_graph` (one IOC that loads every installed module, so the library and the DBD of `measComp`) and `verify_minimal_example`; no fixture of the cycle loads `measComp`; the `SUMMARY ok= fail=` lines of the consumers log are read, because the cycle prints the row as pass when the scripts exit 0 | Debian 13 and Rocky Linux 8.10 test machines | every row passes with `rc=0` |
| T4 | Reconnection | `tests/build_reconnect.pl` and `tests/test_reconnect.pl` of the fork checkout at the pinned commit, inside the user and network namespace, with the libraries of the tree built at T3: all cases of the fork README (digital 4, enum 5, bounds 4, MAC 4, endpoint 8, `silent-device`, `read-error`, `temperature-array`, `temperature-diagnostics` and the default reconnect case) and its exit loop of 150 runs | both test machines | all assertions pass in every case, the exit loop reports 150 passed, every IOC exits normally, the JSON results are kept |
| T5 | Check can fail | the nine original-behavior controls that `tests/README.md` of the fork defines (analog bounds, MAC rediscovery with its two baselines, discovery endpoint, silent device, read error, temperature array, temperature diagnostics and the exit loop; the IOC built from earlier sources in a scratch copy) and the four mutation controls `no-reconnect`, `ignore-auto`, `ignore-enable` and `silent-retry-unspaced` of its "Negative controls" table, thirteen scratch builds in all; each control runs only the cases that its README section or table row names, with the same runner | Debian 13 test machine | each control fails as the README states, at the assertion or deadline it names |
| T6 | Suite | the whole loader suite through `guest-suite.bash` with the changed pin | both test machines | the suite passes |
| T7 | CI | the pushed change | the six CI systems | pass |
| T8 | Hardware | offline start, power cycles and network loss on a real TC32 without EXP-32; the IOC log read from start | a real TC32 | the IOC log holds no `Calling TIn channel N` error for N from 32 to 63; no IOC restart, no invalid replacement samples, INVALID alarms during the loss, valid updates after recovery |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-25T16:26Z | local reading of the fork checkout; Debian 13 and Rocky Linux 8.10 test machines | Pass: the pinned commit `1612c38` holds the halving (`if (infoValue == 0) numTemperatureIn_ /= 2;` at line 1238 of `drvMultiFunction.cpp`, one such line in the source of the build on both machines); the installed `measComp-1612c38` on both machines has `lib=lib/linux-x86_64/libmeasComp.so` and `dbd=dbd/measCompSupport.dbd` as loader entries and both files exist; `measCompSupport.dbd` includes the new `devMeasComp.dbd`, which is installed in `dbd/`; `libmeasComp.so` holds symbols named `measCompAiInt32Average`; `measCompTemperatureBank.template`, `measCompTemperatureCJC.template` and `TC32Network.substitutions` are installed | commit `15b5549`; the probe output is not kept as evidence |
| T2 | 2026-11-25T05:04Z | local scratch clone of the fork at `1612c38` with the rules `patch.measComp.apply` and `patch.measComp.revert`, and the patch-round-trip row of T3 on Debian 13 | Pass: the apply changes `measCompApp/src/Makefile` and adds `CONFIG_MEASCOMP`; the revert returns the source to the pinned commit byte for byte; the second apply gives the same diff hash; the patch-round-trip row of the cycle gives `Patching lines: 46`, `Patching measComp-src lines: 1` and `status lines in all trees: 0` | commit `15b5549`; the scratch clone is not kept |
| T3 | 2026-11-25T16:26Z | Debian 13 and Rocky Linux 8.10 test machines, `cycle.bash measComp MEASCOMP 15b55496d8f81155be7b2e930106dda627fcbfd5 '~/sandbox/alsu-site-modules'` | Pass in the fourth run: every row `rc=0`; `verify_install_metadata` ok=12 fail=0, `verify_dependency_graph` ok=18 fail=0, `run_all rc=0`, `FAIL lines: 0`, 39 modules inspected and agreeing on both machines; installed-tree RPATH 0 of 100, findings 0, no dependent module. Three runs stopped before: the log directory of an old run (nothing ran), the sandbox checkouts with the files of an earlier verification laid over them (moved into a stash on both machines), and a run without the site checkout, whose `verify_install_metadata` gave ok=11 fail=1 (37 modules expected, 39 installed) while the cycle still printed the row as pass | commit `15b5549`; the logs of `work/measComp-bump` are not kept as evidence |
| T4 | 2026-11-25T16:28Z | both test machines: fork checkout at `1612c38`, with the Base, asyn 4.46.0 and ULDAQ of each sandbox tree built at T3, in a user and network namespace | Pass on both: the 30 cases (default, digital 4, enum 5, bounds 4, MAC 4, endpoint 8, `silent-device`, `read-error`, `temperature-array`, `temperature-diagnostics`) passed at the first attempt, and the exit loop reported 150 runs, 150 passed, 0 failed. In earlier runs on Debian 13, `bounds-e1608-online` failed twice (`polling stopped before no-sample check`) and passed in 10 of 10 repeats; it passed at the first attempt on both machines here | fork commit `1612c38`; the scripts are not kept as evidence |
| T5 | 2026-11-25T04:38Z (original-behavior controls) and 2026-11-25T04:58Z (mutation controls) | Debian 13 test machine, Base, asyn 4.46.0 and ULDAQ of a copy of its tree | Pass: the nine original-behavior controls and the four mutation controls failed as the fork README states: analog bounds with the template from before the bounds change (TC32 offline `startup A0 conversion coefficients`, E-1608 offline `startup A0 raw 32768 engineering value`, both online cases pass), MAC rediscovery before it and with exact-case compare (deadline exceeded at the connection deadline), discovery endpoint (`endpoint second port reads its device` for `endpoint-same-ip` and `endpoint-mixed`, the six others pass), `silent healthy port keeps polling`, `read error reported once per channel`, `temperature array one request per poll`, `temperature diagnostics one cold-junction request per poll`, the exit loop (150 runs, 141 passed, 9 failed), and the mutations `no-reconnect` (deadline exceeded), `ignore-auto` (`autoconnect disabled but connected`), `ignore-enable` (`disabled port stops polling`) and `silent-retry-unspaced` (`silent healthy port keeps polling`). The first analog bounds run used the template of `c38974e` by mistake and was redone with the template of `0bb9e82^` | fork commit `1612c38` and its history; the scripts are not kept as evidence |
| T6 | 2026-11-25T16:45Z | both test machines, `guest-suite.bash` with the site checkout, sandbox at `15b5549` | Pass: 18 scripts, suite status 0, 349 ok and 0 fail by the SUMMARY lines on both machines (957 s on Debian 13, 865 s on Rocky Linux 8.10) | commit `15b5549`; the logs are not kept as evidence |
| T7 | 2026-11-25T08:09Z | the six CI systems | Pass: Debian 12, Debian 13, Rocky Linux 8, Rocky Linux 10, Ubuntu 24.04 and Ubuntu 26.04 completed with success for `b23db1b`, which holds the pin move `15b5549` | GitHub Actions runs 45570048281 to 45570048444 of `b23db1b` |
| T8 | 2026-12-04, about 12:10 to 16:04 local time | a real TC32 without EXP-32 (all 32 inputs fitted) on the lab network, `measComp-1612c38`, the library of `uldaq-env` `5bf26d9`, `ioc-runner --local` | Pass with limits. The IOC log read from the start holds no `Calling TIn channel N` line for N from 32 to 63; its one `Calling TIn channel 0` line (`err=107`) is from the sensor removed on channel 0 at 13:13:35. One IOC process ran without a restart through the start with the unit off (about 2.5 min; five connection attempts 4.1 to 5.1 s apart, then about 41 s apart), three power-offs of about 2 min each and a cable pull of 5 min 26 s (the part with read-only records), and through a cable outage of 2 h 27 min (284 connection attempts, three 5.1 s apart, then 31.3 s on average and 32.5 s at most, none at 60 s; IOC memory 24720 kB at the start and 24768 kB at the end, 38 threads and 39 open files constant); whether the IOC restarted in the two power cycles with the committed database (13:19 and 13:29) is not recorded. During each loss all 32 records were INVALID and the value of channel 0 stayed unchanged; after each loss of the read-only part and of the outage 32 of 32 records were valid without a restart (8 to 15 s after the operator's power-on message, 4 s after the message of the cable pull, within 2 s after the message of the outage; these times include the delay of the message). Limits: the held value is recorded for channel 0 only, the other 31 channels only as valid or not; the diagnostics values were read once (12:09:58, cold junction 37.48 C for Ti0 and 38.13 C for Ti31); the outage with the unit powered off for hours was not run, because the 2 h 27 min outage was a cable pull; the recovery after the start with the unit off lies between two samples 2 s apart, so its time from the power-on is not known; the IOC exit status and the build record of `measComp-1612c38` were not recorded. Method: the part with read-only records used copies of the `tcmd` templates without the writes of `Scale`, `TCType`, `Filter` and `OpenTCDetect`, so the IOC wrote no setting to the unit; in the part with the committed database the IOC started before the unit had all those initial writes rejected with "port not connected", and the device information records stayed empty and the setting records INVALID until an IOC restart, while the 32 temperature records were valid after the unit returned (M35 carries this). The `TCType` record of the `tcmd` template sent the values 0 to 7 and set type J on the unit instead of type K, a defect of `tcmd` that is fixed in `tcmd` `7352fe4` and does not concern measComp or ULDAQ. The readings about 7 C higher after the outage are, by the statement of the operator, due to the rack door that was closed during the outage; this was not measured and the state of the door at 12:09 was not recorded | `tcmd` commit `543f4cd`, `docs/tcmd_real_device_verification.md`, section "Results of 2026-12-04 on measComp 1612c38 and ULDAQ 5bf26d9" (a record of the `tcmd` repository, written by its session); the reports of `LAB-tcmd` of 2026-12-04; `work/checklist-t8-tc32.md`, revision 2 (local, not tracked) |

Earlier open check, closed by T8: T8 waited for the session of the gate G5 (D46). The unit exists on the lab network (it serves the IOC of `tcmd`, and the owner states that it has no EXP-32); the owner of `tcmd` decides its use. The session `LAB-measComp` reported on 2026-11-26 a read-only check of the pair (150 s, no power cycle, no cable pull): ModelNumber 306, 32 of 32 temperature channels valid with NO_ALARM, no `Calling TIn channel` line and no error for the channels 32 to 63; this covers only those two items, and the loss and recovery items are open. D44 kept the row open until T8 was done; T8 was done on 2026-12-04 (the row above).

##### Closure Evidence

The pin move and the retired patch are commit `15b5549`, which is on `origin/master` (a fetch at 2026-12-04, `git merge-base --is-ancestor 15b5549 origin/master`); the CI of the six systems passed for `b23db1b`, which holds it (T7). T8 is the session of 2026-12-04 in the row above. The limits of T8 are carried by M35 (D55). The issue #120 was closed as completed at 2026-12-05T03:17Z under the issue authority, not by this row; its body was brought to this result first. Of the items it lists under "Not verified on the real unit", M35 carries the unit powered off for hours, the last value of channels other than channel 0 and the exit status of the IOC; no row carries intermittent network failures, the port-level auto-connect and enable policy on the real device, or the restoration of thermocouple settings after a reconnect.

##### GitHub Projection

Title: Restore TC32 reconnection with ULDAQ and measComp patches
Labels: bug
GitHub Milestone: Backlog
Observed State: closed (completed, 2026-12-05T03:17Z)
Observed Labels: bug
Observed Milestone: Backlog
Last Compared: 2026-12-05 UTC, #120 closed; title, label and milestone as above, the body edited to the implemented state and one close comment added at 2026-12-05T03:17Z

#### M12 - Shared-library version identification

Origin: 441e2e0 / M12
Identity History: none
GitHub Issue: #138 (https://github.com/jeonghanlee/EPICS-env/issues/138)
Status: Complete

GitHub state observed: CLOSED as completed on 2026-11-14 at 21:27 UTC with every criterion of its body checked. Recheck with `gh issue view 138 -R jeonghanlee/EPICS-env --json state,closedAt`.

##### Summary

The modules set no versioned `SONAME` (47 of the 54 distinct values in the Debian 13 tree were bare when the item was recorded, and 61 of 82 in the local tree on 2026-11-14), and the owner's aim is a fingerprint inside every shared library that makes the dynamic loading of `iocsh.bash` more robust, not a new `SONAME`. Every shared object of the trees examined already carries a GNU build-id (101 of 101 on Debian 13 and on Rocky Linux 8.10), and the loader metadata already keys each library by module directory and relative path with a sha256 digest. The item decides the identification rules, measures them on the real libraries and defines the mapping between the metadata and the build-id. The planning detail is `work/plan-library-identity.md` of the working copy; the decisions are in D18. The plan was accepted and authorized on 2026-11-14; the row is complete. The implementation that follows from it is the row M20.

##### Scope

Write the rules page `docs/src/concepts/shared-library-identity.md` (identification of an installed library by module directory and release, relative path, `SONAME` and build-id; the `RUNPATH` rule of exact versioned module directories; the Base rule by its own `SONAME` with `libCap5.so` as the exception; the vendor record), measure the rules on the installed libraries of both test machines, define the `format=2` metadata with the `buildid=` lines and the report of the libraries that a running IOC maps, and try the recording and the runtime comparison in scratch.

Out of scope: changes of `iocsh_metadata.bash`, `iocsh.bash`, `iocsh_elf.bash` and the check targets (a later implementation row, decided after the trial), changes of any module repository or wrapper repository, and the renaming of libraries.

##### Completion Criteria

- The rules page states the identification, `RUNPATH`, `SONAME` and build-id rules and the report of a resolved library with its module and version, and distinguishes the release version of a module from the identity of a build.
- The rules are verified against the real installed libraries of both test machines, with the exceptions listed.
- The mapping and the runtime comparison are tried in scratch, and the constraints found (for example the permission to read a mapped image) are recorded.

##### Dependencies And Decisions

D2, D18 and D19 apply. The vendor record is written by the wrapper repositories `uldaq-env` and `open62541-env`; both were told on 2026-11-14 what it must hold, and this row only defines it.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-14, accepted by the owner in chat with the vendor notification (step 5) taken by the owner
Implementation Authorization: 2026-11-14, authorized by the owner in chat
Superseded Plan Artifacts: none

1. Run the inventory (`SONAME` form, build-id, `RUNPATH` form, uniqueness) on the installed trees of both test machines and the local tree.
2. Write the rules page from the decisions and the inventory, and link it from `installed-tree.md` and `installed-module-loader.md`.
3. Try the mapping and the runtime comparison in scratch: the `format=2` `buildid=` lines for two installed modules, the lookup from a build-id to module and version, the build-ids of the images that a real IOC maps, and a library replaced by another build.
4. Compare the documents with each other and with the criteria of #138.
5. Record the results here and in the text of #138, propose the implementation row (both wrapper repositories were told on 2026-11-14 what the vendor record must hold); each commit and push waits for its own trigger.

The owner decided that this row is steps 1 to 5 as written (D19); the recording in the metadata scripts and the runtime check of the loader are the row M20, after this row is complete.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Inventory | a read-only script over every shared object of each installed tree: module and version, `SONAME` form, build-id, `RUNPATH` form | Debian 13 and Rocky Linux 8.10 test machines | the counts and the exceptions equal what the page states |
| T2 | Uniqueness | the build-ids of one tree grouped with the sha256 of each group | both machines | one build-id per distinct content; shared only by identical files |
| T3 | Mapping | `format=2` `buildid=` lines for two installed modules, one with two versions installed, and a lookup from a build-id | both machines | each recorded value equals the value read from its file; a library of the other version is named with its own version |
| T4 | Runtime read | a real IOC through `iocsh.bash`, the mapped objects under the tree, their build-ids read from the file and from `map_files` | both machines | every mapped object has an expected build-id; the readability of `map_files` without privilege is recorded |
| T5 | Wrong build | the same IOC against a scratch tree with one library replaced by a build of different content | local | the comparison names that library as differing while the loader starts the IOC |
| T6 | Documentation | the rules page, `installed-tree.md`, `installed-module-loader.md` and the criteria of #138 compared | local checkout | they agree and each criterion has its section |
| T7 | Checks can fail | scratch mutations: a changed recorded build-id, a removed entry, a library replaced after the record | local | each makes the intended comparison fail |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-14 | Debian 13, Rocky Linux 8.10 and the local Debian 13 tree | Passed with a corrected expectation | Shared objects 101, 101 and 85, each with a build-id; 82 distinct `SONAME` values in each tree, 21 versioned and 61 bare; Base 12 of 14 versioned, the two exceptions are the copies of `libCap5.so`; no `RPATH`. The plan expected `RUNPATH` entries of exact module directories and `base` only; the trees also hold the form `$ORIGIN/.` (97 of 101 objects), the vendor directory (2 objects), the library directory of the own module from a subdirectory (2 pyDevSup objects) and one absolute system directory (4 objects, `/usr/lib/x86_64-linux-gnu` or `/usr/lib64`), and two `ADVimba` vendor SDK libraries have no `RUNPATH`; the page states these forms. |
| T2 | 2026-11-14 | the same three trees | Passed | No build-id is shared by files of different content and no two files with one SHA-256 digest differ in build-id. A build-id is shared by identical copies only: `libCap5.so` (two copies in Base, every tree) and `libre2.so` of `unidrv-0.5.1` and `unidrv-e5a8561` (both machines). So a lookup from a build-id returns a list of module directories and paths; the page states it. |
| T3 | 2026-11-14 | Debian 13, Rocky Linux 8.10, local tree | Passed | Format 2 `buildid=` lines written for real installed modules in a scratch copy: 42 lines on each machine (`asyn-4.46.0`, `asyn-66bafcd`, `linStat-1.1.1`, `linStat-1.2.1`, `unidrv-0.5.1`, `unidrv-e5a8561`) and 15 locally; every recorded value equals the value of `readelf -n` and of `file`; each library of a non-selected version is named with its own module directory; `libre2.so` returns both `unidrv` directories. |
| T4 | 2026-11-14 | Debian 13, Rocky Linux 8.10, local tree | Passed; H2 settled | A real IOC through `iocsh.bash` with five modules (three locally): the mapped objects under the tree from `/proc/<pid>/maps` are 14, 14 and 12, each with the build-id of the inventory. `/proc/<pid>/map_files` could not be opened by the user that started the IOC in any of the 40 cases (`Operation not permitted`), so the comparison uses the paths of `maps`; the use of privileged access is not examined. |
| T5 | 2026-11-14 | local tree | Passed | `libcalc.so` rebuilt from the same source (`calc-src` at the commit of 3.8.0) with another compile flag, build-id `7490fb45...` instead of `a6f27e63...`, placed in a scratch copy of `calc-3.8.0`: the IOC started (exit status 0) and the comparison named only that library, 11 of 12 equal. An unmodified tree compared 12 of 12 equal. |
| T6 | 2026-11-14 | local checkout | Passed | The page `docs/src/concepts/shared-library-identity.md`, `installed-tree.md`, `installed-module-loader.md` and the build of the book agree on the keys, files and rules. The `RUNPATH` statement and the lookup and `map_files` criteria of #138 were corrected to the measured forms, and each criterion of the body has its section on the page. |
| T7 | 2026-11-14 | local tree | Passed | A recorded build-id changed: the comparison reports `DIFFERS` for that library only; a record entry removed: `UNRECORDED` for that library only; a library replaced after the record: the case of T5. The unmodified control is 12 of 12 equal. |

##### Closure Evidence

Observed 2026-11-14 at 21:27 UTC: every change of this detail is on `origin/master` (the page and its links in commit 614233d, the results in commit 49701cb; the local HEAD equals `origin/master`, with no differing path); issue #138 is CLOSED as completed (closed 2026-11-14 at 21:27 UTC) with every criterion of its body checked. The sessions of the two wrapper repositories, `uldaq-env` and `open62541-env`, were told on 2026-11-14 what the vendor record must hold; no reply is recorded yet. Recheck with `gh issue view 138 -R jeonghanlee/EPICS-env --json state,closedAt`.

#### M13 - Migrate recsync to reccaster

Origin: 441e2e0 / M13
Identity History: none
GitHub Issue: #101 (https://github.com/jeonghanlee/EPICS-env/issues/101)
Status: Complete

GitHub state observed: CLOSED as completed on 2026-11-15 at 17:20 UTC. Recheck with `gh issue view 101 -R jeonghanlee/EPICS-env --json state,url`.

##### Summary

Module source work outside a version bump (D1). The recsync client moved to its own repository `ChannelFinder/reccaster` (recsync 1.10.0 keeps a stub that exits 1). The histories share no commit, but the content is a rewritten copy: against the tag `1.9.7` the current pin differs in 15 hunks of eight source files (14 hunks in seven files of `castApp` with 30 lines added and 19 removed, one in the demo file with 1 and 1; none changing behavior) and in the include depth of the configuration files. The owner decided on 2026-11-14 to add it as a completely new module `reccaster` next to the unchanged module `recsync`. The planning detail is `work/plan-reccaster.md` of the working copy; the decisions are in D22.

##### Scope

Add the module `reccaster` (`ChannelFinder/reccaster` at the tag `1.9.7`) next to the unchanged module `recsync`, so that IOC record publishing can use the reccaster repository. The audit of module dependencies is changed for DB and DBD file names only (D24), because both modules own `reccaster.dbd`.

Out of scope: any change to the module `recsync`, the removal of `recsync` and the migration of IOC startup files, and changes to published release tags.

##### Completion Criteria

- The module `reccaster` is added next to `recsync` with verified build, installation, loader start and the status records of the IOC fragment on both test machines; delivery to a recceiver is not checked here and is carried by the backlog item M22.

These criteria describe the retained outcome; detailed acceptance methods require a plan before activation.

##### Dependencies And Decisions

D1, D2, D22 and D24 apply.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-14, the revision (a separate new module `reccaster`, `recsync` untouched) accepted by the owner in chat, replacing the first plan; 2026-11-15, the second revision (audit of module dependencies, step 7, T10) accepted by the owner in chat
Implementation Authorization: 2026-11-14, authorized by the owner in chat for the revision; 2026-11-15, authorized for the second revision
Superseded Plan Artifacts: the first plan of 2026-11-14 (replace the client of `recsync`, keep the key `recsync`)

1. Done: read every hunk of the diff between the `client/` directory of the pin and reccaster `1.9.7` (T1).
2. Add the pin block of `reccaster` with the key `RECCASTER` and its declarations (`reccaster_DEPS`, `reccaster_CONF_TYPE`) to the module set following the procedure for adding a module; `auto` when the module allows it, otherwise a `conf.reccaster` rule, and `reccaster_CONF_SITE_LINES:=SKIPDEMO=YES` so that the demo IOC is not built (D22).
3. Run `make init` and `make conf` on both test machines from a clean checkout (the step stays even if the module does not need it), build and install, then run the metadata and the checks.
4. Run the loader, the reccaster fragment verification and the integrated verification.
5. Compare the status records of an IOC with `recsync` and with `reccaster`; run the case of both modules in one tree.
6. Update the documents of this repository that name recsync or reccaster, run the scratch mutations, record the results here and in the text of #101; each commit, push and issue operation waits for its own trigger.
7. Reproduce the failure of the CI (`make check.module-deps` with the source of `recsync` and of `reccaster` both present), change the audit for DB and DBD names only (D24), and verify the full-tree audit before and after, with a scratch mutation in which a third module names the ambiguous DBD (T10); then push and read the CI of all six systems.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Source | every hunk of the diff between the pin `client/` and the new pin read and classified | local | no hunk that changes behavior, or each one named and accepted |
| T2 | Build | the new pin block and declarations, `make init`, `make conf` and the module build from a clean checkout | both machines | `libreccaster.so`, `reccaster.dbd` and `db/reccaster.db` installed in `reccaster-1.9.7` and no `bin/<arch>/demo`; `recsync` untouched |
| T3 | Metadata and checks | `iocsh_metadata.bash record`, `generate`, `check`, then `check.module-deps`, `check.deps`, `check.env` | both machines | each passes for the new module |
| T4 | Loader | an IOC through `iocsh.bash` with `module reccaster`, the static inspection, and a start with `module recsync` unchanged | both machines | each library loads from its selected module directory with no inspection defect |
| T5 | Fragment | `verify_reccaster.sh` with `RECCASTER` set to the new module, and the integrated verification | both machines | the status records exist as with `recsync` and the integrated verification passes |
| T6 | Status records | the status-record check of T5 for an IOC with `recsync` and for an IOC with `reccaster`; delivery to a recceiver is not checked | both machines | the status records of the two modules are equal; the missing delivery check is carried by the backlog item M22 |
| T7 | Coexistence | both modules installed in one tree, and an IOC that asks for both modules | both machines | the outcome is recorded: a start that loads both is stopped or reported, or the duplicate registration is shown and documented |
| T8 | Documentation | the documents of this repository that name recsync or reccaster, with the module table of `module-set.md`, compared with each other and with `configure/RELEASE`; the module count in the README of the distribution repository is out of scope | local checkout | they agree on both modules, the pin, the key and the directory |
| T9 | Checks can fail | scratch mutations: a wrong repository URL, a missing `reccaster_CONF_TYPE`, a wrong `RECCASTER` path in the fragment test, and `SKIPDEMO=YES` left out (the `demo` executable is installed) | local | each makes the intended check fail |
| T10 | Full-tree audit | `make check.module-deps` for every module with the source of `recsync` and of `reccaster` both present, before and after the change of the audit, and a scratch mutation in which a third module names the ambiguous DBD | local, then both machines | before: the two findings of CI; after: no finding; the third module still gets `unknown` |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-14 | local | Passed | The `client/` directory of the pin `9834b94` exported and compared with the tag `1.9.7` of reccaster (`diff -ru`): 15 hunks in `caster.c`, `castMain.cpp`, `castudp.c`, `dbcb.c`, `sockhelpers.c`, `testsock.c`, `testtcp.c` and `demoMain.cpp`, all read; none changes behavior (renamed variables, split declarations, `return(0)` to `return 0`; in `castudp.c` the renamed inner `ret` hid an outer `ret` that every exit leaves unchanged). `configure/CONFIG_SITE` and `configure/RELEASE` differ only in the depth of their `-include` lines; `castApp/Db` and `iocBoot` are identical. |
| T2 | 2026-11-14 | Debian 13 and Rocky Linux 8.10 test machines, and the local Debian 13 tree | Passed | The new pin block (`RECCASTER`, `tags/1.9.7`), `reccaster_DEPS`, `reccaster_CONF_TYPE:=auto` and `reccaster_CONF_SITE_LINES:=SKIPDEMO=YES` built through `make RECCASTER`, `make conf.release.modules`, `make conf.reccaster`, `make build.reccaster` and `make symlink.reccaster` in a scratch overlay of the installed tree (the installed tree is only linked). The source checkout is at the tag `1.9.7`; the module `reccaster-1.9.7` holds `cfg`, `configure`, `db/reccaster.db`, `dbd/reccaster.dbd` and `lib/linux-x86_64/libreccaster.so`, and has no `bin` directory, so no `demo`. `recsync` is untouched. The `auto` type needs no `conf.reccaster` rule of its own. Deviation from the plan: `make RECCASTER` and `make conf.release.modules` replaced the whole `make init` and `make conf`, which would clone every module. The first attempt installed into the wrong place because the harness gave `INSTALL_LOCATION` on the make command line instead of in `configure/CONFIG_SITE.local`; the evidence is the corrected run. |
| T3 | 2026-11-15 | the same three trees; CI of all six systems | Passed | The CI of the commit that added the module (`0291307`) failed on all six systems: `make github.check` stopped in `check.module-deps` with two findings, `unknown: reccaster.dbd` at `castApp/src/Makefile:26` of `recsync-src/client` and of `reccaster-src` (a DBD name that two modules own is ambiguous in the audit). The first result below, written on 2026-11-14, ran `check.module-deps` for `reccaster` alone in a checkout without `recsync-src`, so it did not show this; T10 reran the full-tree audit. After the fix of the audit (`6e35b28`, pushed with the register commit `5c5e54c`) the CI passes on Debian 12, Debian 13, Rocky Linux 8, Rocky Linux 10, Ubuntu 24.04 and Ubuntu 26.04, and the linter passes. Earlier evidence: `check.module-deps` for `reccaster`: declared `null.base`, observed none, no finding. The loader metadata is written by the build (`record` and `generate`) and checked by `symlink.reccaster`; it names the macro `RECCASTER`, the library `reccaster` and the DBD `reccaster.dbd`. `check.deps`: 0 files with `RPATH`, `ABSPATH` or lost `$ORIGIN`; `check.env`: 0 findings. Limit: in the overlay the scan counts 16 shared objects, not the 82 of a full tree, because the other modules are links. |
| T4 | 2026-11-14 | the same three trees | Passed | A real IOC through the `iocsh.bash` of the overlay with `module reccaster` loads `reccaster-1.9.7/lib/linux-x86_64/libreccaster.so` and exits 0 after the static inspection of the loader; `module recsync` loads its own library and exits 0. |
| T5 | 2026-11-14 | the same three trees | Passed | `verify_reccaster.sh` with `RECCASTER_MODULE=recsync` and with `RECCASTER_MODULE=reccaster` (the tc32sim IOC rebuilt against each module, then `iocInit`): 2 of 2 checks each. `verify_integrated.sh` with each module: 22 of 22 checks each, as before. The two scripts read the new variable `RECCASTER_MODULE` (default `recsync`); the checks of `recsync` are unchanged. A first run failed because the harness used a `base` that was a link: `$(EPICS_BASE)/../modules` then named the installed tree and not the overlay; the evidence is the run with `base` as a directory of links. |
| T6 | 2026-11-14 | the same three trees | Passed | The same fragment loaded after `module reccaster` and after `module recsync` creates the same records, `t13:Msg-I` and `t13:State-Sts`. Delivery to a recceiver is not checked, as for `recsync` today; the backlog item M22 carries the test server. |
| T7 | 2026-11-14 | the same three trees | Passed | An IOC that loads `module recsync` and `module reccaster` starts, exits 0 and prints no message; both libraries are loaded. The `var` table lists `reccastTimeout` and `reccastMaxHoldoff` once, as it does with either module alone. What the second registration does to a variable that the IOC sets afterwards was not examined, so an IOC loads only one of the two modules. |
| T8 | 2026-11-14 | local checkout | Passed | `module-pins.md` names `reccaster`, `RECCASTER`, `tags/1.9.7`, `1.9.7` and `reccaster-1.9.7`, equal to `make print-INSTALL_LOCATION_RECCASTER` and `configure/RELEASE`; `module-set.md` (source directory and organization variable; `reccaster` follows the default rule, so the loader table, which lists the exceptions, has no row for it), `make-targets.md` (`conf.reccaster` is in the zero-dependency list that `make print-MODS_ZERO_VARS` prints), `common-iocsh-fragments.md`, `common-iocsh-fragment-macros.md`, `load-common-iocsh-fragments.md`, `first-environment.md` and `run-fragment-verification-suite.md` (the variable `RECCASTER_MODULE`) agree; the book builds with no warning. |
| T9 | 2026-11-14 | local | Passed | Four scratch mutations: a wrong repository URL stops `make RECCASTER` (exit 2); a missing `reccaster_CONF_TYPE` stops it with `Missing reccaster_CONF_TYPE declaration`; leaving out `SKIPDEMO=YES` builds and installs `bin/linux-x86_64/demo`, which the T2 expectation of no `bin` directory rejects; a wrong module name in `RECCASTER_MODULE` stops `verify_reccaster.sh` (exit 2). |
| T10 | 2026-11-15 | local checkout, and the Debian 13 and Rocky Linux 8.10 test machines | Passed | `make check.module-deps` for all 37 modules with the sources of `recsync` (pin) and of `reccaster` (tag `1.9.7`) both present: with `tools/audit_module_deps.bash` before the change it stops with the two findings of the CI (`unknown: reccaster.dbd` at `castApp/src/Makefile:26` of both modules), exit status 2, on all three; after the change exit status 0 and no finding, and the rest of the output is equal. Scratch mutations in a hard-linked copy that leaves the sources unchanged: a third module (`std`) that names `reccaster.dbd` in its Makefile and a third module (`iocStats`) that names `reccaster.db` in a substitutions file still get `unknown`; the module `reccaster` that names its own `reccaster.db` in a substitutions file passes with the change and fails with three findings before it. `bash -n` and `shellcheck` of the tool report nothing. Limit: a scratch checkout whose module sources are symlinks gives empty catalogs, because the audit lists files with `find` and does not follow a symlinked root, so it cannot reproduce the failure. |

##### Closure Evidence

Observed 2026-11-15 at 17:28 UTC: the module and its documents are on `origin/master` in the commits `a667fcc` and `0a972ea`, and the change of the audit of module dependencies in `6e35b28` (D24); the register commits are `0291307`, `c4559e6` and `5c5e54c`. The CI of all six systems and the linter pass for `5c5e54c` (Debian 12, Debian 13, Rocky Linux 8, Rocky Linux 10, Ubuntu 24.04 and Ubuntu 26.04); the CI of `0291307` had failed on all six with the two findings `unknown: reccaster.dbd` (T3). Issue #101 is CLOSED as completed (closed 2026-11-15 at 17:20 UTC) with its six acceptance criteria checked and its body updated for the audit change. T1 to T10 are Passed. The register change that records this closure is the commit that follows `5c5e54c`.

#### M14 - Load pyDevSup through the IOC loader

Origin: 441e2e0 / M14
Identity History: none
GitHub Issue: #139 (https://github.com/jeonghanlee/EPICS-env/issues/139)
Status: Complete

Retired on 2026-11-23 by D42: the loader does not support pyDevSup, and the Python work goes on separately. The scope, the plan and the tests below are the plan that D42 replaced.

GitHub state observed: CLOSED (reason not planned) at 2026-11-23T19:20:22Z, label `enhancement`, milestone Backlog; its body was rewritten at the close with the result of the trial and the criteria that apply, all checked, and a closing comment names the reason. Recheck with `gh issue view 139 -R jeonghanlee/EPICS-env --json state,url`.

##### Summary

An exploratory run loaded its library and database definition into the plain `softIoc` and processed a record; relocation, the library name that carries the Python version, and the loader rules are not examined

##### Scope

Make the installed loader `iocsh.bash` load pyDevSup into a plain IOC (`softIocPVX`): declare its library and DBD in `configure/CONFIG_MODS_IOCSH`, with the library stem computed from `PY_LD_VER` (D41), and set the Python package path in the module metadata if the check shows it is needed. Add a check that processes a real Python-backed record and repeats the start from a relocated tree, and change the pyDevSup assertion of `verify_dependency_graph.bash` from no load to the loaded library and DBD.

Out of scope: a pyDevSup version update, a change of the installed Python runtime, a new pyDevSup patch, the `softIocPy` executable as a loader target, platforms other than the two test machines, macOS (M15), and changes to published release tags.

##### Completion Criteria

- The real loader starts pyDevSup in a plain IOC and verifies relocation, Python-version library naming, and loader selection.
- A Python-backed record is processed through the loader, and the loaded library and the Python runtime are identified.
- The start works from a relocated copy of the tree with the original tree and checkout unavailable, on Debian 13 and Rocky Linux 8.10.
- The new check fails on the unchanged loader, and the whole loader suite passes on both machines.

These criteria describe the retained outcome; detailed acceptance methods require a plan before activation.

##### Dependencies And Decisions

D4, D39 and D41 apply; D39 returns the item to Not started and D41 fixes the design decisions of the plan. The prior deferred row carried no plan; the plan below is accepted, and the implementation was authorized on 2026-11-23 and stopped the same day. D42 decides that the loader does not support pyDevSup and that the Python work goes on separately, so the item is not carried out; the row is Complete as a retirement since #139 was closed, with its Closure Evidence and the waived criteria.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-23, accepted by the owner after two third-person passes on `work/plan-pydevsup-loader.md`
Implementation Authorization: 2026-11-23, authorized by the owner in chat; ended the same day by D42
Superseded Plan Artifacts: none

1. Read the installed pyDevSup and the loader on copies of the trees of both test machines: the stem expression from `PY_LD_VER`, and whether a plain IOC needs the Python package path (T1, T2).
2. Write the new check `examples/iocsh/tests/verify_pydevsup.bash` (a start through `iocsh.bash` with a real Python-backed record, the identification of the loaded library and runtime, and the relocated start) and run it on the unchanged loader (T5).
3. Declare `pyDevSup_IOCSH_LIBS` and `pyDevSup_IOCSH_DBDS` in `configure/CONFIG_MODS_IOCSH` (the library from `PY_LD_VER`, `pyDevSup.dbd`) and, if T2 shows it, the Python package path in the module metadata; write the metadata again and rerun the check (T3, T4).
4. Change the pyDevSup assertion of `verify_dependency_graph.bash` from no load to the loaded library and DBD.
5. Add a dated entry for the changed premise to `docs/CLOSED_DOORS.md`, update the `pyDevSup` row of `docs/src/concepts/module-set.md` and the counts and the script list of `examples/iocsh/tests/README.md`.
6. Run the whole suite through `guest-suite.bash` on both machines with the final files (T6), record the results in this detail and in #139, and read the CI of the pushed commit (T7).

##### Test Plan

Objective: the installed loader starts a plain IOC with pyDevSup, processes a real record, selects the right library on both machines and does the same from a relocated tree; the new check fails on the unchanged loader. Real target: copies of the installed trees of the `1.5.0` environment of each test machine, the loader `iocsh.bash`, the real library, DBD and Python package of pyDevSup, and a loopback `caget`.

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Library name | the stem expression (`pyDevSup` plus `PY_LD_VER`) evaluated by the build rules on each machine; the written metadata names the library that exists | Debian 13 and Rocky Linux 8.10 test machines | `libpyDevSup3.13.so` and `libpyDevSup3.6m.so` are named and the loader finds each |
| T2 | Python path | a plain IOC loads the library and the DBD with and without the Python package path | Debian 13 test machine | the result decides whether the loader sets the path |
| T3 | Real record | an IOC through `iocsh.bash` processes a Python-backed record, `caget` reads its value, and the loaded library and the Python runtime are identified (`ldd` or the process maps) | both test machines | the value is the expected one; the library is the stem of T1 and the runtime is the installed Python |
| T4 | Relocation | the same start from a copy of the tree under another path, with the original tree and checkout unavailable | both test machines | status 0 and the same value; no path of the original appears in the loaded libraries |
| T5 | Check can fail | the new check on the unchanged loader | Debian 13 test machine | it fails and the test reports the failure |
| T6 | Suite | the whole loader suite through `guest-suite.bash` with the changed assertion | both test machines | the suite passes |
| T7 | CI | the pushed change | the six CI systems | pass |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | both test machines | Waived by D42 | Closure Evidence |
| T2 | 2026-11-23T19:13Z | Debian 13 test machine, copy of the installed `1.5.0` tree | Result: a plain IOC started by `iocsh.bash` processed the installed `pidmon` record (`caget` read `Running`) after `dlload` of the library, `dbLoadDatabase` of `pyDevSup.dbd`, `registerAllRecordDeviceDrivers`, `py "import devsup"` and `dbLoadDatabase` of the three DBD files under the Python package tree. Without `PYDEV_BASE`, `devsup` was imported from the original install path; with it, from the copy | scratch scripts of this session, not kept as evidence |
| T3 | Not run | both test machines | Waived by D42 | Closure Evidence |
| T4 | Not run | both test machines | Waived by D42 | Closure Evidence |
| T5 | Not run | Debian 13 test machine | Waived by D42 | Closure Evidence |
| T6 | Not run | both test machines | Waived by D42 | Closure Evidence |
| T7 | Not run | the six CI systems | Waived by D42 | Closure Evidence |

##### Closure Evidence

Retired by D42 on 2026-11-23, with no change of the loader: the trial M14 / T2 on a copy of the installed tree of Debian 13 processed the installed `pidmon` record through `iocsh.bash`, but needed the three device DBD files of the Python package tree (`_dbapi.dbd`, `_int64.dbd`, `_lsilso.dbd`), the command `import devsup` after the registration of the library, and the variable `PYDEV_BASE`, without which the IOC imports `devsup` from the install path that the build recorded. The library names follow `PY_LD_VER` (`libpyDevSup3.13.so` on Debian 13, `libpyDevSup3.6m.so` on Rocky Linux 8.10). Supporting this needs a general extension of the loader metadata or a fragment of its own for one module, which the owner judged too much work: the loader does not support pyDevSup, and the Python work goes on separately. Waived checks: T1 and T3 to T7 of this row and its four completion criteria, which belong to a loader change that is not written. The issue #139 was closed as not planned at 2026-11-23T19:20:22Z with its body rewritten to carry the trial result. The plan `work/plan-pydevsup-loader.md` and the copy of the tree used for the trial are not evidence of this row.

#### M15 - Patch revert on macOS

Origin: 441e2e0 / M15
Identity History: none
GitHub Issue: #134 (https://github.com/jeonghanlee/EPICS-env/issues/134)
Status: Complete

##### Summary

Linux results do not verify macOS execution; the Darwin mca path stays in the code

##### Scope

Verify the patch revert on actual macOS.

Out of scope: implementation beyond this retained item and changes to published release tags.

##### Completion Criteria

- Actual macOS patch apply/revert execution verifies the Darwin mca path and clean restored sources.

T1 through T3 cover initial application, restoration to the pinned contents and reapplication.

##### Dependencies And Decisions

D4 deferred this row for want of a macOS machine. D66 (2026-12-13) returns it to Not started: the native macOS installation is on `master`, and the work is done on macOS by a session that works there.

The plan covers local verification with the documented Homebrew tools. CI integration, system-tool support, changes to opcua revert ordering and patch documentation updates are outside this run.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-14, the reviewed plan for one native run and four scratch mutations; revised after the original T2 failure to regenerate the mca patch against its existing pin and repeat the native checks
Implementation Authorization: 2026-12-14, owner approval to execute the accepted plan, including the selected patch regeneration and verification
Superseded Plan Artifacts: none

Observed state, read on Linux from `master` at `ff033e5` on 2026-12-13; nothing below was run on macOS by this reading:

1. The apply half runs on macOS. `scripts/install-macos.bash prepare` runs `make init` and `make patch`, the target `patch` holds `patch.mca.apply`, and the workflow `macos-base.yml` runs that step on a `macos-15` runner; its two runs on `e688781` ended with success (`gh run list --workflow macos-base.yml`). The log line of the mca patch was not read.
2. No shipped path runs `make patch.revert` on macOS: neither `scripts/install-macos.bash`, the workflow `macos-base.yml`, the tests under `examples/iocsh/tests/darwin/` nor `docs/src/procedures/install-macos.md` names it, and no check compares a source tree with its pin after a revert.
3. Three patches act only on Darwin through `make patch`, where this row named one: `patch/mca-libnet.p0.patch` (`mcaApp/CanberraSrc/Makefile`, targets `patch.mca.apply` and `patch.mca.revert`), `patch/darwin/7.0.10-site05-dylib-runpath.p0.patch` (`configure/os/CONFIG.darwinCommon.darwinCommon` of Base, taken by `base_patches` in `configure/RULES_FUNC`, where it sorts after the patches of `patch/`), and `patch/darwin/opcua-version-header.p0.patch` (`devOpcuaSup/Makefile`, targets `patch.opcua.version-header.apply` and `.revert`).
4. `patch/darwin/open62541-vendor-record.patch` is not part of `patch` or `patch.revert`: `scripts/install-macos.bash install` applies it with `patch -o` to a copy under `work/vendor-build/` and changes no source file.
5. On Darwin the opcua revert does not run in the reverse order of the apply. `patch.opcua.version-header.apply` and `patch.opcua.version-header.revert` are prerequisites of `patch.opcua.apply` and `patch.opcua.revert` (`configure/RULES_PATCH`), so the version header patch is first in both directions, while the comment at `patch.revert` in `configure/RULES_SRC` asks for the exact reverse. The two opcua patches change different files.
6. `scripts/install-macos.bash` puts the Homebrew `bash`, GNU `patch` (`gpatch`), `coreutils`, `findutils`, `gawk`, `gnu-sed` and `make` first in `PATH` for its own run and has no subcommand for a revert. A `make patch.revert` typed in a shell runs with the tools of that shell. `tools/revert_patch.bash` calls `patch` with `--batch --forward --ignore-whitespace --no-backup-if-mismatch`, and the revert of the Base patches orders them with `sort -r` without `LC_ALL=C`; whether the system `patch`, `bash` and `sort` of macOS give the same result is not known.
7. On Darwin `SRC_NAMES` holds neither `measComp` nor `linStat`, so their targets drop out of `patch` and `patch.revert` together.
8. The documents do not follow the Darwin patches: `patch/README.md` has a row for `mca-libnet` and none for the two files under `patch/darwin/` that `make patch` applies; the row of `darwin/opcua-version-header.p0.patch` in `docs/maintainer/concepts/upstream-patch-carry.md` names the pin `62e4918`, and the pin is `1fe8fb6`; no document names `7.0.10-site05-dylib-runpath.p0.patch` or `open62541-vendor-record.patch`.
9. Issue #134 asks for more than the criterion of this row: the aggregate `make patch` and `make patch.revert`, sources restored to their contents before the apply with no rejected hunk, an apply again after the revert, and a record of the macOS version, the tool versions and the source revisions.

**Execution sequence on macOS**

1. Use a fresh checkout of `e1db409` under `work/tmp/` on an Apple Silicon Mac. Set a writable installation path in the checkout. Prepare the Homebrew dependencies listed in `scripts/install-macos.bash` before initializing the verification sources. In the verification shell, follow the PATH and Homebrew Bash instructions in [Set up a shell](src/procedures/set-up-shell.md#prerequisites). Record the resolved paths and versions of Bash, make, patch and sort and confirm they select the Homebrew tools. Run `make init` separately. The installer's `prepare` command would apply the patches before the initial state could be captured.
2. Freeze the expected patch inventory from the unmodified commit before any run. Of the 49 tracked patch files under `patch/`, exclude the six linStat 1.2.1 patches, `measComp-CONFIG_MEASCOMP.p0.patch`, the inactive `pvxs-1.3.1.p0.patch` and the install-only `darwin/open62541-vendor-record.patch`. Record the relative path, target source and SHA-256 of each of the remaining 40. For the corrected run, retain the original inventory and make a candidate inventory with only the mca digest updated to the SHA-256 in Verification Results. Copy the regenerated `patch/mca-libnet.p0.patch` over the file at the same path in the fresh `e1db409` verification checkout. Before T1, compute the SHA-256 of the destination file and require it to match the candidate inventory. Use that inventory for the normal run and all four mutations.
3. Confirm that Base and every configured Darwin module are at their pinned revisions and that `git status --porcelain` produces no output in each source. Capture the initialized state of every source tree: relative paths, file types, executable bits, regular-file SHA-256 values and symlink targets. Exclude Git metadata and keep evidence outside the measured trees. Use the same scope and fields for every later comparison.
4. Run T1 through T3 once in the same Homebrew shell. After normal T3 passes, make a separate working copy for each mutation from the checkout saved at T2. Before changing a rule, verify each copy against the initialized source revisions and file manifest and confirm that every source has clean Git status. Run each mutation once. Mutations 1, 2 and 4 start with the initial apply in T1. Mutation 3 starts with reapplication in T3. No reruns are scheduled.
5. Retain each run's macOS version, build and architecture, source revisions, tool identities, hashes of the actual rules and checks used, commands, stdout, stderr and native exit statuses under a separate evidence directory in `work/`. Record confirmed differences as Failed and unavailable evidence as Incomplete for the affected claim. Preserve both if separate claims are affected. Before replay, compare the complete membership and hashes of the replay copy with the frozen originals. Keep the original evidence and record the replay result separately.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | System | Run `make patch` and check the applied changes in the three Darwin-specific files listed above. Capture the complete applied state of every target source and read back its membership and hashes before running `make patch.revert`. If capture fails, retain the applied checkout and report Incomplete. | Pinned Darwin sources, verified initial state and 40-patch inventory | Both targets exit 0. Apply and revert each account for every expected patch exactly once. For the opcua version-header apply, correlate the change to `devOpcuaSup/Makefile` with its patch. Each reverse must report `Reverting applied patch`. A skip does not count. |
| T2 | System | Compare the restored sources with the initialized state before cleanup. Check Git status, file contents and the filesystem search for leftovers separately. When T2 passes, save a copy of the complete restored checkout before running T3 in the normal checkout. Use the saved checkout as the source for all four mutation copies. | Same checkout immediately after T1 | Revisions match, Git status is clean, all captured source entries match exactly, and there are zero `.orig` and zero `.rej` files, including in Git-ignored paths. If restoration fails, record T2 as Failed and T3 as Incomplete. |
| T3 | System | Run `make patch` on the verified restored sources in the normal checkout. Compare against both the frozen inventory and the applied state saved in T1. | Same checkout after T2 passes | Exit 0, the 40 expected patches applied once each, and the complete source state matches the first apply. |

For each mutation, retain the rule change, verify the hash of the file used, and record evidence that the change reached the intended step. Count a mutation only when the named check reports the expected difference.

| Mutation | Change in the isolated copy | Expected failing check |
| --- | --- | --- |
| 1 | Omit the mca patch from the initial apply. | T1 identifies the missing inventory entry and missing change to `mcaApp/CanberraSrc/Makefile`. |
| 2 | Leave an `.orig` file in the mca source at the end of revert. | T2's search reports the exact path before cleanup. |
| 3 | In mutation 3's verified working copy, remove the `patch.opcua.version-header.apply` prerequisite of `patch.opcua.apply` in `configure/RULES_PATCH`. Record the changed file's hash and run T3 there. | The reapply check identifies the missing inventory entry and the content difference in `devOpcuaSup/Makefile` against the normal T1 capture. |
| 4 | Leave one byte changed in an existing tracked source file at the end of a revert that exits 0. | T2's content comparison identifies the path and hash difference independently of Git status. |

##### Verification Results

The normal run used EPICS-env `e1db409` on macOS 26.7.3 (25G342), arm64, with Homebrew Bash 5.3.20, GNU Make 4.4.1, GNU patch 2.8.1 and GNU sort 9.12. The isolated checkout and evidence are retained under `work/tmp/m15-native-20261214/`. The paths below are relative to `evidence/normal/`. The first three results describe the original patch.

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-14T18:36:46Z | Normal run, Base and 32 pinned Darwin modules | Passed | Both targets exited 0. The apply and revert inventories matched all 40 expected patches exactly once. The changes to the three Darwin files matched their patch hunks. See `apply.comparison.json`, `applied.files.json`, `revert.comparison.json` and both command receipts. |
| T2 | 2026-12-14T18:36:50Z | Same checkout immediately after revert | Failed | All original source entries and revisions matched. The sole extra entry was `mca-src/mcaApp/CanberraSrc/Makefile.orig`, also reported by Git as untracked. It first appeared in the applied capture and matched the original Makefile's SHA-256. GNU patch reported an offset of -1 line during apply. One `.orig` and zero `.rej` remained. See `apply.stdout`, `restoration.json` and the initial, applied and restored file manifests. |
| T3 | 2026-12-14T18:36:50Z | Normal run stopped after T2 | Incomplete | The checkout did not meet the clean-restoration precondition. Reapplication and the four mutations were not run. |
| T1 | 2026-12-14T18:43:50Z | Fresh native checkout at `e1db409` with the regenerated mca patch | Passed | All 40 patches applied and reverted exactly once, with both targets exiting 0. The three Darwin file changes matched their patches. The mca hunk applied at line 62 without offset or fuzz. |
| T2 | 2026-12-14T18:43:54Z | Corrected run after revert | Passed | Base and all 32 modules matched their original revisions and file manifests. Git status was clean for all 33 sources. Zero `.orig` and zero `.rej` files remained. |
| T3 | 2026-12-14T18:44:04Z | Corrected run after clean restoration | Passed | Reapplication exited 0 with 40 expected patches and no missing or extra applications. The complete reapplied state matched the initial applied state. |

The candidate was generated by `make patch.mca.make` on mca `687d563`. Its SHA-256 is `f61d159a0628cebdbf6ce4b4250ecc23ee2c6d0017b0e6ea475900148500b5a9`. The original and regenerated patches produced byte-identical Canberra Makefiles on that pin. Corrected-run evidence is under `work/tmp/m15-refresh-20261214/evidence/`: the normal run holds the three comparison records, `restoration.json` and `reapply.diff.json`.

The four independent copies completed by 2026-12-14T18:48:13Z. M1 reported the missing mca patch and Canberra Makefile change. M2 reported the exact leftover path `mca-src/m15-proof.orig`. M3 reported the missing opcua version-header patch and the difference in `devOpcuaSup/Makefile` during reapplication. M4 reported the content hash difference in the Canberra Makefile after a successful revert, and the byte comparison confirmed exactly one changed byte. Each case directory holds its rule change, comparison and `finished.json`.

##### Closure Evidence

- Landing: commit `ceb9c7b` ("Refresh the macOS mca patch against the pinned source", `patch/mca-libnet.p0.patch` and this document) is on `origin/master`. After `git fetch` at 2026-12-14T21:03Z, `git merge-base --is-ancestor ceb9c7b origin/master` ended with status 0.
- Issue: #134 is closed since 2026-12-14T19:21:46Z by the `Closes #134` footer of that commit (`gh issue view 134 -R jeonghanlee/EPICS-env --json state,closedAt`, read at 2026-12-14T22:00Z).
- CI of `ceb9c7b`: the six Linux workflows and Linter Run ended with success (`gh run list -R jeonghanlee/EPICS-env`, read at 2026-12-14T20:46Z). The workflow `macOS installed IOC` (run 49371591966) did not run: its third attempt ended at 2026-12-14T21:01:45Z with the job `installed-ioc` cancelled after 15 minutes in the queue, no runner name and no step, and the annotations "The job was not acquired by Runner of type hosted even after multiple attempts" and a notice on the capacity of the macOS arm64 runners.
- Owner decision (2026-12-14): the row is closed without a macOS CI run of `ceb9c7b`. The evidence of the criterion is the native run on Apple Silicon (T1 to T3 of the corrected run and the four mutations); CI integration is outside this row (Dependencies And Decisions).

#### M16 - Original OPC UA demo startup data

Origin: 441e2e0 / M16
Identity History: none
GitHub Issue: #135 (https://github.com/jeonghanlee/EPICS-env/issues/135)
Status: Complete

Retired on 2026-11-23 by D39: the original startup files of the opcua example are removed and `opcua-server-sim` is its default, so no original startup is left to verify.

GitHub state observed: CLOSED (reason not planned) at 2026-11-23T08:35:20Z, label `enhancement`, milestone Backlog; its body was rewritten at the close with the criteria that apply, all checked, and a closing comment names the removal. Recheck with `gh issue view 135 -R jeonghanlee/EPICS-env --json state,url`.

Related issue: [#93](https://github.com/jeonghanlee/EPICS-env/issues/93), observed CLOSED on 2026-11-05 at 03:05 UTC. Its acceptance text and closure comment explicitly leave the original Unified Automation startup data path outside the completed loader scope. It is not a dedicated issue for this item. Recheck with `gh issue view 93 -R jeonghanlee/EPICS-env --json state,body,comments`.

##### Summary

The 69 nodes of its databases come from the Unified Automation example server, which needs a registered download; a server written to imitate those nodes would be a stand-in

##### Scope

Read the original `opcua-IOC-demo` startup data path.

Out of scope: implementation beyond this retained item and changes to published release tags.

##### Completion Criteria

- The original demo startup data path is documented from the real Unified Automation server and its 69 database nodes.

These criteria describe the retained outcome; detailed acceptance methods require a plan before activation.

##### Dependencies And Decisions

D4 and D39 apply. D39 retires the item on 2026-11-23: the original startup files of the opcua example are removed (commit `b4eb90f`) and `opcua-server-sim` is its default (D36), so the documentation from the real Unified Automation server is no longer needed. The row is Complete since #135 was closed, with its Closure Evidence and the waived criterion. No implementation plan or authorization is carried by the prior deferred row.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

Define the implementation sequence and resolve the scope questions above when this item is activated.

##### Test Plan

No accepted test plan is recorded for this item. Define checks using the real implementation and required environment before execution.

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |

##### Verification Results

No completed acceptance result is carried for this item. The context in Summary does not establish completion.

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |

##### Closure Evidence

Retired by D39 on 2026-11-23: the original startup files `st.cmd` and `st-milo.cmd` of the opcua example were removed by commit `b4eb90f`, and `opcua-server-sim` is the default server of the example (D36, #99 closed), so no original startup is left to verify. Waived check: the documentation of the original startup data path from the real Unified Automation server and its 69 database nodes, which is the only completion criterion. The issue #135 was closed as not planned at 2026-11-23T08:35:20Z.

#### M17 - Libera cross-build and run paths

Origin: 441e2e0 / M17
Identity History: none
GitHub Issue: #133 (https://github.com/jeonghanlee/EPICS-env/issues/133)
Status: Deferred

##### Summary

Needs the real nine-module cross-build; the Libera reference is `docs/libera-cross-build.md`

##### Scope

Verify the Libera cross-build and the run paths of its libraries and programs. The generated library path profile left the scope on 2026-12-30, because `574fc22` removed it from the Libera scripts.

Out of scope: implementation beyond this retained item and changes to published release tags.

##### Completion Criteria

- The actual nine-module cross-build passes the checks in docs/libera-cross-build.md, the run path checks included.

These criteria describe the retained outcome; detailed acceptance methods require a plan before activation.

##### Dependencies And Decisions

D4 applies. No implementation plan or authorization is carried by the prior deferred row.

The required inputs and verification requirements are in [Libera cross-build reference](libera-cross-build.md).

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: none

Define the implementation sequence and resolve the scope questions above when this item is activated.

##### Test Plan

No accepted test plan is recorded for this deferred item. Define checks using the real implementation and required environment before execution.

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |

##### Verification Results

No completed acceptance result is carried for this item. The context in Summary does not establish completion.

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |

##### Closure Evidence

None. This item remains Deferred.

#### M18 - Insert `on error break` in `iocsh.bash` when the startup file has none

Origin: 441e2e0 / M18
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The startup files of this repository carry the line `on error break`; a startup file of a user may not. The generated startup of `iocsh.bash` sets `on error break` for itself, but it loads the caller's file with `iocshLoad`, whose new scope starts with `on error continue` (`iocshScope` in `modules/libcom/src/iocsh/iocsh.cpp` of `R7.0.10`), so a file without the line goes on after an error and the IOC ends with status 0 (probe of 2026-11-20 with the installed `softIocPVX`). The owner decided on 2026-11-20 that `iocsh.bash` reads the startup file and inserts the line when the file has none, and took the recommended answers to the design questions (D35).

##### Scope

Implement D35 in `read_startup` of `tools/iocsh.bash`, its tests and the documents.

Out of scope: a startup file without a directive, a start without a startup file, the generated startup, an error inside a file that the startup file loads with `iocshLoad` (that file runs in a scope of its own that starts with `on error continue`), an option or a variable to turn the insertion off, and a GitHub issue until the owner opens one.

##### Completion Criteria

- `iocsh.bash` writes `on error break` in place of the first directive line of a startup file that has a directive and no `on error` line, without moving a line, and says so with the clause `; on error break added at line <line>` at the end of the start message and of the last line of `-n`; a file with an `on error` line, a file without a directive and a start without a startup file are unchanged; verified with the real loader and `softIocPVX` on both test machines, and the loader suite passes there.
- The documents state the behaviour and the line `on error continue` as the way to keep the old behaviour.

##### Dependencies And Decisions

D2 and D35 apply.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-21, accepted by the owner after four third-person and three second-person passes on the plan
Implementation Authorization: 2026-11-21, authorized by the owner
Superseded Plan Artifacts: none

The plan is `work/plan-on-error-break.md` (2026-11-20); its steps follow D35.

1. `tools/iocsh.bash`: `read_startup` notes an `on error` line and the first directive line and, when a directive exists and no `on error` line, writes `on error break # added by iocsh.bash` into that copy line; the start message and the last line of `-n` end with `; on error break added at line <line>`; the header comment and usage text where they describe the startup file.
2. `examples/iocsh/tests/verify_shell_lifecycle.bash`: checks for a file with a directive and no `on error` line (the error is named at its original line, later lines do not run, and the start message and the last line of `-n` end with `; on error break added at line <line>`), a file with `on error continue`, a file with `on error break`, a file whose first directive is not the first line, a file with two directives (only the first is replaced), a file with an `on error` line below the first directive, a directive line with a trailing comment that holds a macro reference, and a file without a directive; each check shown to fail on a scratch copy of the loader with the behaviour removed.
3. Documents: `installed-module-loader.md` (The generated startup), `run-ioc-from-installed-modules.md`, the row of `iocsh.bash` in `tools-and-scripts.md`, and a sentence on the changed behaviour in `docs/src/tutorial/first-loader-ioc.md`, the first page of the book that shows a startup file and that does not explain its `on error break` line.
4. Register, and a notice to the sessions that write startup files for the loader.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | New checks | the new checks of `examples/iocsh/tests/verify_shell_lifecycle.bash` with the real loader and `softIocPVX`, after `make install.iocsh` has installed the changed loader into the tree that the tests run | both test machines | every check passes |
| T2 | Checks can fail | scratch copies of the loader with one behaviour removed each, each put in place of `base/bin/<arch>/iocsh.bash` in a copy of the installed tree that `IOCSH_TEST_TREE` names | one test machine | each copy fails the matching check |
| T3 | Suite | `examples/iocsh/tests/run_all.bash` in the sandboxes through `tools/module-check/guest-suite.bash`, with the uncommitted files laid over the sandbox checkout and the changed loader installed | both test machines | the suite passes |
| T4 | Static | `bash -n` and shellcheck on the changed scripts | local | no finding |
| T5 | CI | the pushed change | six systems | pass |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-21T08:15Z | sandboxes of Debian 13 and Rocky Linux 8.10: the 41 files that differ from the sandbox checkout `30c6919` laid over it, `make install.iocsh` status 0, installed loader and `tools/iocsh.bash` with the same SHA-256 (`3268bc2fce587c00`), test script `1e6cccec84012aaf` | Pass on both: `verify_shell_lifecycle` ends with 42 checks and no failure, 12 of them the new checks (the six cases of the plan, the message and the show mode in the first case, and one more case with an indented `on error continue` line). Before the indented case was added, the same script on the local tree of release 1.5.0 passed 41 checks | `work/scratch/m18-r/guest/t1-debian13.log`, `t1-rocky8.log` |
| T2 | 2026-11-21T08:19Z | local Debian 13, a scratch copy of the local tree with the loader under test in place of `base/bin/linux-x86_64/iocsh.bash`, the test script of T1 | Pass: the changed loader passes all 42 checks, and each of eight scratch copies fails the matching checks and no other: no insertion fails seven checks; a line written although the file has an `on error` line fails three; only an `on error break` line counting as one fails two; a new first line in place of the directive line fails six; the directive text copied into the line fails one (the macro case); no clause in the show mode fails one; no clause in the start message fails three; no indented line counting fails one. No copy can fail the check that a file without a directive is unchanged, because the code has no path that writes a line for such a file. The runs were local and not on a test machine as the plan states; the script and the loaders are the real ones | `work/scratch/m18-r/mut-run.out`; the copies `work/scratch/m18-r/mutants/` |
| T3 | 2026-11-21T08:36Z | sandboxes of Debian 13 and Rocky Linux 8.10, checkout `30c6919` with the 41 files laid over it, installed loader `3268bc2fce587c00` and test script `1e6cccec84012aaf` | Pass on both: the suite ends with status 0, 18 scripts with exit 0, 328 checks, no FAIL line (868 s on Rocky Linux, 975 s on Debian); `verify_shell_lifecycle` has 42 checks in it. Before the run the owner approved the removal of two leftover directories of earlier runs on the Rocky Linux machine, which had too little free space | `work/scratch/m18-r/guest/t3-rocky8.log`, `t3-debian13.log` |
| T4 | 2026-11-21T08:22Z | local Debian 13 | Pass: `bash -n` and shellcheck give no finding on `tools/iocsh.bash` and `examples/iocsh/tests/verify_shell_lifecycle.bash` | command output |
| T5 | 2026-11-21T19:25Z | CI of commit `17c218acf38009910d92b0553a8d2d9388f411ed` on `origin/master`, which holds the loader change (`323c921`) and the register change (`17c218a`) | Pass: the six OS workflows, the linter and the documentation deployment ended with success (Debian 12, Debian 13, Rocky 10, Rocky 8, Ubuntu 24.04, Ubuntu 26.04, Linter Run, Deploy Docs) | `gh run list --repo jeonghanlee/EPICS-env --commit 17c218acf38009910d92b0553a8d2d9388f411ed`; run ids 44938287399, 44938287372, 44938287388, 44938287466, 44938287452, 44938287422, 44938287500, 44938287387. The CI does not run the loader suite, so T5 shows that the build and the existing checks still pass |

The runs of T1 to T3 were made with the test script `1e6cccec84012aaf`. The review of the implementation then found that no check used a file with two directives or an `on error` line below the first directive: a loader that writes the line at the last directive, and a loader that counts only an `on error` line above the first directive, passed all 42 checks. Three checks were added (45 in `verify_shell_lifecycle`, 15 of them new) and the header comment of the script was completed. On 2026-11-21 the changed script (`ada817981daac8aa`) passed 45 checks on both test machines with the loader `3268bc2fce587c00` installed (`work/scratch/m18-r/guest/t1b-debian13.log`, `t1b-rocky8.log`; on the Debian machine with the free-space limit of `guest-suite.bash` lowered to 2000000 KB for that one script, because 3.0 GB were free after the suite run) and locally on the tree of release 1.5.0, and the two loaders that had passed now fail one new check each (`work/scratch/m18-r2/`). The loader is the same file as in T3; the whole suite of T3 ran with the script before the three checks were added and was not run again.

##### Closure Evidence

The loader, its test section and the four document pages are commit `323c921` ("Insert on error break into a startup file that has none"); the decision, the plan state and the results T1 to T4 are commit `17c218a`. Both were pushed on 2026-11-21, and a fetch at 2026-11-21T19:42Z showed `origin/master` at `17c218a` with no difference to the local branch. The six OS workflows passed on `17c218a` (T5). On 2026-11-21 the notice of plan step 4 (what the loader now does with a startup file that has no `on error` line, and `on error continue` as the way to keep the earlier behavior) was sent to the 36 peer sessions that were live; the 10 offline sessions were not told.

The notice of step 4 of the plan went to the 36 live peer sessions on 2026-11-21.

#### M19 - Base unit test of makeRPath.pl

Origin: 441e2e0 / M19
Identity History: none
GitHub Issue: none
Related issue: #25 (https://github.com/jeonghanlee/EPICS-env/issues/25), carried by M2. The review of epics-base/epics-base#879 asked for the test.
Status: Complete

##### Summary

The upstream review of the corrected `makeRPath.pl` (epics-base/epics-base#879) asked for the comparison driver to become a Perl unit test of the kind Base runs under `make runtests`, after `test/tools/Snippets.plt`, `modules/libcom/test/yajlTest.plt` and `modules/database/test/ioc/dbtemplate/msi.plt`. Such a test runs from `O.<arch>` against the installed `@TOP@/bin/@ARCH@/makeRPath.pl`, uses only Perl 5.10.1 and core modules, and needs no Python original: the expected text of each case is derived by hand from the rules of the Base build, as `tools/makerpath/scenario_makeRPath.pl` already does for 14 scenarios.

##### Scope

Write `test/tools/makeRPath.plt` and the line `TESTS += makeRPath` of `test/tools/Makefile`, carry both inside `patch/7.0.10-site04-makerpath-perl.p0.patch`, verify the test through the real `make -C test/tools runtests` of the patched Base, and show that each case can fail. The cases: the 14 build inputs of the scenario test, the option forms (`-F` absent, another origin text, an empty root part, `--`, a usage error with exit 2, `-h`), `EPICS_DEBUG_RPATH`, and the deliberate differences (the symbolic link warning, a directory named with leading dots).

Out of scope: the upstream PR (the cherry-pick of the original port and the submission), the comparison with `makeRPath.py` and the installed-tree group, which stay in `tools/makerpath`, and hosts other than Linux.

##### Completion Criteria

- `make -C test/tools runtests` of the patched Base passes every case of `makeRPath.plt` under Perl 5.40.1 and 5.10.1 locally and under Perl 5.26.3 on the Rocky Linux 8.10 test machine.
- Each case is shown able to fail by a scratch mutation of the installed script, with the intended failing case written before the run.
- The patch with the two files applies and reverts on a fresh clone, and `patch/README.md` and the test plan name the test.

##### Dependencies And Decisions

D2, D8 and D11 apply. M2 provides the script and the scenarios; M19 waits for no other row.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-13, accepted by the owner in chat (`work/makerpath/plan-plt-test.md`, decisions as recommended)
Implementation Authorization: 2026-11-13, authorized by the owner in chat
Superseded Plan Artifacts: none

1. Write `test/tools/makeRPath.plt` in the style of `Snippets.plt`: a helper that runs the installed script as a child process and captures stdout, stderr and exit status; the cases of Scope with their expected texts written before the first run.
2. Add `TESTS += makeRPath` to `test/tools/Makefile`.
3. Build `src/tools` and `test/tools` of the patched Base source kept for the tests of M2, run `make -C test/tools runtests` with `PERL` as 5.40.1 and as 5.10.1, and keep the `.tap` files; report the first run before the patch is touched.
4. Prove each case can fail by the scratch mutations of M2 / T4, each with its intended failing case written before the run, the unmutated run first and the hash of the mutated file recorded.
5. Regenerate the site patch with the two files and run the patch round trip again.
6. Run `make build.base` and `make -C epics-base-src/test/tools runtests` on the Rocky Linux 8.10 test machine.
7. Record the results here, in `patch/README.md` and in the test plan; each commit and push waits for its own trigger.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Unit test | `make -C test/tools runtests` of the patched Base, the `.t` generated by `expandVars.pl` from `makeRPath.plt` | local Debian 13 under Perl 5.40.1 and 5.10.1; Rocky Linux 8.10 test machine under Perl 5.26.3 | every planned case passes; the `.tap` reports the planned count |
| T2 | Proof of failure | the scratch mutations of M2 / T4 applied to the installed script, the intended failing case of each written before the series | local Debian 13 | the unmutated run passes first; each mutation fails the intended case |
| T3 | Patch round trip | the patch with the two files applied in name order with the other patches and reverted in reverse order on a fresh clone | local Debian 13 and the Rocky Linux 8.10 test machine | both legs exit 0 and the tree returns to its original state |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-13 | local Debian 13 (Perl 5.40.1 and 5.10.1) and the Rocky Linux 8.10 test machine (Perl 5.26.3) | Passed | `make -C test/tools tapfiles` and `runtests` of the patched Base source, with the `.t` that `expandVars.pl` generates from `makeRPath.plt` (sha256 69cfe8a6decac3fe) against the installed `makeRPath.pl` (sha256 eee0f2160a3408af): 72 of 72 checks pass (24 cases on stdout, exit status and stderr) under each of the three interpreters; the Rocky run used a fresh clone of the pinned Base with all 22 patches applied and built with its own install location. A first run of the test under Perl 5.40.1 failed 21 stdout checks because the test did not strip the newline (`chomp` under a file-wide `local $/`); the test was corrected, the script unchanged. A first Rocky run against the tree kept from M2 / T5 failed the 4 message cases because that tree still holds the recording stub of T5 in place of `makeRPath.pl`; the tree was left as it is. |
| T2 | 2026-11-13 | local Debian 13 (Perl 5.40.1 and 5.10.1) | Passed | The 12 scratch mutations of M2 / T4 copied into the installed location and run through the same `makeRPath.t`: the unchanged script passed first (72 of 72), and each mutation fails the checks intended for it, written before the series (`work/makerpath/plt/mut-table.json`), with the run bound to the hash of each mutated file; under both interpreters. Two predictions were corrected after the first run and the series was run again: the stderr pattern of the `EPICS_DEBUG_RPATH` case anchors only the debug line, so the appended warning of the relpath mutation does not fail it; and the join mutation also changes `py_abspath` of relative inputs, so four cases whose directories exist warn on stderr. |
| T3 | 2026-11-13 | local Debian 13 and the Rocky Linux 8.10 test machine | Passed | All 22 `patch/7.0.10-*` patches, with the regenerated site04 patch, apply in name order to a fresh clone of the pinned Base, `makeRPath.plt` in the clone is byte-identical to the file of the test, and `tools/revert_patch.bash` reverts them in reverse order leaving no change and no `makeRPath.plt`, on both machines. |

##### Closure Evidence

T1 to T3 passed on 2026-11-13 on the artifacts named in the results: `test/tools/makeRPath.plt` (sha256 69cfe8a6decac3fe) carried in `patch/7.0.10-site04-makerpath-perl.p0.patch` together with the line `TESTS += makeRPath` of `test/tools/Makefile`; the test plan and `patch/README.md` name the test.

#### M20 - Record library fingerprints in the loader metadata and check them at start

Origin: 441e2e0 / M20
Identity History: none
GitHub Issue: #144
Status: Complete

##### Summary

M12 defines how an installed shared library is identified and tried the recording in scratch. This row carries the implementation in the form of D25 and D26: the build tool records the GNU build-id of each library, and the loader compares the libraries it is about to load with that record before it starts the IOC.

##### Scope

Record a `buildid=<relative path> <hex>` line for every shared object in `cfg/build-record` (`none` with a notice when a library has no build-id), raise that file to format 2 with the digest file `cfg/build-record.sha256`, and split the reader and the format number of `tools/iocsh_metadata.bash` by file; `cfg/iocsh.conf` is not changed. In `tools/iocsh.bash`, read the record, compare the build-id of each loaded module library and each resolved module dependency with it before the `exec`, show the build-ids in the `-n` listing, refuse a start as D26 states with the exit statuses 64 and 78, and add the option `-l, --loader-debug`. Change the tests that read the metadata or expect status 1, and update the documents of the metadata and the loader.

Out of scope: any module repository and any wrapper repository (the vendor record is written by the wrappers), a record for Base, the renaming of libraries, any check inside a running IOC or through `/proc`, and the integration of `iocsh.bash` in `ioc-runner` with its handling of a refused start (jeonghanlee/epics-ioc-runner#169).

##### Completion Criteria

- A module built with the changed scripts has a `cfg/build-record` of format 2 with a build-id for every shared object and a digest file, `check` verifies both, and its `cfg/iocsh.conf` is unchanged.
- `iocsh.bash` refuses, with status 78 and a message that names the module directory, the path and both build-ids, a start whose loaded module library differs from the record, whose record does not match its digest, or whose module has no record; it starts a correct tree without a message and a tree of release 1.5.0 as before.
- `iocsh.bash -n` shows the build-id of every compared file and ends with the status a start would have; `-l` shows the output of the loader for the IOC process, marked by its process number, and for no program that the wrapper runs.
- The tests of the metadata and of the loader pass on both test machines, and each check is shown able to fail.

##### Dependencies And Decisions

D18, D19, D25, D26 and D27 apply; D25 replaces the form that the page `docs/src/concepts/shared-library-identity.md` describes after M12, and that page is rewritten in this row. Constraints that stay from the trial of M12:

- A build-id can be held by identical copies in several module directories, so the key of a library stays its module directory and path, and the comparison goes from the path to the record of its module.
- Every `RUNPATH` entry has one of six forms, so a check cannot assume that every entry names an exact module directory.
- The vendor libraries have no build-id record until the wrapper repositories write one (the gate G2 and D21).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-16, accepted by the owner in chat after two forms of the plan and five third-person passes; the first form (a check inside the running IOC) was dropped the same day
Implementation Authorization: 2026-11-16, authorized by the owner in chat
Superseded Plan Artifacts: the first form of the plan of 2026-11-15 (iocsh `system` command, `/proc/<pid>/maps`, `buildid=` lines in both files, refusal of format 1 trees)

1. `tools/iocsh_elf.bash`: a function that reads the GNU build-id of a file with `readelf -n` and returns `none` when the file has none.
2. `tools/iocsh_metadata.bash`: one format constant per file (`cfg/build-record` 2, `cfg/iocsh.conf` 1); one reader per file with its accepted keys and its list of readable format numbers, sharing the line handling; `record` writes the `buildid=` lines and the digest file; `generate` and `check` read the format line first, read a record of format 1 as before (D27), verify the digest of format 2, and `check` compares each recorded build-id of a format 2 record with the file.
3. `tools/iocsh.bash`: a reader of `cfg/build-record` (format line first; format 1 without a digest, format 2 with one); the compared set as the union of the libraries loaded with `dlload` and the resolved files of class `module`; the `-n` listing with the build-ids; the comparison before the `exec` with the error lines; the exit statuses 64 and 78; the option `-l, --loader-debug`.
4. Tests in `examples/iocsh/tests`: change the checks that expect status 1 from a refusal of the wrapper (`verify_elf_inspection.bash`, `verify_make_rules.bash`) and the expectations of `verify_install_metadata.bash`; add checks for the split readers, the digest of the record, a build-id that differs, a record of format 1, a missing record and the loader option.
5. Documents: `shared-library-identity.md`, `installed-tree.md`, `installed-module-loader.md`, `tools-and-scripts.md`, `run-ioc-from-installed-modules.md` and the glossary, with the note that a tree of release 1.5.0 keeps working with the build rules and that a module gets a record of format 2 when it is built again.
6. Run the checks in three stages: in a scratch overlay of the installed 1.5.0 tree, with a few modules built by the changed scripts beside records of format 1; on a full installation, with mutations; and on that installation under `ioc-runner` in local mode through a launcher script. Record the results here.
7. After the implementation, tell the other repositories by message: the error lines and the exit statuses to jeonghanlee/epics-ioc-runner#169, the form of the record to the two wrapper repositories, and the exit statuses to the repository of the `epics-ioc-run` skill. Each commit, push and issue operation waits for its own trigger.

Settled during the implementation: the comparison adds 25 to 35 ms to a start on the local machine and no measurable time on the two test machines, and the sandbox checkouts of both test machines hold their build directories.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Record | build two modules with the changed scripts (`make build.<module>`); read both files | local, then both machines | `cfg/build-record` has `format=2`, one `buildid=` per shared object equal to `readelf -n`, and a digest file; `cfg/iocsh.conf` is byte for byte as before |
| T2 | Check | `iocsh_metadata.bash check` on the new records | both machines | consistent |
| T3 | Check can fail | in a hard-linked scratch copy: a library of another build at a recorded path; an edited `buildid=` line; an edited record with the old digest; a `lib=` line in the record; an `artifact=` line in the conf | scratch | each makes the intended check fail for its own reason |
| T4 | Old tree | the changed `iocsh.bash` on the installed 1.5.0 tree (records of format 1) | local, both machines | the IOC starts as before and prints no line about build-ids; `-n` marks each module as having no build-id record |
| T5 | Correct start | a real IOC with several modules, on a tree with format 2 records; `-n` on the same startup | both machines | no line with `ERROR`; `iocRun: All initialization complete`; `-n` exits 0 |
| T6 | Mismatch | the same with `libasyn.so`, which is loaded and is no dependency target, replaced by another build after the record; then with an edited record | scratch | the error lines name the module directory, the path and both build-ids; `iocsh.bash` exits 78 and no IOC process starts; `-n` exits 78 with the same lines; the edited record is refused for its digest |
| T7 | Listing | `iocsh.bash -n` with `module asyn` and `module calc` | both machines | every file of the compared set shows its build-id, `libasyn.so` and `libcalc.so` included |
| T8 | Loader option | a real IOC with the loader option | both machines | the wrapper prints the process number of the IOC; `calling init:` lines carry that number; the only other number is the `sh` that `softIocPVX` starts; no output from the programs the wrapper runs, and none without the option |
| T9 | Missing record | a module directory without `cfg/build-record`, in a scratch copy | scratch | `iocsh.bash` exits 78 with a message that names the file; no IOC process starts |
| T10 | Mixed tree | a startup that selects one module with a format 2 record and one with a format 1 record | local, both machines | the IOC starts; `-n` shows the build-id of the first as recorded and marks the second as not recorded |
| T11 | Under `ioc-runner` | `ioc-runner --local` with a launcher that runs `iocsh.bash -e <tree> <startup>`; a correct start, then a refused start (a library of another build) | local | recorded as observed: what `ioc-runner start` prints, whether the IOC is restarted without end, where the message of `iocsh.bash` appears |
| T12 | Exit status | an unknown option; a module that is not installed; `-n` and a start for each | local | 64 for the option and 78 for the module, the same with `-n` and with a start; a correct `-n` exits 0 |
| T13 | Existing tests | `examples/iocsh/tests/run_all.bash` | both machines | all pass |
| T14 | CI | `make github.check` on the pushed change | CI, six systems | pass |

##### Verification Results

The runs used the uncommitted tools with the SHA-256 digests `8161f805f2fa64f8` (`iocsh.bash`), `af616698ca7a33e5` (`iocsh_elf.bash`) and `d923b20fbb44c0f1` (`iocsh_metadata.bash`), first sixteen digits each. Stage 1 ran in a scratch overlay of an installed 1.5.0 tree, which was only linked; stage 2 ran in the sandbox checkout and tree of each test machine, moved to `origin/master` (`30c6919`) with the changed files laid over it and every module and Base built again.

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-16 | local Debian 13 and the Debian 13 and Rocky Linux 8.10 test machines | Passed | Stage 1: `make build.iocStats` and `make build.autosave` (and `make build.pvxs` locally) write `cfg/build-record` with `format=2`, one `buildid=` line per library artifact equal to `readelf -n`, and a digest file that matches; `cfg/iocsh.conf` is identical to the one of the installed tree. The record of pvxs carries a line for each name of a versioned library (`libpvxs.so` and `libpvxs.so.1.5`). Stage 2: `make build` writes 40 records of format 2 on each test machine; 3 records of modules that this checkout does not build stay format 1. |
| T2 | 2026-11-16 | local Debian 13 and the Debian 13 and Rocky Linux 8.10 test machines | Passed | `iocsh_metadata.bash check` reports the new records consistent, and `make symlinks` ends with status 0 on the stage 2 trees with their 40 records of format 2 and 3 of format 1. |
| T3 | 2026-11-16 | local Debian 13 and the Debian 13 and Rocky Linux 8.10 test machines | Passed | Each mutation of a copy of one module directory makes `check` fail for its own reason: a library of another build (`Installed artifact differs`), an edited `buildid=` line with a recomputed digest (`Installed library differs from the build record ... has build-id ..., recorded ...`), an edited record with the old digest (`was changed after it was written`), a `lib=` line in the record and an `artifact=` line in the conf (`Unknown key`), a missing digest file, a removed `buildid=` line, a `buildid=` line for a file that is no artifact, and format 3 (`Unsupported format`). The unchanged copy and a record of format 1 pass (D27). Locally also: a record line with an empty key is refused, and a library linked without a build-id is recorded as `none` with a notice and accepted by `check`. |
| T4 | 2026-11-16 | local Debian 13 and the Debian 13 and Rocky Linux 8.10 test machines | Passed | The changed `iocsh.bash` on the installed 1.5.0 tree, with `module asyn` and `module calc`: the show mode and a real start end with status 0, the IOC reaches `iocRun: All initialization complete`, no line about build-ids is printed, and `-n` marks the module files `not recorded`. Locally `make install.<module>` and `make symlink.<module>` on a module in the state of release 1.5.0 end with status 0 and leave its loader metadata and link in place. |
| T5 | 2026-11-16 | local Debian 13 and the Debian 13 and Rocky Linux 8.10 test machines | Passed | A real IOC with `module iocStats` and `module autosave` on records of format 2: status 0, the readiness line, no line with `ERROR`; `-n` ends with status 0. Stage 2: the fixtures of the loader suite start on trees whose records are format 2. |
| T6 | 2026-11-16 | local Debian 13 and the Debian 13 and Rocky Linux 8.10 test machines | Passed | A library of another build at the recorded path: `iocsh.bash` and `iocsh.bash -n` print the same two lines, `ERROR: 1 of 2 module libraries differ from their build record` and `ERROR: iocStats-4.0.1 lib/linux-x86_64/libdevIocStats.so build-id <found> recorded <recorded>`, end with status 78, and start no IOC. An edited record with its old digest is refused with `Build record of iocStats 4.0.1 was changed after it was written`, status 78. The module is one that the wrapper loads and that no object depends on. |
| T7 | 2026-11-16 | local Debian 13 and the Debian 13 and Rocky Linux 8.10 test machines | Passed | `iocsh.bash -n` with `module asyn` and `module calc` on the stage 2 trees: 7 lines of class `module`, each ending with a build-id of 40 digits, `libasyn.so` and `libcalc.so` among them, none marked `not recorded`. |
| T8 | 2026-11-16 | local Debian 13 and the Debian 13 and Rocky Linux 8.10 test machines | Passed | `iocsh.bash -l`: the wrapper prints `loader lines of the IOC process start with <number>:`, the `calling init:` lines of that number name the library of the module, and without the option no loader line appears. The only other process number is the `sh` that `softIocPVX` starts when it registers the `system` command (23 lines locally). |
| T9 | 2026-11-16 | local Debian 13 and the Debian 13 and Rocky Linux 8.10 test machines | Passed | A module directory without `cfg/build-record`, and a record of format 2 without its digest file: status 78 in both modes, a message that names the file, no IOC. A record that claims format 1 beside a digest file is refused in the same way. |
| T10 | 2026-11-16 | local Debian 13 and the Debian 13 and Rocky Linux 8.10 test machines | Passed | A startup that selects iocStats (record of format 2) and asyn (format 1): the IOC starts; `-n` shows the build-id of the first and marks the files of the second `not recorded`. |
| T11 | 2026-11-16 | local Debian 13, `ioc-runner` 1.4.1 in local mode | Passed | Observed with a launcher script that runs `iocsh.bash -e <tree> <startup>`. Correct start: `ioc-runner start` ends with status 0 and `successfully started`, one child start, the readiness line. Refused start (a library of another build): `ioc-runner start` ends with status 1 and `Error: IOC '<name>' is crash-looping before reaching iocInit.` with the log hint; in about 50 s procServ starts the child 5 times, each ends with `Normal exit status = 78`, the summary line of `iocsh.bash` is in the log 5 times, and the unit stays `active`. The message of `iocsh.bash` is not shown by `ioc-runner start`. |
| T12 | 2026-11-16 | local Debian 13 and the Debian 13 and Rocky Linux 8.10 test machines | Passed | An unknown option, `-n` without a startup file, two startup files and `-e` without its argument end with 64; a module that is not installed and an unreadable startup file end with 78 in the show mode and in a start; `-h` and a correct `-n` end with 0. |
| T13 | 2026-11-16 | Debian 13 and Rocky Linux 8.10 test machines | Passed | `examples/iocsh/tests/run_all.bash` through `guest-suite.bash` on the stage 2 trees: 18 scripts end with status 0, 301 checks pass and none fails on each machine, the new `verify_build_ids` with 29 checks among them. This is the run after the two changes that the code review of the same day brought: the path inside the module directory is cut at the last occurrence of the directory name (`iocsh.bash`), so that a tree whose path holds the name of a module directory is not refused, and three checks that each metadata reader refuses a key of the other file. Before those changes the same run gave 298 and 26. Two checks that the change itself broke were found by the first full run and corrected: a count of a library name in the `-n` output (`verify_directives`), which now counts `dlload` lines, and one more expectation of status 1 (`verify_resolved_paths`). The other failures of the earlier runs came from the sandbox, not from the change: its sources carried the patch set of an older commit, and a repeated `make patch` of the test harness left a reject file in the Base source (`docs/CLOSED_DOORS.md`, K21). |
| T14 | 2026-11-17 | GitHub Actions, commit `49c5a4d` | Passed | The six OS workflows (Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04) and the workflows Linter Run and Deploy Docs completed with `success`, read at 17:59 UTC. The vendor library of this run came from `uldaq-env` after its commit that writes `vendor/cfg`; nothing in this repository reads those files. |

##### Closure Evidence

The tools, the tests and the seven document pages are commit `49c5a4d` ("Record library build-ids and compare them before an IOC starts"), pushed on 2026-11-17; `origin/master` pointed to it after the push. `tools/iocsh.bash` and `examples/iocsh/tests/verify_build_ids.bash` of that commit have the sha256 that the last suite runs on the two test machines printed for them (`05f721d26d70f38f` and `9b30ceac25e93d78`). The plan, the decisions D25 to D27 and the results T1 to T13 are commit `18e37d4`. The issue #144 was opened on 2026-11-17. The other repositories were told on 2026-11-17: the error lines, the exit statuses and the observations of T11 for jeonghanlee/epics-ioc-runner#169, the form of the record to the sessions of `uldaq-env` and `open62541-env`, and the exit statuses to the session that maintains the `epics-ioc-run` skill. On 2026-11-18 the session of `epics-ioc-runner` reported the revised body of jeonghanlee/epics-ioc-runner#169: the contract of this repository stays as it is (78 for every refusal, 64 for a usage error, `iocsh.bash -n` as the check before a start), and its proposal is that `start` also prints the message of the loader from the log on a refusal; a refused start is still restarted by procServ, because `iocsh.bash` runs as the child of procServ and the unit never sees the status 78, which agrees with the observation of T11, and that repository keeps this out of the scope of its issue by its earlier decisions (its `docs/CLOSED_DOORS.md` CI-35 and `docs/adr/0001-restart-supervision-c1h.md`). No tracked file of this repository states that a unit shows the status 78. The new test script was committed without the execute bit, which the suite does not need because it starts each script with `bash`; the bit is set in the commit that sets this row to Complete.

#### M21 - Pin the vendor library sources by tag

Origin: 441e2e0 / M21
Identity History: none
GitHub Issue: #145 (https://github.com/jeonghanlee/EPICS-env/issues/145)
Status: Complete

##### Summary

The CI workflows clone `uldaq-env` and `open62541-env` without a tag or commit, so each build takes the default branch of that day. The published 1.5.0 distribution holds libuldaq 1.2.2 and libopen62541 1.3.15 in its six trees, but no record names the commit that built them, and the sandboxes of both test machines hold libuldaq 1.2.1, built from wrapper checkouts of 2026-09-29 (`uldaq-env` `988b152`, `open62541-env` `00e5e60`, read on 2026-11-18). D20 pins the vendor sources by tag from the next release, as the module pins are. The tags come from the wrappers (G2); this row changes EPICS-env.

##### Scope

Add a pin variable for each of the two wrapper repositories to `configure/RELEASE` (`VENDOR_ULDAQ_TAG` and `VENDOR_OPEN62541_TAG`, D33), make the six OS workflows and the scripts `tools/prep-vendors.bash`, `tools/module-check/guest-baseline.bash` (which skips the clone when the directory already exists) and `tools/install-distribution.bash` (which builds the checkouts that the user placed beside the checkout) use each repository at its pin through the helper `tools/vendor-checkout.bash` (D33), and make every documented installation of the vendor libraries name the tag (D21), document the variables and the pinned vendor libraries in the configuration reference and the pages about the vendor directory, and verify a build on both test machines with the pinned sources.

Out of scope: the tags in the wrapper repositories (created by their owners), `pkg_automation`, and the installed trees that already exist.

##### Completion Criteria

- Each of the six OS workflows, `tools/prep-vendors.bash`, `tools/module-check/guest-baseline.bash` and `tools/install-distribution.bash` installs the vendor libraries from the source at the pin of `configure/RELEASE`, and a changed pin changes the source that is used.
- A build on Debian 13 and Rocky Linux 8.10 installs vendor libraries from the pinned sources, and the version of each installed library is the version that the documents give for its tag (tag `1.2.2-1` of `uldaq-env` gives libuldaq 1.2.2, tag `1.3.15-2` of `open62541-env` gives libopen62541 1.3.15), and the vendor record of each names the pinned tag.
- The documents name the pin variables and the pinned library versions.

##### Dependencies And Decisions

D20, D21, D31, D32 and D33 apply. The row depends on the gate G2, which supplies the tags and closes only with the complete solution of both wrappers (D21). G2 was Complete on 2026-11-18, and the row was restored from Blocked to Not started on that date; the tags to pin are `1.2.2-1` of `uldaq-env` and `1.3.15-2` of `open62541-env`, or later ones of the same form (D32).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-18, accepted by the owner after three third-person and three second-person passes on the plan
Implementation Authorization: 2026-11-18, authorized by the owner
Superseded Plan Artifacts: none

The plan is `work/plan-vendor-tag-pin.md` (2026-11-18, with the decisions of D33).

1. `configure/RELEASE`: `VENDOR_ULDAQ_TAG:=1.2.2-1` beside `VENDOR_ULDAQ_PATH` and `VENDOR_OPEN62541_TAG:=1.3.15-2` beside `OPEN62541_PATH`.
2. `tools/vendor-checkout.bash` (new, with the licence header of the other tools), usage `[--any-commit] <wrapper> <directory>`: it reads the pin with `make -s print-<VARIABLE>`, run in the checkout that holds the script, and stops with status 1 when the pin is empty or is no tag name, because that command prints an empty line with status 0 for a variable that is not set. It clones the tag with `git clone --depth 1 --branch <tag>` from `https://github.com/jeonghanlee/<wrapper>`, or from the base in the environment variable `VENDOR_GIT_BASE`, when the directory is absent. It requires an existing directory to be at the commit of the pinned tag with no changed tracked file; a checkout that does not hold the tag is not fetched, and the message names `git -C <directory> fetch --tags`. It prints the wrapper, the tag and the commit. Exit status 0 at the pin or with `--any-commit`, 1 when it refuses, 2 for a usage error.
3. `tools/verify_vendor_checkout.bash` (new): the retained test of the helper. It builds two local repositories with tags in a scratch directory, points `VENDOR_GIT_BASE` and the pins at them, and checks each behaviour of the helper. Only the remote is replaced by a local repository; the helper, `make` and `git` are the real ones. The repositories that the test makes use no global git configuration and no hook of the user, and get their author name and email on the command line.
4. The six OS workflows call the helper in place of their two `git clone` lines.
5. `tools/prep-vendors.bash` calls the helper with its SSH base and, when that fails, with its HTTPS base; `tools/module-check/guest-baseline.bash` and `tools/install-distribution.bash` call the helper before they build.
6. Documents: `docs/src/reference/tools-and-scripts.md`, the configuration reference, the pages that tell a reader to clone the wrappers or name the vendor variables (`installed-tree.md` among them), `docs/procedures/release-procedure.md`, and the sentence of `shared-library-identity.md` on the vendor record.
7. Register and issue.

Added while implementing: the helper also requires an existing directory to be the root of its own repository, so that a plain directory inside another checkout is not read as that checkout.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Pin is read | `make -s print-VENDOR_ULDAQ_TAG` and `make -s print-VENDOR_OPEN62541_TAG` | local | `1.2.2-1` and `1.3.15-2` |
| T2 | Helper behaviours | `tools/verify_vendor_checkout.bash`: clone of an absent directory, a checkout at the pin, at another commit, with a changed tracked file, without the tag, an empty pin, a pin that is no tag name, a wrong wrapper name, and `--any-commit` | local | every check passes; a scratch copy of the helper with one behaviour changed at a time (no check of the commit, no check of changed files, an empty pin accepted) makes the matching check fail |
| T3 | Real remotes | the helper on an absent directory for each wrapper, with the pins as committed, and again in a scratch copy of `Makefile` and `configure/` whose pins are set to the other real tags (`1.2.2` of `uldaq-env`, `1.0.0` of `open62541-env`), so that no local setting of the checkout is touched | local scratch, network | the checkout is at the commit of the pinned tag (`29994f2`, `ab75700`); with the other tags it is at their commits (`a5094ec`, `00e5e60`) |
| T4 | Callers | in a scratch clone of this repository with the changed files laid over it, and with `HOME` set to a scratch directory, so that no file of the working checkout and no directory of the user is touched: `guest-baseline.bash` (with `GUEST_CHECKOUT` naming the clone) and `install-distribution.bash`, each with a wrapper checkout off the pin beside the clone; and `bash tools/prep-vendors.bash init`, which empties `~/.vendor_temp_folder`, clones both wrappers there and rewrites `configure/CONFIG_SITE.local` of its checkout | local scratch | each of the first two stops before it builds; the two clones of `prep-vendors.bash` under the scratch `HOME` are at the pins |
| T5 | Build from the pins | in each sandbox: move the two wrapper checkouts and the `vendor` directory of the tree aside under new names (nothing is removed), let the helper clone both wrappers at the pins, build and install them with the targets that `guest-baseline.bash` uses, then run `examples/iocsh/tests/run_all.bash` | both test machines | the helper leaves both checkouts at the pinned tags; `vendor/lib` holds libuldaq 1.2.2 and libopen62541 1.3.15 and no file of another version; the vendor record of each names the pinned tag and matches its digest; the suite passes |
| T6 | Static | `bash -n` and shellcheck on the new and the changed scripts; the six workflow files parse as YAML | local | no finding |
| T7 | CI | the pushed change | six systems | pass; each workflow log shows the commits of the pinned tags |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-18 | local, Debian 13, uncommitted change on `0abc552` | Pass: `1.2.2-1` and `1.3.15-2` | output of the two commands |
| T2 | 2026-11-18 | local, Debian 13, uncommitted change on `0abc552` | Pass: 18 checks, no failure. Eight scratch copies of the helper, each with one behaviour changed (no comparison of the commit with the pinned tag, no check of changed tracked files, an empty or malformed pin accepted, a fetch into an existing checkout, `--any-commit` ignored, no check that the directory is the root of its repository, an unknown wrapper name taken as `uldaq-env`, `--help` ended as a usage error), each fail the matching check | `tools/verify_vendor_checkout.bash`; mutation table `work/scratch/m21-mutants.py` |
| T3 | 2026-11-18 | local scratch, network | Pass: `uldaq-env` at `29994f2`, `open62541-env` at `ab75700`; with the other tags in the scratch copy `a5094ec` and `00e5e60` | output line of the helper for each of the four clones |
| T4 | 2026-11-18 | scratch clone at `0abc552` with the changed files laid over it, scratch `HOME` | Pass: `guest-baseline.bash` stops with status 1 before any build and leaves both wrappers unchanged; `install-distribution.bash` stops with status 2 and writes nothing; `prep-vendors.bash init` clones both wrappers at the pins through SSH, and through HTTPS when SSH is made to fail; the working checkout has no new local configuration file | `work/scratch/m21-t4.bash` |
| T5 | 2026-11-18T21:02Z | sandboxes of Rocky Linux 8.10 and Debian 13, the 34 files that differ from the sandbox checkout `30c6919` laid over it | Pass on both: the helper clones `uldaq-env` at `29994f2` and `open62541-env` at `ab75700` and gives status 0 again on the built checkouts; both builds end with status 0; `vendor/lib` holds `libuldaq.so.1.2.2` and `libopen62541.so.1.3.15` and no library of another version; each vendor record names its pinned tag (`1.2.2-1`, `1.3.15-2`) and its commit, equals its digest file, and its `buildid=` line equals `readelf -n` of the installed library; the suite ends with status 0, 18 scripts, 301 checks, no FAIL line. The earlier wrapper checkouts and `vendor` directory stay beside the new ones under names ending in `.before-pin-<stamp>` | `work/scratch/m20/guest/t5-rocky8.log`, `work/scratch/m20/guest/t5-debian13.log` |
| T6 | 2026-11-18 | local, Debian 13 | Pass: `bash -n` and shellcheck give no finding on the two new scripts, `guest-baseline.bash` and `install-distribution.bash`; `prep-vendors.bash` keeps the one shellcheck note it had before the change (`SC1091`) and gains none; the six workflow files parse as YAML | command output |
| T7 | 2026-11-18T23:59Z | GitHub Actions, commit `d69d9ee`: Debian 12, Debian 13, Ubuntu 24.04, Ubuntu 26.04, Rocky 8, Rocky 10 | Pass: the six OS workflows end with success, and the log of each shows `uldaq-env 1.2.2-1 29994f2e0bba4a1aee86fe1fb1c8b5c6d00c1fb2` and `open62541-env 1.3.15-2 ab7570088aa813cc1a906db6a638bd332ef03df1` in the lines of the helper; the Linter and the Deploy Docs workflows also end with success | `gh run list --repo jeonghanlee/EPICS-env --commit d69d9eed9023ed49e8c70821f3c7cc01f5246fcd` and `gh run view <run> --log` |

T3, T4 and T5 ran before two changes that the reviews of the change brought: `guest-baseline.bash --rebuild` checks the pins before it moves the install location aside, and `vendor-checkout.bash --help` prints the usage with status 0. Neither changes the code that clones a wrapper or checks an existing checkout. T1, T2 and T6 were run again on the final files on 2026-11-18. The changed order was observed on that date in a scratch clone with both wrappers off their pins: `guest-baseline.bash --rebuild` ends with status 1 and leaves the install location in place. T7 runs the final files.

##### Closure Evidence

The pins, the helper, its test, the changed workflows and scripts and the eight document pages are commit `0b8db64` ("Pin the vendor wrapper repositories by tag through one helper"), and the results T1 to T6 are commit `d69d9ee`; both were pushed on 2026-11-18, and a fetch at 2026-11-19T00:01Z showed `origin/master` at `d69d9ee` with no difference to the local branch. The six OS workflows passed on `d69d9ee` (T7). The issue #145 was opened on 2026-11-18 and closes with the commit that records this closure.

#### M22 - Container-based test server for IOC checks that need a server

Origin: 441e2e0 / M22
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The static and dynamic load checks of this repository run without an external service, but the IOC checks of some services need a server. The check of the reccaster fragment stops at the status records because delivery to a recceiver needs one (`verify_reccaster.sh`). The owner decided on 2026-11-14 to keep a test server for such checks, built the way `opcua-server-sim` serves OPC UA: a container-based server, or a program that serves the same purpose.

On 2026-11-26 the owner decided the form (D45): one Debian 13 container image that carries the recceiver beside the IOC, run on both test machines. A trial by the session of the `Dockerfiles` repository on the runner images showed that the recceiver starts on Debian 13 and Rocky Linux 8.10, that its announce reaches an IOC in the same container, and that the log of its `show` processor lists the records of the IOC; that session then published the image (G3).

##### Scope

A new check script beside `verify_reccaster.sh` that pulls the published Debian 13 image `jeonghanlee/debian13-epics-recceiver-test:1.5.0.1` by its digest, runs it under `podman` on both test machines, starts the IOC with the reccaster fragment of this repository in it and reads the channel list in the log of the recceiver; the image itself is built by the session of the `Dockerfiles` repository (G3).

Out of scope: ChannelFinder and elasticsearch, the module `reccaster` (M13), the IOC side of other services, a distribution image, a Rocky Linux image, running the check in CI (`docs/CLOSED_DOORS.md`, K22), pinning `python3-venv` and the base tag of the image (the `Dockerfiles` repository), and a GitHub issue until the owner opens one.

##### Completion Criteria

- The new check passes on both test machines against the pulled image and fails when the recceiver is stopped or when the announce address has no listener.
- The digest of the image is recorded in the new script and in this detail.

##### Dependencies And Decisions

D23, D39 and D45 apply. G3 is complete: the image is published. The item runs on the Base pin `tags/R7.0.10` and does not wait for M7 or M8.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-26, accepted by the owner in chat after the second-person passes on `work/plan-m22-recceiver-image.md` (revised for one Debian 13 image) and on this detail; the T3 method and step 3 were corrected on 2026-11-26 at the owner's instruction to match the implemented check (the names of `dbl` equal the record and alias names of the recceiver log, and the output of `install` is shown on failure only), and on 2026-11-26 the T1 method and expected result were extended to the build record of the image at the owner's instruction, and the wait of T2 was set to the 40 s of the script when the results were recorded
Implementation Authorization: 2026-11-26, authorized by the owner in chat
Superseded Plan Artifacts: the first draft of `work/plan-m22-recceiver-image.md` (two images, one per OS), accepted and authorized by the owner on 2026-11-26 and replaced by the revision for one Debian 13 image on the same day; its file was overwritten by the revision

1. Done: the session of the `Dockerfiles` repository built the Debian 13 image and published it (G3).
2. Pull the image by its digest and run it under `podman` as the test user on each test machine: it shows whether the containers run rootless, whether `s6-svscan` runs as PID 1 and whether the loopback announce works with `RECC_ADDRLIST=127.0.0.1:5049` and no network (before T5).
3. Write the new check script beside `verify_reccaster.sh`: it pulls the image by its digest, mounts the directory `commonIocsh` of the checked repository read-only, starts the `demo` IOC with `ioc-runner --container` (the IOC directory, `-f` for `install`; the output of `install` is shown only when the start fails), waits at least 30 s, reads the recceiver log and the IOC values, and removes the container (T2, T3). State the new check in `docs/procedures/commonIocsh-verification-procedure.md`.
4. Prove that the check can fail with the scratch mutations of T4, then run it on both test machines (T5).
5. Commit and push each on its own trigger of the owner, and read the CI of the pushed commit when the script is in the suite.

##### Test Plan

Objective: the recceiver in the image receives the channel list of an IOC that loads the reccaster fragment of this repository, on both test machines with the same image, and the check fails when the delivery fails. Real target: the pulled image, `ioc-runner --container`, the fragment `reccaster.iocsh` of this repository and the log of the recceiver; no stub of the announce, the connection or the delivery.

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Image | the digest of the stored image; `podman inspect` for the labels `epics.recsync-ref` and `epics.base-image-digest`; `cat` of `/etc/epics-bake.manifest` and the hash of `/etc/recceiver/pip-freeze.txt`; the version that the venv reports | the stored image on a test machine | the recorded digest, the label `9834b94`, the manifest line `9834b94edc63eece42712b8355a4703d4286dd8f`, `recceiver` 1.5, the base-image digest of the manifest equal to its label, the `python3-venv`, `python3.13-venv` and venv Python versions recorded, and the manifest hash of `pip-freeze.txt` equal to the file |
| T2 | Announce and connection | the new script starts the image and the `demo` IOC; `caget` of `State-Sts` and `Msg-I`; the recceiver log | the Debian 13 test machine under `podman` | the IOC reads `State-Sts = Done` and `Msg-I = Synchronized` within 40 s (the default of `RECC_WAIT`); the log shows the announcer started and one transaction from the IOC |
| T3 | Channel list | the `show` log of the same run | the same run as T2 | the log lists the records of the IOC (`State-Sts`, `Msg-I` and a record of the loaded database) and the names of `dbl` on the IOC console equal the record names plus the alias names of that log |
| T4 | Check can fail | scratch mutations: the recceiver stopped, and `addrlist` set to an address with no listener | scratch copies on a test machine | the check reports failure for that reason in both |
| T5 | Both test machines | T1 to T3 with the same image | the Debian 13 and the Rocky Linux 8.10 test machine | all pass on both |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-27T06:56Z (Debian 13) and 2026-11-27T06:57Z (Rocky Linux 8.10) | the committed script of `3ad58bd` cloned into a scratch folder on each test machine, with the image stored from Docker Hub at the digest of the script | Passed on both machines: the digest, the label `epics.recsync-ref` `9834b94`, the full commit `9834b94edc63eece42712b8355a4703d4286dd8f` in the manifest, `recceiver` 1.5, the base-image digest `sha256:cd492e31795e533b35aca903c8a961713c6758ed8624c9ba4c84cd33ba9ed82b` of the manifest equal to its label, `python3-venv` 3.13.5-1, `python3.13-venv` 3.13.5-2+deb13u5, the venv Python 3.13.5, and the manifest hash of `pip-freeze.txt` equal to the file | commit `3ad58bd`; the run output is not kept as evidence |
| T2 | the same runs | the same | Passed on both machines: `State-Sts = Done` and `Msg-I = Synchronized` after 14 s in the runs before the commit; the committed script reports PASS=19 FAIL=0 in 31 s (Debian 13) and 33 s (Rocky Linux 8.10); the log shows the announcer and one transaction from the IOC | commit `3ad58bd` |
| T3 | the same runs | the same | Passed on both machines: the log lists `RECCHK:State-Sts`, `RECCHK:Msg-I`, `RECCHK:li` and `RECCHK:lo`, and the six names of `dbl` (the four records and the aliases `lix1` and `lix2`) equal the record and alias names of the log | commit `3ad58bd` |
| T4 | 2026-11-27T06:48Z to 06:52Z | scratch copies of the script on both test machines | Passed: with the recceiver service stopped and with the announce list `127.0.0.1:5999` (no listener), each run on each machine reports PASS=12 FAIL=7: `State-Sts` stays `Listening` and `Msg-I` `Searching` for 40 s, the log shows no transaction and no record. A scratch copy with the manifest keys renamed reports PASS=15 FAIL=4 on Debian 13, one failure for each renamed key group. A stored image is used without contacting the registry (the run passes with the registry unreachable, 32 s on both machines); an absent image is pulled and the run passes (34 s on Debian 13) | commit `3ad58bd` and its scratch copies; the copies are not kept as evidence |
| T5 | 2026-11-27T06:56Z (Debian 13) and 2026-11-27T06:57Z (Rocky Linux 8.10) | the Debian 13 and the Rocky Linux 8.10 test machine under rootless `podman` (5.4.2 and 4.9.4), one image | Passed: T1 to T3 pass on both machines with the same image, PASS=19 FAIL=0 | commit `3ad58bd` |

##### Closure Evidence

Both completion criteria are met on 2026-11-27. The check `examples/commonIocsh/tests/verify_reccaster_delivery.sh` passed on the Debian 13 and the Rocky Linux 8.10 test machines against the image `jeonghanlee/debian13-epics-recceiver-test` at the digest `sha256:f5092f132f1074d8909f9ca22853151ae7002c2c374752e8aa30322ef2932a97`, which the script and this detail record, and it fails for each of its two mutations on both machines (T1 to T5). The commit `3ad58bd` is on the upstream: on 2026-11-27T07:26Z `origin/master` was `3ad58bdf62be7a64e26f40fd95a34c1c917e2669`, and the committed script and procedure document equal it. The CI of that commit passed on the Linter and on the six systems (runs 45955011283 to 45955011379, completed between 2026-11-27T06:57Z and 07:25Z). The CI does not run the check (`docs/CLOSED_DOORS.md`, K22).

#### M23 - Use the patch skill for the patch work of the next release

Origin: 441e2e0 / M23
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The skill `patch` of the `dev-env` repository states the rules for applying and reverting carried patches, holds the revert tool, of which `tools/revert_patch.bash` is a copy, and holds a condensed copy of the general stages of `docs/procedures/upstream-fix-carry-procedure.md`. The skill is the original of the rules and of the tool, and this repository is the source of the procedure copy (D28). The owner decided on 2026-11-16 that the next release uses the skill for its patch work (D29). The EPICS-env session reviewed the skill against the repository on that date and found the text in agreement, but no carry was run with it; D29 names the reviewed revision. The release is planned (D39), so the item waits for M7 and M8, whose patch work it records, and D40 defers it until the release starts. D48 (2026-11-27) retired the row: its work moves into M7 and M8, and this paragraph is the history of the row.

##### Scope

At the next release, do the patch work with the skill: the selection of upstream fixes to carry, the generation and naming of the patches, apply and revert of the set, and the recovery after a second apply. The apply is done with the direct `patch` calls of this repository, not with the apply tool of the skill (D28, `docs/CLOSED_DOORS.md` K21). Before use, confirm that `tools/revert_patch.bash` of this repository equals the revert tool of the skill, and take the skill file when they differ (D28). Record each place where the skill is wrong, incomplete or differs from a repository document, tell the `dev-env` session, and settle it. Name the parts of the repository document that the skill alone served, as candidates for leaving the document (D28).

Out of scope: a change of the apply side, an edit of the copy `tools/revert_patch.bash` (a change of the tool is proposed to the skill), moving a part out of the repository document (a change of its own after this item, D28), editing the skill from this repository (the `dev-env` session is its writer), and a GitHub issue until the owner opens one.

##### Completion Criteria

- The patch work of the next release was done with the skill, and the record names the commit of the skill that was used.
- Each difference found between the skill and the repository is recorded with its outcome.
- The parts of `docs/procedures/upstream-fix-carry-procedure.md` that the skill alone served are listed for the owner's decision.

These criteria describe the retained outcome; detailed acceptance methods require a plan before activation.

##### Dependencies And Decisions

D28, D29, D39 and D40 apply. It waits for M7 and M8: the patch work of the release is their patch work. D40 defers the item until the release starts, and a new dated decision then returns it to Not started. D48 retired the row on 2026-11-27 and moved its three completion criteria into M7 and M8, so what is said here about D40 is the history of the row.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-27, accepted by the owner in chat after six second-person passes on the plan, with the three points of the plan as it recommends them
Implementation Authorization: 2026-11-27, authorized by the owner in chat for the plan as accepted
Superseded Plan Artifacts: none

The owner proposed on 2026-11-27 to fold this row into M7 and M8 so that the register has one row fewer. The release does its patch work with the skill `patch` anyway (D29), so M7 and M8 carry the work and its record, and nothing of this row is waived. The change below is a plan only; no row is edited before the owner accepts and authorizes it.

1. Read D28, D29, D39 and D40, and the details of M7 and M8, again at the start. Confirm that no row other than M23 names M23 in its Deps column (the retirement rule asks for the dependents first).
2. Add the decision D48, dated with the day of the owner's acceptance (the owner's local date, as the other decisions are): M23 is retired and its content moves into M7 and M8; the skill `patch` stays the original for the rules and the revert tool (D28), the release still uses it (D29), and the apply stays the direct `patch` calls (K21). D48 replaces D29, D39 and D40 where they name M23 as the row that records the patch work or as a deferred row; those decisions stay as they were written.
3. M7: add to its Completion Criteria the three criteria of this row: the patch work of the release was done with the skill and the record names the commit of the skill that was used; each difference found between the skill and the repository is recorded with its outcome and the `dev-env` session was told; the parts of `docs/procedures/upstream-fix-carry-procedure.md` that the skill alone served are listed for the owner's decision. Before the first use, M7 confirms that `tools/revert_patch.bash` equals the revert tool of the skill and takes the skill file when they differ (D28). Replace "recorded by M23 (D29)" in its Dependencies And Decisions by "recorded in this row (D48)". In the work table, add the skill record to its `Done when / Evidence` cell and D48 to its `Deps` cell.
4. M8: add to its Completion Criteria that its patch work was done with the skill and that each difference it finds is recorded in this row with its outcome; replace "recorded by M23 (D29)" in its Dependencies And Decisions by "recorded in this row (D48)". In the work table, add the skill record to its `Done when / Evidence` cell and D48 to its `Deps` cell.
5. M23: set its status to `Complete` in the table and in the detail, with the Ready column `No` and the evidence cell "Retired by D48: its work moves into M7 and M8". Closure Evidence records the decision date and that no check is waived because each of the three criteria is carried by M7 or M8; it names no commit, since the commit that carries the change cannot hold its own hash. Add one sentence to the Summary and one to the Dependencies And Decisions of this detail that D48 retired the row, so that the sentences which say that D40 defers it read as the history of the row.
6. Update the tally (Complete 25, Deferred 7, without M23 in the Deferred list) and the sentences of `Next session entry point:` that name M23.
7. Run the checker. Commit and push only under the separate commit and push authority.

Three points need the owner's choice with the acceptance, each as this plan recommends: (1) the list of the parts of the procedure document that the skill alone served is carried by M7 and not by M8, because M7 is the first row that does patch work (recommended; M8 would carry it if the owner wants the list after both rows); (2) M8 records only the differences found in its own patch work; (3) D29, D39 and D40 are not edited, and D48 replaces them where they name M23 (recommended).

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Register | `perl ~/.claude/skills/milestone-tracking/scripts/check-register.pl docs/milestone-441e2e0.md` and `git diff --check` | local | the checker prints `OK`, `git diff --check` prints nothing |
| T2 | Dependents | the Deps column of every row of the work table, read before step 5 | local | no row other than M23 names M23 |
| T3 | References | `grep -n 'M23' docs/milestone-441e2e0.md` after the change; the lines from the heading of M23 to the heading of M24 are set aside and every other output line is judged on its own | local | every line outside the detail of M23 is one of: a dated fact kept as written (D29, D39 and D40, the line of M23 in the Assignment History, the sentence of the Backlog section of 2026-11-23); a statement in D48 or in the row of M23 that M23 is retired by D48; or a list of ids (the tally, the `Next session entry point:`). No line outside the detail says that M23 records the patch work or is Deferred. In the detail of M23, the Summary and the Dependencies And Decisions each carry the sentence that D48 retired the row |
| T4 | Carrying rows | the table rows, the Completion Criteria and the Dependencies And Decisions of M7 and M8, read after the change | local | M7 holds the three criteria and the revert-tool comparison, M8 holds its one added criterion, the `Deps` cell of each names D48 and its `Done when / Evidence` cell names the skill record, and neither names M23 as the row that records the work |
| T5 | Tally | the statuses of the work table counted against the tally line | local | the tally reads 25 Complete and 7 Deferred and matches the table |

##### Verification Results

The checks below are those of the plan that retires the row (D48).

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-28T07:26Z | local | Pass: the checker prints `OK` and `git diff --check` prints nothing | `check-register.pl docs/milestone-441e2e0.md`; `git diff --check` |
| T2 | 2026-11-28T07:26Z | local | Pass: no row of the work table names M23 in its Deps cell (the Deps cell of M23 holds D28, D29, D39, D40, M7 and M8) | the Deps column (the seventh cell) of every row of the work table, read by `awk` with the pipe as the field separator |
| T3 | 2026-11-28T07:26Z | local | Pass: `grep -n 'M23'` outside the detail of M23 gives nine lines, the entry point (10), the row of M23 (42), the tally (56), D29 (90), D39 (100), D40 (101), D48 (109), the Assignment History (126) and the Backlog sentence (2371), and each is a kept dated fact, a retirement statement or a list of ids; none says that M23 records the patch work or is Deferred; the Summary (1682) and the Dependencies And Decisions (1700) of M23 each carry the sentence that D48 retired the row | `grep -n 'M23'` with the lines from the heading of M23 to the heading of M24 set aside, and each line read |
| T4 | 2026-11-28T07:26Z | local | Pass: M7 holds the three criteria (lines 601 to 603) and the revert-tool comparison in its Scope (line 593), M8 holds its criterion (line 657), the Deps cell of each names D48, the done-when cell of each names the skill, and neither names M23 | the table rows of M7 and M8 and their details, read after the change |
| T5 | 2026-11-28T07:26Z | local | Pass: the statuses of the table count to 25 Complete, 7 Deferred, 2 Blocked and 1 Open (35 items), and the tally reads 25 Complete and 7 Deferred (M7, M8, M9, M15, M17, M27 and M28) | the Status column of the work table counted by `awk`; the tally line |

##### Closure Evidence

Retired by D48 on 2026-11-27: the owner folded the row into M7 and M8 so that the register has one row fewer. No check is waived, because each of the three completion criteria is carried by M7 (the use of the skill with the commit of the skill, the differences with their outcomes, and the list of the parts of the procedure document that the skill alone served; the comparison of the revert tool moves into its Scope) and by M8 (the use of the skill and the differences of its own patch work).

#### M24 - Take the revert tool from the patch skill

Origin: 441e2e0 / M24
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The skill `patch` of the `dev-env` repository is the original of the revert tool since 2026-11-16 (D28). On that day the skill changed its file: both of its tools now end with one set of exit statuses (0 done or skipped, 1 `patch` failed while changing the source, 2 usage or input error, 3 the state cannot be classified), and the file carries the licence header of the owner. `tools/revert_patch.bash` of this repository was, when this row was opened, the earlier file (218 lines, sha256 `d99690bb8c7b5b87…`), which ends with status 2 for a state it cannot classify and has no header and no record of its origin. The owner decided to take the new file now (D30).

##### Scope

Replace `tools/revert_patch.bash` by the file of the skill at a named `dev-env` commit, add the record `tools/revert_patch.bash.source` that step 9 of the skill requires, and bring the documents that state the exit statuses or the size of the tool to the new file.

Out of scope: the apply rules and the apply tool of the skill (D28, `docs/CLOSED_DOORS.md` K21), the patch files, a change of the tool itself (it is proposed to the skill), the carry procedure document, and a GitHub issue until the owner opens one.

##### Completion Criteria

- `tools/revert_patch.bash` equals the revert tool of the skill at the commit that `tools/revert_patch.bash.source` names, and `check-copy.bash` of the skill reports it as the same.
- `docs/src/reference/tools-and-scripts.md` states the four exit statuses of the tool, and no document of this repository states the earlier ones.
- `make patch.revert` followed by `make patch` gives the same sources as before on both test machines, and a second `make patch.revert` ends with status 0.
- CI passes on the six systems.

##### Dependencies And Decisions

D28 and D30 apply. The row changes no rule in `configure/`: the ten revert macros and the nine named revert recipes call the tool without reading the value of its status.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-16
Implementation Authorization: 2026-11-16
Superseded Plan Artifacts: none

The plan is `work/plan-revert-tool-from-skill.md` (2026-11-16): copy the skill file over `tools/revert_patch.bash`, write the record `tools/revert_patch.bash.source`, correct the documents that state the exit statuses or the size of the tool, and verify as in the Test Plan.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Tool on the real families | both tools side by side in scratch copies of the unpatched sources, with the loop of the revert macro: revert of a copy patched by the direct calls, a second revert, and for Base a copy patched up to `pr0934` | local scratch | the new tool gives the same statuses, the same counts of reversed and skipped patches and the same sources as the present one |
| T2 | Copy | `check-copy.bash` of the skill in the repository root; the four lines of the record against the file | local | `same`; the recorded sha256 is the sha256 of the file |
| T3 | Static | `bash -n` and shellcheck on the tool | local | no finding |
| T4 | Round trip through make | `examples/iocsh/tests/run_all.bash`, whose `verify_make_rules.bash` runs `make patch.revert` and `make patch` on every source | both test machines | all scripts pass |
| T5 | Revert twice through make | `make patch.revert` on the reverted sources of the sandbox checkout | both test machines | status 0, every patch skipped, the sources unchanged |
| T6 | Statuses | the tool with a wrong option, with a missing patch file, and with a patch that fits neither direction | local scratch | 2, 2 and 3, as the document row states |
| T7 | CI | `make github.check` on the pushed change | six systems | pass |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-16 | local Debian 13, scratch copies of the clean source checkouts | Passed | Skill tool of `dev-env` commit `2ef69e7` (sha256 `a327a96e6a567e11`, 255 lines) beside `tools/revert_patch.bash` (sha256 `d99690bb8c7b5b87`, 218 lines). For each of the ten families (Base 22 patches, pvxs 2, autosave 2, linStat 6, lua 1, modbus 1, StreamDevice 1, sscan 1, ADCore 1, pyDevSup 2) both tools reverse every patch of a patched copy with status 0, leave it equal to the unpatched copy with no `.orig` or `.rej` file, and skip every patch in a second revert with status 0. For a Base copy patched up to `pr0934` both reverse 15 and skip 7 and reach the unpatched copy. The message lines of the two tools for the first revert of Base are the same. The nine named patches of `configure/RULES_PATCH` were not in this run. |
| T2 | 2026-11-16 | local Debian 13 | Passed | `check-copy.bash` of the skill in the repository root prints `same a327a96e6a567e11 tools/revert_patch.bash` and ends with status 0. The sha256 in `tools/revert_patch.bash.source` is the sha256 of the file, its commit is the HEAD of the skill checkout (`2ef69e7`), whose tool files had no uncommitted change, and its first four lines are `Original`, `Skill commit`, `sha256` and `Copied on`. |
| T3 | 2026-11-16 | local Debian 13 | Passed | `bash -n` and shellcheck on `tools/revert_patch.bash` end with status 0 and print nothing. `verify_docs_and_tools.bash` does not list this tool, so the check was run on the file directly. |
| T4 | 2026-11-16 | Debian 13 and Rocky Linux 8.10 test machines, sandbox checkout at `30c6919` with the uncommitted files of M20 and the tool and record of this row laid over it | Passed | On each machine the tool in the checkout has the sha256 `a327a96e6a567e11` and 255 lines, as the record names. `guest-suite.bash` ends with status 0: 18 scripts end with status 0, 301 checks pass and none fails, `verify_make_rules` with 33 checks among them (1167 s on Debian, 1026 s on Rocky). |
| T5 | 2026-11-16 | the same two sandbox checkouts, after the suite | Passed | On each machine the first `make patch.revert` ends with status 0 and reverses 47 patches, which are the 49 files under `patch/` without `mca-libnet` (its recipe runs on Darwin only) and `pvxs-1.3.1` (its recipe is commented out). The second `make patch.revert` ends with status 0, reverses none and skips 47, and the `git diff` of the source checkouts is the same before and after it; no `.rej` or `.orig` file lies in the sources. `make patch` afterwards ends with status 0 and gives the `git diff` the sources had before the first revert. |
| T6 | 2026-11-16 | local Debian 13, scratch copy of the unpatched Base source | Passed | A wrong option ends with status 2 and the usage line; a missing patch file with 2 (`Patch file missing, empty or unreadable`); a four-file patch of which one file was put back, which fits neither direction, with 3 (`Prerequisite view does not confirm an unapplied patch`), and the source is unchanged. The row of the tool in `docs/src/reference/tools-and-scripts.md` states these statuses. With the directory of the last file of a four-file patch made read-only, the tool ends with status 1 and `Patch failed while reverting; the source may be changed`; the first three files are reverted and the last is not. |
| T7 | 2026-11-17 | GitHub Actions, commit `2ad1ad0` | Passed | The six OS workflows (Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04) and the workflows Linter Run and Deploy Docs completed with `success`, read at 16:23 UTC. |

##### Closure Evidence

The tool, its record and the two changed places of `docs/src/reference/tools-and-scripts.md` are commit `2ad1ad0` ("Replace revert_patch.bash with the revert tool of the patch skill"), pushed on 2026-11-17; `origin/master` pointed to it after the push. The `dev-env` session was told the commit, and its skill names it since `dev-env` commit `dcaf8b8`. This detail, the decisions D28 to D30 and the sentence of `docs/CLOSED_DOORS.md` K21 that this row changed are commit `18e37d4`, pushed on 2026-11-17; `origin/master` pointed to it after the push. A check of the change against the tool found one sentence of the tool note in `docs/src/reference/tools-and-scripts.md` that no longer held: the new tool names a missing source directory or patch file by itself, not together with the other. The sentence is corrected in the commit that sets this row to Complete. The row has no GitHub issue.

#### M25 - Compare the vendor libraries with their record before an IOC starts

Origin: 441e2e0 / M25
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

`iocsh.bash` compares the build-id of each module library with the record of its module before it starts an IOC (M20, D25, D26). The vendor libraries `libuldaq` and `libopen62541` have a record of the same form since the wrapper tags `1.2.2-1` and `1.3.15-2` (D31, D32, M21), and nothing reads it: D25, D31 and D32 left open what the loader does with a vendor record. The owner asked on 2026-11-18 to take this up next and decided the behaviour on that date (D34).

##### Scope

Implement what D34 decides for the vendor records and for a vendor library that a selected module needs, in the loader, its tests and the documents, and correct the sentence of `docs/src/concepts/shared-library-identity.md` (Limits) that says the libraries of `vendor` have no record.

Out of scope: the wrapper repositories and the form of the record (D31, D32), libraries of EPICS base and of the system, a check at build time of the vendor record against the pinned tag (D34), and the handling of a refused start under `procServ` (jeonghanlee/epics-ioc-runner#169).

##### Completion Criteria

- `iocsh.bash` behaves as D34 states for a vendor library whose build-id differs from its record, for a vendor directory without a record, and for a changed record, in a start and with `-n`, and the loader suite passes on both test machines.
- The documents state the behaviour and no longer say that the vendor libraries have no record.

##### Dependencies And Decisions

D18, D25, D26, D31, D32 and D34 apply. M20 supplies the comparison and M21 the records on the test machines; both are Complete. The owner answered the five questions of the draft plan on 2026-11-18 (D34).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-18, accepted by the owner after two third-person and three second-person passes on the plan
Implementation Authorization: 2026-11-18, authorized by the owner
Superseded Plan Artifacts: none

The plan is `work/plan-vendor-record-check.md` (2026-11-18). Its facts are read from commit `74db939`; its implementation steps follow D34.

1. `tools/iocsh.bash`: a reader for the vendor records and the comparison of the resolved files of class `vendor`, with paths taken against the vendor directory resolved to its real path.
2. The show mode marks a vendor file with its build-id.
3. `examples/iocsh/tests/verify_build_ids.bash`: a vendor section on its copy of the installed tree, with startup files that name `opcua` and `measComp`, the real loader and the real ELF tool.
4. Documents: `shared-library-identity.md`, `installed-module-loader.md`, `installed-tree.md`, the page `run-ioc-from-installed-modules.md` with its table of messages (added after the review of the implementation), and the row of `iocsh.bash` in `tools-and-scripts.md` when its text changes.
5. Register, and information to the sessions of the wrapper repositories and of `epics-ioc-runner`.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Vendor cases | the vendor section of `examples/iocsh/tests/verify_build_ids.bash` with every record case, after `make install.iocsh` has installed the changed loader into the tree that the tests run | both test machines, whose trees hold vendor records | every check passes |
| T2 | Tree without a record | the same script on a tree whose vendor directory has no record, after `make install.iocsh` | local | the two checks that need no record pass (the show mode marks the vendor file `not recorded`, and a start reaches `iocInit`), and the script prints that the record cases were not run |
| T3 | Checks can fail | scratch copies of the loader with one behaviour removed each (no vendor comparison, no digest check, no format check, no duplicate check, a missing record refused, the vendor directory not resolved), each put in place of `base/bin/<arch>/iocsh.bash` in a copy of the installed tree that `IOCSH_TEST_TREE` names | one test machine | each copy fails the matching check |
| T4 | Suite | `examples/iocsh/tests/run_all.bash` in the sandboxes through `tools/module-check/guest-suite.bash`, with the uncommitted files laid over the sandbox checkout and the changed loader installed | both test machines | the suite passes |
| T5 | Static | `bash -n` and shellcheck on the changed scripts | local | no finding |
| T6 | CI | the pushed change | six systems | pass |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-19T00:53Z | sandboxes of Debian 13 and Rocky Linux 8.10: the 39 files that differ from the sandbox checkout `30c6919` laid over it, `make install.iocsh` status 0, installed loader and `tools/iocsh.bash` with the same SHA-256 (`3a5e3bcfba9013aa`) | Pass on both: `verify_build_ids` ends with 42 checks and no failure, 13 of them in the vendor section, on trees whose vendor directories hold the records of `open62541` and `uldaq`. A first run on both machines failed one check, the one for a tree reached through a symbolic link, because the check compared the whole error line with a shortened text; the loader had refused the start with status 78 and the expected line. The check was corrected and the run repeated | `work/scratch/m25/guest/t1b-debian13.log`, `t1b-rocky8.log`; the first run `t1-debian13.log`, `t1-rocky8.log` |
| T2 | 2026-11-19T00:55Z | local Debian 13, a tree of release 1.5.0 whose vendor directory has no record, after `make install.iocsh` (same SHA-256 as above) | Pass for the vendor section: the script prints that the record cases were not run, and its two checks pass. The script as a whole reports 18 failed checks on this tree, all outside the vendor section: the module records of a release 1.5.0 tree are format 1, and the script expects a tree with records of format 2. The committed script reports the same 18 failures on the same tree (11 passed there, 13 with the vendor section) | `work/scratch/m25/out-local2/verify_build_ids.log`; the committed script `work/scratch/m25/out-local0/verify_build_ids.log` |
| T3 | 2026-11-19T02:00Z | Debian 13 test machine, a copy of the sandbox tree with the loader under test in place of `base/bin/linux-x86_64/iocsh.bash`, the test script of T1 | Pass: the unchanged loader passes all 42 checks, and each of the six changed copies fails the matching check and no other outside it: no vendor comparison fails ten checks of the vendor section; no digest check fails "a vendor record changed after it was written"; no format check fails "an unknown vendor record format"; no check of a path that two records name fails "two vendor records that name one path"; a refusal of a library that no record names fails the two checks for that case; an unresolved vendor directory fails the check for a tree reached through a symbolic link. The log gives the SHA-256 of each loader | `work/scratch/m25/guest/t3-debian13.log`; the changed copies `work/scratch/m25/mutants/` |
| T4 | 2026-11-21T01:08Z | sandboxes of Debian 13 and Rocky Linux 8.10, checkout `30c6919` with the 39 files laid over it, installed loader `b7ffc1dddd633ca2` and test script `54e4776407dd0c81` | Pass on both: the suite ends with status 0, 18 scripts with exit 0, 316 checks, no FAIL line (854 s on Rocky Linux, 976 s on Debian). An earlier run on the loader `3a5e3bcfba9013aa` (314 checks) passed too, after a first run that did not count: the disk of the Rocky Linux machine filled while the suite ran and its last four scripts failed for lack of space, and on the Debian machine the suite refused to start with too little free space. The owner approved the removal of the leftovers of earlier runs on both machines twice, and the suite was run again each time | `work/scratch/m25/guest/t4c-rocky8.log`, `t4c-debian13.log`; the earlier runs `t4b-*.log`, `t4-*.log` |
| T5 | 2026-11-19T00:56Z | local Debian 13 | Pass: `bash -n` and shellcheck give no finding on `tools/iocsh.bash` and `examples/iocsh/tests/verify_build_ids.bash` | command output |
| T6 | 2026-11-21T00:43Z | GitHub Actions, commit `2deb695` | Pass: the six OS workflows (Debian 12, Debian 13, Ubuntu 24.04, Ubuntu 26.04, Rocky 8, Rocky 10) end with success, and Linter Run and Deploy Docs also end with success | `gh run list --repo jeonghanlee/EPICS-env --commit 2deb69566f167cd688a8524ca4d32b01323bdc78` |

The first runs of T1 to T4 were made on the files as they stood on 2026-11-19. The review of the implementation then brought four changes: the message for a path that one vendor record names twice, the name of one check, one more check for that message (43 checks in `verify_build_ids` in place of 42, 14 of them in the vendor section), and the page `run-ioc-from-installed-modules.md`. After them, on 2026-11-20, `verify_build_ids` was run again on both test machines with the loader `5c5b89341cfbe3eb` installed (43 checks, no failure; `work/scratch/m25/guest/t1c-debian13.log`, `t1c-rocky8.log`), also locally on a tree without vendor records (13 checks passed, 18 failed outside the vendor section as in T2) and on a scratch copy with vendor records (43 checks, no failure). The two mutants that touch the changed code (no check of a path that records name twice, and the new message reported as two records) were run on the Debian machine: the unchanged loader passes 43 checks, the first mutant fails the two checks for a path named twice, the second fails the one new check (`t3c-debian13.log`). The other five mutants of T3 change code that was not touched and were not run again. The whole suite of T4 was run again on the final files on 2026-11-21 (see its row). A later change of the remedy text of the vendor messages of the loader (loader `b7ffc1dddd633ca2`) and of the message table of the procedure page was followed on 2026-11-20 by another run of `verify_build_ids` on both test machines (43 checks, no failure; `t1d-rocky8.log`, `t1e-debian13.log`) and locally on both trees (13 checks passed on the tree without vendor records, 43 on the scratch copy with records). On the Debian machine the free-space limit of `guest-suite.bash` (`GUEST_SUITE_MIN_FREE_KB`) was lowered to 3000000 KB for that one script, because the leftovers of the mutation run left 5.6 GB free and the script needs about 1.2 GB. The mutants ran on the loader `5c5b89341cfbe3eb`, which differs from the final one in the remedy text only. The review of the documents then brought two more changes: the two message rows of the procedure page now point to steps 1, 3 and 4 of the build page, and `verify_build_ids` counts a refusal of the correct case on a tree with vendor records as a failed check (44 checks in all, 15 of them in the vendor section), because such a refusal had made the whole vendor section skip with no failure (`ok=29 fail=0` on a scratch copy that held a second record for one path). With the loader changed to read format 2 only, the script ends with one failed check on that copy (run locally on the scratch copy). On 2026-11-20 the script passed again on both test machines (44 checks; `t1f-rocky8.log`, `t1f-debian13.log`) with the free-space limit of `guest-suite.bash` lowered as before, and on the scratch copy with records (44 checks); on the tree without records 13 checks passed as before. The test machines hold 3.8 GB (Rocky Linux) and 3.3 GB (Debian) free after these runs.
`shellcheck` and `bash -n` of T5 were run again on the final files.

##### Closure Evidence

The loader, its test and the four document pages are commit `69f03dc` ("Compare vendor libraries with their records before an IOC starts"); the decision, the plan state and the results T1 to T5 are commit `2deb695`. Both were pushed on 2026-11-20, and a fetch at 2026-11-21T01:08Z showed `origin/master` at `2deb695` with no difference to the local branch. The six OS workflows passed on `2deb695` (T6). On 2026-11-20 the sessions of `uldaq-env`, `open62541-env` and `epics-ioc-runner` were told what the loader accepts and the new message lines.

#### M26 - Fix the exit crash of the `opcua` module after a server restart

Origin: 441e2e0 / M26
Identity History: none
GitHub Issue: #146 (https://github.com/jeonghanlee/EPICS-env/issues/146)
Status: Complete

Retired on 2026-11-22 by D38: the exit crash is fixed in the upstream `master` of `epics-modules/opcua` (commits `608ba37` and `454525f`), and this repository takes the fix with the module bump of the release. The scope, the plan and the tests below are the plan that D38 replaced.

GitHub state observed: CLOSED (reason not planned) at 2026-11-23T07:11:37Z, label `bug`, milestone Backlog; its body was rewritten at the close with the upstream fix and the three criteria that apply, all checked, and a closing comment names the upstream commits. Recheck with `gh issue view 146 -R jeonghanlee/EPICS-env --json state,url`.

##### Summary

An IOC that runs the `opcua` module 0.11.2 (open62541 1.3.15 as the client library) and has lived through a stop and a start of its OPC UA server can end with SIGSEGV (exit status 139) when it is closed with `exit`. M4 saw it on 2026-11-22: 4 of 9 runs of the fixture test on Debian 13 and 0 of 7 on Rocky Linux 8.10 (the IOC without a server restart ended with status 0 in all of them), and 3 of 10 repeated runs of the body of that test on Debian 13, each of which left a core file. The three cores show the crash in the reconnect timer thread of the module (`Session::AutoConnect::expire`, `SessionOpen62541::connect`, `connectSync`, `connectionStatusChanged` with the session state ACTIVATED) with a null client: in one core `__UA_Client_Service(client=0x0)` at `ua_client.c` line 465 through `readCustomTypeDictionaries`, in two cores `findSubscription` at `ua_client_subscriptions.c` line 130 through `addAllMonitoredItems`. The source of v0.11.2 shows how: `connect()` creates the client and runs `UA_Client_connect` without `clientlock`, and `SessionOpen62541::atExit()` deletes the client under `clientlock` and sets it to null without stopping the reconnect timer or waiting for a connect that is running. The server is not involved: the simulator sets no session or channel timing and its own tests never restart the server. A search of `epics-modules/opcua` on 2026-11-22 found no issue with this symptom, and v0.11.2 is the latest release. The cause is a reading of the cores and the source until the patch is shown to remove the crash.

##### Scope

Write a patch for `devOpcuaSup/Session.h` and `devOpcuaSup/open62541/SessionOpen62541.cpp` of the `opcua` source that this repository carries, by the patch rules of the skill `patch`: at IOC exit `atExit()` first turns the automatic reconnection off and cancels the reconnect timer (waiting for an expiry that is running), and then closes the sessions. Add the patch to the `patch.opcua.*` targets of `configure/RULES_SRC`, rebuild and install the module, and show the effect with the repeated runs of the fixture test of M4. Remove the limitation paragraph from `examples/iocsh/opcua-IOC-demo/README.md` and the matching text where the results of M4 state it.

Out of scope: the report to `epics-modules/opcua` (D37 puts it after the verification), a change of the open62541 library or of the simulator, an upgrade of the module, and a change of what the module does at connection loss other than at exit.

##### Completion Criteria

- The patch applies to and reverts from the `opcua` source twice in a row, and the rebuilt module is installed in the tree of each test machine.
- The repeated runs of the body of `verify_fixture_opcua.bash` that ended with status 139 in 3 of 10 runs on Debian 13 end with status 0 in at least 30 runs on Debian 13 and in at least 30 runs on Rocky Linux 8.10, and no core file is left.
- A check of the fixture test fails on the unpatched module and passes on the patched module, so that the exit status of an IOC after a server restart is no longer only printed.
- The whole loader suite passes on both machines and the six CI systems pass.
- The limitation text of the fixture README is removed.

##### Dependencies And Decisions

D36, D37 and D38 apply; D38 replaces D37. M4 supplies the fixture test whose runs show the crash and the README text that this row removes; M26 starts after M4 is committed.

##### Implementation Plan

Plan Status: draft
Plan Acceptance: none
Implementation Authorization: none
Superseded Plan Artifacts: `work/plan-opcua-exit-crash.md` (the draft of 2026-11-22 that carried a patch, replaced by D38)

1. Reproduce the crash on Debian 13 with the unpatched module in at least 30 runs of the body of the fixture test with core dumps enabled, and keep the rate.
2. Read `connect()`, `disconnect()`, `atExit()`, the worker thread `run()` and `connectionStatusChanged()` of the source and decide the smallest change that removes the race; stop for the owner if more than `atExit()` and the timer class need a change.
3. Write the patch, add its apply and revert targets, and rebuild and install the module in the sandbox of each test machine.
4. Repeat the runs of step 1 with the patched module and run the whole suite on both machines.
5. Change the fixture test so that the exit status after a server restart is checked, remove the limitation text, and record the results here and in the results of M4.
6. After the verification write the report for `epics-modules/opcua`; each commit, push and issue operation waits for its own trigger.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Baseline | at least 30 runs of the body of `verify_fixture_opcua.bash` with the unpatched module and core dumps enabled | Debian 13 test machine | status 139 in about a third of the runs, as observed before; the rate is recorded |
| T2 | Patch round trip | `make patch.opcua.apply`, `make patch.opcua.revert` and apply again on the `opcua` source | local checkout and one test machine | each step is clean and the second apply gives the same files |
| T3 | Effect | the runs of T1 with the patched module installed | Debian 13 and Rocky Linux 8.10 test machines | at least 30 runs on each end with status 0, no core file |
| T4 | Check can fail | the new check of the fixture test on the unpatched module | one test machine | it fails in the runs that crash and the test reports the failure |
| T5 | Suite | the whole loader suite through `guest-suite.bash` | both test machines | the suite passes |
| T6 | CI | the pushed change | six systems | pass |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Not run | Debian 13 test machine | Waived by D38 | Closure Evidence |
| T2 | Not run | local checkout and one test machine | Waived by D38 | Closure Evidence |
| T3 | Not run | both test machines | Waived by D38 | Closure Evidence |
| T4 | Not run | one test machine | Waived by D38 | Closure Evidence |
| T5 | Not run | both test machines | Waived by D38 | Closure Evidence |
| T6 | Not run | six CI systems | Waived by D38 | Closure Evidence |

##### Closure Evidence

Retired by D38 on 2026-11-22, with no patch of this repository: the exit crash of the `opcua` module after a server restart is fixed in the upstream `master` of `epics-modules/opcua` by `608ba37` and `454525f` (2026-11-03), which follow the release v0.11.2 that this repository pins. The upstream commits were read on 2026-11-22 through the API of GitHub (both are in `master`, the head of which was `eb098d6` and 65 commits ahead of v0.11.2), and the carried patches were tried with `patch --dry-run` on a shallow clone of `master`: `opcua-CONFIG_OPCUA.p0.patch` applies, and `opcua-anon-ns-export.p0.patch` does not, because `master` already holds its change. The issue #146 was closed as not planned at 2026-11-23T07:11:37Z. Waived checks: T1 to T6 of this row, which belong to a patch that is not written; the repeated runs of the fixture test on the new module belong to the module bump of the release, where the limitation paragraph of the README of the opcua fixture is removed. The draft plan `work/plan-opcua-exit-crash.md` and the shallow clone under `work/scratch/opcua-master/` are not kept as evidence.

#### M27 - Move the opcua module to upstream master with the module bump

Origin: 441e2e0 / M27
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The `opcua` module is pinned to the release `tags/v0.11.2`. The exit crash after a server restart, which the fixture test of M4 shows, is fixed in the upstream `master` by `608ba37` and `454525f`, which follow that release (D38). The owner decided on 2026-11-22 that this repository takes the fix by moving the module to the upstream `master` with the module bump of the release. It is release work (D39) and does not wait for M7 or M8, as M9 does not (D50).

##### Scope

At the module bump of the release, pin `SRC_TAG_OPCUA` to a commit of the upstream `master` and set `SRC_VER_OPCUA` to match, following `docs/procedures/module-bump-procedure.md`. Retire `patch/opcua-anon-ns-export.p0.patch`, which does not apply to `master` because the upstream code already holds its change, together with its `patch.opcua.export.*` rules in `configure/RULES_PATCH` and its entries in `configure/RULES_SRC`. Keep `patch/opcua-CONFIG_OPCUA.p0.patch`, which applies to `master`. Update `docs/src/reference/module-pins.md`. Remove the limitation paragraph of `examples/iocsh/opcua-IOC-demo/README.md` after the repeated runs end with status 0.

Out of scope: a patch of this repository for the exit crash, a report to `epics-modules/opcua` (D38), a change of the vendor library open62541, and a GitHub issue until the owner opens one.

##### Completion Criteria

- `SRC_TAG_OPCUA` names a commit of the upstream `master` that contains `608ba37` and `454525f`.
- `opcua-anon-ns-export` is retired, `opcua-CONFIG_OPCUA` applies, and apply and revert of the patch set are clean.
- At least 30 runs of the opcua fixture test on each test machine end with exit status 0 and leave no core file, and the whole loader suite passes on both.
- The limitation paragraph of the README of the opcua fixture is removed.

##### Dependencies And Decisions

D38, D39 and D40 apply. It does not wait for M7 or M8, as M9 does not (D50), because the module bump runs on the tree of the Base pin of the release, which stays `tags/R7.0.10`. D40 defers the item until the release starts, and a new dated decision then returns it to Not started. D49 started the release on 2026-11-28 and returned the item to Not started. D51 (2026-12-01) pins the commit `fe20f08`. The item was In progress from the pin commit `f35ebce` of 2026-12-01. D52 (2026-12-02) places the patch for the fault that T2 found in M31, on which this item depends: T2 is run again on the tree that holds the patch of M31, and until then the item stays In progress, because a failed check of its own opens no gate. M31 is Complete since 2026-12-03, and this item is Complete since 2026-12-03, when T3 passed.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-01
Implementation Authorization: 2026-12-01
Superseded Plan Artifacts: none

1. Verify the repository-side claims: the pin, the version value, the dependents, the library stems, the two patches and their rules in `configure/RULES_PATCH` and `configure/RULES_SRC`, and every document that names the pin `tags/v0.11.2`, the version `0.11.2` or the patch `opcua-anon-ns-export`.
2. Judge the 81 commits of the upstream `master` since `v0.11.2` against the asyn, the Base pin `tags/R7.0.10` (D50) and the open62541 library of the pin `VENDOR_OPEN62541_TAG`, with the header diff of stage 4 of `docs/procedures/module-bump-procedure.md`, and record the decision IN or HOLD. The commit to pin is the head of the upstream `master` when the pin is edited (`d928241` at the time of this plan), and the version value is its abbreviated commit, as for the other module pins that name a commit.
3. Edit the pin and the version value in `configure/RELEASE`, retire `patch/opcua-anon-ns-export.p0.patch` with its `patch.opcua.export.*` rules and its entries in `configure/RULES_SRC` (`git rm` for the patch), keep `opcua-CONFIG_OPCUA`, and bring `docs/src/reference/module-pins.md`, `patch/README.md` and the other documents of step 1 to the new state, as stage 2 and stage 6 of the procedure say. Push the commit, because the cycle checks out the candidate from origin.
4. Run the module cycle with `tools/module-check/cycle.bash` on both test machines (T1).
5. Run the repeated runs of the opcua fixture test on both test machines (T2).
6. Remove the limitation paragraph of `examples/iocsh/opcua-IOC-demo/README.md` after T2 passed (T3).

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Module cycle | `tools/module-check/cycle.bash opcua OPCUA <candidate> <site checkout>` | Debian 13 and Rocky Linux 8.10 test machines | every row passes with `rc=0`, including the patch round trip with `opcua-CONFIG_OPCUA` applied and the retired patch absent, the module scripts of the loader suite with `verify_fixture_opcua` among them, `make check.deps`, `make check.env` and the reverse-dependency search |
| T2 | Repeated fixture runs | at least 30 consecutive runs of `verify_fixture_opcua` through `guest-suite.bash` with the scripts argument `verify_fixture_opcua` on the installed tree of T1, each run with a log directory of its own, started in a shell that runs `ulimit -c unlimited` first, because both machines start with `ulimit -c` 0 and no core can be written under that limit; after each run the directory `fixture_opcua-<time>` of that log directory (about 473 MiB with the simulator and the open62541 build; the directory `fixture_opcua` and the logs stay) is removed, because `guest-suite.bash` refuses to start below `GUEST_SUITE_MIN_FREE_KB` 6291456 KB free and the free space of the machines (Debian 13 16212780 KB, Rocky Linux 8.10 10329800 KB when read) would stop 30 runs after about 21 and about 9 runs, and the removal is a deletion outside `work/` that runs only with the owner's approval of each named path; of each run the last line `ioc sim exit status` of `verify_fixture_opcua.log` is read, because the log holds two such lines and the last is the IOC that lived through the server restart; after the last run a search for `core*` in the directory `fixture_opcua` of every log directory is read on Debian 13, where the core is written to the working directory of the IOC, and `coredumpctl list` is read on Rocky Linux 8.10, because Debian 13 has no `coredumpctl`; the form of the loop is tried with one run on one machine before the 30 runs, together with a `sleep` process killed by `SEGV` in the same shell form, which must leave a core file on Debian 13 and an entry of `coredumpctl list` on Rocky Linux 8.10 | Debian 13 and Rocky Linux 8.10 test machines | the last `ioc sim exit status` line of every run is 0, no run prints `FAIL`, and no core file of the runs is found on Debian 13 and no core dump of the runs is listed on Rocky Linux 8.10 |
| T3 | Document | `git grep -n 'Limitation: the IOC' examples/iocsh/opcua-IOC-demo/README.md` after the edit, and the loader suite run on both machines with the edited tree | Debian 13 and Rocky Linux 8.10 test machines | the search prints nothing, and the whole loader suite prints `FAIL lines: 0` on both |

##### Verification Results

No completed acceptance result is carried for this item. T1 passed; T2 did not pass on Rocky Linux 8.10 on the tree without the patch of M31 and passed on both machines on the tree that holds it; T3 passed.

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-01T19:54Z | Debian 13 and Rocky Linux 8.10 test machines, candidate `f35ebce` | Pass: `cycle.bash opcua OPCUA f35ebce` printed `CYCLE-DONE` with exit 0; the build, the patch round trip with `opcua-CONFIG_OPCUA` applied, the consumers (`run_all rc=0`, `FAIL lines: 0` on both machines, `verify_fixture_opcua` among the scripts) and the installed-tree checks passed; the reverse-dependency search found no dependent outside `opcua`; the installed library has the SONAME `libopcua.so.0.12` | commit `f35ebce` (on `origin/master`); logs `work/opcua-bump-20261201/` and `work/tmp/opcua-t1-run1.txt` (local, not tracked) |
| T2 | 2026-12-01T19:59Z to 2026-12-02T00:55Z | Debian 13 and Rocky Linux 8.10 test machines, installed tree of T1 | Fail on Rocky Linux 8.10, pass on Debian 13: Debian 13 ended 30 of 30 runs with the last `ioc sim exit status` 0 and no core file; Rocky Linux 8.10 ended 27 of 30 runs with 0 and 3 runs (10, 12 and 16) with 139, and `coredumpctl list` lists 3 core dumps of `softIocPVX` (12:32:52, 13:34:41 and 16:12:23 PST); all three backtraces have the same top frames: the main thread in `exit` runs `SessionOpen62541::deleteAllSubscriptions`, then `UA_Client_Subscriptions_deleteSingle`, `processDataChangeNotification`, `ItemOpen62541::setIncomingData` and `DataElementOpen62541Node::setIncomingData` (`DataElementOpen62541Node.cpp:221`), which calls `UA_Variant_clear`, and `clearStructure` (`ua_types.c:1213`) of `libopen62541.so.1.3.15` crashes with a heap `type` pointer; no run printed `FAIL`; the upstream `master` has no commit after `fe20f08` (read 2026-12-02 after `git fetch`) | `work/opcua-t2/` (local, not tracked): `summary-debian13.txt`, `summary-rocky8.txt`, `loop.bash`, `t2-10-bt*-rocky8.log`, `t2-12-bt*-rocky8.log`, `t2-16-bt-rocky8.log`, `coredump-list2-rocky8.log`; recheck on Rocky Linux 8.10 with `coredumpctl list --since '2026-12-01 19:59:19 UTC'` |
| T2 | 2026-12-03T02:57Z to 2026-12-03T04:30Z | Debian 13 and Rocky Linux 8.10 test machines, the installed tree of the module cycle at `71d63e3`, which holds the patch of M31 | Pass: the runs are those of M31 / T3 (runs 501 to 530 on each machine), which have the form of this check. On both machines 30 of 30 runs ended with the last `ioc sim exit status` 0, printed no `FAIL` and left no core file in the directory `fixture_opcua` of its log directory, and `coredumpctl list --since '2026-12-03 02:57:44 UTC'` on Rocky Linux 8.10 prints `No coredumps found.` | the evidence of M31 / T3 |
| T3 | 2026-12-03T08:10Z | Debian 13 and Rocky Linux 8.10 test machines, the checkout at `4e19a2b` and the installed tree of the module cycle at `71d63e3` | Pass: `git grep -n 'Limitation: the IOC' examples/iocsh/opcua-IOC-demo/README.md` prints nothing in the local checkout, and the same search counts 0 lines in the checkout of each machine; `guest-suite.bash` with every script ran on both machines from 07:55Z to 08:10Z and printed `run_all rc=0` and `FAIL lines: 0` on both, with 349 checks in the 15 scripts that print a summary and exit status 0 of the two scripts that print none | commit `4e19a2b` (on `origin/master`); logs `work/opcua-m27-t3/` (local, not tracked) |

##### Closure Evidence

The pin `fe20f08`, the version value and the retirement of `opcua-anon-ns-export` are commit `f35ebce` ("Move opcua to the master commit fe20f08 and retire the export patch"); the removal of the limitation paragraph of `examples/iocsh/opcua-IOC-demo/README.md` and the library name `libopcua.so.0.12` in `docs/src/concepts/shared-library-identity.md` are commit `4e19a2b` ("Drop the opcua exit limitation note and name libopcua.so.0.12"). The patch that the repeated runs needed is the work of M31 (commit `d42b621`). A fetch at 2026-12-03T08:11Z showed `origin/master` at `4e19a2b`, the same commit as the local branch, and `git diff HEAD origin/master` printed nothing. The item has no GitHub issue. The six OS workflows are not part of the plan of this item and were not observed.

#### M28 - Add a development loader for modules outside the installed tree

Origin: 441e2e0 / M28
Identity History: none
GitHub Issue: #143 (https://github.com/jeonghanlee/EPICS-env/issues/143)
Status: Complete

GitHub state observed: CLOSED with the reason completed on 2026-12-07T08:43Z, label `enhancement`, no milestone, one comment (the closing comment). Recheck with `gh issue view 143 -R jeonghanlee/EPICS-env --json state,closedAt`. The body of the issue states the design of D56 with its acceptance criteria checked.

##### Summary

`iocsh.bash` loads only modules installed under `<tree>/modules`, from the metadata that the build wrote for the pinned commit. A module built outside the installed tree stops with `Module <name> has no installed default link`, so a module under development, or one build of an installed module that is made elsewhere to find a fault, cannot be tried in an IOC that runs through the loader. The item was Deferred by D43 and is taken up again by D56 with the design of the trial of 2026-12-05: a separate front end, `tools/dev_iocsh.bash`, which leaves the three loader tools unchanged. The tool is `tools/dev_iocsh.bash`, committed as `0a41161`.

##### Scope

Add `tools/dev_iocsh.bash`. It takes a startup file with `module` lines, each outside module as `-o NAME=DIR` and each outside vendor library as `-V FILE`; an outside module is a replacement of an installed one or a module that the tree lacks, and its entries come from `DIR/cfg/iocsh.conf` or, when that file is absent, from the installed module of the same name. The tool resolves the dependencies of the start, where each dependency is outside or in the tree, writes a startup file and runs the unchanged `iocsh.bash` on it as a separate process. A module that is outside, that needs an outside vendor library, or that depends on such a module is written as `dlload`, `dbLoadDatabase` and `epicsEnvSet` lines in dependency order, followed by a second `registerAllRecordDeviceDrivers`; every other module stays a `module NAME VERSION` line, which `iocsh.bash` resolves, checks and loads. The written startup names each outside module, each outside vendor library and each installed module that the tool loads itself in a comment line. `-n` prints the written startup and what `iocsh.bash` generates from it and starts nothing; `-k FILE` keeps the written startup; `-e`, `-S`, `-v` and `-l` have the meaning they have in `iocsh.bash`.

Before the start the tool refuses, with status 78: an installed dependent that needs a symbol that the outside build of a module does not define; the same for an outside vendor library; an outside library that was built against another file than the one this start loads, the libraries of EPICS Base included; an outside module or vendor library that no selected module uses; a missing library or DBD file; an outside module without entries; an installed module that the tool loads itself and whose library has another build-id than its build record names (D56; a record of format 1, which holds no build-id, is reported and not refused); and a missing or failing `readelf`. A usage error ends with status 64. The tool is installed beside `iocsh.bash` in the Base executable directory of the tree.

Out of scope: a change of `iocsh.bash`, `iocsh_elf.bash` or `iocsh_metadata.bash`; a symbolic link in or beside the tree; a replacement of EPICS Base or of `pvxs`; building the outside module or writing its `cfg/iocsh.conf`, which the unchanged `iocsh_metadata.bash` of the checkout does; a production IOC started with the tool; keeping the line numbers of the startup file in the messages of the IOC shell; and a comparison of an outside vendor library with the vendor record, since another vendor library is what the option asks for.

##### Completion Criteria

- `tools/iocsh.bash`, `tools/iocsh_elf.bash` and `tools/iocsh_metadata.bash` are byte for byte the files of the commit before the change, and the existing loader suite passes.
- A new test file of the loader suite runs the shipped `dev_iocsh.bash` of the installed tree against that tree and against real builds outside it, with no substitute for a step of the path: a replacement of an installed module starts and serves a record with the outside library in the memory map of the IOC; a module that the tree lacks starts and its device support is registered; an outside module that depends on another outside module starts; and each refusal of Scope ends with status 78 before an IOC starts.
- The tree and every outside directory are byte for byte unchanged after each case, and the written startup file is removed after a start, after `-n` and after a refusal.
- One run of the scenario set of the trial with the shipped file passes on Debian 13 against the released 1.5.0 tree and against a tree with build records of format 2, with `snmp3` as the module that the tree lacks.
- The new file is listed where the suite and the install rule hold fixed lists, and the documents named in the plan are written or updated.

##### Dependencies And Decisions

D43 deferred the item; D56 takes it up again and replaces the design. The draft plan of the snmp3 session of the lab host (revision 9, based on `62599f0`) is not used.

Trial of 2026-12-05. The owner ordered a trial of another design than the one of the issue while the row was Deferred. The design of the trial: `iocsh.bash`, `iocsh_elf.bash` and `iocsh_metadata.bash` are not changed; `dev_iocsh.bash` is a separate front end that takes each outside module as `-o NAME=DIR` and each outside vendor library as `-V FILE`, resolves the dependencies of the start, writes a startup file and runs the unchanged `iocsh.bash` on it as a separate process. A module that is outside, that uses an outside vendor library, or that depends on such a module is written as `dlload`, `dbLoadDatabase` and `epicsEnvSet` lines in dependency order with a second `registerAllRecordDeviceDrivers`; every other module stays a `module NAME VERSION` line. No symbolic link is made in or beside the tree. A replacement of EPICS Base or of `pvxs` is not a case of the tool. Before the start the front end refuses, with status 78 and with `readelf` only: an installed dependent that needs a symbol that the outside build does not define, the same for an outside vendor library, an outside library that was built against another file than the one this start loads (another Base included), an outside module or vendor library that no selected module uses, and a missing library, DBD file or `readelf`.

Observed with the trial (a file of about 600 lines, `work/tmp/m28/tools/dev_iocsh.bash`, not tracked, with its builds and logs under `work/tmp/m28`; that file is kept until plan step 1 is done, and the rest can be discarded, because the scenario set below defines what T4 runs): on Debian 13 (2026-12-05T19:05Z to 20:17Z) and on a Rocky Linux 8.10 guest with the outside modules built on the guest (gcc 8.5.0, `readelf` 2.30, 2026-12-06T01:10Z), each against the released 1.5.0 tree of that system, 14 scenarios started (`iocRun: All initialization complete`, a record read by `caget`, and the outside libraries in the memory map of the IOC) and 11 were refused with status 78, with the same messages on both systems. The scenarios were replacements of `asyn` and of `StreamDevice`, alone and together; dependents inside and outside the tree; `measComp` and `opcua` against a vendor library outside the tree; and `snmp3` (`47fdb00`) as a module that the tree lacks, where the record type `ai` listed the device support of `snmp3`. On Rocky Linux 8.10 a start without `nm` behaved as with it, a start without `readelf` was refused, and a failing `readelf` was refused.

The released 1.5.0 tree has build records of format 1 and no vendor records. The same scenarios were therefore run on Debian 13 against a tree built and installed from `master` at `4655dd5` in a separate clone by the steps of `docs/src/procedures/build-and-install.md` (every step and both gates with status 0, 2026-12-06T02:59Z to 03:19Z), whose build records are of format 2 and which holds the vendor records of `uldaq` (tag `1.2.2-2`) and `open62541`, with the outside modules built again against that tree: the same 14 scenarios started and the same 11 were refused with status 78 and the same messages, and the three checks of `nm` and `readelf` ended as on Rocky Linux 8.10. In the starts with an outside vendor library, the library of another build than the vendor record names was loaded, because `iocsh.bash` does not see the module that needs it (the first gap below).

Not observed: an outside `libopen62541` that lacks a symbol, and a format 2 tree on Rocky Linux 8.10. Known gaps of the trial design: `iocsh.bash` does not see the installed modules that the front end writes as `dlload` lines, so its ELF inspection, its build-id comparison and its vendor comparison do not cover them; the line numbers of the startup file are not kept; and an outside vendor library that is found through `LD_LIBRARY_PATH` passes `iocsh.bash` as a system library. D56 closes the first gap for the build-id of the installed modules that the tool loads itself; the ELF inspection and the vendor comparison of `iocsh.bash` still do not cover them, and the other two gaps stay as limits that the documents state.

Scenario set of the trial, which T4 runs. `<tree>` is the tree under test and `<other>` is a second installed tree with its own EPICS Base and vendor directory (for T4, the other of its two trees). Each outside build is installed into a directory of its own outside both trees. A build of a module of the checkout takes its source and its two configure files as plan step 3 states, from a checkout that built `<tree>`, and then changes only the lines that its row names: `ASYN` for the build `asyn`, `EPICS_BASE` for the Base of `<other>`, `ULDAQ_DIR` and `ULDAQ_INCLUDE` for the `libuldaq` of `<other>`, and `OPEN62541` and `CONFIG_OPCUA_EXPANDFLAGS` for the `libopen62541` of `<other>`. The source of `snmp3` is `https://github.com/jeonghanlee/snmp3`; its `configure/RELEASE.local` holds the `EPICS_BASE` line of `<tree>` and its `configure/CONFIG_SITE.local` the `INSTALL_LOCATION` line of the build and `CHECK_RELEASE = NO`. `vendor-nofunc` is built once and serves both trees, which hold the same soname `libuldaq.so.1`: its source is a copy of the directory `uldaq-src` of the `uldaq-env` checkout that `bash tools/vendor-checkout.bash uldaq-env <directory>` and `make -C <directory> init` make at the tag `VENDOR_ULDAQ_TAG` of `configure/RELEASE`, with `ulAInScanStop` renamed in `src/uldaq.h` and `src/ulc.cpp`, built with `autoreconf -i -f`, its own `configure --prefix` of a directory outside both trees, `make -C src` and `make -C src install-exec`. When no checkout that built `<tree>` exists, as for the released 1.5.0 tree, one is made without a build: a clone of this repository at the commit that `<tree>/.versions` names, with `INSTALL_LOCATION` in `configure/CONFIG_SITE.local` set so that `make print-INSTALL_LOCATION_EPICS` prints `<tree>`, and with the two lines `VENDOR_ULDAQ_PATH` and `OPEN62541_PATH` in `configure/RELEASE.local` that the vendor steps of `docs/src/procedures/build-and-install.md` write for the `vendor` directory of `<tree>`, in which `make init`, `make patch` and `make conf` are run. The builds are:

| Build | Source | Built against |
| --- | --- | --- |
| `asyn` | `asyn` as the checkout holds it | `<tree>` |
| `asyn-nosym` | `asyn` with the data symbol `pasynManager` renamed | `<tree>` |
| `asyn-nofunc` | `asyn` with the function `asynPortDriver::getAddress(asynUser *, int *)` renamed | `<tree>` |
| `stream-tree` | `StreamDevice` | `<tree>` and its installed `asyn` |
| `stream-out` | `StreamDevice` | `<tree>` and the build `asyn` |
| `stream-otherbase` | `StreamDevice` | the Base of `<other>` and the installed `asyn` of `<tree>` |
| `meascomp-tree` | `measComp` | `<tree>` and its `libuldaq` |
| `meascomp-outvendor` | `measComp` | `<tree>` and the `libuldaq` of `<other>` |
| `opcua-outvendor` | `opcua` | `<tree>` and the `libopen62541` of `<other>` |
| `snmp3` | `snmp3` at `47fdb00` | `<tree>` |
| `vendor-nofunc` | `libuldaq` with the function `ulAInScanStop` renamed | none |
| `empty` | an empty directory | none |

Each scenario is one start with `-e <tree>` and `-S`, on a startup file that holds the module lines, `dbLoadRecords` of a database with the one record `ai` named `M28:ai` (`VAL` 7) and `iocInit`. In the table, `-o NAME=<build>` names a build of the table above, `U` is the `libuldaq` and `P` the `libopen62541` of `<other>`, and `N` is the library of `vendor-nofunc`. A start counts when the log holds `iocRun: All initialization complete`, `caget` reads 7 from `M28:ai`, and each outside library of the start is in the memory map of the IOC; a refusal counts when the tool ends with status 78 and no IOC process exists.

| Label | Module lines | Options | Result |
| --- | --- | --- | --- |
| s1 | `StreamDevice`, `modbus` | `-o asyn=asyn` | starts |
| s2 | `StreamDevice` | `-o StreamDevice=stream-tree` | starts |
| s3 | `StreamDevice`, `modbus` | `-o asyn=asyn -o StreamDevice=stream-out` | starts |
| s5 | `measComp` | `-o asyn=asyn` | starts |
| s6 | `measComp` | `-o measComp=meascomp-tree` | starts |
| s7 | `StreamDevice` | `-o asyn=asyn-nosym` | refused: `libstream.so` needs `pasynManager` |
| s7b | `modbus` | `-o asyn=asyn-nofunc` | refused: `libmodbus.so` needs the renamed function |
| s8 | `StreamDevice` | `-o StreamDevice=stream-out` | refused: built against the outside `libasyn.so`, the start loads the installed one |
| s8b | `StreamDevice` | `-o StreamDevice=stream-otherbase` | refused: built against a library of the Base of `<other>` |
| s9 | `StreamDevice` | `-o asyn=empty` | refused: the library of `asyn` is missing |
| s10 | `calc` | `-o asyn=asyn` | refused: the outside module is not used |
| v1 | `measComp` | `-o measComp=meascomp-outvendor` | starts |
| v2b | `measComp` | `-V U` | starts |
| v4 | `measComp` | `-o measComp=meascomp-tree -V U` | refused: built against the `libuldaq` of `<tree>`, the start loads `U` |
| v5 | `measComp` | `-o measComp=meascomp-outvendor -V U` | starts |
| v6 | `StreamDevice` | `-V U` | refused: the outside vendor library is not used |
| v7 | `measComp` | `-o asyn=asyn -V U` | starts |
| v8 | `measComp` | `-V N` | refused: `libmeasComp.so` needs `ulAInScanStop` |
| o1 | `opcua` | `-V P` | starts |
| o2 | `opcua` | `-o opcua=opcua-outvendor` | starts |
| o3 | `opcua` | `-o opcua=opcua-outvendor -V P` | starts |
| o4 | `opcua` | `-o opcua=opcua-outvendor -V` the `libopen62541` of `<tree>` | refused: built against `P`, the start loads the one of `<tree>` |
| n1 | `snmp3` | `-o snmp3=snmp3`, the build without `cfg/iocsh.conf` | refused: the outside module has no entries |
| n2 | `snmp3` | `-o snmp3=snmp3`, after `iocsh_metadata.bash record` and `generate` of the checkout wrote `cfg` of the build with `--macro SNMP3` | starts |
| n3 | `snmp3`, `StreamDevice` | `-o snmp3=snmp3 -o asyn=asyn` | starts |

After n2, one more start with the startup lines `module snmp3`, `dbDumpDevice(pdbbase,"ai")` and `exit` ends with status 0 and lists the device support of `snmp3`. The three tool checks repeat s7 with `-n` and a `PATH` that holds every program but one: without `nm` the tool ends with status 78 and the message of s7; without `readelf` it ends with status 78; with a `readelf` that exits with status 1 it ends with status 78.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-06, the plan of commit `e67b48c`
Implementation Authorization: 2026-12-06, by the owner for the plan of commit `e67b48c`
Superseded Plan Artifacts: none

1. `tools/dev_iocsh.bash`: the trial file (`work/tmp/m28/tools/dev_iocsh.bash`) brought to the Bash rules of the repository (`shellcheck` without findings, the header of the other tools), with the build-id comparison of D56 added. The build-id of a library is read with the `buildid` mode of the `iocsh_elf.bash` beside the tool, which prints `none` for a library without the note, and the recorded one from the `buildid=` lines of `cfg/build-record` of the installed module; the two values are compared as text, so `none` against `none` is no difference; a difference is one message line per library and a refusal with status 78. For a record of format 1 the tool prints one line that names the module and says that its build-id is not compared. Closed by T1, T3 and T4.
2. `configure/RULES_INSTALL`: `dev_iocsh.bash` joins `IOCSH_WRAPPER_SRC`, so `install.iocsh` puts it beside `iocsh.bash`. Closed by T2 and T3.
3. `examples/iocsh/tests/verify_dev_loader.bash`, a new file of the loader suite. It builds its outside modules itself in the output directory of the suite and writes nothing in the checkout: each source is a `git clone` of `asyn-src` or `StreamDevice-src` of the checkout into the output directory, to which the output of `git diff` of that source directory is applied with `git apply` when it is not empty, and into which each file that `git ls-files --others --exclude-standard` lists in that source directory, a file that a patch added, is copied at its path. The clone then holds the working state of the checkout without the files that Git ignores there, which after `make patch` and `make conf` is the pinned source with the patches of the repository (for `StreamDevice` also without `GNUmakefile`), and none of its build products; the checkout must be the one that built the tree, as it is for the rest of the suite. `configure/RELEASE.local` and `configure/CONFIG_SITE.local` are written in the clone only, from the files that `make conf` wrote in the checkout and that Git ignores: `configure/RELEASE.local` of the clone is `RELEASE.local` of the top of the checkout (`EPICS_BASE`) followed by `configure/RELEASE.local` of the source directory, and `configure/CONFIG_SITE.local` of the clone is `CONFIG_SITE.local` of the top of the checkout (`CHECK_RELEASE = NO` and the linker flags) followed by `configure/CONFIG_SITE.local` of the source directory with its `INSTALL_LOCATION` line set to the directory of the build; a build against the outside `asyn` also sets its `ASYN` line to that build. The builds are `asyn` as it is, `asyn` with one data symbol renamed, `StreamDevice` against the installed `asyn` and against the outside `asyn`, and a small support module of its own, kept under `examples/iocsh/tests/`, as the module that the tree lacks (one device support for `ai`, built with and without `cfg/iocsh.conf`). The outside vendor libraries are a copy of the installed `libuldaq` under another directory and a library of the same soname that defines no symbol. For the build-id case it uses a copy of the installed tree in which one library of an installed dependent is replaced. Its cases are the ones of Completion Criteria. Closed by T3.
4. Fixed lists: `examples/iocsh/tests/run_all.bash`, `verify_docs_and_tools.bash` (the list of tool files) and `verify_install_metadata.bash` (the installed file equals the source). Closed by T2.
5. Documents: a new procedure page `docs/src/procedures/run-ioc-with-outside-modules.md` with its line in `docs/src/SUMMARY.md`; a section in `docs/src/concepts/installed-module-loader.md` that states what the front end does, which modules `iocsh.bash` still checks, and the limits; a row of the tool in the table of `docs/src/reference/tools-and-scripts.md`; the files that `install.iocsh` installs, in `docs/src/concepts/installed-tree.md` (the tree figure and the sentence on `install.iocsh`), `docs/src/reference/make-targets.md` (the row of `install.iocsh`) and `docs/src/concepts/build-pipeline.md` (the line of `install.iocsh`); the list of the suite in `examples/iocsh/tests/README.md` and in `docs/src/procedures/run-loader-verification-suite.md`; and `ChangeLog.md`. Closed by T5.
6. The body of issue #143 is brought to the design of D56 as a separate issue operation under the owner's authority; it is not part of the commits of this plan.

Not in the automated suite, because the test machines hold no second Base, no second vendor build and no `snmp3`: an outside module built against another Base, `measComp` and `opcua` against a vendor library of another build, and `snmp3`. They are the manual run T4.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Static | `shellcheck` on `tools/dev_iocsh.bash` and the new test file; `git diff` of the three loader tools against the commit before the change | local checkout | no finding; the diff is empty |
| T2 | Loader suite | the whole loader suite, the existing files and the new one, through `tools/module-check` | Debian 13 and Rocky Linux 8.10 test machines, each with a tree built from the change | every check passes |
| T3 | New file | `verify_dev_loader.bash` alone, with its log read case by case | both test machines | each start serves its record with the outside library mapped, each refusal ends with status 78 and its message, the tree and the outside directories are unchanged, and no written startup file is left |
| T4 | Scenario set | the 25 scenarios and the three tool checks of the scenario set under Dependencies And Decisions, with the shipped `dev_iocsh.bash`, once per tree: for the released 1.5.0 tree, which does not hold the tool, the file under `tools/` of the checkout with `-e` naming that tree; for the format 2 tree the installed file of that tree | Debian 13 host, against the released 1.5.0 tree and against a tree built and installed from the change in a separate clone by the steps of `docs/src/procedures/build-and-install.md`, with build records of format 2 | 14 starts and 11 refusals per tree, with `snmp3` (`47fdb00`) as the module that the tree lacks; on the 1.5.0 tree each start in which the tool loads an installed module itself prints the line that its build-id is not compared, and on the format 2 tree no start prints it |
| T5 | Lists and documents | the fixed lists of plan step 4, the pages of plan step 5 read against the shipped tool, and the build of the book | local checkout | complete, and the book builds |
| T6 | CI | the pushed change | the six CI systems | pass |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-06T19:22Z | local checkout, Debian 13, ShellCheck 0.10.0 | Pass: `shellcheck` on `tools/dev_iocsh.bash` and on `examples/iocsh/tests/verify_dev_loader.bash` ends with status 0 and no finding, from the top of the checkout and from the directory of the test; `git diff HEAD` of `tools/iocsh.bash`, `tools/iocsh_elf.bash` and `tools/iocsh_metadata.bash` is empty | the two commands of the Method column |
| T2 | 2026-12-06T23:38Z | Debian 13 and Rocky Linux 8.10 test machines, 2 vCPU and 8 GiB each, each with a tree built from commit `a333145` by the build procedure | Pass: `tools/module-check/guest-suite.bash` ends with `run_all rc=0` and 0 FAIL lines on both machines; every script count equals the Expected results table of `examples/iocsh/tests/README.md`, among them `verify_install_metadata.bash` 13 and `verify_dev_loader.bash` 138; one whole run lowered the free space by about 6.8 GB on Debian 13 and 8.7 GB on Rocky Linux 8.10, and took 16 minutes on each | the suite logs of the two machines in `work/m28-guest` of the checkout (untracked); recheck by `guest-suite.bash` on a tree built from `a333145` |
| T3 | 2026-12-07T03:14Z | Debian 13 and Rocky Linux 8.10 test machines, the trees of T2 built from commit `a333145` | Pass: `guest-suite.bash` with `verify_dev_loader` alone ends with `run_all rc=0`, 0 FAIL lines and `SUMMARY ok=138 fail=0` on both machines. The log was read case by case: the 5 starts reach `iocInit` and read their PV with the outside libraries in the memory map, and the installed asyn (case 1) and the installed vendor library (case 5) are absent from it; the 10 refusals (cases 6 to 15) and the build-id refusal (case 16) end with status 78 in both modes with their message, and the usage errors end with 64; every case leaves the tree and the outside directories unchanged and no written startup file behind; no IOC is left. The case lines of the two machines are identical except for build-id and digest values | the logs `m28-t3b-<os>.log` and `m28-t3-cases-<os>.log` in `work/m28-guest` of the checkout (untracked); recheck by `guest-suite.bash` with `verify_dev_loader` on a tree built from `a333145` |
| T4 | 2026-12-07T07:27Z | Debian 13 host with EPICS Base 7.0.10 in both trees: the released 1.5.0 tree (76 build records of format 1, no vendor records) and a tree built from commit `6642600` in a separate clone by steps 1 to 11 of `docs/src/procedures/build-and-install.md` (every step ends with status 0; 74 build records of format 2 and the vendor records of `uldaq` and `open62541`); when one tree is under test, the other is the second installed tree, and the builds against another Base or another vendor library use its Base and its `vendor` directory | Pass: on each tree the 14 starts and the 11 refusals of the scenario set end as the table states, together with the `dbDumpDevice` start after n2 (it lists the device support of `snmp3`) and the three tool checks (status 78 each), 29 checks per tree with no failure. Each start reaches `iocRun: All initialization complete`, `caget` reads 7 and every outside library is in the memory map of the IOC, and no IOC is left; each refusal ends with status 78 and its message, among them the build against the Base of the other tree ("but the selected Base has"). On the released tree the 7 starts in which the tool loads an installed module itself (s1, s3, s5, v2b, v7, o1, n3) print the line that its build-id is not compared, for exactly the modules that the show mode of the tool names, and no other start prints it; on the format 2 tree no start prints it, although the show mode names the same modules. The first runs of the driver showed three defects of the driver and not of the tool (an expected message text, a missing configure file of `opcua`, a reused install directory of `snmp3`); the result is that of the runs with the corrected driver | the logs `run-a-final.log` and `run-b-final.log`, the earlier logs and the driver `t4.bash` in `work/m28-t4` of the checkout (untracked); recheck by running the scenario set again on the two trees |
| T5 | 2026-12-07T08:27Z | local checkout at `de32371`, and the format 2 tree of T4 on the Debian 13 host | Pass: the fixed lists of plan step 4 are closed by T2 (`run_all.bash` runs every script, and `verify_docs_and_tools.bash` 6 and `verify_install_metadata.bash` 13 pass on both test machines). The commands that the procedure page shows ran as shown with the installed `dev_iocsh.bash` of that tree: the `-n` output equals the listing of the page without its `dbLoadDatabase` lines, the start ends with `exit`, `record` and `generate` write `cfg/build-record` and `cfg/iocsh.conf`, `-V` loads the vendor library first, `-k` keeps the written startup and without `-k` nothing is left under `TMPDIR`, and `pgrep` and `grep` of the memory map print what the page states. The concept page holds as written for the refusals, the build-id line, the `LD_LIBRARY_PATH` limit and `pvxs` as a module that cannot come from outside; `-o base=` is refused with the message that the module is not used, not with the message of `pvxs`. `install.iocsh` installed the file with mode 0755. `mdbook build docs` with mdbook 0.4.48 ends with status 0 and no warning and lists the new page in its table of contents, and the book build of the CI (Deploy Docs) of `a333145` succeeded. `ChangeLog.md` holds the entry under the heading `### Unreleased` | the output of the page commands in `work/m28-t5/page-run.log` and the built book in `work/m28-t5/book` of the checkout (untracked); recheck by the same commands on a tree that holds the installed tool |
| T6 | 2026-12-07T08:27Z | the CI of the six systems on GitHub | Pass: the push of `a333145`, which holds the change, ran Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04, Deploy Docs and Linter Run, each with the conclusion success; the commits after it change only the register, the README of the suite and `ChangeLog.md`, and `6642600` ran Linter Run with the conclusion success | the runs 47709096620 (Debian 12), 47709096553 (Debian 13), 47709096564 (Rocky 8), 47709096555 (Rocky 10), 47709096622 (Ubuntu 24.04), 47709096655 (Ubuntu 26.04), 47709096643 (Deploy Docs), 47709096583 (Linter Run) and 47766858100 (Linter Run of `6642600`) of the repository; recheck by `gh run view <id>` |

##### Closure Evidence

The deliverable is commit `0a41161` (`tools/dev_iocsh.bash`, the install rule, `verify_dev_loader.bash` with `devloaderDemo`, the fixed lists and the documents), with the records of the checks in the commits `a333145`, `6642600`, `de32371` and `20f1019`. Landing: on 2026-12-07T08:48Z, after `git fetch`, `HEAD` and `origin/master` were both `20f1019`, and the paths that the plan changes did not differ from `origin/master`; recheck with `git fetch` and `git diff origin/master -- tools/dev_iocsh.bash configure/RULES_INSTALL examples/iocsh/tests docs/src ChangeLog.md`.

Every Completion Criterion has its result in Verification Results: the first by T1, by T2 and by `cmp` of the three loader tools against the files of `e67b48c` on 2026-12-07, the second and the third by T3, the fourth by T4 and the fifth by T5; T6 holds the CI of the six systems. No check is waived.

Issue #143: its body was brought to the design of D56 as plan step 6 states, with its acceptance criteria checked, a closing comment was posted, and the issue was closed with the reason completed on 2026-12-07T08:43Z, observed `CLOSED` on 2026-12-07T08:48Z. The status comment of 2026-11-24, which this state contradicted, was deleted at the owner's direction.

#### M29 - Check the ULDAQ timeout patch on a real TC32

Origin: 441e2e0 / M29
Identity History: none
GitHub Issue: #142 (https://github.com/jeonghanlee/EPICS-env/issues/142), shared with M10; the issue carries the real-device criterion of this row and is closed when this row is complete (D47)
Status: Complete

##### Summary

The timeout patch of ULDAQ (`1.2.2-net-timeout.p0.patch`, carried by M10) is verified against the simulator of `uldaq-env` and by a read-only check of `LAB-measComp` on the lab unit (G5), not on a failed command of a real TC32. This row holds that check, taken out of M10 by D47: a failed command of the TC32 ends after the command timeout with error 7 and without a second wait for the connection timeout. The session is the one of D46, the same as the hardware check M11 / T8, on the pair of measComp `1612c38` and the library of the tag that M10 pins. The only known unit is on the lab network; the permission and the time belong to the owner of `tcmd` (G5).

##### Scope

One session on a real network TC32 without EXP-32, with the library that is installed in the lab tree of the unit: `LAB-measComp` built it from `uldaq-env` `5bf26d9` (G5), the commit on which the tag `1.2.2-2` is. The session needs the commit in its build record under `vendor/cfg/uldaq` to equal the commit of the tag that M10 pins (D46). The items of M11 / T8 and a failed command are run, with the times of the attempts and the identity of the library from that build record (tag, source commit, patch). The results are recorded here and in M11 / T8.

Out of scope: the E-TC device check, the alarm configuration write (`uldaq-env#4`), a unit with EXP-32, and the checks on the test machines (M10).

##### Completion Criteria

- A failed command of the TC32 with the patched library ends after the command timeout with error 7, and the times of the attempts are recorded with the identity of the library (tag, source commit, patch) and the local times of the session, without host names or addresses.
- The commit in the build record of the library in the lab tree equals the commit of the tag that M10 pins.
- The items of M11 / T8 are recorded in the same session.
- The checklist of G5 is revised for the patched library before the session: its retry-pattern step compares with the older library.

##### Dependencies And Decisions

D2, D3, D39, D46 and D47 apply. M10 is complete and pins the tag `1.2.2-2` (commit `5bf26d9`), whose commit the library of the lab tree is compared with; the row waited for G5 (the permission and the time of the owner of `tcmd`) and was to resume as Not started; G5 is complete since 2026-12-04, T1 ran in its session, and the row is Complete (D55). When the commit of the lab tree differs from the commit of the pinned tag, `LAB-measComp` builds the library again from the pinned tag before the session. If the session is done on a build of an untagged commit, D46 applies: the result holds when the tag is later put on the same commit and is repeated when it is put on another. The cycle runs on the tree of the Base pin `tags/R7.0.10` and does not wait for M7 or M8 (D39).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-04, the owner in chat, for the session described by `work/checklist-t8-tc32.md`, revision 2
Implementation Authorization: 2026-12-04, the owner in chat, for that session
Superseded Plan Artifacts: none

1. Revise `work/checklist-t8-tc32.md` (untracked) for the patched library and send it to `LAB-tcmd` again.
2. After M10, read the build record under `vendor/cfg/uldaq` of the lab tree and compare its commit with the commit of the tag that M10 pins; when they differ, `LAB-measComp` builds the library again from the pinned tag.
3. When the owner of `tcmd` gives the permission and the time (G5), run the session with the owner of EPICS-env and `LAB-measComp`; read the IOC log from the start.
4. Record the results in T1 and in M11 / T8, and close #142 with the body in step with the result.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Pair, real device | one session of G5 on a real TC32 without EXP-32: the items of M11 / T8, and a failed command; the IOC log read from start | a real TC32 | the library commit of the lab tree equals the commit of the pinned tag, the expected results of M11 / T8, a failed command ends after the command timeout with error 7, and the times of the attempts are recorded with the identity of the library |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-04, about 12:10 to 16:04 local time; the failed command 13:18:58 to 13:19:05 | the session and the unit of M11 / T8; the library of `uldaq-env` `5bf26d9` in the lab tree | Pass with limits. The build record of the library in the lab tree (file dated 2026-11-26) names `version=1.2.2`, `source=5bf26d9a87095b2beb8ac6d981fe9db24dcf2a13`, `patch=1.2.2-net-timeout.p0.patch` and `tag=untagged`, so its commit equals the commit of the tag `1.2.2-2` that M10 pins (D46: the result holds because that tag is on this commit). The sha256 of the loaded `libuldaq.so.1.2.2` was the same at the start and at the end of the session and equals the artifact digest of that build record, `606354481400d6252c0037387ddb4eca140795d6cbf324dac578040008b6121e`. In the packet capture of the power cycle at 13:19 the last request was sent at 13:18:58.798 without a reply, the host closed the connection with a TCP reset at 13:19:01.880 and the log line `err=7` is at the same time, about 3.08 s; the first connection attempt after it ended with `err=98` at 13:19:04.948, about 3.06 s after its first packet. A failed command therefore ends after the command timeout (3000 ms) with error 7 and without a second wait for the connection timeout. Error 7 appeared once at the onset of each power-off and of the cable pull of the read-only part, and error 98 for the connection attempts afterwards; all 284 attempts of the 2 h 27 min outage are error 98, and its onset line is not recorded. The retry pattern after a loss is three attempts 5.1 s apart, then 30.2 to 32.3 s apart, the same as in the `tcmd` runs with the older library, so there is no difference to report for it; after the start with the unit off the gaps were five attempts 4.1 to 5.1 s apart and then about 41 s apart, and the `tcmd` record holds no result of the older library to compare them with. Limits: one failed command is measured against its packets (the capture holds one failed poll, and the later attempts of the log were not matched to packets); the read-only part has no capture and so no duration | `tcmd` commit `543f4cd`, `docs/tcmd_real_device_verification.md`, section "Results of 2026-12-04 on measComp 1612c38 and ULDAQ 5bf26d9"; the reports of `LAB-tcmd` of 2026-12-04, which read the packet capture and the build record of the lab tree |

##### Closure Evidence

The pin of the tag `1.2.2-2` is commit `90eb845` of M10, which is on `origin/master` (a fetch at 2026-12-04, `git merge-base --is-ancestor 90eb845 origin/master`). T1 is the session of 2026-12-04 in the row above, with `work/checklist-t8-tc32.md` revision 2 sent to `LAB-tcmd` before it (the fourth completion criterion). The limits of T1 are carried by M35 (D55). The issue #142 was closed as completed at 2026-12-05T03:17Z under the issue authority, not by this row; its body was brought to this result first.

#### M30 - Move the reconnection test and the vendor library update into tools/module-check

Origin: 441e2e0 / M30
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The checks of M10 ran two procedures that are not in the repository. The reconnection test of the measComp fork ran through `m11/t4.bash`, which exists only on the two test machines and has the pin `1612c38254e3584ac32279665df6962379601c1b`, the root `/home/vmadmin/m11` and the tree (the first match of `sandbox/epics/1.5.0/*/7.0.10`) written in the file. The install of a vendor library into the tree of a sandbox was done by hand, as steps 1 and 3 of the build and installation page, and it leaves the modules that include the header of the library out of date: after the install of `uldaq-env` at its new pin the next `make install` recompiled four sources of measComp and relinked `libmeasComp.so`, whose hash then differed from its build record, and the first run of the loader suite failed with 12 checks on each machine (M10 / T1); `make build.measComp` after the install removed the failures. This row puts both procedures into `tools/module-check/`, next to `guest-update.bash` and `guest-suite.bash`, as scripts that read their values from the checkout and run on a machine through `guest-run.bash`.

##### Scope

- `tools/module-check/guest-meascomp-reconnect.bash`, from `t4.bash`: the pin of measComp comes from `SRC_TAG_MEASCOMP` and the clone URL from `SRC_BASE_MEASCOMP` and `SRC_NAME_MEASCOMP` of `configure/RELEASE` of the checkout, the tree from `make print-INSTALL_LOCATION_EPICS`, and the checkout and the run root are arguments. It builds the reconnect IOC of the fork against the Base, asyn and ULDAQ of that tree, runs each case in a user and network namespace with up to three attempts, runs the exit loop, keeps the logs and the JSON results of the run in the run directory, and moves an earlier run directory into `trash` through `tools/test-trash.bash`.
- `tools/module-check/guest-vendor-update.bash <wrapper> [conf_target] [checkout]`, from `work/m10-vm-install.bash`: `<wrapper>` is `uldaq-env`; `conf_target` is the configuration target of the wrapper, `conf` by default and `conf.rocky8` on Rocky Linux 8, as for `guest-baseline.bash`; `checkout` is the EPICS-env checkout, `${HOME}/sandbox/EPICS-env` by default, and the wrapper checkout is the directory `uldaq-env` beside it. The script moves the old wrapper checkout into the directory `trash` beside it, takes the checkout at the pin with `tools/vendor-checkout.bash`, installs the library into the `vendor` directory of the tree with `conf_target` as step 3 of the build and installation page, and then runs `make build.measComp`, which rebuilds the module, writes its build record and generates its loader metadata. It prints the vendor record keys `tag`, `source` and `patch` and ends with `BUILD-END rc=<n>`, as `guest-baseline.bash` does.
- Two rows in `docs/src/reference/tools-and-scripts.md`, in the table of the other `module-check` scripts, and the item of the same file that says where the `module-check` scripts run (it now counts five scripts that run on a test machine and three on the local host), which then counts seven and three and names the two new scripts among those that run on a test machine.

Out of scope: `t5.bash` and `t5m.bash` (the negative controls of the fork README, which belong with the fork), `suite-run.bash` and `baseline-build.bash` (`guest-suite.bash` and `guest-baseline.bash` replace them), the vendor update of `open62541-env` (its consumer module `opcua` is configured with care by `RULES_MODS_BUILD`, and no measurement shows that its update leaves the module out of date), a call of the new scripts from `cycle.bash`, and a helper that reads the logs of the CI jobs.

##### Completion Criteria

- Both scripts are in `tools/module-check/` with a header that names the usage, the arguments, the environment and the exit status, like the other scripts of the directory, and `bash -n` and ShellCheck print nothing for them.
- `guest-meascomp-reconnect.bash` run on both test machines at the pin of `configure/RELEASE` gives the results of M10 / T2 for the reconnection test: the cases pass and the exit loop reports every run passed, and no value of a machine is written in the file.
- `guest-vendor-update.bash` run on both test machines leaves `vendor/cfg/uldaq/build-record` with the tag, the source commit and the patch of the pin, and `guest-suite.bash` with the site checkout `~/sandbox/alsu-site-modules` as its third argument passes (349 checks, as in M10 / T1) with no rebuild step outside the script.
- On a tree whose measComp was built against the library of the previous pin (`1.2.2-1`), a scratch copy of `guest-vendor-update.bash` without its `make build.measComp` step, run at the new pin, makes `verify_install_metadata` fail as in the first run of M10 / T1, and the script restores the tree.
- The tools reference lists both scripts, and its item on where the `module-check` scripts run counts them.

##### Dependencies And Decisions

D2 and D3 apply. M10 is complete and supplies the measurements for both scripts (M10 / T1 and T2). The row does not depend on G5, M11 or M29. The owner of EPICS-env accepted three points with the plan on 2026-11-27, each as this plan recommends: (1) the vendor update covers `uldaq-env` only, because the effect on `open62541-env` and `opcua` is not measured (recommended); (2) the table of cases of `guest-meascomp-reconnect.bash` stays in the script as one table that names the README of the fork at the pin, since `test_reconnect.pl` fails on a case it does not know (recommended), and is not read from the fork; (3) `cycle.bash` does not call the new scripts in this row (recommended).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-11-27, the revision of step 5, of T4 and of the completion criterion on the scratch copy accepted by the owner in chat after the fourth second-person pass on the plan, which read the revision (the first three passes read the plan before it), with the other choices of the earlier acceptance unchanged
Implementation Authorization: 2026-11-27, the owner, for the plan as accepted above, including the deletion of earlier suite logs in `trash` of the sandbox when the free space of a machine is below the limit of `guest-suite.bash`
Superseded Plan Artifacts: Step 5 and T4 with the completion criterion on the scratch copy of the plan accepted and authorized on 2026-11-27 (commit `766e6fa`); the first run of that T4 did not fail `verify_install_metadata` (Verification Results, T4)

1. Read the sources again: `t4.bash` (the two copies are identical), `work/m10-vm-install.bash`, and `tools/module-check/guest-update.bash`, `guest-suite.bash` and `guest-baseline.bash` for the header form, the `set` options, the use of `tools/test-trash.bash` and the exit statuses.
2. Write `tools/module-check/guest-meascomp-reconnect.bash` as in the scope. Arguments `[checkout] [root]`, with the defaults `${HOME}/sandbox/EPICS-env` and `${HOME}/sandbox/reconnect`. The table of cases (the default case, `digital-word`, `digital-control`, `digital-policy`, `digital-bits`, the five `enum-` cases, the four `bounds-` cases, the four `mac-` cases, the eight `endpoint-` cases, `silent-device`, `read-error`, `temperature-array`, `temperature-diagnostics`, 30 in all, each with its time limit and template) is one table at the top. `SRC_TAG_MEASCOMP` holds an abbreviated commit; the script checks out the commit it names and prints the full hash. The exit status is 0 only when every case passed within three attempts and the exit loop reported every run passed.
3. Write `tools/module-check/guest-vendor-update.bash <wrapper> [conf_target] [checkout]` as in the scope, with the defaults named there. A wrapper other than `uldaq-env` ends with a usage error.
4. Add the two rows to `docs/src/reference/tools-and-scripts.md` and change its item on where the `module-check` scripts run so that it counts seven scripts on a test machine and three on the local host.
5. On both test machines, lay the two scripts over the sandbox checkout and run them through `guest-run.bash` (T2 and T3), then the check that can fail (T4) on the Debian machine. When the free space of a machine is below the limit of `guest-suite.bash`, the earlier suite logs in `trash` of the sandbox are deleted first, as the owner allowed in chat on 2026-11-27.
6. Record the results in this detail. Commit and push only under the separate commit and push authority.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Syntax | `bash -n` and ShellCheck on both scripts | local | no output, status 0 |
| T2 | Reconnection test | `guest-meascomp-reconnect.bash` through `guest-run.bash` on each machine, with the sandbox checkout and its tree | Debian 13 and Rocky Linux 8.10 test machines | every case passes within three attempts, the exit loop reports 150 runs and 150 passed, the commit in the output begins with `SRC_TAG_MEASCOMP` of the checkout, and the run directory under the run root (not the log directory of `guest-run.bash`) holds the JSON results |
| T3 | Vendor library update | `guest-vendor-update.bash uldaq-env <conf_target>` through `guest-run.bash` (`conf` on Debian, `conf.rocky8` on Rocky Linux), then `guest-suite.bash` with the site checkout `~/sandbox/alsu-site-modules` as its third argument | Debian 13 and Rocky Linux 8.10 test machines | `BUILD-END rc=0`, the record shows `tag=1.2.2-2`, a source that begins with `5bf26d9` and `patch=1.2.2-net-timeout.p0.patch`, and the suite gives 349 ok and 0 fail |
| T4 | Check can fail | (1) the sandbox checkout at `e07ab5d`, the commit before the pin (`VENDOR_ULDAQ_TAG` is `1.2.2-1`), and the real script with `conf`, which installs the library of `1.2.2-1` and builds measComp against it; (2) the checkout back at `3a646d9`, its commit before this step; (3) the same script copied, with the line `make build.measComp` removed, to the file `scratch-no-rebuild.bash` in `tools/module-check/` of the sandbox checkout (the scripts of that directory source `../test-trash.bash` relative to their own place), run with `conf`, which installs the library of `1.2.2-2` over it; (4) `guest-suite.bash` with the site checkout `~/sandbox/alsu-site-modules` as its third argument and the script `verify_install_metadata`; (5) the real script again with `conf`; (6) `guest-suite.bash` with the site checkout for every script | Debian 13 test machine | step 4 fails in `verify_install_metadata` with `Installed artifact differs from the build record`; after step 5 the suite of step 6 gives 349 ok and 0 fail; the scratch file is moved into `trash` afterwards |
| T5 | Document | the two rows of the tools reference and its item on where the `module-check` scripts run; `examples/iocsh/tests/verify_docs_and_tools.bash` | local | the rows name the scripts as the files are named, the item counts seven scripts on a test machine and three on the local host, and the script passes |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-11-28T06:34Z (`bash -n` and `shellcheck` on the files after the changes of the second-person review; the first run 2026-11-28T06:19Z gave the same result) | local | Pass: `bash -n` and plain `shellcheck` on both scripts print nothing, status 0; no value of a machine is written in the code | `bash -n tools/module-check/guest-meascomp-reconnect.bash tools/module-check/guest-vendor-update.bash`; `shellcheck` on the same two files; `grep -n -i -E 'vmadmin\|debian\|rocky\|/home/'` on the two files, without the comment lines, prints nothing (no value of a machine is written in the code; the only address literals are the fixture addresses 192.0.2.1 to 192.0.2.3 of the namespace) |
| T2 | finished 2026-11-27T23:10Z | Debian 13 and Rocky Linux 8.10 test machines, sandbox at `3a646d9` with the two scripts laid over it, trees `debian-13/7.0.10` and `rocky-8.10/7.0.10`, asyn 4.46.0 | Pass on both machines: the commit is `1612c38254e3584ac32279665df6962379601c1b`, which begins with `SRC_TAG_MEASCOMP` `1612c38`, the build status is 0, `cases: 0 of 30 failed`, the exit loop reports `case endpoint-same-ip: 150 runs, 150 passed, 0 failed`, and the last line is `RECONNECT-END rc=0`; the run directory `~/sandbox/reconnect/run` of each machine holds 30 files `<case>.attempt1.out` and 30 files `<case>.attempt1.log.json` (95 files in all), observed 2026-11-28T06:21Z; the file of `guest-meascomp-reconnect.bash` changed after these runs in one message of an error path and in comments (a finding of the second-person review of 2026-11-27), and no run reaches that message | `work/m30/m30-review-run-debian13.log`, `work/m30/m30-review-run-rocky8.log` for the run directory, and `work/m30/m30-reconnect-debian13.log` and `work/m30/m30-reconnect-rocky8.log` (the run directory is `~/sandbox/reconnect/run` on each machine; the time is the modification time of the log) |
| T3 | Debian 13 2026-11-27T23:11:01Z to 23:28:13Z; Rocky Linux 8.10 2026-11-27T23:10:41Z to 23:26:37Z | Debian 13 and Rocky Linux 8.10 test machines, sandbox at `3a646d9`, site checkout `~/sandbox/alsu-site-modules` as the third argument of `guest-suite.bash` | Pass on both machines (`conf` on Debian and `conf.rocky8` on Rocky Linux, as the commands of the runs give): `guest-vendor-update.bash uldaq-env` ends with `BUILD-END rc=0` and the record shows `tag=1.2.2-2`, `source=5bf26d9a87095b2beb8ac6d981fe9db24dcf2a13` and `patch=1.2.2-net-timeout.p0.patch`; the suite that follows gives `run_all rc=0`, 0 FAIL lines, and the `SUMMARY` lines add up to 349 ok and 0 fail | `work/m30/m30-vendor-update-debian13.log`, `work/m30/m30-vendor-update-rocky8.log`, `work/m30/m30-suite-debian13.log`, `work/m30/m30-suite-rocky8.log` |
| T4 | 2026-11-28T03:26:50Z to 03:52:54Z (revised method) | Debian 13 test machine, sandbox checkout moved to `e07ab5d` and back to `3a646d9` | Pass: step 1 installed `tag=1.2.2-1` (`BUILD-END rc=0`); step 3, the copy without `make build.measComp`, installed `tag=1.2.2-2`; step 4, `guest-suite.bash` with the site checkout and the script `verify_install_metadata` (03:31:07Z to 03:33:16Z), gave `ok=9 fail=3` with `Installed artifact differs from the build record` for `libmeasComp.so` and the failed checks `repeated make install succeeded`, `content is unchanged after the repeated installation` and `content is unchanged after the repeated base installation`; step 5, the real script, restored `tag=1.2.2-2` (`BUILD-END rc=0`, 03:36:31Z); step 6, the whole suite with the site checkout (finished 03:52:46Z), gave `run_all rc=0`, 0 FAIL lines and 349 ok, 0 fail; the scratch file is in `~/sandbox/trash` and `git status` of the sandbox shows only the two new scripts. The first method of the superseded T4 (2026-11-27T23:30Z to 23:35Z) installed the library of `1.2.2-2` over the same library and `verify_install_metadata` gave `ok=12 fail=0`, so that method did not fail | `work/m30/t4r-1-prev-pin-debian13.log`, `t4r-3-scratch-debian13.log`, `t4r-4-suite-fail-debian13.log`, `t4r-4-fail-detail-debian13.log`, `t4r-5-real-debian13.log`, `t4r-6-suite-pass-debian13.log`, `t4r-7-cleanup-debian13.log`; the first method: `work/m30/m30-t4-*-debian13.log`; before step 1 the earlier suite logs of `~/sandbox/trash/20261127T233042Z.SCIRTd` (6.3 G) were deleted, as the plan allows (`t4r-clean-debian13.log`) |
| T5 | 2026-11-28T06:19Z for the rows; the script ran inside the suites (T3, T4 step 6) | local for the rows; Debian 13 and Rocky Linux 8.10 test machines for `verify_docs_and_tools.bash` | Pass: the two rows are in `docs/src/reference/tools-and-scripts.md` (lines 55 and 60) under the names of the files, the item on where the `module-check` scripts run counts seven scripts on a test machine, names both new scripts, and names `guest-run.bash`, `cycle.bash` and `plan-facts.pl` as the three that run on the local host, and `verify_docs_and_tools` gave `ok=6 fail=0` in each of the three suite runs; the script needs an installed tree, so it was not run on the local host | `grep -n -E 'guest-meascomp-reconnect\|guest-vendor-update\|Seven scripts' docs/src/reference/tools-and-scripts.md`; `work/m30/m30-suite-debian13.log`, `work/m30/m30-suite-rocky8.log`, `work/m30/t4r-6-suite-pass-debian13.log` |

##### Closure Evidence

The two scripts and the changed places of the tools reference are commit `d4a6c4b` ("Add module-check scripts for the reconnection test and vendor update"); the plan revision and the results T1 to T5 are commit `ad6fe8e`. Both were pushed on 2026-11-27, and a fetch at 2026-11-28T06:56Z showed `origin/master` at `ad6fe8e`, with no difference between it and the local branch for the four committed paths (`git diff HEAD origin/master` on them printed nothing). The six OS workflows are not part of the plan of this row and were not observed.

#### M31 - Carry a patch for the use after free of the opcua module at session disconnect

Origin: 441e2e0 / M31
Identity History: none
GitHub Issue: #147 (https://github.com/jeonghanlee/EPICS-env/issues/147)
Status: Complete

##### Summary

With the `opcua` module at the commit `fe20f08` (D51), M27 / T2 ended 3 of 30 runs of the opcua fixture test on Rocky Linux 8.10 with a segmentation fault of the IOC at exit. The cause is a use after free in `SessionOpen62541::disconnect()` (`devOpcuaSup/open62541/SessionOpen62541.cpp`): it calls `clearCustomTypeDictionaries()`, which frees the member arrays of the custom type descriptions, and then `deleteAllSubscriptions()`, which still receives. A data notification for an item whose cached value has a custom structure type then makes `UA_Variant_clear` in `DataElementOpen62541Node::setIncomingData` (`DataElementOpen62541Node.cpp:221`) read the freed type description in `clearStructure` (`ua_types.c`). The call `deleteAllSubscriptions()` in `disconnect()` came with the upstream commit `4b7954f`, which lies in the range that D51 took, so this is not the fault of D38. The upstream `master` had no commit after `fe20f08` when it was read on 2026-12-02.

Observed before this row was created (trial builds on the two test machines, which were put back to the source of `fe20f08` on 2026-12-03T01:58Z):

- The core dump of run 16 of M27 / T2 shows the freed type `udtData` with 11 members and an overwritten first member.
- With the change of this row applied by hand, 30 runs on Rocky Linux 8.10 (runs 41 to 70) and 30 runs on Debian 13 (runs 41 to 70) ended with the last `ioc sim exit status` 0 and without a core dump.
- With a counter of the data notifications that arrive while `disconnect()` deletes the subscriptions, 15 runs on Debian 13 without the change counted none.
- Under Valgrind 3.22.0 on Rocky Linux 8.10, without the change, 100 runs (322 to 421, 2026-12-02T20:29Z to 2026-12-03T01:48Z) all ended with status 0; 12 runs had a notification in that window, 11 of them only for items of built-in types and without a Valgrind error, and run 388 had one for `"DataStatic"."myUdt"`, where Valgrind reports invalid reads at `ua_types.c:1209` and `ua_types.c:1210` inside blocks that `clearCustomTypeDictionaries()` freed and `parseCustomDataTypes` allocated, with `disconnect()`, `deleteAllSubscriptions()` and `processPublishResponseAsync` on the stack. No other Valgrind error names a frame of `opcua` or open62541.

The evidence is in `work/opcua-t2/` (local, not tracked): `opcua-disconnect-type-order.p0.patch` (sha256 `04233e5a97a512b87b74ad8553f5247875584f16d796aab12264209abac83392`), `summary-debian13.txt`, `summary-rocky8.txt`, `t2-16-why-rocky8.log`, `trace-read-debian13.log`, `trace-read-rocky8.log`, `vg-read-322-421-rocky8.log`, `vg-report-388-rocky8.log`, `valgrind-report.md`, `restore-rocky8.log` and `restore-debian13.log`.

##### Scope

- `patch/opcua-disconnect-type-order.p0.patch`: one p0 patch of `devOpcuaSup/open62541/SessionOpen62541.cpp` that moves `clearCustomTypeDictionaries()` in `disconnect()` after `deleteAllSubscriptions()` and `UA_Client_disconnect(client)`, before `UA_Client_delete(client)`.
- Rules of its own in `configure/RULES_PATCH` (`patch.opcua.disconnect-type-order.make`, `.apply` and `.revert`) and their entries in the `patch` and `patch.revert` lists of `configure/RULES_SRC`, placed as `docs/src/procedures/add-module-site-patch.md` says: the block at the end of `configure/RULES_PATCH`, the apply entry at the end of the `patch` list and the revert entry first in the `patch.revert` list.
- Its section in `patch/README.md`, its places in `docs/src/concepts/upstream-patch-carry.md` (the apply order, the table of the module site patches and the paragraph that names them) and its name in the `patch.<name>.apply` row of `docs/src/reference/make-targets.md`. `docs/src/reference/module-pins.md` names no patch and does not change.

Out of scope: the other callers of `clearCustomTypeDictionaries()` (when the connection becomes inactive, when the session state returns to created, and at the start of `readCustomTypeDictionaries()`), where the cached values keep their type pointers too and which this patch does not change and which M33 covers with a patch of its own; the report to `epics-modules/opcua`, which D53 decides and which follows further tests of its own; the limitation paragraph of `examples/iocsh/opcua-IOC-demo/README.md`, which M27 / T3 removes; a change of the vendor library open62541; and a tracked tool for the repeated runs.

##### Completion Criteria

- The patch applies to the pinned source of `opcua` with `--fuzz=0`, the revert restores the source, a second apply after the revert succeeds (T1), and the module builds on both test machines (T2).
- 30 consecutive runs of the opcua fixture test on each test machine end with the last `ioc sim exit status` 0 and leave no core file and no core dump (T3). The whole loader suite on the tree that holds the patch is run by M27 / T3, not by this row.
- `patch/README.md` and the two document pages name the patch, and `patch/README.md` records its case, its origin and the pin.

##### Dependencies And Decisions

D51 and D52 apply. D51 pins the commit `fe20f08`, to which the patch is made. D52 creates this row and places the patch here, not in M27. The row has no M or G dependency. It was In progress from 2026-12-02, when the owner authorized the plan and its steps 1 to 3 were carried out, and is Complete since 2026-12-03, when its issue was observed closed. M27 depends on this row: M27 / T2 is run again on the tree that holds the patch. D38 concerns the fault of `v0.11.2`; D53 (2026-12-02) decides that this fault is reported to the upstream project, outside this row.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-02, the owner in chat, first for the plan before the revision and then for the revision of steps 2 and 3 and of T4 that is described under Superseded Plan Artifacts, together with the changes that the second-person passes on the change before its commit asked for: the second apply in T1, the patch round trip and the four suite scripts in the expected result of T2, the removal of the report clause from D52, and the completion criterion on the 30 runs, which leaves the whole loader suite to M27 / T3
Implementation Authorization: 2026-12-02, the owner in chat, for the plan as accepted above; steps 1 to 3 were carried out in the revised form
Superseded Plan Artifacts: Steps 2 and 3 and T4 of the plan accepted and authorized on 2026-12-02, which named the rules `patch.opcua.disconnect.*`, placed the apply entry after `patch.opcua.apply` and the revert entry before `patch.opcua.revert`, and named `docs/src/reference/module-pins.md` as a page to change. `docs/src/procedures/add-module-site-patch.md`, which that plan had not read, names the target prefix after the slug of the file, places the block and the entries at the ends, and names `docs/src/reference/make-targets.md`; the module pins page names no patch

1. Read the sources again: the `patch` skill procedure, `docs/src/procedures/add-module-site-patch.md` and `patch/README.md`, the rules `patch.opcua.*` of `configure/RULES_PATCH`, the lists of `configure/RULES_SRC`, the two document pages, and the source of `disconnect()` at `fe20f08`. Verify the patch file per hunk with `patch --dry-run --fuzz=0` against a clean clone at `fe20f08`, with `opcua-CONFIG_OPCUA` applied first and applied second, because both orders must hold (the two patches touch different files) (T1).
2. Add `patch/opcua-disconnect-type-order.p0.patch` and, at the end of `configure/RULES_PATCH`, the rules `patch.opcua.disconnect-type-order.make`, `.apply` and `.revert` in the form of step 5 of `docs/src/procedures/add-module-site-patch.md`, with a comment that names the fault and the upstream commit `4b7954f`. Add the apply target at the end of the `patch` list of `configure/RULES_SRC` and the revert target first in the `patch.revert` list (step 6 of that procedure).
3. Add the section of the patch to `patch/README.md` (step 9 of that procedure) and bring `docs/src/concepts/upstream-patch-carry.md` and `docs/src/reference/make-targets.md` to the new state (step 10). The `Tested` row of the section is completed with the dates of T2 and T3 in step 7.
4. Commit and push under the separate commit and push authority, because the cycle checks out the candidate from origin.
5. Run the module cycle with `tools/module-check/cycle.bash` on both test machines (T2).
6. Run the repeated runs of the opcua fixture test on both test machines (T3).
7. Record the results in this detail and project them to #147. Commit and push only under the separate commit and push authority.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Patch | `patch --dry-run --fuzz=0 -p0` of the patch file against a clean clone of `opcua` at `fe20f08`, once before and once after `opcua-CONFIG_OPCUA`; then apply, and read `disconnect()`; then revert with `tools/revert_patch.bash`, apply a second time, and revert both patches | local | both dry runs succeed without fuzz and offset; in the applied source `clearCustomTypeDictionaries()` stands after `UA_Client_disconnect(client)` and before `UA_Client_delete(client)`, and nowhere else in `disconnect()`; the revert leaves only the change of `opcua-CONFIG_OPCUA`, the second apply ends with status 0 and gives the diff of the patch file again, and at the end the clone is clean, with no `.orig` or `.rej` file |
| T2 | Module cycle | `tools/module-check/cycle.bash opcua OPCUA <candidate> <site checkout>` | Debian 13 and Rocky Linux 8.10 test machines | every row passes with `rc=0`, including the patch round trip, which `cycle.bash` runs on the first machine only as `make init`, `make patch` and `make patch.revert` with both patches of `opcua` in the lists, the four suite scripts that `cycle.bash` runs for `opcua` (`verify_install_metadata`, `verify_dependency_graph`, `verify_minimal_example` and `verify_fixture_opcua`), `make check.deps` and `make check.env` |
| T3 | Repeated fixture runs | 30 consecutive runs of `verify_fixture_opcua` on the installed tree of T2 in the form of M27 / T2 (a log directory per run, `ulimit -c unlimited`, the last `ioc sim exit status` line of each run, the core search on Debian 13 and `coredumpctl list` on Rocky Linux 8.10, the removal of each `fixture_opcua-<time>` directory only with the owner's approval of the named paths). That this check fails on the fault is the result of M27 / T2: the same runs on the tree without the patch ended 3 of 30 with status 139 on Rocky Linux 8.10 | Debian 13 and Rocky Linux 8.10 test machines | the last `ioc sim exit status` line of every run is 0, no run prints `FAIL`, and no core file of the runs is found on Debian 13 and no core dump of the runs is listed on Rocky Linux 8.10 |
| T4 | Document | read the section of `patch/README.md` and the changed places of the two pages against the files and the rules, and `make -n patch` and `make -n patch.revert` | local | the section and the pages name the patch file and the targets as the files name them, the apply order of the concept page is the order of the `patch` list of `configure/RULES_SRC`, and the two dry runs of make name the patch last and first |

##### Verification Results

T1 to T4 passed. The runs named in the Summary were trials with the change applied by hand and are not results of T1 to T4.

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-03T02:36Z | local, a clean clone of `opcua` at `fe20f088ef2630ce1e2335240826e5b7a92b0b21`, the patch file with sha256 `04233e5a97a512b87b74ad8553f5247875584f16d796aab12264209abac83392` | Pass: both dry runs with `--fuzz=0` end with status 0 and print only `checking file`, without a fuzz or offset line; in the applied source `clearCustomTypeDictionaries()` is at line 853 of `disconnect()`, after `UA_Client_disconnect(client)` (848) and before `UA_Client_delete(client)` (854), and at no other line of `disconnect()`; `tools/revert_patch.bash` reverts the patch and `git status` then lists only `CONFIG_OPCUA@`; the second apply ends with status 0 and the diff of the source file has the sha256 of the patch file; after the revert of both patches the clone is clean, with no `.orig` or `.rej` file. A first run at 02:32Z, without the second apply, gave the same result for its steps | `work/opcua-t2/m31-t1-run2.log` and `work/opcua-t2/m31-t1.log` (local, not tracked) |
| T2 | 2026-12-03T02:57Z | Debian 13 and Rocky Linux 8.10 test machines, the candidate `71d63e3` of `origin/master` | Pass: `cycle.bash opcua OPCUA 71d63e3` ran from 02:46Z to 02:57Z, printed `CYCLE-DONE opcua 71d63e3` and ended with status 0. The build passed on both machines and applied both patches of `opcua`; the patch round trip on Debian 13 ended `make init`, `make patch` and `make patch.revert` with `rc=0` and left no changed line in any source tree; the four suite scripts ended with `run_all rc=0` and `FAIL lines: 0` on both machines; `make check.deps` and `make check.env` passed on both. On Rocky Linux 8.10 the built source has `clearCustomTypeDictionaries()` at line 853, after `UA_Client_disconnect(client)` (848) | `work/opcua-m31-cycle/` and `work/tmp/m31/cycle-run1.txt` (local, not tracked) |
| T3 | 2026-12-03T04:30Z | Debian 13 and Rocky Linux 8.10 test machines, the installed tree of T2 | Pass: runs 501 to 530 on each machine (Debian 13 from 02:57Z to 04:20Z, Rocky Linux 8.10 from 02:57Z to 04:30Z). On both machines 30 of 30 runs have `FAIL lines: 0`, `run_all rc=0`, the first and the last `ioc sim exit status` 0 and no core file in the directory `fixture_opcua` of its log directory; `coredumpctl list --since '2026-12-03 02:57:44 UTC'` on Rocky Linux 8.10 prints `No coredumps found.` The directory `fixture_opcua-<time>` of each run was removed after its result was read, which the owner approved on 2026-12-02 | `work/opcua-t2/summary-debian13.txt`, `work/opcua-t2/summary-rocky8.txt`, `work/opcua-t2/loop-debian13-501.out`, `work/opcua-t2/loop-rocky8-501.out` and `work/opcua-t2/m31-t3-coredump-rocky8.log` (local, not tracked) |
| T4 | 2026-12-03T04:30Z | local, the checkout at `71d63e3` | Pass: the section `opcua fe20f08 site patches (1)` of `patch/README.md`, `docs/src/concepts/upstream-patch-carry.md` and the `patch.<name>.apply` row of `docs/src/reference/make-targets.md` name the file `opcua-disconnect-type-order.p0.patch` and the targets `patch.opcua.disconnect-type-order.*` as `configure/RULES_PATCH` names them; the 18 entries of the apply order of the concept page are the `patch` list of `configure/RULES_SRC` in the same order; `make -n patch` names the patch last and `make -n patch.revert` names it first | the commands of the Method, run again on request |

##### Closure Evidence

The patch file, its rules, its section in `patch/README.md` and the changed places of the two pages are commit `d42b621` ("Carry a site patch for the opcua use after free at disconnect"); the row and its decisions are commit `71d63e3`; the results T2 to T4 and the completed `Tested` row of `patch/README.md` are commit `0dd2e50` ("Record the build and repeated-run results of the opcua disconnect patch"). A fetch at 2026-12-03T07:45Z showed `origin/master` at `0dd2e50`, the same commit as the local branch, and `git diff HEAD origin/master` printed nothing. The issue #147 was closed as completed at 2026-12-03T07:42Z after its body was brought to the implemented state, with every acceptance criterion checked. The six OS workflows are not part of the plan of this row and were not observed. The report to the upstream project (D53) and the other callers of `clearCustomTypeDictionaries()` are outside this row.

##### GitHub Projection

Title: Fix the opcua exit crash on structure items
Labels: bug
GitHub Milestone: Backlog
Observed State: closed (completed, 2026-12-03T07:42Z)
Observed Labels: bug
Observed Milestone: Backlog
Last Compared: 2026-12-04 17:55 UTC, #147 closed; title, label and milestone as above, the body edited at 2026-12-04T17:54Z (the first item of Out of Scope), and an earlier comment of 2026-12-03T23:12Z

#### M32 - Report the use after free of the opcua module at session disconnect to the upstream project

Origin: 441e2e0 / M32
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The use after free in `SessionOpen62541::disconnect()` of the `opcua` module at the commit `fe20f08`, which M31 describes and for which M31 carries `patch/opcua-disconnect-type-order.p0.patch`, is also in the upstream `master`. D53 decides that the fault is reported to the upstream project `epics-modules/opcua` as an issue, after further tests under Valgrind. D54 widens those tests and makes the report this row. The row holds the tests, their results and the report. In this detail the window is the time in which `disconnect()` deletes the subscriptions.

Observed before this row was created, without the patch: under Valgrind 3.22.0 on Rocky Linux 8.10, 1 of 100 runs of the opcua fixture test had a data notification for the structure item `"DataStatic"."myUdt"` while `disconnect()` deleted the subscriptions, and Valgrind reported invalid reads inside blocks that `clearCustomTypeDictionaries()` freed (the Summary of M31). On Debian 13, 15 runs with a counter of those notifications counted none; T2 of this row shows that such notifications do arrive on Debian 13, with the patch in 4 of 100 runs for the structure item, while the 100 runs of T3 without the patch had none for it.

##### Scope

- Repeated runs of `examples/iocsh/tests/verify_fixture_opcua.bash` with every IOC process under Valgrind, on the tree that holds the patch (T1 and T2) and on the tree without it (T3). The source of the module carries a trial trace for these runs: it prints the number of data notifications that arrive while `disconnect()` deletes the subscriptions and the node of each. The trace, the changed line of the installed `iocsh.bash` that puts Valgrind before the IOC and the longer waits of `examples/iocsh/tests/common.bash` exist only on the test machines and are removed after the runs.
- The results in this detail and in the `Reproduction` and `Tested` rows of the section of the patch in `patch/README.md`.
- One issue in `epics-modules/opcua` with the code path, the Valgrind report, the occurrence numbers of the runs and the change of the patch.

Out of scope: a pull request to `epics-modules/opcua`; the other callers of `clearCustomTypeDictionaries()` (when the connection becomes inactive and when the session state returns to created), which the report names as not examined; the errors that Valgrind reports in `libreadline` on Rocky Linux 8.10; and a tracked tool for runs under Valgrind.

##### Completion Criteria

- 100 runs under Valgrind on each test machine with the patch report no error with a frame of `opcua` or open62541, and the runs in which a notification for the structure item arrived while the subscriptions were deleted are counted (T1 and T2).
- 100 runs under Valgrind on Debian 13 without the patch are read in the same way (T3). The result is recorded whether or not Valgrind reports the invalid reads there.
- Both test machines are back at the source with the patch and without the trace, with the installed `iocsh.bash` and `common.bash` as before the runs.
- Every number of the report agrees with the evidence of T1 to T3 and of M31 (T4), and the issue exists in `epics-modules/opcua`; its URL is recorded in this detail.

##### Dependencies And Decisions

D53 and D54 apply. D53 decides the report and its tests on Rocky Linux 8.10; D54 adds the runs on Debian 13 and the runs without the patch, and creates this row. The row depends on M31, which is Complete: the tests use the patch file and the rules of M31. It has no G dependency. The row was In progress from 2026-12-03 to 2026-12-09: the owner set the size of T1 on 2026-12-02 (D53) and of T2 and T3 on 2026-12-03 (D54) before each ran, and the runs of T1 and T2 began before this row was written. On 2026-12-03, after T3, the owner decided that no further runs without the patch are made on Debian 13: the report says that the condition was observed there and the fault was not. The owner created the issue in `epics-modules/opcua` on 2026-12-09 (Closure Evidence).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-03, the owner in chat, for the plan of six steps and the Test Plan T1 to T4 as written here
Implementation Authorization: 2026-12-03, the owner in chat, for the plan as accepted above; steps 1 and 2 and the start of step 3 were carried out before the acceptance, each run after the owner set its size
Superseded Plan Artifacts: none

1. Run T1 and T2 and read their results.
2. Put both test machines back and verify the state, as written below the steps.
3. Set up the Debian 13 machine for T3, run it, read its result and put the machine back, as written below the steps.
4. Record the results in this detail and in `patch/README.md`. Commit and push only under the separate commit and push authority.
5. Bring the report text to the results and check it (T4).
6. Create the issue in `epics-modules/opcua` under the owner's separate authority and record its URL here.

Setup of a test machine for the runs, in its checkout `~/sandbox/EPICS-env` after `make patch` (for T3 after `make patch.opcua.disconnect-type-order.revert` as well). The installed tree is `~/sandbox/epics/1.5.0/rocky-8.10/7.0.10` on the Rocky Linux 8.10 machine and `~/sandbox/epics/1.5.0/debian-13/7.0.10` on the Debian 13 machine:

1. The directory `~/sandbox/opcua-patch-trial/` of each test machine holds `trace-apply.bash` (sha256 `94020350b5a6fe93071d99832753ad6d2b5234d114ff395e3f4eca0dd24dea22`), `trace-item-apply.bash` (sha256 `936b282bf01c5373da1cc5c72995e4178c37ffe51297b12035c2f3e89c51ecc2`), `iocsh.bash.orig`, which is the copy of the installed `iocsh.bash` made before the runs (sha256 `3268bc2fce587c0005af89fcaa79ddf93ca6df25dd5dfe76587ff16fb0ae171b` on both machines), and the Valgrind logs in `vg/`. The two scripts are not tracked. Run `bash ~/sandbox/opcua-patch-trial/trace-apply.bash opcua-src`, then `bash ~/sandbox/opcua-patch-trial/trace-item-apply.bash opcua-src`, then `make build.opcua`. The trace sets a flag around `deleteAllSubscriptions()` in `disconnect()` and, while it is set, counts the calls of `ItemOpen62541::setIncomingData`. It prints to the standard error of the IOC one line `OPCUA-TRACE session <name>: <n> data notifications while deleting subscriptions` per session and one line `OPCUA-TRACE-ITEM <node> builtin=<0 or 1> kind=<n>` per notification; a custom structure type has `builtin=0`. The lines are in `fixture_opcua/ioc-1.log` and `fixture_opcua/ioc-2.log` of the log directory of each run.
2. In `base/bin/linux-x86_64/iocsh.bash` of the installed tree, line 884 (`exec "$@"`, the last line of the function `start_ioc`) becomes `exec ${IOCSH_TRIAL_WRAPPER:-} "$@"`.
3. In `examples/iocsh/tests/common.bash` of the checkout, the loop limits `i < 160` and `i < 60` become `i < 2400`, because an IOC under Valgrind starts slowly.
4. Each run starts with `IOCSH_TRIAL_WRAPPER` exported as `valgrind --error-limit=no --num-callers=40 --log-file=/home/vmadmin/sandbox/opcua-patch-trial/vg/<prefix>-%p.log`. The prefix is `vg3` for T1 and T2 and `vg4` for T3.

Putting a machine back, in the same checkout:

1. `cp -p ~/sandbox/opcua-patch-trial/iocsh.bash.orig <installed tree>/base/bin/linux-x86_64/iocsh.bash` with the installed tree named above, then compare the sha256 of the installed file with the value above.
2. `git checkout -- examples/iocsh/tests/common.bash`.
3. `git -C opcua-src checkout -- devOpcuaSup/open62541/ItemOpen62541.cpp devOpcuaSup/open62541/SessionOpen62541.cpp`, then `make patch.opcua.disconnect-type-order.apply` and `make build.opcua`.
4. Done when `git status --short` of the checkout prints nothing, `git -C opcua-src status --short` lists only `CONFIG_OPCUA@` and `SessionOpen62541.cpp`, `clearCustomTypeDictionaries()` stands after `UA_Client_disconnect(client)` in `disconnect()`, and `strings` of the built and of the installed `libopcua.so.0.12` holds no `OPCUA-TRACE`.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Repeated fixture runs under Valgrind, with the patch | 100 consecutive runs of `verify_fixture_opcua` in the form of M31 / T3, with the module built from the source that `make patch` patched plus the trial trace, and every IOC process started as `valgrind --error-limit=no --num-callers=40 --log-file=<file with the process id>`; then read the exit status lines, the trace lines of each run, the `ERROR SUMMARY` line and the frames of every Valgrind log, and the core dumps | Rocky Linux 8.10 test machine, Valgrind 3.22.0 | every run has `FAIL lines: 0`, `run_all rc=0` and the last `ioc sim exit status` 0; no Valgrind log names a frame of `opcua` or open62541 in an error; no core dump; the number of runs with a notification for the structure item in the window is counted, and a count of 0 is recorded as such |
| T2 | Repeated fixture runs under Valgrind, with the patch | the Method of T1 | Debian 13 test machine, Valgrind 3.24.0 | the Expected Result of T1, with the core search in the directory `fixture_opcua` of each log directory |
| T3 | Repeated fixture runs under Valgrind, without the patch | the Method of T1 with the patch reverted by `make patch.opcua.disconnect-type-order.revert` before the trace is added. The Valgrind log of an IOC of a run is the log that has an `ERROR SUMMARY` line and `-v` in its `Command:` line and whose modification time is nearest to that of `fixture_opcua/ioc-1.log` or `fixture_opcua/ioc-2.log` of the run, because both files get their last line when the IOC exits; the third IOC process of a run has no `-v` in its `Command:` line and writes neither of the two files | Debian 13 test machine, Valgrind 3.24.0 | the runs with a notification for the structure item in the window are counted, and for each of them the Valgrind log of its IOC process is read: the invalid reads at `clearStructure` inside blocks that `clearCustomTypeDictionaries()` freed are reported, or their absence is recorded as observed |
| T4 | Report | read every number, version and line number of the report text against the evidence of T1 to T3, the Summary of M31 and the source of `disconnect()` at `fe20f08` | local | each agrees, and the report names no machine of the site |

##### Verification Results

T1 to T4 ran.

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-03T14:00Z | Rocky Linux 8.10 test machine, Valgrind 3.22.0, the checkout at `4e19a2b` with both patches of `opcua` applied by `make patch` and the trial trace | Pass: runs 601 to 700 from 08:33Z to 14:00Z. 100 of 100 runs have `FAIL lines: 0`, `run_all rc=0`, the first and the last `ioc sim exit status` 0 and no core file; `coredumpctl list --since '2026-12-03 08:30:00 UTC'` prints `No coredumps found.` 9 runs had at least one data notification in the window; in run 607 one of them was for `"DataStatic"."myUdt"`. Of the 600 Valgrind logs, 300 are of IOC processes and have an `ERROR SUMMARY` line and 300 are short logs without one, each with an IOC process as its parent. No log names `clearStructure`, `clearCustomTypeDictionaries` or another frame of `opcua` or open62541 in an error. 200 of the 300 IOC processes report errors, all of them `Conditional jump or move depends on uninitialised value(s)` or `Invalid read of size 1` in `read_history_range` of `libreadline.so.7.0`, called from `setup` (`iocsh.cpp:643`) | `work/opcua-t2/summary-rocky8.txt`, `work/opcua-t2/loop-rocky8-601.out`, `work/opcua-t2/d53-read1-rocky8.log` and `work/opcua-t2/d53-read2-rocky8.log` (local, not tracked) |
| T2 | 2026-12-03T13:39Z | Debian 13 test machine, Valgrind 3.24.0, the checkout at `4e19a2b` with both patches of `opcua` applied by `make patch` and the trial trace | Pass: runs 601 to 700 from 08:43Z to 13:39Z. 100 of 100 runs have `FAIL lines: 0`, `run_all rc=0`, the first and the last `ioc sim exit status` 0 and no core file in the directory `fixture_opcua` of its log directory. 11 runs had at least one data notification in the window; in runs 602, 613, 654 and 665 one of them was for `"DataStatic"."myUdt"`. Of the 600 Valgrind logs, 300 are of IOC processes and all have `ERROR SUMMARY: 0 errors from 0 contexts`; 300 are short logs without that line, each with an IOC process as its parent | `work/opcua-t2/summary-debian13.txt`, `work/opcua-t2/loop-debian13-601.out` and `work/opcua-t2/d53-read1-debian13.log` to `d53-read4-debian13.log` (local, not tracked) |
| T3 | 2026-12-03T21:54Z | Debian 13 test machine, Valgrind 3.24.0, the checkout at `4e19a2b` with `opcua-CONFIG_OPCUA` applied, `opcua-disconnect-type-order` reverted and the trial trace | Pass, and the fault was not observed: runs 701 to 705 from 16:11Z to 16:26Z and runs 707 to 801 from 17:14Z to 21:54Z, 100 runs with an IOC. Run 706 started no IOC, because the clone of the simulator failed at 16:26Z with `Could not resolve host: github.com`; the loop stopped there and was continued with run 707. 100 of 100 runs have `FAIL lines: 0`, `run_all rc=0`, the first and the last `ioc sim exit status` 0 and no core file in the directory `fixture_opcua` of its log directory. 8 runs (712, 718, 724, 754, 766, 780, 786 and 788) had a data notification in the window, each session one, 6 for `Clock_Byte` and 3 for `"DataStatic"."myByte"`, all of built-in types; no run had one for `"DataStatic"."myUdt"`. Of the 602 Valgrind logs, 301 are of IOC processes (one of them the minimal IOC of run 706) and all have `ERROR SUMMARY: 0 errors from 0 contexts`; 301 are short logs without that line. The condition of the fault did not occur in these runs, so they do not show whether Valgrind reports the invalid reads on Debian 13 | `work/opcua-t2/summary-debian13.txt`, `work/opcua-t2/loop-debian13-701.out`, `work/opcua-t2/loop-debian13-707.out`, `work/opcua-t2/t2-706-debian13.log`, `work/opcua-t2/d53b-706b-debian13.log`, `work/opcua-t2/d53c-read1-debian13.log` and `work/opcua-t2/d53c-items-debian13.log` (local, not tracked); on the machine the Valgrind logs are `~/sandbox/opcua-patch-trial/vg/vg4-<pid>.log`, and the logs `vg3-<pid>.log` of the same directory belong to T2 |
| T4 | 2026-12-03T22:30Z | local, `work/opcua-t2/valgrind-report.md` with sha256 `9d3b2bca1afea1edaeea493b17062c75eb6154a30bb933feecd8ce211696f12d` | Pass: the run numbers of the report are those of T1 to T3 here and of M27 / T2 and the Summary of M31; `38 errors from 4 contexts`, the four read places and the block sizes 264 and 192 are in the Valgrind log of run 388, and the stacks of the report are that log abridged, which the report says; the lines 842 and 848, the hunk of the change and the title of the commit `4b7954f` agree with the source of `epics-modules/opcua` at `fe20f08` and with the patch file. The upstream `master` was at `62e4918` when read between 21:54Z and 22:30Z, 6 commits after `fe20f08`, and holds the same order of the two calls in `disconnect()`, which the report names; no issue of `epics-modules/opcua` on this fault was found. The report names no machine of the site | `work/opcua-t2/vg-report-388-rocky8.log` (local, not tracked), `patch/opcua-disconnect-type-order.p0.patch`, and `gh api` reads of `repos/epics-modules/opcua` (the commits `4b7954f` and `master`, the comparison `fe20f08...62e4918` and the file at both commits) |

After T1 and T2 both machines were put back at 2026-12-03T14:01Z: the installed `iocsh.bash` has the sha256 of its copy made before the runs, the checkout has no changed file, the source of the module has only the two patches of `make patch`, `clearCustomTypeDictionaries()` stands at line 853 after `UA_Client_disconnect(client)` (848), and the built and the installed library hold no trace string (`work/opcua-t2/d53-restore-rocky8.log` and `work/opcua-t2/d53-restore-debian13.log`). For T3 the Debian 13 machine was prepared again at 16:10Z (`work/opcua-t2/d53b-setup-debian13.log`) and put back at 21:54Z with the same result (`work/opcua-t2/d53c-restore-debian13.log`).

##### Closure Evidence

- The issue https://github.com/epics-modules/opcua/issues/230 (`epics-modules/opcua#230`), titled "[BUG] Use after free in disconnect() at IOC exit", was created by the owner on 2026-12-09T17:41:04Z with no label; it was open when read back with `gh issue view 230 -R epics-modules/opcua` on 2026-12-09. Its body is the draft that rewrites the report text for the bug report form of the upstream project, minus the first line, the title, which the form takes separately. The numbers of the draft are those of the report text of T4. Read on 2026-12-09 for the draft: the upstream `master` is `62e4918` with the same order of the two calls in `disconnect()`, the change of the report applies to its `SessionOpen62541.cpp` (`patch --dry-run`), `fe20f08` includes the merge of `epics-modules/opcua#218`, and a search of the issues and pull requests of the upstream project on 2026-12-09 for use after free, disconnect, segfault, crash, shutdown, valgrind, `clearCustomTypeDictionaries`, custom type, structure and subscription found no earlier report of this fault.

##### GitHub Projection

Title: none
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M33 - Clear the cached item data of the opcua module before its custom types are freed

Origin: 441e2e0 / M33
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

`SessionOpen62541::clearCustomTypeDictionaries()` of the `opcua` module at `fe20f08` frees the member arrays of the custom type descriptions and clears the vector that holds the descriptions. Besides `disconnect()`, which M31 patches, it is called when the connection becomes inactive (`connectionInactive()`), when the session state returns to created, and at the start of `readCustomTypeDictionaries()`, which reads the types again after a reconnection. The value that a structure item caches (`incomingData` of its data elements, and the outgoing copy) keeps pointing to the freed descriptions. The first data after the reconnection clears that value with whatever description now lies at the old address.

Observed before this row was created, with both patches of `opcua` applied (`opcua-CONFIG_OPCUA` and the patch of M31), on the Rocky Linux 8.10 test machine under Valgrind 3.22.0 on 2026-12-04 (one IOC against the simulation server of the opcua fixture test, the server stopped and started again with a changed model):

- The server came back with a new structure in the place of `"udtData"` (variant `ins`): 3 of 3 runs report `Invalid free()` in `clearStructure (ua_types.c:1213)`, called from `UA_Variant_clear` in `DataElementOpen62541Node::setIncomingData` on the first read after the reconnection (`readComplete`). The address is `0xc`, the length 12 of the old string value read as a pointer.
- The server came back with 12 more structures in front (variant `add12`, 21 to 33 custom types): 3 of 3 runs report invalid reads in `clearStructure` and `UA_Array_delete` inside a block that `std::vector<UA_DataType>` freed when `parseCustomDataTypes` grew the vector, and the same `Invalid free()`.
- The same model (1 run), two structures swapped (4 runs) and 3 structures added in front (4 runs) report no error of `opcua` or open62541; the old value was then cleared with a description that happened to fit.
- With the server stopped by `SIGSTOP` and resumed (5 runs), `connectionInactive()` was called in every run, the session also passed through the created state, and no error of `opcua` or open62541 was reported. With writes to `SIM:Udt:Int` while the server stopped and started 20 times (3 runs), the written values reached the server and no such error was reported.

The trial tools are `work/opcua-weak/e-run.bash` (sha256 `c89b6de236688bbb…` as last uploaded) and `work/opcua-weak/mk-model.pl`, both local and not tracked; the logs are under `~/sandbox/opcua-weak/` of the Rocky Linux 8.10 test machine and in `work/opcua-t2/e1-*-rocky8.log`, `work/opcua-t2/e2b-runs-rocky8.log` and `work/opcua-t2/e3-runs-rocky8.log`.

##### Scope

- `patch/opcua-type-reload-cache.p0.patch`: before `clearCustomTypeDictionaries()` frees the descriptions, every item of the session clears the cached data of its data elements under its `dataTreeWriteLock`. The patch adds a function to the data element classes (`DataElementOpen62541.h`, `DataElementOpen62541Node.{h,cpp}`, `DataElementOpen62541Leaf.{h,cpp}`), one to `ItemOpen62541.{h,cpp}`, and the call in `SessionOpen62541.cpp`. It applies after `opcua-disconnect-type-order.p0.patch`, which changes the same file.
- Rules of its own in `configure/RULES_PATCH` and their entries in `configure/RULES_SRC`, as `docs/src/procedures/add-module-site-patch.md` places them, its section in `patch/README.md` and its places in `docs/src/concepts/upstream-patch-carry.md` and `docs/src/reference/make-targets.md`.

Out of scope: updates already queued to a record that hold a copy of a value of a custom enum type; a change of open62541; the move to a newer upstream commit; the report to `epics-modules/opcua`.

##### Completion Criteria

- The patch applies to `fe20f08` after `opcua-CONFIG_OPCUA` and the patch of M31 with `--fuzz=0`, and the revert and a second apply succeed (T1).
- Under Valgrind on the Rocky Linux 8.10 test machine, the variants `ins` and `add12` report no error of `opcua` or open62541 in 3 of 3 runs each (T2), and the same model, `swap`, `add3`, the stopped server and the writes during restarts report none either (T3).
- The module cycle passes on both test machines with the patch in the lists, and 30 consecutive runs of the opcua fixture test on each machine end with status 0 and without a core dump (T4).
- `patch/README.md` and the two pages name the patch, and `patch/README.md` records its case, the reproduction and what it does not cover.

##### Dependencies And Decisions

The row depends on M31, which is Complete: the patch applies on top of `opcua-disconnect-type-order.p0.patch`. It has no G dependency. The owner chose on 2026-12-04 to carry a site patch for this fault rather than to record it only. It was In progress from 2026-12-04 and is Complete since 2026-12-04.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-04, the owner in chat, for the design and the checks as written here
Implementation Authorization: 2026-12-04, the owner in chat, for the plan as accepted above
Superseded Plan Artifacts: none

1. Make the change in a clean clone of `opcua` at `fe20f08` with `opcua-CONFIG_OPCUA` and the patch of M31 applied, and write the patch file as the difference from that state (T1).
2. Build it on the Rocky Linux 8.10 test machine and run T2 and T3 with the trial tools; then put the machine back.
3. Add the rules, the entries, the section of `patch/README.md` and the places of the two pages. Commit and push only under the separate commit and push authority.
4. Run the module cycle and the repeated fixture runs on both test machines (T4), record the results and commit them under the same authority.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Patch | `patch --dry-run --fuzz=0 -p0` of the three patch files in their order against a clean clone of `opcua` at `fe20f08`; then apply, revert in reverse order with `tools/revert_patch.bash`, apply again | local | every dry run and apply ends with status 0 without fuzz or offset, the revert leaves the clone clean, the second apply gives the same files |
| T2 | Fault cases under Valgrind | `e-run.bash` with the variants `ins` and `add12`, 3 runs each, on the module built with the three patches | Rocky Linux 8.10 test machine, Valgrind 3.22.0 | no Valgrind log names a frame of `opcua` or open62541 in an error; the same runs without this patch reported the errors in the Summary |
| T3 | Other cases under Valgrind | `e-run.bash` with the same model, `swap` and `add3` (1 run each), the stopped server (2 runs) and the writes during 20 restarts (1 run) | Rocky Linux 8.10 test machine, Valgrind 3.22.0 | no Valgrind log names a frame of `opcua` or open62541 in an error, every IOC ends with status 0, and the values return after each reconnection |
| T4 | Module cycle and repeated fixture runs | `tools/module-check/cycle.bash opcua OPCUA <candidate>` and 30 consecutive runs of `verify_fixture_opcua` in the form of M31 / T3 | Debian 13 and Rocky Linux 8.10 test machines | as M31 / T2 and T3, with three patches of `opcua` in the lists |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-04T04:20Z | local, a fresh clone of `opcua` at `fe20f088ef2630ce1e2335240826e5b7a92b0b21`, the patch file with sha256 `0736dfc7c89ccda70acab7593bf88849671b8a91abc9a9d0eaa2d0663726c806` | Pass: `opcua-CONFIG_OPCUA`, `opcua-disconnect-type-order` and `opcua-type-reload-cache` pass `patch --dry-run --fuzz=0 -p0` and apply in that order, printing only `checking file` and `patching file` lines; `tools/revert_patch.bash` reverts the three in reverse order to a clone with no changed file and no `.orig` or `.rej` file; the second apply gives the same diff (sha256 of `git diff` of `devOpcuaSup` `55f13caafaa7129b…` both times). `make SRC_PATH_OPCUA=<that clone> patch.opcua.type-reload-cache.make` writes a file with the same sha256 and leaves the index of the clone as it was; `make -n patch` names the patch last and `make -n patch.revert` first | the commands of the Method, run again on request |
| T2 | 2026-12-04T04:08Z | Rocky Linux 8.10 test machine, Valgrind 3.22.0, the checkout at `4e19a2b` with both patches of `opcua` applied by `make patch` and this patch applied by hand, the module built at 04:02Z (the installed `libopcua.so.0.12` exports 4 symbols named `clearCachedData`) | Pass: `t2-ins-1` to `t2-ins-3` and `t2-add12-1` to `t2-add12-3` (04:02Z to 04:08Z) each report no Valgrind error with a frame of `opcua` or open62541; the only errors are those of `read_history_range` in `libreadline.so.7.0`. In every run the IOC ends with status 0, and after the reconnection to the changed model `SIM:Udt:Int` is 42 again and `SIM:Clock:Byte` changes. The same variants without this patch gave the errors of the Summary in 6 of 6 runs | `work/opcua-t2/m33-t23-rocky8.log` (local, not tracked); the logs under `~/sandbox/opcua-weak/` of the machine |
| T3 | 2026-12-04T04:20Z | as T2 | Pass: `t3-same-1`, `t3-swap-1` and `t3-add3-1` (04:08Z to 04:11Z), `t3-e2-1` and `t3-e2-2`, in which `connectionInactive()` was called in each run (two `server inactive` lines), and `t3-e3-1`, in which 20 server restarts passed with the written values of `SIM:Udt:Int` read back after each (04:13Z to 04:20Z), report no Valgrind error with a frame of `opcua` or open62541, and every IOC ends with status 0. The machine was put back at 04:20Z: the sha256 of the installed `iocsh.bash`, the second line of `m33-restore-rocky8.log`, is `3268bc2fce587c00…`, the value that `d53b-sha-rocky8.log` records for the saved original `iocsh.bash.orig`, this patch is reverted with `tools/revert_patch.bash`, the module is rebuilt and its installed library exports no `clearCachedData` symbol, and the source has only the two patches of `make patch` | `work/opcua-t2/m33-t23-rocky8.log`, `work/opcua-t2/m33-restore-rocky8.log` and `work/opcua-t2/d53b-sha-rocky8.log` (local, not tracked) |
| T4 | 2026-12-04T08:46Z | Debian 13 and Rocky Linux 8.10 test machines, the candidate `2db0805` of `origin/master` | Pass: `cycle.bash opcua OPCUA 2db0805` ran from 06:56Z to 07:11Z, printed `CYCLE-DONE opcua 2db0805` and ended with status 0. The build passed on both machines with the three patches of `opcua` in the lists (`Patching opcua-src lines: 3`); the patch round trip on Debian 13, which `cycle.bash` runs on the first machine only, ended `make init`, `make patch` and `make patch.revert` with `rc=0` and printed `status lines in all trees: 0`; the consumers on both machines ended with the minimal IOC exit 0, `run_all rc=0`, `FAIL lines: 0` and 39 modules inspected and agreeing; the installed trees have RPATH 0 of 102 files, findings 0 and no dependent module, and the pin `fe20f08` did not move. The installed `libopcua.so.0.12` on Rocky Linux 8.10 exports 4 symbols named `clearCachedData`. The 30 runs of `verify_fixture_opcua` on the installed tree of the cycle (runs 901 to 930 on each machine, from 07:13Z; Debian 13 ended at 08:37Z and Rocky Linux 8.10 at 08:46Z): on both machines 30 of 30 runs have `FAIL lines: 0`, `run_all rc=0`, the first and the last `ioc sim exit status` 0 and no core file in the directory `fixture_opcua` of its log directory, and `coredumpctl list --since '2026-12-04 07:13:29 UTC'` on Rocky Linux 8.10 prints `No coredumps found.`. Each run directory was removed by its literal path with the approval of the owner for the named paths, and the 60 removal logs show every directory gone | `work/tmp/m33/cycle-run1.txt`, `work/opcua-m33-cycle/`, `work/opcua-t2/summary-debian13.txt`, `work/opcua-t2/summary-rocky8.txt`, `work/opcua-t2/loop-debian13-901.out`, `work/opcua-t2/loop-rocky8-901.out`, `work/opcua-t2/t2-9nn-rm-<os>.log`, `work/opcua-t2/m33-t4-sym-rocky8.log` and `work/opcua-t2/m33-t4-coredump-rocky8.log` (local, not tracked) |

##### Closure Evidence

The patch file, its rules, its section in `patch/README.md` and the changed places of the two pages are commit `1616fcf` ("Discard cached opcua item data before custom types are freed"); the row, its decisions and the results T1 to T3 are commit `2db0805`; the result T4 and the completed `Tested` row of `patch/README.md` are in the commit that carries this text. A fetch at 2026-12-04T16:19Z showed `origin/master` at `2db0805`, the same commit as the local branch, `git branch -r --contains` named `origin/master` for both `1616fcf` and `2db0805`, and `git diff HEAD origin/master` printed nothing. The row has no GitHub issue. The six OS workflows are not part of the plan of this row and were not observed. The report to the upstream project is M32, the move of the pin to a newer upstream commit is outside this row, and updates already queued to a record that hold a copy of a custom enum value are not covered.

##### GitHub Projection

Title: none
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M34 - Move the opcua module to the upstream commit 62e4918

Origin: 441e2e0 / M34
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The repository pins `opcua` at the upstream commit `fe20f08` (`configure/RELEASE`: `SRC_TAG_OPCUA` and `SRC_VER_OPCUA`) and carries three patches on it: `opcua-CONFIG_OPCUA` (a build patch), `opcua-disconnect-type-order` (M31) and `opcua-type-reload-cache` (M33). The upstream `master` is at `62e4918` (read 2026-12-04), six commits after `fe20f08` (2026-12-02 to 2026-12-03): the initialization of the dirty flag of data elements (`2ba2039`), three CI changes (`13368f5`, `1288bb2`, `efc5cfe`), library-owned allocation of leaf data (`a9fb664`) and nodes identified by browse path (`62e4918`). The range changes `SessionOpen62541.cpp`, `ItemOpen62541.{h,cpp}`, `DataElementOpen62541.h` and `DataElementOpen62541Leaf.cpp`, which the patch of M33 touches, and no file of `configure` or a `Makefile`, so the library version `0.12` stays.

Observed on 2026-12-04 in a clone at `62e4918` (local, not tracked, `work/tmp/pin/opcua-62e4918`): the three patch files as they stood (the third is the file of M33) pass `patch --dry-run --fuzz=0 -p0` in the order of `make patch`, the first two without offset and the third with offsets of 14, 20 and 130 lines, and no hunk is rejected; the offsets leave `.orig` backups, so the third file is made again against `62e4918` (Scope, T1). In `SessionOpen62541.cpp` the range changes the bodies of `registerNodes` and `initializeSession` and adds a new function, `resolveBrowsePaths()`, after `rebuildNodeIds`, which is why the file of M33 applied there with an offset of 130 lines; the bodies of `disconnect()`, `clearCustomTypeDictionaries()` and `connectionInactive()` are unchanged, and `a9fb664` changes who allocates the leaf data, not how long the cached values live. These observations say that the patches probably remain necessary; the Valgrind check of this row (T2) confirms it for the fault of M33. The order of the two calls in `disconnect()` was read at `62e4918` on 2026-12-03 (M32 / T4).

Where the pin is named: `configure/RELEASE` (2 lines), `docs/src/reference/module-pins.md` (1 row, with the source directory `opcua-fe20f08`) and `patch/README.md` (6 places).

##### Scope

- `configure/RELEASE`: `SRC_TAG_OPCUA` and `SRC_VER_OPCUA` set to `62e4918`.
- `docs/src/reference/module-pins.md`: the `opcua` row names `62e4918` and the source directory `opcua-62e4918`.
- `patch/README.md`: the heading of the section of the site patches and the places that state the pinned version name `62e4918`; the places that state what was observed at `fe20f08` stay; the `Tested` row of each patch gets the check at `62e4918`.
- `patch/opcua-type-reload-cache.p0.patch` is made again against `62e4918` with `make patch.opcua.type-reload-cache.make`: the file of M33 applied to `62e4918` needs offsets of 14, 20 and 130 lines, and the apply rules do not pass `--no-backup-if-mismatch`, so each offset hunk leaves a `.orig` backup in the source (found by T1 on 2026-12-04). The other two patch files apply without offset and are not changed (decided by the owner on 2026-12-04).

Out of scope: a change of the apply rules (for example `--no-backup-if-mismatch`) and of the other two patch files; the report to `epics-modules/opcua` (M32); the vendor library open62541; the browse-path feature of the new commit, which this repository does not use; a change of the Base pin.

##### Completion Criteria

- The pins name `62e4918`, and the three patches apply to the pinned source in order with `--fuzz=0`, without offset and without a `.orig` or `.rej` file, revert in reverse order to a clean checkout and apply again (T1).
- Under Valgrind on the Rocky Linux 8.10 test machine, the variants `ins` and `add12` (3 runs each) report the errors of M33 without `opcua-type-reload-cache` and none with all three patches (T2).
- The module cycle passes on both test machines at the commit that carries the pin, and 30 consecutive runs of the opcua fixture test on each machine end with the last `ioc sim exit status` 0 and without a core dump (T3).
- Each place that names the pin names `62e4918` where it states the pin, and the others are still true (T4).

##### Dependencies And Decisions

The row depends on M31 and M33, which are Complete: the patches it carries are theirs. It has no G dependency. The owner decided on 2026-12-04 (1) to run the Valgrind variants of M33 in addition to the module cycle and the repeated runs, and (2) first to keep the patch files unchanged, and then, when T1 showed that the offsets of the third leave `.orig` backups, to make the third patch again against the new pin. The trial tools are those of M33: `work/opcua-weak/e-run.bash` (local, not tracked) names `m27-t3/fixture_opcua-075907` as its simulator directory, so that directory stays on the Rocky Linux test machine. It was In progress from 2026-12-04, when the owner accepted the plan and authorized its implementation, and is Complete since 2026-12-04.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-04, the owner in chat, for the design and the checks as written here, revised the same day by the owner in chat: the third patch is made again against the new pin (step 1)
Implementation Authorization: 2026-12-04, the owner in chat, for the plan as accepted above, including its revision of the same day
Superseded Plan Artifacts: the plan of 2026-12-04 that kept the three patch files unchanged, accepted and authorized the same day before T1 found the `.orig` backups of the offsets

1. In a clone of `opcua` at `62e4918` with the three patches applied, make `patch/opcua-type-reload-cache.p0.patch` again with `patch.opcua.type-reload-cache.make` and check that the clone with the new file applied has the same diff as with the old file (sha256 `f4e790650c07025a…`); then, on a clean clone, run the dry run and the apply of the three patch files in order, the revert in reverse order with `tools/revert_patch.bash`, and a second apply (T1).
2. Set `SRC_TAG_OPCUA` and `SRC_VER_OPCUA` to `62e4918` in `configure/RELEASE`, change the `opcua` row of `docs/src/reference/module-pins.md`, and change the heading and the places of `patch/README.md` that state the pinned version; read each changed place against the pin (T4). Commit and push only under the separate commit and push authority, because the module cycle needs the commit on `origin/master`.
3. On the Rocky Linux 8.10 test machine, check out the commit of step 2 in the sandbox, build the module with the three patches (`make patch`) and with `opcua-type-reload-cache` reverted, run `e-run.bash` with the variants `ins` and `add12` (3 runs each) on both builds, then put the machine back: the source with the patches of `make patch`, the installed `iocsh.bash` with its digest of before the runs, the module rebuilt (T2).
4. Run `tools/module-check/cycle.bash opcua OPCUA <commit of step 2>` and 30 consecutive runs of the opcua fixture test on each test machine in the form of M31 / T3, with each run directory removed only with the owner's approval of its named path (T3).
5. Write the `Tested` rows of `patch/README.md`, then read every place of step 2 and the new `Tested` rows against the pin and the results (T4), record the results in T1 to T4, and commit and push them under the separate authority.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Patch | the third patch file made again with `patch.opcua.type-reload-cache.make` in a clone of `opcua` at `62e4918` with the three patches applied; then, in a clean clone at `62e4918`, `patch --dry-run --fuzz=0 -p0` and apply of the three patch files in the order of `make patch`; the revert in reverse order with `tools/revert_patch.bash`; a second apply | local | every dry run and apply ends with status 0 without fuzz and without offset, no `.orig` or `.rej` file remains after the revert, the revert leaves the clone clean, the second apply gives the same diff, and that diff has the sha256 `f4e790650c07025a…` of the clone with the file of M33 applied |
| T2 | Fault cases under Valgrind | `e-run.bash` with the variants `ins` and `add12`, 3 runs each, on the module built at the pin with `opcua-CONFIG_OPCUA` and `opcua-disconnect-type-order` only, and on the module built with all three patches | Rocky Linux 8.10 test machine, Valgrind 3.22.0 | without `opcua-type-reload-cache` the logs report `Invalid free()` or invalid reads in `clearStructure`, as at `fe20f08` (M33); with all three patches no Valgrind log names a frame of `opcua` or open62541 in an error and every IOC ends with status 0 |
| T3 | Module cycle and repeated fixture runs | `tools/module-check/cycle.bash opcua OPCUA <candidate>` and 30 consecutive runs of `verify_fixture_opcua` in the form of M31 / T3 | Debian 13 and Rocky Linux 8.10 test machines | as M33 / T4 with the three patches of `opcua` in the lists, at the commit that carries the pin |
| T4 | Documents | read every place that names the pin (`configure/RELEASE`, `docs/src/reference/module-pins.md`, `patch/README.md`) against the pin and the observed facts, once after step 2 and again after step 5 has written the `Tested` rows, and run `make -n patch` and `make -n patch.revert` | local | each place names `62e4918` where it states the pin and `fe20f08` only where it states what was observed there; `make -n patch` names the three patches in the same order as before |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-04T20:25Z | local, clones of `opcua` at `62e4918e716b69700c160019a4c07d299e980042`, the new third patch file with sha256 `28dd2ba29217c9fa273032d41591bd36a62bc78f44d341ccc4299439849a221a` | Pass: with the file of M33 (sha256 `0736dfc7c89ccda7…`) the three patches applied in order with `--fuzz=0`, the third with offsets of 14, 20 and 130 lines, and left three `.orig` backups (`ItemOpen62541.cpp`, `ItemOpen62541.h`, `SessionOpen62541.cpp`), while the revert and the second apply were clean; `make patch.opcua.type-reload-cache.make` in a clone with the three patches applied wrote the new file, which differs from the old one only in the `index` blob hashes and three hunk line numbers (same added and removed lines, same file headers); in a new clean clone the three patches then pass `patch --dry-run --fuzz=0 -p0` and apply with status 0 without offset and without a `.orig` or `.rej` file, `tools/revert_patch.bash` reverts them in reverse order with status 0 and leaves no changed file and no `.orig` or `.rej` file, and the second apply gives the same diff, whose sha256 `f4e790650c07025aae12c332f280a3988fe76839e0b5461892f51000d0d953a9` is the same as with the file of M33 | `work/tmp/pin/t1.log` (the file of M33) and `work/tmp/pin/t1b.log` (the new file) (local, not tracked) |
| T2 | 2026-12-04T21:07Z | Rocky Linux 8.10 test machine, Valgrind 3.22.0, the checkout at `dfa9c8c`; the module `opcua-62e4918` built by `make build.opcua` at 20:47Z with the three patches applied by `make patch`, and for the baseline at 21:00Z with `opcua-type-reload-cache` reverted by `make patch.opcua.type-reload-cache.revert` (the installed `libopcua.so.0.12` exports 4 symbols named `clearCachedData` with the three patches and none without) | Pass: with the three patches `m34t2-ins-1` to `-3` and `m34t2-add12-1` to `-3` (20:54Z to 20:59Z) report no Valgrind error with a frame of `opcua` or open62541 (the count of such logs is 0 in each run); the only errors are those of `read_history_range` in `libreadline.so.7.0`; in every run the IOC ends with status 0, and after the reconnection to the changed model `SIM:Udt:Int` is 42 and `SIM:Clock:Byte` changes. Without `opcua-type-reload-cache`, `m34b-ins-1` to `-3` report `Invalid free()` in `clearStructure` (`ua_types.c:1213`) and `m34b-add12-1` to `-3` report invalid reads of size 1 and 8 in `clearStructure` (`ua_types.c:1207` and `1208`), in 6 of 6 runs, as at `fe20f08` (M33). The machine was put back at 21:07Z: `make patch.opcua.type-reload-cache.apply` and the rebuild gave a library with 4 `clearCachedData` symbols, the installed `iocsh.bash` has the sha256 `3268bc2fce587c00…` of before the runs, the checkout is clean, `opcua-src` holds only the 9 files of the three patches, and no `.orig` or `.rej` file exists in it | `work/tmp/m34/t2/m34-t2-three-rocky8.log`, `m34-t2-base-rocky8.log` and `m34-t2-restore-rocky8.log`, and the logs under `~/sandbox/opcua-weak/` of the machine (`m34t2-*` and `m34b-*`) (local, not tracked) |
| T3 | 2026-12-04T22:45Z | Debian 13 and Rocky Linux 8.10 test machines, the candidate `dfa9c8c` of `origin/master` | Pass: `cycle.bash opcua OPCUA dfa9c8c` ran from 20:40Z to 20:52Z, printed `CYCLE-DONE opcua dfa9c8c` and ended with status 0. The build passed on both machines with the three patches of `opcua` in the lists (`modules/opcua -> ./opcua-62e4918`, `libopcua.so.0.12`); the patch round trip on Debian 13, which `cycle.bash` runs on the first machine only, ended `make init`, `make patch` and `make patch.revert` with `rc=0` and printed `status lines in all trees: 0`; the consumers on both machines ended with the minimal IOC exit 0, `run_all rc=0`, `FAIL lines: 0` and 39 modules inspected and agreeing; the installed trees have RPATH 0 of 103 files, findings 0 and no dependent module, and the pin `62e4918` did not move. The 30 runs of `verify_fixture_opcua` on the installed tree of the cycle (runs 931 to 960 on each machine; Debian 13 from 20:52Z to 22:18Z, Rocky Linux 8.10 from 21:07Z to 22:44Z): on both machines 30 of 30 runs have `FAIL lines: 0`, `run_all rc=0`, the first and the last `ioc sim exit status` 0 and no core file in the directory `fixture_opcua` of its log directory, and `coredumpctl list --since '2026-12-04 21:07:02 UTC'` on Rocky Linux 8.10 prints `No coredumps found.`; the Rocky library kept its 4 `clearCachedData` symbols and the installed `iocsh.bash` its original sha256 after the runs. Each run directory was removed by its literal path with the approval of the owner for the named paths, and the 60 removal logs show every directory gone | `work/tmp/m34/cycle-run1.txt`, `work/opcua-m34-cycle/`, `work/opcua-t2/summary-debian13.txt`, `work/opcua-t2/summary-rocky8.txt`, `work/opcua-t2/loop-debian13-931.out`, `work/opcua-t2/loop-rocky8-931.out`, `work/opcua-t2/t2-9nn-rm-<os>.log` and `work/tmp/m34/t2/m34-t3-coredump-rocky8.log` (local, not tracked) |
| T4 | 2026-12-04T22:45Z | local, the checkout at `dfa9c8c` with the `Tested` rows of `patch/README.md` written after T1 to T3 | Pass, read after step 2 and again after step 5: `configure/RELEASE` names `62e4918` in `SRC_TAG_OPCUA` and `SRC_VER_OPCUA`; the `opcua` row of `docs/src/reference/module-pins.md` names `62e4918` and `opcua-62e4918`; the heading of the section of the site patches of `patch/README.md` names `62e4918`; `fe20f08` remains only in the `Case` and `Tested` rows and in the `Upstream` row of the first patch, where it states what was observed or made there, and the two `Tested` rows now state the checks at `62e4918` beside them; `make -n patch` names `opcua-CONFIG_OPCUA`, `opcua-disconnect-type-order` and `opcua-type-reload-cache` in this order and `make -n patch.revert` names them in the reverse order, as before | the commands of the Method, run again on request |

##### Closure Evidence

The pin change, the heading of `patch/README.md` and the third patch file made again against `62e4918` are commit `dfa9c8c` ("Move the opcua pin to 62e4918 and remake its cache patch for it"); the row and its plan are commit `97a0659` ("Plan the move of the opcua module to upstream commit 62e4918"); the results T2 to T4, the added `Tested` sentences of `patch/README.md` and the completion are in the commit that carries this text. A fetch at 2026-12-04T20:37Z showed `origin/master` at `dfa9c8c`, the same commit as the local branch, and `git diff HEAD origin/master` printed nothing. The row has no GitHub issue. The six OS workflows are not part of the plan of this row and were not observed. The browse-path feature of the new commit, a change of the apply rules and the report to the upstream project (M32) are outside this row.

##### GitHub Projection

Title: none
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M35 - Check the offline start and the open items of the TC32 session

Origin: 441e2e0 / M35
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The real TC32 session of 2026-12-04 closed M11 / T8, M29 / T1 and G5 with limits (D55). The limits that need a second session are: (1) when the IOC starts before the unit, the initial writes of `OpenTCDetect`, `Scale`, `TCType` and `Filter` are rejected with "port not connected", and the device information records stay empty and the setting records INVALID until an IOC restart; (2) an outage with the unit powered off for hours was not run; (3) the held value was recorded for channel 0 only; (4) the diagnostics values were read once; (5) one failed command was matched to its packets; (6) the time from the power-on to the recovery is known to the minute only; (7) the build record of `measComp-1612c38` and the IOC exit status were not recorded. This row holds the second session. G6, the permission and the time of the owner of `tcmd`, is complete. The session runs on the measComp pin that carries the fix of the offline start (D61).

##### Scope

One session on the real TC32 without EXP-32 with the measComp pin that carries the fix of the offline start (D61) and the library of `uldaq-env` `5bf26d9`, with the items 1 to 7 of the proposal that was sent to `LAB-tcmd` on 2026-12-04 and item 8, which was sent on 2026-12-14, each run only if the owner of `tcmd` agrees: (1) the IOC started with the unit off and then the unit powered on, recording whether the device information and setting records fill without a restart, which initial writes are rejected, and what remedy is needed; (2) the unit powered off for hours with the IOC running, recording the severity counts of all 32 channels, the retry gaps and the recovery without a restart; (3) the held value of at least two channels besides channel 0 every 2 s through a loss, and a sensor removal on one of them; (4) the diagnostics values at the start, during each loss and at the end, with times; (5) a packet capture across several consecutive failed polls and failed connections, with each `err=7` and `err=98` log line matched to its first packet; (6) the power-on time to the second with a second clock reading; (7) the build records of `measComp` and ULDAQ copied into the evidence at test time, and the IOC exit status; (8) an offline start with the unit left holding a thermocouple type and an open detection that differ from the record values of the session database (with the site database of `tcmd` described below, whose record values are type K and open detection Enable, that is another type such as J and open detection Disable; where autosave is on, the record values are those of the autosave file, which are read before the session), recording from a packet capture or a read of the settings of the unit whether the first connection overwrites them; the settings that the unit holds before the test are noted first and restored after it, and the means is the one that `LAB-tcmd` named on 2026-12-14 and that prepared the start tests of 2026-12-07: the IOC of `tcmd` with the database as installed is started with the unit on, the records `TCType` and `OpenTCDetect` are written with `caput`, and the IOC is stopped before the test; where that IOC autosaves `TCType`, the values written for the test must not stay in its autosave file, or the record values of the next start equal the stored settings and the test shows no overwrite, so the record values are restored in the autosave file before the offline start; the settings are read from the unit itself by a read-only C program of `LAB-tcmd` that calls the ULDAQ function `ulAIGetConfig` (the program has no name here and is not tracked), which runs only while no IOC is connected, so the IOC is stopped before each such read; the same means restores the noted settings, and each write to the unit needs the agreement of the owner of `tcmd`. The session of the fork named item 8 and three points of method on 2026-12-14, and the owner added them on that day: in item 1 the evidence is the values and alarms of the records `ModelName`, `ModelNumber`, `FirmwareVersion`, `UniqueID`, `ULVersion`, `DriverVersion` and `PollSleepMS` and of the `Scale` and `Filter` of each channel, together with the field CNCT of the asyn record of the port, because the driver prints no log line for the fix and the readback of `TCType` and `OpenTCDetect` is the cache of the driver; in items 1 and 4 the log is read for an `err=107` line and a line of the return to normal about 14 s after the write of the open detection; in item 6 the delay from the power-on to the first filled record is recorded against the retry rule of the driver (5 s for the first 3 failures, then the larger of 5 s and 10 times the attempt time, up to 60 s). The open detection belongs to the bank of 32 channels, so the database of the session gives all 32 channels the same VAL of `OpenTCDetect`. The site database of `tcmd`, as `LAB-tcmd` read it from the `tcmd` tree on 2026-12-14 (not run), loads the asyn record of the port and site copies of the two reconnect templates: `measCompTemperatureInReconnect-alsu.template` for each of the 32 channels and `measCompDeviceReconnect-alsu.template` for the port, copied from the fork at `ee5428e`, where the two templates have the same git blobs as at `c5f4c30` (`gh api` of the fork, read on 2026-12-14); its record names begin with `_` (`_$(P)$(R)ConnectTrigger`, `_$(P)DeviceConnectTrigger`). It gives `TCType` the VAL 1 (type K) on all 32 channels with PINI YES and autosave, and writes Enable to `OpenTCDetect` once at the start through a record `_$(P)$(R)OpenTCDetectInit` on all 32 channels. A change of that database after `c5f4c30` is installed is the decision of the owner of `tcmd` and is not made. The owner added two things on 2026-12-24 (2026-12-23 PST) from the list of missing tests of `LAB-measComp`. In item 2 the resident memory of the IOC process is read at the start, once an hour and after the recovery. Item 9 is new: with the four temperature output records loaded with PINI NO, the writes of the thermocouple type and of the open detection that reach the unit are counted in a packet capture at an IOC start with the unit on, at an IOC start with the unit off and the first connection, and at a recovery after a power cycle, followed by one `caput` of the value that a `TCType` record already holds. Item 9 needs a test copy of the site database with PINI NO on `TCType`, `OpenTCDetect`, `Scale` and `Filter`, the VAL 1 on `OpenTCDetect`, and without the record `_$(P)$(R)OpenTCDetectInit`, because that record writes the open detection a second time at a start; the owner of `tcmd` decides whether it is made, and it needs the packet capture. The results are recorded here with local times and without host names or addresses.

Out of scope: a change of measComp or of the `tcmd` templates (a result that shows the offline start needs a fix is a finding that needs a decision of its own), E-TC devices, a unit with EXP-32, and the alarm configuration write (`uldaq-env#4`).

##### Completion Criteria

- The offline start is run, and the records of the device information and of the settings, the rejected initial writes and the remedy are recorded.
- The outage with the unit powered off is run for the duration that the owner of `tcmd` allows, and its duration, the severity counts of the 32 channels, the retry gaps, the memory readings of the IOC process and the recovery are recorded.
- The held value of at least two channels besides channel 0 is recorded through a loss, and the diagnostics values at the start, during each loss and at the end.
- Several consecutive failed polls and failed connections are matched to their packets, and the durations are recorded.
- The power-on time to the second, the second clock reading, the two build records and the IOC exit status are recorded, or an item is recorded as not recorded with the reason.
- The offline start with stored settings that differ from the record values is run and the settings of the unit after the first connection are recorded, or it is recorded as not run with the reason.
- The counts of item 9 at the two starts and at the recovery are recorded, or it is recorded as not run with the reason.

##### Dependencies And Decisions

D55, D61 and D64 apply. M11 and M29 are complete and supplied the first session. G6 is complete (2026-12-08). The row was Deferred by D61 (2026-12-09) until the measComp pin that carries the fix of the offline start was chosen; D64 (2026-12-10) names `c5f4c30` as the candidate pin, opens M40 for the move and returns the row to Not started, and the session runs on the pin that M40 lands. The cycle runs on the tree of the Base pin `tags/R7.0.10` and does not wait for M7 or M8 (D39). D68 (2026-12-16) moves the Base pin in M7. D69 (2026-12-17): the session runs on a tree of the Base pin `tags/R7.0.10`, as the baseline M38 did, also when M7 lands before it, so the tree of the session is not rebuilt from a commit that holds M7 before the session; the draft of revision 3 of the checklist (`work/checklist-m35-tc32-r3-draft.md`, untracked) holds a line for the Base version of the tree in its identity table since 2026-12-17. `LAB-tcmd` answered on 2026-12-17, read from the installed tree: the tree was installed from `0752183b` of this repository (the `git version` line of its `.versions` file, time stamp 20261106-103723), which is the tag `1.5.0` and pins `tags/R7.0.10` (`git rev-parse '1.5.0^{commit}'` and `configure/RELEASE` at that commit, read here on 2026-12-17); the build records of the four measComp builds in the tree (`c38974e`, `1612c38`, `f95e8a3` and `8963799`) hold `base=7.0.10`; and the tree holds no measComp `c5f4c30` yet. `LAB-EPICS-env` installs modules into that tree, not `LAB-tcmd`: the build of `c5f4c30` for the session is made against the Base of that tree, from a commit of this repository that does not hold M7, and its build record is read for `base=7.0.10` before the first start (section 1 of the checklist). `LAB-EPICS-env` was told of the Base move on 2026-12-18, before the push of M7: it builds measComp `c5f4c30` for the lab tree from a commit of this repository between `1149ef0` and `1bdbf90`. It answered on that day that its checkout is at `8c330ad`, behind `1149ef0`, with a local change of `configure/RELEASE` (measComp at `8963799`), and that it builds nothing until its owner decides how the checkout reaches such a commit. It is told before M7 is pushed (step 6 of the plan of M7).

D76 (2026-12-23) moves the session to measComp `1f3d7ad`, which M44 moved the pin to on 2026-12-24 (2026-12-23 PST), and every place of this row and of the draft checklist that names `c5f4c30` as the measComp of the session means `1f3d7ad` from that day; step 2 of the Implementation Plan writes it into the checklist. A checkout of a commit from `1149ef0` to `1bdbf90` pins `c5f4c30` itself, so the build for the session sets the two measComp variables on the `make` command line, and `VENDOR_ULDAQ_PATH` to the directory of the uldaq build of the lab tree; the commands are in the Closure Evidence of M44. `1f3d7ad` no longer writes the thermocouple type and the open detection from the driver at a connection: the records of the reconnect template write them. The site database of `tcmd` loads that template for each channel (Scope), so by reading the settings are still written; its site copies come from `ee5428e`, before the PINI of the four temperature output records became the macro `$(PINI=YES)`, and with PINI YES each of the four records is written twice at an IOC start with the unit on. Whether `tcmd` sets PINI to NO is the decision of its owner. `LAB-tcmd` and `LAB-EPICS-env` were told of the new measComp on 2026-12-23. The items, the date, the window, the power-off and the executor were not agreed on that day.

Answers of 2026-12-24: `LAB-tcmd` reported the decisions of its owner. All items 1 to 9 may run, with the memory readings of item 2 and the test copy of the database for item 9; the settings that item 8 changes are restored at the end. The IOC may load `measComp-1f3d7ad`: the local release file of `tcmd` names it, and `tcmd` is not built again yet. The packet capture is allowed, and the owner of `tcmd` starts it. `LAB-tcmd` runs the IOC, the power through the PDU outlet, the readings and the evidence files; a person at the unit removes and refits the sensor of item 3. The power-off is allowed, but its longest time and the number of times are open; `LAB-tcmd` proposed at most 3 hours once for item 2 and about 2 minutes each time for the items 1, 6 and 9. The date and the window are open. `LAB-tcmd` sends one more notice when the open points are set. `LAB-EPICS-env` reported that `1f3d7ad` is installed in the lab tree (Closure Evidence of M44).

Session of 2026-12-24: the owner of `tcmd` let `LAB-tcmd` start without a fixed date, so the session ran on the same day. The results below are the report of `LAB-tcmd`; its files (62, with a list of sha256 sums) stay on its side and were not read here. Two short runs from 23:34Z to 23:41Z (15:34 to 15:41 PST) added readings that the first runs did not take. The long outage ran before the sections 5 and 6 of the checklist. After the session `tcmd` was built against `f95e8a3` again, the unit held the settings noted before the session, and the owner of `tcmd` decided on 2026-12-24 PST that no normal IOC has to run on this unit.

Remaining run, decided by the owner on 2026-12-24: M35 stays In progress until these parts are run. (1) The diagnostics records are in the measComp module, in `db/TC32Network.substitutions` (cold junction of the 32 channels, and rejection frequency, calibration table and calibration dates of bank 0); the site database does not load that file, so the session had none of them, although the earlier read-only sessions of `tcmd` loaded it from a scratch startup. (2) The sensor is switched off by a write to the driver parameter `TEMPERATURE_SENSOR` (1073741824 is disabled, 2 is thermocouple) instead of being removed by hand; this shows a disabled input and not an open one. (3) The packet capture runs through an outage of 3 h. A second clock is not needed, because the power switch and the IOC use the clock of one host. The three parts ran on 2026-12-24 PST, with the permission of the owner of `tcmd`, who also put the diagnostics records into the default database of `tcmd`.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-14, the owner in chat, for the plan and the checks as written here; the owner accepted the plan a first time without item 8, the three points of method and T4, added them, and accepted it again with them on the same day; on 2026-12-24 (2026-12-23 PST) the owner in chat added item 9, the memory reading of item 2 and T5
Implementation Authorization: 2026-12-14, the owner in chat, for the same plan, given again on the same day after the addition, and on 2026-12-24 (2026-12-23 PST) for the addition of that day; each item of the session runs only if the owner of `tcmd` agrees (Scope)
Superseded Plan Artifacts: none

1. Agree the list of items and the date with the owner of `tcmd` through `LAB-tcmd`; G6 covered the session of 2026-12-08 only. The request went to `LAB-tcmd` on 2026-12-14 in two messages, the second with item 8 and the request for one notice when the agreement is complete; neither of the two was answered on that day. A third message of the same day asked by what means the unit is given the other settings of item 8 and how they are read back from the unit, and a fourth asked whether the database of the session loads the asyn record of the port and the two reconnect templates; `LAB-tcmd` answered both on that day (Scope). The questions were sent again on 2026-12-23, and item 9 and the memory reading of item 2 on 2026-12-24 (2026-12-23 PST); the questions were sent once more on 2026-12-24, and `LAB-tcmd` answered on that day (Dependencies And Decisions). The session then ran on that day without a fixed date.
2. Revise `work/checklist-t8-tc32.md` (untracked) into a revision 3 for the agreed items and send it to `LAB-tcmd` before the session. The revision is written on 2026-12-24 (`work/checklist-m35-tc32-r3-draft.md`, untracked) and went to `LAB-tcmd` on that day, without a confirmation that it was read. It needs five power-offs: one long for item 2 and four short ones for the items 1, 8 and 9.
3. Run the session with `LAB-tcmd`, read the IOC log from the start, and copy the build records at test time. The session ran on 2026-12-24, and its remaining parts from 2026-12-24T23:51Z to 2026-12-25T03:12Z (15:51 to 19:12 PST).
4. Record the results in T1 to T5.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Pair, real device | the IOC with the committed database started with the unit off, then the unit powered on; the device information records, the setting records and the log lines of the initial writes read until the IOC is restarted; the field CNCT of the asyn record and the lines `err=107` and return to normal after the write of the open detection | a real TC32 | the records and the rejected writes are recorded, with the remedy that is needed |
| T2 | Pair, real device | the unit powered off for hours with the IOC running; the severity counts of the 32 channels, the log lines and the resident memory of the IOC process read throughout | a real TC32 | the 32 records are INVALID during the outage, the retry gaps and the memory readings are recorded, and the records are valid again after the power-on without a restart |
| T3 | Pair, real device | the observer records two further channels, the diagnostics records and a packet capture; the clock, the build records and the exit status are copied | a real TC32 | the items 3 to 7 of the Scope are recorded or marked not recorded with the reason |
| T4 | Pair, real device | the settings of the unit noted, then the unit set to a thermocouple type and an open detection that differ from the record values (Scope, item 8) by the means of item 8 of the Scope, the IOC started with the unit off, then the unit powered on; the settings of the unit read after the first connection from a packet capture, or from the unit with the IOC stopped first; the noted settings restored at the end | a real TC32 | the settings that the unit holds after the first connection are recorded, and whether they are the record values; the unit holds the noted settings again |
| T5 | Pair, real device | item 9 of the Scope: the packet capture of an IOC start with the unit on, of an IOC start with the unit off and the first connection, of a recovery after a power cycle, and of one `caput` of the held `TCType` value, with the test copy of the database | a real TC32 | each start and the recovery carry 32 type writes and 32 open detection writes, and the `caput` carries one type write |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-24T10:09Z (02:09 PST) and 23:39Z to 23:41Z (15:39 to 15:41 PST) | the real TC32 of the lab without EXP-32; `tcmd` with measComp `1f3d7ad` on EPICS Base 7.0.10 and the library of `uldaq-env` `5bf26d9` | Pass | as reported by `LAB-tcmd`: the IOC started with the unit off held 32 channels INVALID; the first valid update came 26.0 s after the power-on command, then all 32 channels were NO_ALARM without an IOC restart; no `err=107` line in any log; the log holds 32 rejected initial writes ("port ... not connected") for each of `TCType`, `OpenTCDetect`, `Scale` and `Filter`. A second offline start read the records: before the power-on `ModelNumber` and `PollSleepMS` and the `Scale` and `Filter` of 32 channels were INVALID, and `ModelName`, `FirmwareVersion` and `ULVersion` were empty; `CNCT` was 1 at 27.1 s after the power-on command, and 30 s later, in the same IOC process, `ModelName`, `ModelNumber`, `FirmwareVersion`, `UniqueID`, `ULVersion`, `DriverVersion`, `PollSleepMS` and the `Scale` and `Filter` of 32 channels were filled and NO_ALARM. No remedy is needed. The load check gave 33 `ConnectTrigger` and 33 `ConnectReapply` |
| T2 | 2026-12-24T10:11Z to 13:11Z (2026-12-24 02:11 to 05:11 PST) | the real TC32 of the lab without EXP-32; `tcmd` with measComp `1f3d7ad` on EPICS Base 7.0.10 and the library of `uldaq-env` `5bf26d9` | Pass | as reported by `LAB-tcmd`: unit off for 10799.7 s; 32 of 32 channels INVALID with the last values held; all 32 NO_ALARM between 6.3 s and 8.4 s after the power-on command, with the same IOC process; log with 1 `err=7` line and 346 `err=98` lines, the first two gaps 5.1 s, and after the third failure 30.2 s to 32.5 s, mean 31.4 s; resident memory 25808 kB before, 25828 kB at each hour and 25832 kB after the recovery. The second outage of 3 h, 2026-12-25T00:01Z to 03:01Z (2026-12-24 16:01 to 19:01 PST), gave the same result: 32 channels INVALID at 1 h, 2 h and before the switch-on, `CNCT` 1 about 16 s after the power-on command and 32 channels NO_ALARM in the same IOC process, 346 `err=98` lines, and resident memory 25932 kB before, 26188 kB just after the power-off and 26232 kB from 1 h to the end |
| T3 | 2026-12-24T10:09Z to 23:41Z (02:09 to 15:41 PST), and the remaining parts 2026-12-24T23:51Z to 2026-12-25T03:12Z (15:51 to 19:12 PST) | the real TC32 of the lab without EXP-32; `tcmd` with measComp `1f3d7ad` on EPICS Base 7.0.10 and the library of `uldaq-env` `5bf26d9` | Pass | as reported by `LAB-tcmd`: the channels 15 and 31 besides channel 0 read every 2 s through the outage; the build records name `1f3d7ad954257f0497cb2ee3db68de0577bd6f25` with `base=7.0.10` and `5bf26d9a87095b2beb8ac6d981fe9db24dcf2a13`; every IOC stop had exit status 0 and no core file; the power-on commands are known to 0.01 s. The remaining parts: (diagnostics) before the second outage of 3 h the cold junction of 32 channels was NO_ALARM (27.7 C on channel 0), the rejection frequency 60 Hz, the calibration table Factory and both calibration dates "Thu Mar 11 03:38:19 2021"; at 1 h, 2 h and before the switch-on the 32 cold junction records, the rejection frequency and the table were INVALID and the dates kept their value; after the recovery all were NO_ALARM without a restart; (sensor) channel 31 switched off by `TEMPERATURE_SENSOR` for 2 min read -11111 with a MAJOR alarm, the other 31 channels stayed NO_ALARM, and channel 31 was valid again about 4 s after it was switched on; (capture) the capture ran from before the power-off through the outage, which held one `err=7` line, because the driver disconnects after the first failed poll, and 346 `err=98` lines; the `err=7` came 3.06 s after the first packet of its poll, and the first eleven `err=98` came 3.02 s to 3.23 s after the first packet of their attempts. The sensor was not removed by hand and there was no second clock (Dependencies And Decisions). Failed commands matched in the earlier capture of the power cycle of T5: `err=7` at 2.99 s after the first packet of its poll, and two `err=98` at 3.06 s and 3.11 s after the first packet of their attempts; the next attempt connected. In the starts with the unit off a failed attempt sends four discovery packets one second apart and logs "Device connection failed" after about 4.1 s; one such line has no packet in the 4 s before it. In an added loss of 2 min `PollTimeMS` was 53.9 before, 53.6 at 40 s and at 100 s, and 53.2 after, and the model records, `Scale` and `Filter` of channel 0 kept their values |
| T4 | 2026-12-24T22:31Z (2026-12-24 14:31 PST) | the real TC32 of the lab without EXP-32; `tcmd` with measComp `1f3d7ad` on EPICS Base 7.0.10 and the library of `uldaq-env` `5bf26d9` | Pass | as reported by `LAB-tcmd`: the unit held type J on 32 channels and open detection mode 1 (Disable) on its first bank; the IOC started with the unit off, `CNCT` was 1 at 25.1 s after the power-on command, and the capture holds 32 type writes and 32 open detection writes in that connection; after the IOC stop the unit held type K on 32 channels and mode 2 on both banks, which are the record values and the settings noted before the session, so no restore was needed |
| T5 | 2026-12-24T22:30Z to about 23:30Z (2026-12-24 14:30 to about 15:30 PST) | the real TC32 of the lab without EXP-32; `tcmd` with measComp `1f3d7ad` on EPICS Base 7.0.10 and the library of `uldaq-env` `5bf26d9` | Pass | as reported by `LAB-tcmd`, type writes and open detection writes in the capture, no packet sent again: IOC start with the unit on 32 and 32; start with the unit off and first connection 32 and 32; recovery after a power cycle of about 9 s 32 and 32; one `caput` of the held `TCType` value 1 and 0. The test copy of the database had PINI NO on the 128 records, VAL 1 on `OpenTCDetect` and no `OpenTCDetectInit` record |

##### Closure Evidence

- Results: T1 to T5, as `LAB-tcmd` reported them on 2026-12-24. Its files stay in the `tcmd` checkout; sha256 of the main ones: the second offline start `7ff855162458c47cd718bd25c94c71e410ef3aac6ff20916058467126d318e47`, the packet capture of T4 and T5 `626ef1b0670779bb06b0be2552a0fd9879ac88a10ffb1f5988fab3d8e97bf66a`, the write counts `d7e2f30b410038706c90ae993a6b1a206eb0b454edc2f0d22f146110b492d596`, the readings of the first outage of 3 h (T2) `4099149d2cbd5b877386bb6721b0379d40c588828e13ef368759a0242b77b9a5`. The packet capture of the second outage of 3 h (T3) is a file of its own, `23ab5c45fc43efc7775f5e2aef11c28deb2f4a67da5ca5260540284121f050b0`.
- Criterion of the failed commands: a run of consecutive failed polls does not occur with this driver, because it disconnects at the first failed poll and then only tries to connect again (`drvMultiFunction.cpp` at `1f3d7ad`, read here). Matched to their packets were therefore one failed poll and the failed connections after it in each of two losses: two connections in the power cycle of T5 and eleven in the second outage of 3 h.
- Unit after the session: type K on 32 channels and open detection enabled on both banks, as noted before it. `tcmd` is built against `f95e8a3` again, and no IOC of `LAB-tcmd` is connected to the unit; none has to run (Dependencies And Decisions).
- Observation for the fork: `PollTimeMS` kept its last value without an alarm through the outage. `setInputStatus` of `drvMultiFunction.cpp` at `1f3d7ad` marks the inputs at a lost connection and does not include that parameter (read here). It is a duration and not a measured temperature.
- Observation for a site database: with SCAN "1 second" the cold junction records kept their last value without an alarm for more than 4 s after the loss and then showed a SCAN alarm; with SCAN "I/O Intr", as in the module file, `Ti0ColdJunction` turned INVALID together with `Ti0`. `tcmd` uses "I/O Intr" since that check.

#### M36 - Move pvxs to 1.5.4 on EPICS Base R7.0.11

Origin: 441e2e0 / M36
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

pvxs is pinned to `tags/1.5.3`. The upstream tagged 1.5.4 (`0512b148c`) on 2026-12-06 and published its GitHub release on 2026-12-07; it holds 13 commits and 18 changed files after 1.5.3 (`gh api repos/epics-base/pvxs/compare/1.5.3...1.5.4`, observed 2026-12-07). Both pvxs carry patches of this repository, `1.5.3-01-7176098-single-put-marked-value` and `1.5.3-02-96345dd-tcp-listener-backlog`, name upstream commits that are in 1.5.4 (the compare of each commit with 1.5.4 reports 1.5.4 ahead by 10 and by 9 commits). The other changes are the bundled libevent 2.2.2, the snapshot of the network interfaces in `UDPManager`, the exception that `config` throws again when a non-empty address list expands to an empty one, the removal of `split_addr_into`, and documentation and CI. The restored exception and the removal of `split_addr_into` come with the commits `d23de00` and `a9f8b7b`, a pair that the carry review of release 1.5.0 deferred because the parsing of addresses moves to a later point and a malformed name server token of the environment then reaches the client (D58, T6). The builds of this repository link pvxs against the system libevent: the build passes an empty `LIBEVENT`, Rocky Linux 8.10 holds `libevent-2.1.8-11.el8_10`, Rocky Linux 10.3 holds `libevent-devel-2.1.13-1.el10_2`, and the installed `libpvxs.so` of Debian 13 needs `libevent_core-2.1.so.7`, so the bundled libevent is not used. The owner decided on 2026-12-07 to move pvxs now on the Base `tags/R7.0.10` and to wait for the Base move (D57). On 2026-12-21 the runtime check was repeated on the Base of the 7.0.11 tree: pvxs 1.5.4 still aborts (status 134) on a malformed name server token and ends with a segmentation fault (status 139) on an address list without a valid entry, with a record that has a pva link, while pvxs 1.5.4 with the upstream commits `70e3c0a` and `1db6f24` applied, and the upstream `master` at `291e2d0`, do neither (Verification Results, the second T6). D71 (2026-12-21) returns the row to Not started on that basis: the pin moves to 1.5.4 and those two commits are carried. D75 (2026-12-22) adds `340fecb` as the third carry patch.

##### Scope

Set `SRC_TAG_PVXS` to `tags/1.5.4` and `SRC_VER_PVXS` to `1.5.4` in `configure/RELEASE`, following `docs/procedures/module-bump-procedure.md`. Retire `patch/1.5.3-01-7176098-single-put-marked-value.p0.patch` and `patch/1.5.3-02-96345dd-tcp-listener-backlog.p0.patch` (`git rm`) with their entries in `patch/README.md`; the rule `patch.pvxs.commit.apply` stays and finds the three `1.5.4` files added below. Bring `docs/src/reference/module-pins.md`, `docs/maintainer/concepts/upstream-patch-carry.md`, `patch/README.md`, the sample output of `docs/src/procedures/set-up-shell.md`, and the two loader suite scripts that name the installed `pvxs-1.5.3` (`examples/iocsh/tests/verify_elf_inspection.bash` and `verify_failure_diagnostics.bash`) to 1.5.4, and add one entry under `### Unreleased` in `ChangeLog.md`. D59 deferred the move and D71 returns the row to Not started with the release 1.5.4. Add three carry patches on 1.5.4 for the upstream commits `70e3c0a` (client: skip name servers that do not resolve), `1db6f24` (demote an empty address list from an error to a warning) and `340fecb` (ioc: mitigate incomplete initialization of pvalink, adopted by M43, D75), applied in that order; `70e3c0a` precedes `1db6f24` because the test hunk of `1db6f24` needs the context of the test hunk of `70e3c0a`, named `patch/1.5.4-01-70e3c0a-skip-unresolved-name-servers.p0.patch`, `patch/1.5.4-02-1db6f24-empty-address-list-warning.p0.patch` and `patch/1.5.4-03-340fecb-pvalink-null-lset.p0.patch` by the naming rule of `docs/procedures/upstream-fix-carry-procedure.md`, with their rows in the pvxs carry table of `patch/README.md` and the rule `patch.pvxs.commit.apply` finding them. The numbers 01 and 02 were fixed first (D71), so `340fecb` takes 03, which departs from the merge order of the naming rule and is recorded in the decision record of M43 (`docs/pvxs-carry-1.5.4.md`), and the apply order of any two patch files that touch the same source file is verified by a dry-run. The bundled libevent 2.2.2 of 1.5.4 stays unused, as the builds link the system libevent.

Out of scope: the Base move and M8, any carry patch for 1.5.4 other than the three named (the other upstream commits after 1.5.4 are the survey of M43), a GitHub issue until the owner opens one, and the records of release 1.5.0 (`docs/source-inventory-1.5.0.tsv` and `docs/archive/`).

##### Completion Criteria

- `SRC_TAG_PVXS` is `tags/1.5.4`, `SRC_VER_PVXS` is `1.5.4`, the two `1.5.3` carry patches are removed, the three `1.5.4` carry patches for `70e3c0a`, `1db6f24` and `340fecb` are added with their rows in `patch/README.md`, and `make patch` and `make patch.revert` are clean on a fresh clone.
- The module cycle passes on both test machines, and the whole loader suite passes on both with pvxs 1.5.4 installed.
- A search of the tracked files for `1.5.3` outside `docs/archive`, `docs/source-inventory-1.5.0.tsv`, the decision record `docs/pvxs-carry-1.5.4.md` and the register finds only two lines that record history: the 1.5.0 entry of `ChangeLog.md`, and the sentence of `docs/procedures/upstream-fix-carry-procedure.md` that tells the retirement of the 1.5.2 track at the 1.5.3 bump. Every other line names `1.5.3` as the pvxs pin or as the label of a pvxs patch, and has moved to 1.5.4 or is gone. The book builds.
- With pvxs 1.5.4 and its three carry patches installed on the Base 7.0.11, a malformed name server token and an address list without a valid entry neither crash nor hang the client tool `pvxget` beyond its timeout and neither abort nor crash the IOC `softIocPVX`, and the IOC prints `All initialization complete` in every case, with or without a pva link record.
- The six Linux workflows pass on the pushed candidate, and `ChangeLog.md` holds the entry.
- The upstream test `testconfig` passes on 1.5.4 with the three carry patches, and the effect of `340fecb` alone is recorded (T7).
- `docs/pvxs-carry-1.5.4.md` holds the results of the checks, and the Completion review of the carry procedure is recorded with every finding resolved.

##### Dependencies And Decisions

D50 applied when the item was planned: Base stayed at `tags/R7.0.10`, so the item did not wait for M7 or M8, as M9 and M27 did not; D68 moved the Base, and M7 and M8 are Complete (2026-12-19), so the item runs on the Base `tags/R7.0.11`. D57 (2026-12-07) opens it. D59 (2026-12-07) defers it: the runtime check T6 of D58 failed for `softIocPVX`, and the row waits for an upstream pvxs release that fixes it. D62 (2026-12-09): the crash with the address list is reported as `epics-base/pvxs#239`, and the abort on a malformed name server token is fixed on the upstream `master` by `70e3c0a` (`epics-base/pvxs#238`), in no release yet. D67 (2026-12-14): the crash is fixed on the upstream `master` by `1db6f24`, in no release yet, and the owner leaves the observation of the re-test to the upstream maintainer. D68 (2026-12-16) moves EPICS Base to `tags/R7.0.11` in M7, and D71 (2026-12-21) returns the row to Not started on the Base `tags/R7.0.11`: the title, the Scope and the checks of this detail are brought to that Base. D71 replaces the condition of D59 (an upstream pvxs release that fixes the two stops) with the carry of the two upstream commits that fix them, `70e3c0a` (the abort, D62) and `1db6f24` (the crash, D67), on 1.5.4; D59 stays as it was written. The repeat of T6 on the Base of the 7.0.11 tree is the evidence for D71. M43 surveyed the commits after 1.5.4 and adopted `340fecb` (its stage 5), and D75 (2026-12-22) places its patch in this item beside the two of D71; this item carries only these three. Owner decisions of 2026-12-22 (2026-12-21 PST), at the plan review: the checks on the test machines run in the sandbox `~/sandbox/m43` that M43 / T3 built, because the tree in `~/sandbox` was built before the four Base carry patches of `2bc8de7`; T7 is added, which runs the upstream test `testconfig` and shows the effect of `340fecb` alone; the Completion review of the carry procedure and the update of `docs/pvxs-carry-1.5.4.md` are steps of the plan; and T5 names the six Linux workflows, with the known failure of the macOS workflow (D70) outside them. Owner decision of 2026-12-22 (2026-12-21 PST), after the push of the change: T6 runs on pvxs 1.5.4 with its three carry patches only, without a baseline run on pvxs 1.5.3, because the T6 row of 2026-12-21 already shows that 1.5.3 starts in all five cases with a pva link record on Base R7.0.11; every case must pass on 1.5.4 by itself. The two test machines are valid until 2026-12-25T08:00Z (2026-12-25 00:00 PST); this is not a gate of this repository.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-22 (2026-12-21 PST), the owner in chat, for the plan with the changes of the plan review (Dependencies And Decisions), and on the same day for the plan without the run on pvxs 1.5.3
Implementation Authorization: 2026-12-22 (2026-12-21 PST), the owner in chat, for the edit of the pin, the patches and the documents and for the checks; each commit and each push needs its own delegation
Superseded Plan Artifacts: the plan accepted on 2026-12-07 (steps 1 to 7 naming pvxs 1.5.4 on the Base `tags/R7.0.10` and no carry patch), whose implementation authorization of the same day ended with D59; its Test Plan and its Verification Results T1 and T6 stay as the record of that plan

1. Verify the repository-side claims: the pin and version lines, the patch family `1.5.3-*` and the rule `patch.pvxs.commit.apply`, the entries of `patch/README.md`, the documents and suite scripts named in Scope, and every other tracked file that `git grep -n -F '1.5.3'` finds for pvxs (stage 2 of the procedure).
2. Read the findings that exist: T1 of the first plan (stages 1 to 4 for 1.5.3..1.5.4, D58, kept in `work/pvxs-bump-20261207/`) and the survey of the commits after 1.5.4 (`work/pvxs-carry-154/`: `70e3c0a`, `1db6f24` and `340fecb` apply on the 1.5.4 source, and 1.5.4 with the three applied in that order builds against the Base of the 7.0.11 tree). The decision IN is D71, with D75; a finding that speaks against it goes to the owner before step 3.
3. After the acceptance and the explicit authority to edit the pin: edit `configure/RELEASE`, `git rm` the two `1.5.3` patches and their rows, generate the three `1.5.4` carry patches by the rules of `docs/procedures/upstream-fix-carry-procedure.md` (Patch generation: a no-prefix p0 diff of each upstream commit against the 1.5.4 source, a clean forward and reverse dry-run, the apply order `70e3c0a`, `1db6f24`, `340fecb`) and add their rows to `patch/README.md`, bring the documents and the two suite scripts of Scope and the statements of `docs/pvxs-carry-1.5.4.md` on the pin to 1.5.4, add the ChangeLog entry, run T7 on the local host, and push the commit, because the cycle checks out the candidate from origin.
4. In the sandbox `~/sandbox/m43` of both test machines, run the module cycle with `tools/module-check/cycle.bash` and `GUEST_SANDBOX` set to that sandbox (T2).
5. Run the whole loader suite on both machines on the installed tree of T2 (T3).
6. Run the runtime check of the malformed name server token and of the address list without a valid entry with `pvxget` and with `softIocPVX`, on the installed tree of T2 (pvxs 1.5.4 with its three carry patches) (T6). When a case fails, run it on pvxs 1.5.3 on the same machine for comparison and report it to the owner.
7. Search for the old version, read the changed documents and build the book (T4); observe the six Linux workflows on the pushed candidate (T5).
8. Write the results of the checks on the test machines into the Verification section of `docs/pvxs-carry-1.5.4.md`, then run the Completion review of `docs/procedures/upstream-fix-carry-procedure.md`: one third-person review of the patch result and one second-person review of the resulting documents, both called by the owner, with the disposition of every finding recorded in this detail before it is closed.

State of the steps: steps 1 to 3 are done, with the change in commit `dc805a4` on `origin/master`, and steps 4 to 7 are done, with T2 to T6 passed (2026-12-22 (2026-12-21 PST)). Step 8 is done: the results are written, and the Completion review ended with every finding resolved. The landing evidence is in Closure Evidence.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Survey | stages 1 to 4 of `docs/procedures/module-bump-procedure.md` for pvxs: `tools/update-release.bash check`, the git inspection of the upstream refs, the reverse-dependency search of the sources and of the installed tree, and `git diff --stat 1.5.3..1.5.4` with the header and Makefile diff | local checkout and an installed tree | the findings are recorded in `work/pvxs-bump-20261207/`, every changed header is judged for symbol removal and signature change against each consumer, and the maintainer decides IN |
| T2 | Module cycle | `GUEST_SANDBOX='~/sandbox/m43' tools/module-check/cycle.bash pvxs PVXS <candidate> '' work/pvxs-154/cycle`, with an empty site checkout argument, because that sandbox holds no site module checkout, and a new log directory, because the default `work/pvxs-bump` holds logs of an earlier run and the tool does not overwrite a log; the site modules are not part of this check | Debian 13 and Rocky Linux 8.10 test machines | every row passes with `rc=0`: the build, the patch round trip with the three `1.5.4` carry patches applied and reverted, the consumers, `make check.deps`, `make check.env` and the reverse-dependency search |
| T3 | Loader suite | `tools/module-check/guest-suite.bash` with every script on the installed tree of T2, with the two edited scripts | Debian 13 and Rocky Linux 8.10 test machines | `run_all rc=0` and `FAIL lines: 0` on both, with the counts of the Expected results table of `examples/iocsh/tests/README.md` |
| T4 | Documents | `git grep -n -F '1.5.3'` over the tracked files outside `docs/archive`, `docs/source-inventory-1.5.0.tsv`, the decision record `docs/pvxs-carry-1.5.4.md` and the register, read for pvxs, and `mdbook build docs` | local checkout | the search finds only the two history lines of the Completion Criteria, every other hit has moved to 1.5.4 or is gone, and the book builds without a warning |
| T5 | CI | the pushed candidate | the six Linux workflows (Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04) | all end with success; `macOS installed IOC` is outside the six and is expected to fail only on `verify_fixture_seq_program` (D70), and any other failed check of it goes to the owner |
| T6 | Runtime | `pvxget -w 3 <pv>`, and `softIocPVX -d <db>` with a record whose input link is `{pva:"<pv>"}` and with a database that has no pva link, each with `EPICS_PVA_NAME_SERVERS` set to a malformed token, to a malformed token beside a valid address, and with `EPICS_PVA_ADDR_LIST` set to tokens that are all invalid (the IOC is told `exit` on its standard input), started in a shell that sourced the setup script of the tree; each run is kept with its exit status and its log | the installed tree in `~/sandbox/m43` of the Debian 13 and Rocky Linux 8.10 test machines after T2 (pvxs 1.5.4 with its three carry patches) | on pvxs 1.5.4 with its carry patches no run of `pvxget` or `softIocPVX` ends with a signal or an abort or runs past its timeout, and `softIocPVX` reaches `iocRun: All initialization complete` in every case |
| T7 | Effect of each patch | build pvxs from the tag 1.5.4 outside the installed tree in three forms: with the three patch files of `patch/`, with the test hunks of the three files only, and with `1.5.4-03` only; run `testconfig` on the first two, and the pva link cases of T6 on the third and on 1.5.4 without patches | local Debian 13 host, a Base R7.0.11 build with the seven Base patches | `testconfig` passes all 36 checks with the three patches and fails without their source hunks; the outcome of `1.5.4-03` alone is recorded beside that of 1.5.4 for every case |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-07 | local checkout and an installed tree | Passed: stages 1 to 4 ran and the findings are in D58 | `work/pvxs-bump-20261207/survey.txt`, `pin-search.txt`, `header-diff.txt` and `reverse-deps.md`; the maintainer decision IN of D58 was made conditional on T6 |
| T2 | 2026-12-22T07:17Z to 07:28Z (2026-12-21 23:17 to 23:28 PST) | Debian 13 and Rocky Linux 8.10 test machines, `~/sandbox/m43`, candidate `dc805a4` | Passed: every row of `cycle.bash` passes. The build applies the three `1.5.4` patches and sets the link `pvxs` to `pvxs-1.5.4`; ADCore is rebuilt; the patch round trip on Debian 13 ends with status 0 for `patch` and for the revert and leaves no changed file; the consumers run ends with `FAIL lines: 0`; `make check.deps` finds no RPATH and `make check.env` reports `findings: 0`. The reverse-dependency search names ADCore, which links pvxs and is a build-order dependent, and the older `pvxs-1.5.3` that stays installed beside the new version | `work/pvxs-154/cycle.out` and `work/pvxs-154/cycle/` |
| T3 | 2026-12-22T07:30:17Z to 07:47:10Z on Debian 13 and to 07:45:57Z on Rocky Linux 8.10 (2026-12-21 23:30 to 23:47 PST) | Debian 13 and Rocky Linux 8.10 test machines, the installed tree of T2 | Passed: `run_all rc=0` and `FAIL lines: 0` on both, and every script has the count of the Expected results table | `work/pvxs-154/t3/suite-debian13.log` and `suite-rocky8.log` |
| T4 | 2026-12-22T07:47:26Z (2026-12-21 23:47 PST) | local checkout | Passed: the search finds only the two history lines of the Completion Criteria, and the book builds without a warning | `work/pvxs-154/t4-book.log` |
| T5 | 2026-12-22T07:47:15Z (2026-12-21 23:47 PST), `gh run list --commit dc805a4` | the six Linux workflows on `dc805a4` | Passed: all six end with success. `macOS installed IOC` fails only on `verify_fixture_seq_program` (`ok=6 fail=1`), the known failure of D70 | GitHub Actions runs of `dc805a4`; `work/pvxs-154/macos-failed.log` |
| T6 | 2026-12-07T16:12Z to 16:13Z | the local Debian 13 host: the released 1.5.0 tree (pvxs 1.5.3, baseline) and pvxs 1.5.4 built from the tag outside the installed tree against the same Base; the test machines were not used | Failed: `pvxget` ends with status 1 in at most 3 s in every case on both versions, but `softIocPVX` of 1.5.4 aborts (status 134) on a malformed name server token with and without a pva link record and ends with a segmentation fault (status 139) on an address list without a valid entry when the IOC has a pva link record; `softIocPVX` of 1.5.3 starts in all five cases | `work/pvxs-bump-20261207/t6-baseline-1.5.3.log`, `t6-early-1.5.4.log`, and in `work/pvxs-bump-20261207/t6-pvalink/` the logs `t6-pvalink-baseline-1.5.3.log`, `t6-pvalink-early-1.5.4.log`, `t6-pvalink-nolink-baseline-1.5.3.log` and `t6-pvalink-nolink-early-1.5.4.log` |
| T6 | 2026-12-21T20:09Z to 20:18Z (2026-12-21 12:09 to 12:18 PST), a repeat on Base R7.0.11 | the local Debian 13 host with the Base of the 7.0.11 tree (`~/sandbox/epics/1.5.0/debian-13/7.0.11`): pvxs 1.5.3 of that tree (baseline); pvxs 1.5.4 and the upstream `master` at `291e2d0` built from their refs outside the installed tree against the same Base; and pvxs 1.5.4 with the upstream commits `70e3c0a` and `1db6f24` applied in that order, and the same with `340fecb` added; the same cases as the first T6 | Failed for 1.5.4, as on R7.0.10; Passed for the other four | `pvxget` ends with status 1 in at most 3 s in all eight cases on all five versions. `softIocPVX` with a record that has a pva link: pvxs 1.5.4 aborts (status 134) on a malformed name server token (alone, and beside a valid address) and ends with a segmentation fault (status 139) on an address list without a valid entry, and does not print `All initialization complete` in those three cases; pvxs 1.5.3, `master`, 1.5.4 with `70e3c0a` and `1db6f24`, and that with `340fecb` added end every one of the five cases with status 0 and print `All initialization complete` in each. The two stops of D59 are therefore not caused by Base R7.0.10. The repeat is the evidence for D71 (2026-12-21), which returns the row to Not started; D59 stays as it was written. Logs: `work/pvxs-bump-20261207/t6-r7011-<label>.log` and `work/pvxs-bump-20261207/t6-pvalink/t6-pvalink-r7011-<label>.log` with the labels `baseline-1.5.3`, `1.5.4`, `master`, `a-70e3c0a-1db6f24` and `b-plus-340fecb`; builds in `work/pvxs-r7011/` |
| T7 | 2026-12-22T06:50:23Z to 06:50:56Z (2026-12-21 22:50 PST) | local Debian 13 host, pvxs 1.5.4 built four times against a Base R7.0.11 build with the seven Base patches; `ldd` shows that each program loads the pvxs library of its own build | Passed | `testconfig` with the three patches ends with status 0 and 36 of 36 checks pass; with the test hunks only it aborts (status 134) after 34 checks, at the address list check of `1db6f24`, so the later check of `70e3c0a` is not reached there. `softIocPVX` with a pva link record: on 1.5.4 a malformed name server token (alone, and beside a valid address) aborts (134) and an address list without a valid entry ends with a segmentation fault (139); with `1.5.4-03` only, the two aborts stay and the address list case ends with status 0 and prints `All initialization complete`, although the log still holds `Error in pvxsBaseRegistrar`; with the three patches all ten cases, with and without a pva link record, end with status 0 and print that line. So `340fecb` alone also stops the crash of D67. Builds and logs: `work/pvxs-154/` |
| T6 | 2026-12-22T07:29:07Z to 07:30:13Z (2026-12-21 23:29 to 23:30 PST) | Debian 13 and Rocky Linux 8.10 test machines, the installed tree of T2 (pvxs 1.5.4 with its three carry patches) | Passed on both: `softIocPVX` ends all ten cases (five client settings, with and without a pva link record) with status 0 and prints `All initialization complete` in each; `pvxget` ends all eight cases with status 1, its timeout for an absent PV, after 3 s | `work/pvxs-154/t6/t6-debian13.log` and `t6-rocky8.log` |

Completion review of `docs/procedures/upstream-fix-carry-procedure.md`, started 2026-12-22T08:09Z (2026-12-22 00:09 PST) and ended before 18:37Z (10:37 PST) of the same day, run by the assistant in the working session and called by the owner; every finding is resolved.

| Review | Target | Passes | Findings and disposition |
| --- | --- | --- | --- |
| Third-person | the complete patch result of `dc805a4` (the three pvxs carry patches, the two retired `1.5.3` patches, `patch/README.md`) and the recorded results of T2 to T7 | 2; the second had no finding | No defect in a patch. One minor finding, corrected: the entry point of this register still held a sentence that called this item Deferred and the pin `tags/1.5.3` |
| Second-person | the resulting documents, read as the maintainer of the next pvxs bump: `docs/pvxs-carry-1.5.4.md`, the pvxs parts of `patch/README.md` and of `docs/maintainer/concepts/upstream-patch-carry.md`, `docs/README.md`, `ChangeLog.md` and this detail | 1; no finding | None |

Evidence of the third-person review: the changed lines of the three patches equal those of the upstream commits read from GitHub; both retired commits are in `1.5.4`; `make patch` and `make patch.revert` end with status 0 in a fresh clone of `dc805a4`, and `pvxs-src` has no changed tracked file after the revert; the source tree on both test machines holds the three patches, and ADCore loads the libraries of `pvxs-1.5.4`; the medians and totals computed again from the raw scores equal the record. Logs: `work/pvxs-154/r3/`.

##### Closure Evidence

- Landing: the commits `dc805a4` (the pin, the three carry patches, the two retired patches and the documents) and `b9b1b42` (the test results and the record of the Completion review) are on `origin/master`. After `git fetch` at 2026-12-22T18:40Z (2026-12-22 10:40 PST), `origin/master` is `b9b1b42ea344b57d03494e5de5f31d855e0128a5`, and `git merge-base --is-ancestor` holds for both.
- Checks: T2 to T7 passed (Verification Results). The first two T6 rows are Failed for pvxs 1.5.4 without carry patches; the third T6 row passes with the three carry patches.
- Completion review: both reviews are in Verification Results, with every finding resolved.
- GitHub issue: none.
- Left open: `macOS installed IOC` failed on `verify_fixture_seq_program`, which is not caused by this item; M42 found the cause and commit `3da5d4b` corrects the script.

#### M37 - Move measComp to the head of the fork branch site

Origin: 441e2e0 / M37
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

measComp is pinned to `1612c38` of the fork `jeonghanlee/measComp` (committed 2026-11-11). The branch `site` of the fork is at `f95e8a3`, 11 commits after the pin (`gh api repos/jeonghanlee/measComp/compare/1612c38...f95e8a3`, observed 2026-12-07). The commits that change the driver or the templates are `8729a11` (2026-12-05: the driver writes the saved thermocouple type after the sensor write, because ULDAQ sets type J when a channel is enabled again), `322bc8e` (2026-12-06: the template `measCompTemperatureInReconnect.template` processes `TCType` and `OpenTCDetect` again each time the `CNCT` field of the asyn record of the port shows a connection, so that a TC32 that was off when the IOC started receives them) and `250828a` (2026-12-07: the TC32 read function serves the E-TC as well and the E-TC channels are read in one request); the others record the register of the fork or add E-TC fixture cases. According to the work register of the fork, the TC32 fixture case `temperature-sensor` passed at `8729a11` and `temperature-reapply-offline` at `322bc8e`, and the E-TC cases passed at `4f9b411` and on the tree of `f85f228`; the register records its runs on a real unit with `1612c38` and earlier commits only. The template does not process `Scale` and `Filter`, which the driver never writes to the unit as a setting. The vendor library stays at the tag `1.2.2-2` of `uldaq-env`, whose commit `5bf26d9` is the head of `origin/master` (`git ls-remote`, observed 2026-12-07); the issue 6 of `uldaq-env` (the write of the E-TC factory calibration table clears the wrong bit, opened 2026-12-07, no patch) is open. The work register of the fork records `etc-calibration` passing at `f85f228` with the byte that it attributes to this ULDAQ defect as the expected value, so the case is not expected to fail against `1.2.2-2`, and its expectation changes when that issue is fixed. The owner decided on 2026-12-07 to move the pin to the head of the branch (D60).

##### Scope

Set `SRC_TAG_MEASCOMP` and `SRC_VER_MEASCOMP` to `f95e8a3` in `configure/RELEASE`, following `docs/procedures/module-bump-procedure.md`. Bring `docs/src/reference/module-pins.md`, the loader suite script `examples/iocsh/tests/verify_elf_inspection.bash` (it names `measComp-1612c38` and the message `Module measComp 1612c38 has no loader metadata`) and the other tracked lines that name the old pin to `f95e8a3`, add one entry under `### Unreleased` in `ChangeLog.md`, and add to the table of `tools/module-check/guest-meascomp-reconnect.bash` the cases that the README of the fork names at the new pin (a case that the test script does not know fails there). The carry patch `patch/measComp-CONFIG_MEASCOMP.p0.patch` is examined against the new pin with the skill `patch` and kept, adjusted or retired as the examination shows.

Out of scope: a rerun on the real TC32 or a real E-TC for the new pin (it needs the decision of the owner and the permission of the owner of `tcmd`, and becomes a row of its own when the owner decides it), a change of the vendor library tag, the load of the new template by a site database (the `tcmd` repository), and a change of the measComp sources.

##### Completion Criteria

- `SRC_TAG_MEASCOMP` and `SRC_VER_MEASCOMP` are `f95e8a3`, `make patch` and `make patch.revert` are clean on a fresh clone, and the carry patch of measComp is kept, adjusted or retired with the reason recorded.
- The module cycle and the measComp reconnection check (the cases of the table, including those added for the new pin) pass on both test machines; a case that fails against the library of `1.2.2-2` fails the check, and its cause is recorded for the decision of the maintainer.
- The whole loader suite passes on both machines with measComp `f95e8a3` installed.
- A search of the tracked files for `1612c38` outside `docs/archive` and the register finds no line that names it as the pin; the book builds; the six CI systems pass on the pushed candidate; `ChangeLog.md` holds the entry.

##### Dependencies And Decisions

M11 supplied the first move of the pin. D50 applies: Base stays at `tags/R7.0.10`, so the item does not wait for M7 or M8. D60 (2026-12-07) opens the item. The real TC32 session of M35 runs on the measComp pin that carries the fix of the offline start (D61), not on `f95e8a3`, so its results do not close any check of this row. The item needs the two test machines, which the session that provides them starts again on a new request after a capacity check; this is not a gate of this repository.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-07, accepted by the owner in chat after third-person and second-person passes on the plan
Implementation Authorization: 2026-12-07, authorized by the owner in chat for the plan as accepted; the push of the candidate is not included and needs the separate push delegation of the owner
Superseded Plan Artifacts: none

1. Verify the repository-side claims: the pin and version lines, the files named in Scope, the carry patch and its rule, and every tracked file that `git grep -n -F '1612c38'` finds (stage 2 of the procedure).
2. Run stages 1 to 4 of the procedure for measComp and record them in `work/meascomp-bump-20261207/`: the survey, the reverse dependencies, the diff `1612c38..f95e8a3` with the header and Makefile diff, the dry run of the carry patch at the new pin, and the README of the fork read against the table of the reconnection check. Present the finding for the decision IN or HOLD (stage 5, T1).
3. After IN and the explicit authority to edit the pin: edit `configure/RELEASE`, the documents, the suite script, the table of the reconnection check and `ChangeLog.md`; push the commit only under the separate push delegation of the owner, because the cycle checks out the candidate from origin. When a check of T2 to T6 fails after the push, the maintainer decides IN or HOLD; on HOLD a new commit puts `1612c38` back (stage 6, step 1 of the procedure), pushed under its own push delegation.
4. Run the module cycle with `tools/module-check/cycle.bash` on both test machines (T2) and the reconnection check on both (T3).
5. Run the whole loader suite on both machines on the installed tree of T2 (T4).
6. Search for the old pin, read the changed documents and build the book (T5); observe the six CI systems on the pushed candidate (T6).

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Survey | stages 1 to 4 of `docs/procedures/module-bump-procedure.md` for measComp: `tools/update-release.bash check`, the git inspection of the upstream refs, the reverse-dependency search, `git diff --stat 1612c38..f95e8a3` with the header and Makefile diff, and `patch --dry-run` of the carry patch at the new pin | local checkout | the findings are recorded in `work/meascomp-bump-20261207/`, every changed header is judged against each consumer, and the maintainer decides IN |
| T2 | Module cycle | `tools/module-check/cycle.bash measComp MEASCOMP <candidate> [site_checkout]`, with the pushed commit as the candidate | Debian 13 and Rocky Linux 8.10 test machines | every row passes with `rc=0` |
| T3 | Reconnection check | `tools/module-check/guest-meascomp-reconnect.bash [checkout] [root]` on each machine, with the EPICS-env checkout at the candidate and the cases of the table at the new pin | Debian 13 and Rocky Linux 8.10 test machines | every case passes within three attempts and the exit loop reports every run passed |
| T4 | Loader suite | `tools/module-check/guest-suite.bash` with every script on the installed tree of T2, with the edited script | Debian 13 and Rocky Linux 8.10 test machines | `run_all rc=0` and `FAIL lines: 0` on both, with the counts of the Expected results table of `examples/iocsh/tests/README.md` |
| T5 | Documents | `git grep -n -F '1612c38'` over the tracked files outside `docs/archive` and the register, and `mdbook build docs` | local checkout | no line names `1612c38` as the pin and the book builds without a warning |
| T6 | CI | the pushed candidate | the six CI systems | pass |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-07 | local checkout | Pass | `tools/update-release.bash check` exit 0 (MEASCOMP `1612c38` to `f95e8a3`); no header file changed between the pins and no module lists `build.measComp` in `CONFIG_MODS_DEPS`; `patch --dry-run` of the carry patch passed at both commits; the README of the fork names 8 cases that the table of the reconnection check lacks; the owner decided IN (record in `work/meascomp-bump-20261207/`, not tracked) |
| T2 | 2026-12-08 | Debian 13.7 and Rocky Linux 8.10 test machines (fresh guests of the provisioner, 2 vCPU, 8 GiB memory, 60 GB disk; the baseline tree was built at the candidate `86f9d20`, so the build row rebuilt a tree that already held `f95e8a3`) | Pass | `tools/module-check/cycle.bash measComp MEASCOMP 86f9d20` ended with `CYCLE-DONE measComp 86f9d20`: build (`UPDATE-DONE`, link `modules/measComp -> ./measComp-f95e8a3` on both), patch round trip (on Debian 13: `make init`, `make patch` and `make patch.revert` rc=0, no status line after the revert), consumers (322 records, 0 FAIL lines on both), metadata lines (37 modules inspected, 37 agree on both), installed tree (RPATH 0 of 80 files, 0 findings on both) and reverse dependencies (none); logs in `work/meascomp-bump-20261207/cycle/`, not tracked |
| T3 | 2026-12-08 | Debian 13.7 and Rocky Linux 8.10 test machines, EPICS-env checkout at `86f9d20`, fork at `f95e8a3b99e2a42531e488b126137fcee4b4304f`, asyn-4.46.0 | Pass | `tools/module-check/guest-meascomp-reconnect.bash` ended with `RECONNECT-END rc=0` on both: `cases: 0 of 38 failed`, each case passed at its first attempt, including the eight added cases (the limit of `120s`, taken from the README of the fork, was enough) and `etc-calibration`; the exit loop `endpoint-same-ip` ran 150 runs, 150 passed, 0 failed on both; logs in `work/meascomp-bump-20261207/logs/`, not tracked |
| T4 | 2026-12-08T09:29:02Z on Debian 13.7, 2026-12-08T09:28:06Z on Rocky Linux 8.10 | the same test machines | Pass | `tools/module-check/guest-suite.bash` with every script, without a site checkout: `run_all rc=0`, `FAIL lines: 0`, `records listed: 322` on both; the 16 scripts with a count equal the Expected results table of `examples/iocsh/tests/README.md` (for example `verify_dev_loader` 138, `verify_build_ids` 44, `verify_make_rules` 33), and the three scripts without a count ended with exit 0 |
| T5 | 2026-12-08T09:30Z | local checkout | Pass | `git grep -n -F '1612c38' -- . ':!docs/archive' ':!docs/milestone-441e2e0.md'` found no line (exit 1), and `mdbook build docs` ended with exit 0 and no warning line |
| T6 | 2026-12-08 | the six CI systems on the pushed candidate `86f9d20` | Pass | `gh run list -R jeonghanlee/EPICS-env --commit 86f9d204ea98f847d0e043c86ef5cd907be9504c`: Debian 12, Debian 13, Ubuntu 24.04, Ubuntu 26.04, Rocky 8 and Rocky 10 ended with `success`, and so did Linter Run and Deploy Docs |

##### Closure Evidence

- Landing: commit `86f9d20` (the pin, the documents, the suite script, the table of the reconnection check and `ChangeLog.md`) is on `origin/master`. After `git fetch` at 2026-12-08T09:32:35Z, `HEAD` and `origin/master` are both `86f9d204ea98f847d0e043c86ef5cd907be9504c` and `git diff --stat origin/master 86f9d20` is empty. The assistant pushed it under the push delegation of the owner on 2026-12-07.
- Carry patch of measComp: kept unchanged; it applies and reverts at `f95e8a3` (T1, T2).
- Completion criterion 2: no case failed against the library of `1.2.2-2`. `etc-calibration` passed with the byte that the fork attributes to the defect of the issue 6 of `uldaq-env`, and its expectation changes when that issue is fixed.
- Test machines: the baseline tree was built at the candidate, so T2 rebuilt a tree that held `f95e8a3` already; the upgrade from the old pin on an installed tree was not run.
- Not covered: a rerun on the real TC32 or a real E-TC with the new pin is out of scope and not decided; the fork cases are fixture runs.

#### M38 - Real-unit check of measComp f95e8a3 on the lab TC32 and E-TC

Origin: 441e2e0 / M38
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The pin `f95e8a3` of M37 ran on the real lab TC32 and E-TC in the plan M4 of `docs/milestone-543f4cd.md` of the `tcmd` repository (T1 to T13), which the owner accepted and authorized on 2026-12-08 (G6). `LAB-tcmd` ran it with the owner on 2026-12-08 and 2026-12-09 and reported the results by message; they are recorded in the `tcmd` repository at commit `06c51b0` (results of `f95e8a3`), with `30a9ce5` and `ffe6928` for the follow-up runs. The local checkout of `tcmd` does not hold these commits, so the evidence here is the report of `LAB-tcmd` with those commit identifiers. 12 of 13 items passed and one was not run by a decision of the owner of `tcmd`.

##### Scope

The items that EPICS-env sent to `LAB-tcmd` and their items in the `tcmd` plan: 1 to T1 and T2, 2 to T3, 3 to T4, 5 to T5, 6 to T6, 7 to T7, 8 to T8, 9 to T11, 10 to T12, (b) to T9, (a) to T10; item 4 was dropped, and T13 is the end check of the `tcmd` plan. Trees: `tcmd` `543f4cd` (T-A, without the reconnection records) and `tcmd` `428cf3d` (T-B, with the reconnection records of the fork template and the E-TC calibration records as site copies), both built against `measComp-f95e8a3` of the lab tree (`libmeasComp.so` sha256 `59bf52ee...79d8` as reported) and the library of `uldaq-env` `5bf26d9`.

Out of scope: the open items of the first TC32 session, which M35 holds on the pin that carries the fix of the offline start (D61); a change of measComp or of the `tcmd` templates; the fix of the offline start on the branch `fix-cold-start-records` of the fork (commit `ee5428e`, not merged), whose real-unit runs are recorded under Closure Evidence as observations only.

##### Completion Criteria

- Every item of the plan has a recorded result, or is recorded as not run with the reason.
- The trees, the measComp build and the vendor library of the runs are recorded.
- The findings outside the scope are recorded for the owner.

##### Dependencies And Decisions

D60 and D61 apply. M37 supplies the pin. G6 is complete (2026-12-08). The E-TC checks are a row of their own because the scope of M35 excludes E-TC devices (D61).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-08, the owner, for the plan M4 of the `tcmd` repository as `LAB-tcmd` relayed it
Implementation Authorization: 2026-12-08, the owner, for the same plan; T7 is not run by the decision D4 of that plan (2026-12-08)
Superseded Plan Artifacts: none

1. Send the items of the check to `LAB-tcmd` and agree the plan with the owner of `tcmd` (G6).
2. `LAB-tcmd` runs the plan with the owner at the units.
3. Record the reported results here.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Real device | IOC started with the TC32 off (T-A), then the unit powered on; records, packet capture and direct read | lab TC32, T-A | the behavior of `1612c38`: setting records INVALID, no type or detection write |
| T2 | Real device | the same start with T-B | lab TC32, T-B | type and open detection written at the first connection |
| T3 | Real device | one input disabled and enabled through `TEMPERATURE_SENSOR` | lab TC32 | the saved type is written again after the sensor write (`8729a11`) |
| T4 | Real device | the TC32 powered off for 2 minutes with the IOC running; capture | lab TC32 | recovery without a restart, type and detection reapplied |
| T5 | Real device | IOC start with the E-TC on; temperature requests counted | lab E-TC | one temperature request per poll with one scale (`250828a`) |
| T6 | Real device | calibration records read against a direct read | lab E-TC | the dates equal the unit |
| T7 | Real device | Field table write | lab E-TC | not run (decision D4 of the `tcmd` plan) |
| T8 | Real device | open detection disabled, then Factory written | lab E-TC | the ULDAQ 1.2.2 defect (`uldaq-env` issue 6) reproduced |
| T9 | Real device | one input disabled and enabled | lab E-TC | the other inputs unchanged, the type read back |
| T10 | Real device | a sensor removed and fitted again, owner at the unit | lab E-TC | the removed input in alarm, the others unchanged |
| T11 | Real device | IOC started with the E-TC off | lab E-TC | type and detection written at the first connection |
| T12 | Real device | the E-TC powered off for 2 minutes with the IOC running | lab E-TC | recovery without a restart, Factory kept |
| T13 | Real device | end check of identity and state | both units | build identity unchanged, units left in the agreed state |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-08 | lab TC32, T-A | Pass: 3 minutes after the unit was valid, Scale, TCType, Filter and OpenTCDetect were INVALID on 32 channels and the device information was empty; the capture held no type (0x15) and no detection (0x19) write; the direct read gave K with detection off, as with `1612c38` | report of `LAB-tcmd`; `tcmd` `06c51b0` |
| T2 | 2026-12-08 | lab TC32, T-B | Pass: TCType and OpenTCDetect NO_ALARM on 32 channels at the first connection; 32 type and 32 detection writes in the second of the connection and none in the next 3 h 23 min; direct read J on 32 channels with detection on; Scale, Filter and the device information INVALID or empty until a restart with the unit on | report of `LAB-tcmd`; `tcmd` `06c51b0` |
| T3 | 2026-12-08 | lab TC32 | Pass: the disabled input read -11111 with LOLO MAJOR and the other 31 stayed NO_ALARM; after the enable it read 33.25; direct read K on that channel, where `1612c38` had left J | report of `LAB-tcmd`; `tcmd` `06c51b0` |
| T4 | 2026-12-08 | lab TC32 | Pass: one `err=7` and six `err=98` during the loss; 32 records INVALID with the last value held; 32 of 32 NO_ALARM 18.4 s after the power-on command without a restart; 64 type and 33 detection writes at the recovery; direct read K on 32 channels with detection on | report of `LAB-tcmd`; `tcmd` `06c51b0` |
| T5 | 2026-12-08 | lab E-TC | Pass: no load or link error; 8 records NO_ALARM; device information filled; one temperature request (0x10) per poll with one scale, three with one input in Fahrenheit | report of `LAB-tcmd`; `tcmd` `06c51b0` |
| T6 | 2026-12-08 | lab E-TC | Pass: the factory and field calibration dates equal the unit, which holds the Factory table; `UnitCalTable` stays UDF INVALID until written | report of `LAB-tcmd`; `tcmd` `06c51b0` |
| T7 | not run | lab E-TC | Not run: the owner of `tcmd` kept the Factory table, because a Field write cannot be undone through ULDAQ 1.2.2 (decision D4 of the `tcmd` plan, 2026-12-08) | report of `LAB-tcmd` |
| T8 | 2026-12-08 | lab E-TC | Pass, the defect reproduced: with detection disabled the control left it off; the Factory write switched detection on and the table stayed Factory | report of `LAB-tcmd`; `tcmd` `06c51b0` |
| T9 | 2026-12-08 | lab E-TC | Pass: the disabled input read -11111 with LOLO MAJOR and the other 7 stayed NO_ALARM; direct read K | report of `LAB-tcmd`; `tcmd` `06c51b0` |
| T10 | 2026-12-09 | lab E-TC | Pass: the removed input read -9999 with LOLO MAJOR, not INVALID; the other 7 kept their alarm state; NO_ALARM after the sensor was fitted again, with a few one-second spikes while the terminal was fastened | report of `LAB-tcmd`; `tcmd` `06c51b0` |
| T11 | 2026-12-08 | lab E-TC | Pass: 8 type (0x13) and 8 detection (0x17) writes at the connection; direct read T on 8 channels with detection on and Factory; Scale, Filter and the device information INVALID until a restart with the unit on | report of `LAB-tcmd`; `tcmd` `06c51b0` |
| T12 | 2026-12-08 | lab E-TC | Pass: one `err=7` and six `err=98`; 8 records NO_ALARM 20.9 s after the power-on command without a restart; `UnitCalTable` Factory; direct read K with detection on and Factory | report of `LAB-tcmd`; `tcmd` `06c51b0` |
| T13 | 2026-12-09 | both units | Pass: the measComp build record, `libmeasComp.so`, `libuldaq.so.1.2.2` and the `tcmd` binaries were unchanged; both units at type K with detection on, the E-TC at Factory; the test services were removed | report of `LAB-tcmd`; `tcmd` `06c51b0` |

##### Closure Evidence

- The plan ran with 12 of 13 items passed and T7 not run by decision (Verification Results); the trees and the build are in Scope.
- Finding for the owner (open, not fixed): after an IOC start with the unit off, Scale, Filter, PollSleepMS and the device information stay INVALID or empty until a restart (T1, T2, T11). `LAB-measComp` made a template-only fix on the branch `fix-cold-start-records` of the fork (`ee5428e`, not merged, not installed in the tree). With that build and matching `tcmd` site copies, `LAB-tcmd` reported all those records filled at the first connection on both units, a Kelvin type restored by autosave reached the driver, and the power cycles recovered (`tcmd` `30a9ce5`). With the `tcmd` site copies and the installed `f95e8a3`, Scale, Filter and PollSleepMS were fixed and the device information stayed empty until a restart (`tcmd` `ffe6928`).
- Observations reported by `LAB-tcmd`, not fixed: at the first connection after an IOC start with the unit off, every temperature read 0 with DISABLE or INVALID for 3.4 to 4.0 s (the scale-following limit records of `tcmd`); on the E-TC, `UnitCalTable` showed Factory with NO_ALARM from IOC init with the unit off, in the runs of 2026-12-09 with both builds above. The `tcmd` site copy of the calibration template since `30a9ce5` carries `info(asyn:READBACK,"1")`, so the record reads at init the value 1 (Factory) that the driver constructor sets; the copy of T6 (`428cf3d`) has no readback tag, so there the record stayed UDF INVALID until written.
- Observation for EPICS-env: the `libmeasComp.so` of the scratch build of `ee5428e` has no NEEDED entry for `libuldaq`, unlike the installed library of `f95e8a3`; this concerns how the tree builds measComp and is to be checked at the next pin move.

#### G1 - open62541-env changes committed

Origin: 441e2e0 / G1
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The simulator `opcua-server-sim` builds open62541 through a checkout of `open62541-env` and needs the `CMAKE_EXTRA_OPTIONS` support in its `configure/CONFIG_SITE` and `configure/RULES_INSTALL` and the patch `patch/1.5.10.p0.patch`. According to the register of the simulator they were uncommitted in `open62541-env` on 2026-11-13. The owner commits them there. This gates M4.

##### Completion Criteria

- `git status --short` of the `open62541-env` repository shows those paths committed, and the commit that carries them is on its upstream.

##### Responsible Party And Affected Work

The owner of the `open62541-env` repository. M4 depends on it.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-11-22T06:22Z | Pass: on the branch `1.5` of `open62541-env`, `origin/1.5` is at `fc8cc33897c84dca699a3e1a7d998ce3e2748dfe`; `16e8fa2` (2026-11-16, `CMAKE_EXTRA_OPTIONS` appended to the cmake lines of the conf targets, in `configure/CONFIG_SITE` and `configure/RULES_INSTALL`) and `05ecc5e` (2026-11-16, `patch/1.5.10.p0.patch`) are in it, and the register of the simulator records its G1 as Complete | `git ls-remote --heads https://github.com/jeonghanlee/open62541-env refs/heads/1.5`; `gh api repos/jeonghanlee/open62541-env/compare/master...1.5`; the contents of `patch/` and `configure/` on `1.5` |

##### Closure Evidence

The changes are commits `16e8fa2` and `05ecc5e` on the branch `1.5` of `open62541-env`, which the branch carries on its upstream (observed 2026-11-22T06:22Z); the simulator builds open62541 1.5.10 from that branch (D13 of its register).

#### G2 - uldaq-env and open62541-env pin tags

Origin: 441e2e0 / G2
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

EPICS-env pins the vendor sources by tag from the next release (D20) and needs, in each of `uldaq-env` and `open62541-env`, a tag that names the exact source of the library version that it pins: libuldaq 1.2.2 and libopen62541 1.3.15 for the published 1.5.0 distribution. On 2026-11-14 `uldaq-env` has the tags 1.2.1 (commit 988b152) and 1.2.2 (commit a5094ec), and its owner confirmed the tag 1.2.2 as the source of the libuldaq 1.2.2 in the 1.5.0 distribution (the libraries of the Debian 12 and Debian 13 trees equal the digests that its verification document records; for the other four trees the statement rests on the owner's recollection that they were built from the master of that date). `open62541-env` has the annotated tag 1.0.0 on origin at commit 00e5e60, which its owner confirmed as the source of the libopen62541 1.3.15 of the 1.5.0 distribution; that repository holds no build record. The gate stays Open by D21 until both owners deliver the tag rule for later versions and the place and format of the build-id record. This gates M21.

##### Completion Criteria

- `git ls-remote --tags` of each repository shows the tag that names the pinned source (`uldaq-env`: the tag 1.2.2, `open62541-env`: the tag 1.0.0, both confirmed by their owners on 2026-11-14), and the owner has recorded the commit that it points at.
- Each owner has delivered the tag rule for later versions and the place and format of the build-id record.

##### Responsible Party And Affected Work

The owners of the `uldaq-env` and `open62541-env` repositories. M21 depends on it.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-11-14 | Pending | `git ls-remote --tags https://github.com/jeonghanlee/uldaq-env` shows 1.2.1 and 1.2.2, and the same command for `open62541-env` shows 1.0.0; the tag rule and the build-id record are not decided |
| 2026-11-17 | Pending | The place and the format of the vendor record are decided (D31) and were sent to the sessions of both wrapper repositories. `uldaq-env` writes an earlier form of its own since its commit `c9f31c9` (`vendor/cfg/uldaq-env.buildid` and `vendor/cfg/uldaq-env.source`), which it changes to the decided form; `open62541-env` writes no record yet. The tag rule for later versions is not decided. |
| 2026-11-18 | Pending | The values of the record and the tag rule are decided (D32) and were sent to the sessions of both wrapper repositories. Neither repository has a commit that writes the decided form yet: `uldaq-env` has it in its working tree, and `open62541-env` starts after this decision. |
| 2026-11-18 | Pending | `open62541-env` delivered: `git ls-remote https://github.com/jeonghanlee/open62541-env` shows `master` at `ab75700` ("Write the vendor record at install and remove it at uninstall") and the annotated tag `1.3.15-2` (tag object `97473d8`) pointing at that commit, which follows the tag rule of D32. Its session reports that the install step writes `<prefix>/cfg/open62541/build-record` and its digest in the form of D31 and D32, and that a build with its opt-in patch installs the library as the single file `lib/libopen62541.so`, so the record of such a build names that file. `uldaq-env` has no such commit yet. |
| 2026-11-18 | Pending | `uldaq-env` delivered the record: `git ls-remote https://github.com/jeonghanlee/uldaq-env` shows `master` at `29994f2`, and its session reports that the install step of that commit writes `<prefix>/cfg/uldaq/build-record` and its digest in the form of D31 and D32. The repository has no tag of the new form yet (its tags are `1.2.1` and `1.2.2`), so the installed record of that commit reads `tag=untagged`. |
| 2026-11-18 | Passed | `git ls-remote https://github.com/jeonghanlee/uldaq-env` shows the annotated tag `1.2.2-1` (tag object `598f1ce`) pointing at `29994f2`, the commit that writes the record. Both repositories now have a commit that writes the vendor record in the form of D31 and D32 and a tag of the form `<upstream version>-<N>` on it: `uldaq-env` `29994f2` with `1.2.2-1`, `open62541-env` `ab75700` with `1.3.15-2`. |

##### Closure Evidence

Both completion criteria are met on 2026-11-18. The tags that name the source of the 1.5.0 libraries were confirmed by their owners on 2026-11-14 (`uldaq-env` `1.2.2`, `open62541-env` `1.0.0`). The tag rule for later versions is `<upstream version>-<N>` (D32), and each repository carries its first tag of that form on the commit whose install step writes the vendor record (D31): `uldaq-env` `1.2.2-1` on `29994f2`, `open62541-env` `1.3.15-2` on `ab75700`, both read with `git ls-remote` on that date. The install behaviour and the test results of the two commits are reported by the sessions of those repositories and were not run from this repository. What the loader of this repository does with a vendor record is not part of this gate.

#### G3 - recceiver test image available

Origin: 441e2e0 / G3
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The check of M22 pulls a ready-made image instead of building one: the runner image of the EPICS-env distribution 1.5.0 for Debian 13 with the recsync server at `9834b94` and the recceiver as a second `s6` service. The session of the `Dockerfiles` repository built it, after a trial on both runner images, and published it on Docker Hub on 2026-11-26. The owner decided that there is one image, for Debian 13, and no Rocky Linux image.

##### Completion Criteria

- The image is published at a place the owner has decided, and its name, tag and digest are recorded.
- The image carries a label and a file that name the source commit `9834b94`, and its Python packages are pinned by version.

##### Responsible Party And Affected Work

The session of the `Dockerfiles` repository, the single writer of that repository, builds and publishes the image; the owner decides its place. M22 depends on it.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-11-26 | Pending | The session of the `Dockerfiles` repository reported the local trial on both runner images (nothing pushed, nothing changed in its repository); no image was published yet |
| 2026-11-26T21:51Z | Passed | `docker buildx imagetools inspect` of `jeonghanlee/debian13-epics-recceiver-test:1.5.0.1` and of `:latest` shows the same digest `sha256:36c50ef0f7b91c7d28dcc0f1a342c9200587580860fd69ee76bbe9818856a173`, and the same command for `jeonghanlee/rocky8-epics-recceiver-test:1.5.0.1` reports it as not found; `git -C <Dockerfiles checkout> log -1` shows `ad57cef` and its directory `debian13-epics-recceiver-test/` sets `RECSYNC_REF=9834b94`, the label `epics.recsync-ref`, the full commit in `/etc/epics-bake.manifest`, and the packages of `requirements.txt` pinned by version (the pyCFClient archive also by `sha256`); `python3-venv` and the base tag are not pinned |

##### Closure Evidence

Both completion criteria are met on 2026-11-26: the image is published on Docker Hub as `jeonghanlee/debian13-epics-recceiver-test:1.5.0.1` at the digest above, and the source directory names `9834b94` in its label and manifest and pins the packages by version. That the two test machines can pull and run it is checked in M22 (T5).

#### G4 - uldaq-env tag with the timeout patch

Origin: 441e2e0 / G4
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

M10 takes the timeout patch of ULDAQ from `uldaq-env`, and EPICS-env pins a tag of that repository, never a commit. On 2026-11-26 `master` of `uldaq-env` is `5bf26d9` with `patch/1.2.2-net-timeout.p0.patch` (issues #3 and #5 completed, #4 closed as not planned) and its last tag is `1.2.2-1` (commit `29994f2`), whose build record names the old patch `1.2.2-tcp-receive.p0.patch`. The session of `uldaq-env` creates a tag only with the delegation of its owner and on that day no tag was decided (the tag `1.2.2-2` exists since 2026-11-27, see Verification Results); by the rule `<upstream version>-<N>` the next one would be `1.2.2-2`. The owner of `uldaq-env` may first check an E-TC command against the command timeout, which can lead to one more change and tag; nothing else is open there, and no change of the library file names, the install layout or the build-record format (`format=1`) is planned.

##### Completion Criteria

- `git ls-remote --tags https://github.com/jeonghanlee/uldaq-env` shows a tag of the form `<upstream version>-<N>` on a commit that holds `patch/1.2.2-net-timeout.p0.patch`, and the owner of `uldaq-env` has recorded the commit.

The check that the build record of a build from that tag names the tag and the patch is M10 / T1 (D47).

##### Responsible Party And Affected Work

The owner of the `uldaq-env` repository decides the tag and its commit; its session creates it only with the tag delegation. The owner of EPICS-env asks for it. M10 depended on it, and the identity of the library of the real-device session (M11 / T8, M29 / T1) names its commit.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-11-26 | Pending | `git tag` of the repository shows `1.2.1`, `1.2.2` and `1.2.2-1` only, and `master` is `5bf26d9`; the session of `uldaq-env` answered that no tag is decided and nothing else is open |
| 2026-11-27T08:02Z | Complete | `git ls-remote --tags https://github.com/jeonghanlee/uldaq-env` shows `refs/tags/1.2.2-2` as the annotated tag object `f5edeca5249a3def1af48385223896254ac89c15` peeled to `5bf26d9a87095b2beb8ac6d981fe9db24dcf2a13`, which is the tip of `master`; the tree of that tag holds `patch/1.2.2-net-timeout.p0.patch`; the session of `uldaq-env` reported the commit and the tag in its push notice |

##### Closure Evidence

Complete on 2026-11-27: the tag `1.2.2-2` of `uldaq-env` names the commit `5bf26d9a87095b2beb8ac6d981fe9db24dcf2a13` that holds the timeout patch, observed with the command of the Observed At 2026-11-27T08:02Z row. Not covered: the E-TC command is not run on a device, so a later tag may follow, and the TC32 behavior is verified on the simulator of `uldaq-env` only, both reported by the owner of `uldaq-env`; the pin of EPICS-env was still `1.2.2-1` on that day and moved to `1.2.2-2` in M10.

#### G5 - Real TC32 session and its permission

Origin: 441e2e0 / G5
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The hardware check of M11 (T8) and the real-device check of the timeout patch (M29) need a real network TC32 without EXP-32, and their loss items cut the power of the unit for minutes, pull its network cable and stop the IOC that normally runs on it. The only known unit is on the lab network and serves the IOC of the `tcmd` repository. The permission and the time to use it again belong to the owner of `tcmd`, and the session `LAB-tcmd` relays a request to that owner. The session `LAB-measComp` reported on 2026-11-26 a read-only check on that unit with `measComp-1612c38` and the ULDAQ library built from `uldaq-env` `5bf26d9`, which it installed into the shared 1.5.0 tree of the lab: ModelNumber 306, firmware 1.08, 32 of 32 channels valid with NO_ALARM, no `Calling TIn channel` line and no error for the channels 32 to 63. The loss and recovery items were not done then; the session planned them with the owner of `tcmd` for the week after 2026-11-26, and they ran on 2026-12-04 (Verification Results).

##### Completion Criteria

One session on the unit with the pair, whose results are recorded in M11 / T8 and M29 / T1 with the local times and without host names or addresses, and with the identity of the library (the build record under `vendor/cfg/uldaq`: tag, source commit, patch) and of `measComp-1612c38`:

- the online start: ModelNumber 306, the 32 temperature records and their severity, no `Calling TIn channel` error for N from 32 to 63, the diagnostics records sane;
- the offline start: the IOC stays up, the records are INVALID, the connection failures are logged with an `err=` code, and the recovery follows at the first attempt after the path returns;
- three power cycles of 2 minutes and one network loss of 5 minutes: all 32 records INVALID with the last value held, no IOC restart, the time to the first valid update;
- the retry pattern after a loss and the time that a failed command takes, compared with the earlier result of the `tcmd` runs (three attempts about 5.1 s apart, then 30.2 to 32.3 s apart, with the older library); a difference is reported, not a failure;
- the normal end of the IOC with no crash, and the normal IOC of the unit started again.

The working copy of the checklist is `work/checklist-t8-tc32.md` (not tracked); it was sent to `LAB-tcmd` on 2026-11-26, and its revision 2, with the retry-pattern step revised for the patched library, was sent on 2026-12-04 before the session.

##### Responsible Party And Affected Work

The owner of `tcmd` gives the permission and the time; `LAB-tcmd` relays. The owner of EPICS-env asks the owner of `tcmd` and decides when. `LAB-measComp` built and installed the pair in the shared lab tree and planned the loss items with the owner of `tcmd`. The session of EPICS-env revises the checklist and records the results in M11 / T8 and M29 / T1. M11 (T8) and M29 depend on it.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-11-26 | Pending | Reported by `LAB-measComp`, not observed in this repository: the read-only check of the summary (one IOC, 150 s, local Channel Access, no power cycle, no cable pull) covers only the items "no error for the channels 32 to 63" and "valid samples"; the other items are open |
| 2026-12-04 | Complete: the owner of `tcmd` gave the permission and the time, and the session ran. Against the criteria: (1) online start, met: ModelNumber 306, the diagnostics read once (12:09:58), 32 of 32 records valid in the periods without a fault, no `Calling TIn channel` line for N from 32 to 63; (2) offline start, met for the IOC staying up, the connection failures logged with `err=98`, the records INVALID and the recovery without a restart, while the time from the power-on to the first attempt after the unit returned is not known; the initial writes of the part with the committed database were rejected (M35); (3) power cycles and network loss, met: three power-offs of about 2 min each, a cable pull of 5 min 26 s and a cable outage of 2 h 27 min, all 32 records INVALID with the value of channel 0 held, no IOC restart in the read-only part and in the outage (not recorded for the two power cycles with the committed database), valid again 8 to 15 s, 4 s and within 2 s after the operator's message; (4) retry pattern and failed command, met: after a loss three attempts 5.1 s apart, then 30.2 to 32.3 s apart, as with the older library, and a failed command of about 3.1 s with error 7, no difference to report for these; after the start with the unit off the gaps were about 41 s, with no result of the older library to compare with; (5) normal end of the IOC, not shown: the exit status was not recorded (M35); (6) the normal IOC of the unit started again, not applicable (D55) | M11 / T8 and M29 / T1 of this document; `tcmd` commit `543f4cd`, `docs/tcmd_real_device_verification.md`, section "Results of 2026-12-04 on measComp 1612c38 and ULDAQ 5bf26d9"; the reports of `LAB-tcmd` of 2026-12-04 |

##### Closure Evidence

The owner of `tcmd` gave the permission and the time, and the session ran on 2026-12-04 with `LAB-tcmd` as the executor and the unit left powered, holding type K on its 32 channels, with the test IOCs removed and the installed library unchanged (`5bf26d9`). The results are in M11 / T8 and M29 / T1; the limits are carried by M35 behind G6 (D55). The record of the `tcmd` repository is its commit `543f4cd`.

#### G6 - Second TC32 session and its permission

Origin: 441e2e0 / G6
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The items that the session of 2026-12-04 left open (M35) need the unit again; one of them cuts its power for hours and the IOC that normally runs on it is stopped. The only known unit is on the lab network and serves the IOC of the `tcmd` repository. The permission and the time to use it again belong to the owner of `tcmd`, and the session `LAB-tcmd` relays. The owner of EPICS-env decided on 2026-12-04 to ask for a second session in the week of 2026-12-07 (D55).

##### Completion Criteria

`LAB-tcmd` reports that the owner of `tcmd` has given the permission and a date for one session, with the list of items agreed with the owner of EPICS-env.

##### Responsible Party And Affected Work

The owner of `tcmd` gives the permission and the time; `LAB-tcmd` relays. The owner of EPICS-env asks the owner of `tcmd` and decides when. M35 depends on it.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-12-04 | Pending | The proposal with seven items was sent to `LAB-tcmd` on 2026-12-04; the transport accepted it and did not confirm delivery, and no answer has come |
| 2026-12-08 | Pass | `LAB-tcmd` reported that the plan M4 (T1 to T13) of `docs/milestone-543f4cd.md` of the `tcmd` repository is accepted and authorized by the owner on 2026-12-08, and that the owner set the date the same day; the TC32 block began that day (T1 on `tcmd` `543f4cd`). The items sent by EPICS-env map to T1 to T12, item 4 is dropped, and item 7 is not run by the decision D4 of that plan. The report is a peer message; the owner of EPICS-env asked for the session |

##### Closure Evidence

The criterion is met by the report of `LAB-tcmd` on 2026-12-08: permission and date given by the owner of `tcmd`, items agreed. The E-TC checks of that session are outside M35 (D61); M38 records the results of the session.

#### G7 - measComp fork merges the fix of PollTimeMS

Origin: 441e2e0 / G7
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The fork `jeonghanlee/measComp` fixes `PollTimeMS` (issue 19 of the fork) on its branch `fix-poll-time-status`. The change is in `drvMultiFunction.cpp` only, as `LAB-measComp` reported on 2026-12-25 (2026-12-24 PST).

##### Completion Criteria

The branch `site` of the fork holds the fix, and `LAB-measComp` has reported the merge commit.

##### Responsible Party And Affected Work

The owner of the fork merges after its fixture run and a check on a real TC32 with `LAB-tcmd`; `LAB-measComp` relays. M46 depends on it.

##### Verification Results

| Observed At | Result | Evidence |
| --- | --- | --- |
| 2026-12-25 (2026-12-24 PST) | Pending | `LAB-measComp` reported that its owner accepted the plan and authorized the implementation; `site` is at `d462ab4`, which changes only the register of the fork after `1f3d7ad` |
| 2026-12-25T10:35Z (02:35 PST) | Pending | `fix-poll-time-status` is at `2a21850`, whose parent `f79795c` holds the change (three lines of `drvMultiFunction.cpp`), read with `gh api`; `LAB-measComp` reported that the code is final unless the real unit shows a defect, and that all 50 cases of the fixture passed (49 at `1f3d7ad`, and `poll-time-status`). Open are the check on the real TC32 and the merge; `site` is still at `d462ab4` |
| 2026-12-26T01:03Z (2026-12-25 17:03 PST) | Pending | the check on the real units passed, as `LAB-tcmd` reported (M46, Summary); `fix-poll-time-status` is at `3da6e60` and `site` still at `d462ab4`, so the merge is open |
| 2026-12-26T10:05Z (02:05 PST) | Pass | `site` is at `2a4d74f8976351e695379eae93cfdeed4de95104` (`git ls-remote`), the merge of `d462ab4` and `fb91dc9`; its tree equals that of `fb91dc9`, and it holds the three lines of the fix |

##### Closure Evidence

The criterion is met: `site` holds the fix, and `LAB-measComp` reported the merge commit `2a4d74f` on 2026-12-26.

#### M39 - Build and check the distribution on ARM in CI

Origin: 441e2e0 / M39
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

Pull request #149 (`rfgunion`, 4 commits, head `6bcc641`) adds six workflow files that copy the six OS workflows with the runner `ubuntu-24.04-arm` and `MODS_DEFAULT_EXCLUDES_RULES=ADVimba`, and adds the path `/usr/lib/aarch64-linux-gnu` for the SSH library of pmac in `configure/RULES_MODS_CONFIG`. Its twelve jobs passed in the fork for `6bcc641` (2026-12-09). The ARM log of Debian 13 (run 48406189234 of `rfgunion/EPICS-env`) shows that `make check.deps` looked for `base/bin/linux-x86_64`, `modules/*/bin/linux-x86_64` and `base/lib/linux-x86_64`, found none, checked 0 binaries and 2 vendor libraries, and passed. `configure/RULES_BASE` writes the `--enable-new-dtags` lines for the libraries of Base and of the modules only into `os/CONFIG_SITE.linux-x86_64.linux-x86_64`, which an ARM build does not read.

##### Scope

- `configure/RULES_BASE` and `configure/CONFIG_BASE`: the two `--enable-new-dtags` lines go into the host site file named by the host architecture, which is `EPICS_HOST_ARCH` when set, otherwise the value of `src/tools/EpicsHostArch.pl` of the Base source, as the `configure/CONFIG` of Base resolves it.
- `tools/check_deps.bash`: the `bin` and `lib` folders use the host architecture of the installed tree (`EPICS_HOST_ARCH` when set, otherwise `base/lib/perl/EpicsHostArch.pl` of the tree), and the script stops with an error when the `bin` or `lib` folder of Base for that architecture does not exist.
- The six OS workflows (`debian12.yml`, `debian13.yml`, `rocky8.yml`, `rocky10.yml`, `ubuntu24.yml`, `ubuntu26.yml`): one job with a matrix of two architectures; the ARM entry uses `ubuntu-24.04-arm` and excludes ADVimba, whose vendor libraries are x86 only. The ARM entry is in the matrix for `schedule` (once a month), `workflow_dispatch`, and a push to a branch other than `master`; a push to `master`, a tag push and a pull request run the x86 entry only. Rocky 8 installs `python3-numpy` and `python3-nose` with `dnf` on both architectures, as the ARM file of the pull request does.
- The six ARM workflow files of the pull request are removed, and the names they added to `paths-ignore` of the six OS workflows are removed with them.
- The pmac change of the pull request is kept as it is.
- The book pages that state the runner, the triggers and the Rocky 8 packages of the OS workflows, the folders and exit status of `tools/check_deps.bash`, and the site file of the two linker lines: `reference/supported-platforms-and-ci.md`, `reference/tools-and-scripts.md`, `reference/make-targets.md`, `concepts/build-pipeline.md`, `concepts/installed-tree.md`, `concepts/verification-gates.md`, `procedures/run-verification-gates.md` and `procedures/carry-upstream-fix.md`.

Out of scope: README badges, other book pages about ARM, ADVimba on ARM, other places that name `linux-x86_64` (the pmac clean lines of `configure/RULES_MODS_CONFIG`, `tools/makerpath`, `tools/linstat-carry`, `tools/module-check`), and a release.

##### Completion Criteria

- On `linux-x86_64`, `configure/RULES_BASE` writes the same lines to the same file as before, and `tools/check_deps.bash` gives the same output and exit status as before on an installed tree.
- `tools/check_deps.bash` exits with an error when the folders of the host architecture are missing.
- On ARM, `make check.deps` checks the binaries and the libraries of Base and of the modules, and no file carries `RPATH`.
- The twelve jobs pass on the branch; after the merge, a push to `master` runs six x86 jobs, and a manual run on `master` runs twelve.
- Pull request #149 shows as merged.

##### Dependencies And Decisions

D63 applies. The schedule and the manual run take effect only from the workflow files on `master`, the default branch; the check on the branch therefore uses a push to `arm-build`. GitHub turns off a schedule after 60 days without activity in the repository.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-10, the owner, for the plan of commit `8bb0f05`
Implementation Authorization: 2026-12-10, the owner, for the same plan; T1 runs on copies of the Base source, and the scope adds the book pages and the tag push condition by the owner's acceptance of the review findings (owner, 2026-12-10)
Superseded Plan Artifacts: none

0. Merge `master`, which carries this plan, into the local branch `arm-build`, so the results are recorded in the same register.
1. `configure/RULES_BASE` and `tools/check_deps.bash` as in Scope; T1, T2 and T3 on this host.
2. The six OS workflows as in Scope, with `git rm` of the six ARM files of the pull request; T4.
3. Push `arm-build` to `origin`; T5.
4. A comment on pull request #149 that tells the contributor how the change continues, prepared for the owner to post.
5. Merge `arm-build` into `master` without squashing, push; T6 and T7.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Build configuration | two copies of `configure` and `src/tools` of the clean `epics-base-src` (`git -C epics-base-src status` prints nothing); `make conf.base SRC_PATH_BASE=<copy>` with the code before the change on one copy and after the change on the other, `EPICS_HOST_ARCH` unset; compare the two copies and the make output | local Debian 13, `linux-x86_64` | byte for byte equal |
| T2 | Script | `tools/check_deps.bash` on an installed tree, before and after the change; compare standard output and exit status | local Debian 13, an installed 1.5.0 tree | equal |
| T3 | Script | `tools/check_deps.bash` with `EPICS_HOST_ARCH=linux-aarch64` on the x86 tree, which has no such folders | local Debian 13 | exit status not 0, with a message that names the missing folder |
| T4 | Workflow | the `Linter Run` workflow and a read of each matrix against the six files | GitHub Actions | the linter passes; each workflow has the two entries and the event condition of Scope |
| T5 | CI | push of `arm-build` | GitHub Actions | twelve jobs pass; in each ARM log, `make check.deps` reports a non-zero number of binaries and libraries and 0 files with `RPATH` |
| T6 | CI | push of `master` after the merge, then one manual run of each OS workflow on `master` | GitHub Actions | the push runs six x86 jobs that pass; the manual runs run twelve jobs that pass |
| T7 | Repository | read pull request #149 after the push of `master` | GitHub | state merged, with the four commits of the contributor |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-10T09:23Z | local Debian 13, `linux-x86_64`, Base `bf11a0c` | Pass: both runs exit 0 (before the change at 09:06Z, after the change at 09:23Z); the two copies are equal file for file, both with the two `--enable-new-dtags` lines in `os/CONFIG_SITE.linux-x86_64.linux-x86_64`, and the make output is equal; `epics-base-src` is unchanged | `work/tmp/m39/t1-before*`, `work/tmp/m39/t1-recheck*` |
| T2 | 2026-12-10T09:06Z | local Debian 13, installed 1.5.0 tree, `EPICS_HOST_ARCH` unset | Pass: standard output byte for byte equal, exit 0 both times; 86 binaries and 82 libraries, 0 with `RPATH` | `work/tmp/m39/t2-before.*`, `work/tmp/m39/t2-after.*` |
| T3 | 2026-12-10T09:06Z | local Debian 13, installed 1.5.0 tree, `EPICS_HOST_ARCH=linux-aarch64` | Pass: exit 2 with `ERROR: Directory '.../base/bin/linux-aarch64' does not exist.`; the code before the change ignored the variable, checked the `linux-x86_64` folders and exited 0 | `work/tmp/m39/t3-before.*`, `work/tmp/m39/t3-after.*` |
| T4 | 2026-12-10T09:32Z | GitHub Actions, push of `arm-build` at `7305876` | Pass: `Linter Run` success; each of the six OS workflows holds the two-entry `arch` matrix and the event condition of Scope (read of the files, and the push expanded each workflow to an `x86_64` and an `aarch64` job) | run 48515373031; the six workflow files at `7305876` |
| T5 | 2026-12-10T09:58Z | GitHub Actions, push of `arm-build` at `7305876` | Pass: twelve jobs success; each `aarch64` job checked 82 binaries and 76 libraries with 0 `RPATH`, and each `x86_64` job 86 and 80 with 0 `RPATH`; the `aarch64` installed tree has no ADVimba | runs 48515373099, 48515373089, 48515372876, 48515373511, 48515372878 and 48515373271; job logs in `work/tmp/m39/t5-*.log` |
| T6 | 2026-12-10T18:41Z | GitHub Actions, `master` at `e886b8d` | Pass: the push of `master` ran one `x86_64` job in each of the six OS workflows, all success; one manual run of each OS workflow on `master` ran an `x86_64` and an `aarch64` job, twelve jobs, all success | push runs 48612250782, 48612250724, 48612250579, 48612250445, 48612250775 and 48612250692; manual runs 48613341030, 48613369328, 48613557554, 48613586142, 48613609945 and 48613626293 |
| T7 | 2026-12-10T18:06Z | GitHub, pull request #149 | Pass: state merged at 2026-12-10T18:06:33Z, with the four commits of the contributor `d79a955`, `a402906`, `963ff00` and `6bcc641` | `gh pr view 149` |

##### Closure Evidence

- Landing: `master` moved from `8bb0f05` to `e886b8d` by a fast-forward to `arm-build`, pushed on 2026-12-10 (the push runs of T6 start at 18:06:34Z); `origin/master` read back at `e886b8d`. The change is `0df40fc` and `7305876`, with the results in `e886b8d`; the four commits of pull request #149 are on `master` with their hashes.
- T1 to T7 passed (Verification Results). The scheduled run, 06:00 UTC on the first day of each month, is not a completion check; its first run is 2027-01-01.
- Not covered: no IOC was run on `aarch64`; the checks are the build, the install and the static checks of the workflows.
- Observation: the `pull_request` runs of pull request #149 waited for the approval that the repository requires for a first-time contributor (`first_time_contributors`) and ended as failures without jobs when the pull request was merged; a pull request of a first-time contributor runs the OS workflows only after "Approve and run".

#### M40 - Move measComp to c5f4c30 with the fix of the offline start

Origin: 441e2e0 / M40
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

measComp is pinned to `f95e8a3` of the fork `jeonghanlee/measComp` (M37). The branch `site` of the fork holds 20 commits after it up to `c5f4c30` (`gh api repos/jeonghanlee/measComp/compare/f95e8a3...c5f4c30`, observed 2026-12-11T03Z). The commits that change the driver, the templates or the build are `82aca99` and `ee5428e` (2026-12-09: cold-start fixture cases, and the records that are processed once at the IOC start are filled at the first connection), `bd6694c` (2026-12-10: the bank settings show an alarm until the unit reports them) and `484d00d` (2026-12-10: `measCompApp/src/Makefile` adds `measComp_LIBS_Linux += uldaq` when `ULDAQ_DIR` is defined, and `measComp_SYS_LIBS_Linux += uldaq` otherwise), and `a4c356b` (2026-12-11: the driver holds no default thermocouple type or open detection, and `measCompTemperatureIn.template` gives `TCType` and `OpenTCDetect` the VAL 0, type J with the detection disabled, so a site database that relied on the old start value sets its own VAL); they reach `site` through the merges `a174f28`, `8963799` and `c5f4c30`. The changed files outside the register of the fork are six templates (one of them new, `measCompDeviceReconnect.template`), `drvMultiFunction.cpp`, the Makefile, `docs/reconnection.md`, `docs/source/measCompMultiFunctionDoc.rst` and the fixture (`tests/README.md`, `tests/reconnect_ioc.cpp`, `tests/test_reconnect.pl`). The head of `site` is `05a8ef8`; the commits from `a4c356b` to it change only the register of the fork (`gh api repos/jeonghanlee/measComp/compare/a4c356b...05a8ef8`), so the code of `c5f4c30` is that of `a4c356b`. `LAB-measComp` reported on 2026-12-10 that 18 fixture cases with 172 checks passed at `8963799` and that `libmeasComp.so` lists `libuldaq.so.1` when `ULDAQ_DIR` is defined, and on 2026-12-11 that the 4 new cases with 17 checks and the 18 cases with 172 checks passed at `a4c356b` (the fixture did not run on `c5f4c30` itself), that the enum, bounds, MAC, endpoint and digital cases were not run, and that `a4c356b` did not run on a real TC32 or E-TC (the last real-unit runs are of `ee5428e` and `bd6694c`). The fork adds after `f95e8a3` the cases `temperature-cold-start-reapply`, `temperature-cold-start-values`, `temperature-cold-start-online`, `temperature-calibration-reported`, `etc-calibration-reported`, `temperature-first-start-on`, `temperature-first-start-on-reapply`, `temperature-first-start-off-reapply` and `temperature-first-start-default`. `LAB-measComp` tries a further driver change that writes the type and the open detection less often; it is not on `site`. D64 opens this item; the move to `c5f4c30` is decided at stage 5 (T1) and with the acceptance of this plan.

Two lines of this repository depend on the link that the fork now makes itself. The rule `conf.measComp` of `configure/RULES_MODS_CONFIG` writes `measComp_LIBS_Linux += uldaq` into `CONFIG_SITE.local` of measComp, which `docs/maintainer/concepts/module-set.md` describes; at the new pin the fork Makefile adds the same entry. The section "a library with undefined symbols is rejected at installation" of `examples/iocsh/tests/verify_elf_inspection.bash` deletes that line from `CONFIG_SITE.local` to build a `libmeasComp.so` without libuldaq; at the new pin the Makefile adds the entry again while `ULDAQ_DIR` is defined, so the library is expected to keep libuldaq and the section to fail. T1 observes both.

##### Scope

Set `SRC_TAG_MEASCOMP` and `SRC_VER_MEASCOMP` to `c5f4c30` in `configure/RELEASE`, following `docs/procedures/module-bump-procedure.md`. Bring `docs/src/reference/module-pins.md`, the lines of `examples/iocsh/tests/verify_elf_inspection.bash` that name `measComp-f95e8a3` and `measComp f95e8a3`, and the other tracked lines that name the old pin to `c5f4c30`; add one entry under `### Unreleased` in `ChangeLog.md`; and add to the table of `tools/module-check/guest-meascomp-reconnect.bash` the cases that the README of the fork names at the new pin. Change the section of `verify_elf_inspection.bash` that builds a library without libuldaq so that it still builds one at the new pin, by the method of owner decision B. Keep or remove the link line of `conf.measComp` and its comment, and the sentence of `docs/maintainer/concepts/module-set.md` that names it, by owner decision A. The carry patch `patch/measComp-CONFIG_MEASCOMP.p0.patch` is examined against the new pin with the skill `patch` and kept, adjusted or retired as the examination shows.

Out of scope: the session on the real TC32 (M35); a change of the vendor library tag; the load of the new template `measCompDeviceReconnect.template` and the VAL of `TCType` and `OpenTCDetect` in a site database (the `tcmd` repository); a change of the measComp sources.

##### Completion Criteria

- `SRC_TAG_MEASCOMP` and `SRC_VER_MEASCOMP` are `c5f4c30`, `make patch` and `make patch.revert` are clean on a fresh clone, and the carry patch of measComp is kept, adjusted or retired with the reason recorded.
- `libmeasComp.so` of the installed tree lists libuldaq in `NEEDED`, and the link line of `conf.measComp` is kept or removed as owner decision A states.
- The module cycle and the measComp reconnection check (the cases of the table, including those added for the new pin) pass on both test machines.
- The whole loader suite passes on both machines with measComp `c5f4c30` installed, and its section on a library with undefined symbols still builds a rejected `libmeasComp.so`.
- A search of the tracked files for `f95e8a3` outside `docs/archive` and the register finds no line that names it as the pin, apart from the entry of M37 in `ChangeLog.md`; the book builds; the six CI systems pass on the pushed candidate; `ChangeLog.md` holds the entry.

##### Dependencies And Decisions

M37 supplied the previous move of the pin. D50 applies: Base stays at `tags/R7.0.10`, so the item does not wait for M7 or M8. D61 and D64 (2026-12-10) open the item, and M35 depends on it. The item needs the two test machines, which the session that provides them starts again on a new request after a capacity check; this is not a gate of this repository.

Owner decision A: the link line of `conf.measComp` (1) is removed with its comment and the sentence of `module-set.md`, because the fork Makefile adds the same entry when `ULDAQ_DIR` is defined; or (2) is kept, which is redundant at the new pin and keeps an older pin working. The owner chose (1) on 2026-12-10 after T1, whose second build kept `libuldaq.so.1` in `NEEDED` without the line; a return to `f95e8a3` or an earlier pin (step 3 on HOLD) restores the line.

Owner decision B: the section of `verify_elf_inspection.bash` builds a library without libuldaq at the new pin (1) by also deleting the line `ULDAQ_DIR` from `CONFIG_SITE.local`, so the Makefile takes `measComp_SYS_LIBS_Linux += uldaq`, whose outcome without the vendor path T1 observes; (2) by deleting the entry from the Makefile of the measComp source tree during the section; or (3) by moving the section to another module. The owner chose (2) on 2026-12-10 after T1, whose third build ended at the link with `cannot find -luldaq` and built no library, so (1) yields no library with undefined symbols; the section deletes the line `measComp_LIBS_Linux += uldaq` from `measCompApp/src/Makefile` of the source tree and restores the file afterwards.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-10, accepted by the owner in chat after a second-person pass on the plan with the candidate `c5f4c30`; owner decisions A and B are taken on the result of T1
Implementation Authorization: 2026-12-10, authorized by the owner in chat for the plan as accepted; the edit of the pin waits for IN and decisions A and B (step 3), and the push of the candidate needs the separate push delegation of the owner
Superseded Plan Artifacts: the plan with the candidate `8963799`, accepted and authorized by the owner in chat on 2026-12-10 and superseded the same day, before T1 ran, when the owner chose `c5f4c30` (D64)

1. Verify the repository-side claims: the pin and version lines, the files named in Scope, the carry patch and its rule, and every tracked file that `git grep -n -F 'f95e8a3'` finds (stage 2 of the procedure).
2. Run stages 1 to 4 of the procedure for measComp and record them in `work/meascomp-bump-20261210/`: the survey, the reverse dependencies, the diff `f95e8a3..c5f4c30` with the header and Makefile diff, the dry run of the carry patch at the new pin, and the README of the fork read against the table of the reconnection check. Build measComp at `c5f4c30` three times on the Debian 13 test machine, which holds an installed tree and the ULDAQ library of `1.2.2-2` (this checkout holds neither the fork nor ULDAQ: its `measComp-src` is a clone of `epics-modules/measComp` and `/usr/local/lib` has no libuldaq). In its checkout `~/sandbox/EPICS-env` at `origin/master`, pass `SRC_TAG_MEASCOMP=c5f4c30 SRC_VER_MEASCOMP=c5f4c30` on every `make` command line, move `measComp-src` into `work/trash`, and run `make reconf.modules`, `make MEASCOMP`, `make patch.measComp.apply` and `make conf.measComp`, the steps of `tools/module-check/guest-update.bash` up to the configuration. Then build with `make -C measComp-src` and read `measComp-src/measCompApp/src/O.linux-x86_64/libmeasComp.so`, which `make -C measComp-src clean` removes, with `readelf -d` three times: as configured; after deleting the line `measComp_LIBS_Linux` from `measComp-src/configure/CONFIG_SITE.local` and `make -C measComp-src clean`; and after deleting the line `ULDAQ_DIR` as well and cleaning again. Record the `NEEDED` entries and how each build ends. The builds install into `modules/measComp-c5f4c30` of the test tree without a link of `modules/measComp`. Present the finding for the decision IN or HOLD and for owner decisions A and B (stage 5, T1).
3. After IN, the two decisions and the explicit authority to edit the pin: edit `configure/RELEASE`, `conf.measComp` and `module-set.md` per decision A, the documents, the suite script per decision B, the table of the reconnection check and `ChangeLog.md`; push the commit only under the separate push delegation of the owner, because the cycle checks out the candidate from origin. When a check of T2 to T6 fails after the push, the maintainer decides IN or HOLD; on HOLD a new commit puts `f95e8a3` back (stage 6, step 1 of the procedure), pushed under its own push delegation.
4. Run the module cycle with `tools/module-check/cycle.bash` on both test machines (T2) and the reconnection check on both (T3).
5. Run the whole loader suite on both machines on the installed tree of T2 (T4).
6. Search for the old pin, read the changed documents and build the book (T5); observe the six CI systems on the pushed candidate (T6).

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Survey | stages 1 to 4 of `docs/procedures/module-bump-procedure.md` for measComp: `tools/update-release.bash check`, the git inspection of the upstream refs, the reverse-dependency search, `git diff --stat f95e8a3..c5f4c30` with the header and Makefile diff, `patch --dry-run` of the carry patch at the new pin, and the three builds of measComp at `c5f4c30` of step 2 of the Implementation Plan (with the `conf.measComp` line, without it, and without it and `ULDAQ_DIR`) read with `readelf -d` | local checkout; the three builds on the Debian 13 test machine | the findings are recorded in `work/meascomp-bump-20261210/`, every changed header is judged against each consumer, and the maintainer decides IN, A and B |
| T2 | Module cycle | `tools/module-check/cycle.bash measComp MEASCOMP <candidate> [site_checkout]`, with the pushed commit as the candidate | Debian 13 and Rocky Linux 8.10 test machines | every row passes with `rc=0` |
| T3 | Reconnection check | `tools/module-check/guest-meascomp-reconnect.bash [checkout] [root]` on each machine, with the EPICS-env checkout at the candidate and the cases of the table at the new pin | Debian 13 and Rocky Linux 8.10 test machines | every case passes within three attempts and the exit loop reports every run passed |
| T4 | Loader suite | `tools/module-check/guest-suite.bash` with every script on the installed tree of T2, with the edited script | Debian 13 and Rocky Linux 8.10 test machines | `run_all rc=0` and `FAIL lines: 0` on both, with the counts of the Expected results table of `examples/iocsh/tests/README.md`, and the section on a library with undefined symbols passes |
| T5 | Documents | `git grep -n -F 'f95e8a3'` over the tracked files outside `docs/archive` and the register, and `mdbook build docs` | local checkout | no line names `f95e8a3` as the pin, apart from the entry of M37 in `ChangeLog.md`, and the book builds without a warning |
| T6 | CI | the pushed candidate | the six CI systems | pass |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-11T03:30Z (local checkout) and 2026-12-11T04:15Z (builds) | local checkout; the three builds on the Debian 13 test machine (Debian 13.7, 2 vCPU, 8 GiB, baseline tree of EPICS-env `8c330ad` with `BUILD-END rc=0`, `make exist`, `make check.deps` and `make check.env` 0, RPATH 0 of 80, 75 entries in `modules`) | Pass | `tools/update-release.bash check` exit 0 (MEASCOMP `f95e8a3` to the branch head `05a8ef8`, whose code equals `c5f4c30`); `git grep -F f95e8a3` finds `configure/RELEASE`, `module-pins.md`, `verify_elf_inspection.bash` lines 137, 145 and 151 and the M37 entry of `ChangeLog.md`; no module lists `build.measComp` in `CONFIG_MODS_DEPS`; `f95e8a3..c5f4c30` has 20 commits and 16 files, no header file, and of the build files only `measCompApp/src/Makefile`; `patch --dry-run` of the carry patch at `c5f4c30` exit 0 without offset or fuzz; the nine cases of the Summary are in `tests/test_reconnect.pl` and `tests/README.md` of the fork and not in the table of the reconnection check, with the README limits 150s (cold-start), 120s (first-start) and 100s (calibration-reported), and no command line in the README for `temperature-cold-start-online`, `temperature-first-start-on-reapply` and `temperature-first-start-off-reapply`. The three builds of step 2 (`make -C measComp-src`): as configured exit 0 with `libuldaq.so.1` in `NEEDED`; without the line `measComp_LIBS_Linux` exit 0 with `libuldaq.so.1` in `NEEDED`; without it and the line `ULDAQ_DIR` exit 2 with `/usr/bin/ld: cannot find -luldaq` and no library. The owner decided IN in chat on 2026-12-10 after the result. Record in `work/meascomp-bump-20261210/` (`t1-local.md`, `t1/`, `prep/`), not tracked |
| T2 | 2026-12-11T04:31Z to 04:39Z | Debian 13.7 and Rocky Linux 8.10 test machines (fresh guests of the provisioner, 2 vCPU, 8 GiB memory, 60 GB disk; baseline tree of EPICS-env `8c330ad` with `BUILD-END rc=0`, `make exist`, `make check.deps` and `make check.env` 0, RPATH 0 of 80 and 75 entries in `modules` on both; Rocky Linux 8.10 with kernel 4.18.0-553.193.1 and gcc 8.5.0) | Pass | `tools/module-check/cycle.bash measComp MEASCOMP 1149ef0` ended with `CYCLE-DONE measComp 1149ef0`: build (`UPDATE-DONE`, link `modules/measComp -> ./measComp-c5f4c30` on both), patch round trip (on Debian 13: `make init`, `make patch` and `make patch.revert` rc=0, no status line after the revert), consumers (322 records, 0 FAIL lines, 37 modules inspected and 37 agree on both), installed tree (RPATH 0 of 81 files, 0 findings on both) and reverse dependencies (none); the installed `libmeasComp.so` lists `libuldaq.so.1` in `NEEDED` on both, and `CONFIG_SITE.local` of measComp holds no `LIBS_Linux` line; logs in `work/meascomp-bump-20261210/cycle/`, not tracked |
| T3 | 2026-12-11T04:55Z | the same test machines, EPICS-env checkout at `1149ef0`, fork at `c5f4c30060840f976776049f679202e3dc75377a` | Pass | `tools/module-check/guest-meascomp-reconnect.bash` ended with `RECONNECT-END rc=0` on both: `cases: 0 of 47 failed`, each case passed at its first attempt, including the nine added cases; the exit loop `endpoint-same-ip` ran 150 runs, 150 passed, 0 failed on both; logs in `work/meascomp-bump-20261210/reconnect/`, not tracked |
| T4 | 2026-12-11T05:10Z | the same test machines | Pass | `tools/module-check/guest-suite.bash` with every script: `run_all rc=0`, `FAIL lines: 0`, `records listed: 322` on both; the 16 scripts with a count equal the Expected results table of `examples/iocsh/tests/README.md` (`verify_elf_inspection` 31, `verify_dev_loader` 138, `verify_build_ids` 44); in the section on a library with undefined symbols, `libuldaq` was in `NEEDED` before (1), absent after the build without the line of the fork Makefile (0), the wrapper refused the module with status 78, and the restoring build recorded it again (1), and the fork Makefile holds the line again after the run; logs in `work/meascomp-bump-20261210/suite/`, not tracked |
| T5 | 2026-12-11T05:11Z | local checkout at `1149ef0` | Pass | `git grep -n -F 'f95e8a3' -- . ':!docs/archive' ':!docs/milestone-441e2e0.md'` found only the M37 entry of `ChangeLog.md`, and `mdbook build docs` ended with exit 0 and no warning line |
| T6 | 2026-12-11T05:11Z | the six CI systems on the pushed candidate `1149ef0` | Pass | `gh run list -R jeonghanlee/EPICS-env --commit 1149ef0d26dc60d82d20973da29d4e203fb81e45`: Debian 12, Debian 13, Ubuntu 24.04, Ubuntu 26.04, Rocky 8 and Rocky 10 ended with `success`, and so did Linter Run and Deploy Docs |

##### Closure Evidence

- Landing: commit `1149ef0` (the pin, `conf.measComp`, the documents, the suite script, the table of the reconnection check, `ChangeLog.md` and the plan of this row) is on `origin/master`. After `git fetch` at 2026-12-11T05:11:29Z, `origin/master` is `1149ef0d26dc60d82d20973da29d4e203fb81e45`. The assistant pushed it under the push delegation of the owner at 2026-12-11T04:31Z (2026-12-10 in the local time of the owner).
- Carry patch of measComp: kept unchanged; it applies and reverts at `c5f4c30` (T1, T2).
- Owner decisions: IN, A (1) and B (2) on 2026-12-10 after T1 (Dependencies And Decisions).
- Not covered: a run on a real TC32 or E-TC with `c5f4c30` is M35; the fork cases are fixture runs. From `c5f4c30` the shipped template gives `TCType` and `OpenTCDetect` the VAL 0 (type J, detection disabled), so a site database that loads it sets its own VAL before the session of M35. `LAB-measComp` tries a further driver change that is not on `site`.
- Test machines: two fresh guests of the provisioner hold the trees of T1 to T4; they are released by a finished notice when the owner no longer needs them.

#### M41 - Move the opcua module to the upstream commit 1fe8fb6 and retire its two site patches

Origin: 441e2e0 / M41
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The repository pins `opcua` at the upstream commit `62e4918` (M34) and carries three patches on it: `opcua-CONFIG_OPCUA` (a build patch), `opcua-disconnect-type-order` (M31) and `opcua-type-reload-cache` (M33). The owner reported the fault of M31 as `epics-modules/opcua#230` on 2026-12-09 (M32). The upstream maintainer did not take the change proposed in the review of pull request `epics-modules/opcua#231`, because it discards updates received before a connection loss, and merged his own fix on 2026-12-10: the commit `1fe8fb6` ("open62541: share ownership of custom type descriptions (#230)"), which keeps a custom type description alive while a cached value or a queued update uses it. `1fe8fb6` is 16 commits after `62e4918` (45 files changed); the range changes 16 header files, the Makefiles of `unitTestApp` only, and no file of `configure`, and no module of this repository lists `build.opcua` in `configure/CONFIG_MODS_DEPS`.

The runs of 2026-12-11 and 2026-12-12 on `1fe8fb6` without the two site patches (T2, T3) reported no error of the module, also in the runs where a notification for a structure item arrived while the subscriptions were deleted, which is the condition of the fault of M31.

##### Scope

- `configure/RELEASE`: `SRC_TAG_OPCUA` and `SRC_VER_OPCUA` set to `1fe8fb6`.
- `configure/RULES_SRC` and `configure/RULES_PATCH`: the rules of `opcua-disconnect-type-order` and `opcua-type-reload-cache` and their entries in the `patch` and `patch.revert` lists are removed. The two patch files are removed from `patch/`. `opcua-CONFIG_OPCUA` stays.
- `docs/src/reference/module-pins.md`, `docs/src/reference/make-targets.md`, `docs/maintainer/concepts/upstream-patch-carry.md` and `patch/README.md` name the new pin and no longer name the two patches; the record of the two patches moves from `patch/README.md` to `docs/archive/opcua-site-patches-62e4918.md`, which `patch/README.md` and `docs/README.md` link.
- `ChangeLog.md`: one entry under `### Unreleased`.

Out of scope: a comment on `epics-modules/opcua#231` (the owner decided on 2026-12-12 not to post one); the six risks that a reading of `1fe8fb6` named and no run checked (a member removed or renamed between two connections, a nested structure during a concurrent write, outgoing data built with the old model, the payload of an update dropped at queue overflow, the show commands without a lock, a clear during the dictionary read; the owner decided on 2026-12-14 not to track them, `docs/CLOSED_DOORS.md`, K23); a leak check; the upstream unit tests, which did not build in the trial tree.

##### Completion Criteria

- The pins name `1fe8fb6`, `opcua-CONFIG_OPCUA` applies to the pinned source with `--fuzz=0`, without offset and without a `.orig` or `.rej` file, reverts to a clean checkout and applies again, and `make -n patch` names no other patch of `opcua` (T1).
- On `1fe8fb6` without the two site patches, 100 runs of the opcua fixture test under Valgrind on each test machine and the fault cases of M33 on Rocky Linux 8.10 report no error with a frame of `opcua` or open62541, every IOC ends with status 0, and the structure member is read again after each reconnection (T2).
- 30 runs of the opcua fixture test without Valgrind on each test machine end with status 0 and without a core dump, and the upstream end-to-end tests pass on an AddressSanitizer build without a sanitizer report (T3).
- The module cycle passes on both test machines at the commit that carries the pin (T4).
- No tracked file outside `docs/archive`, this document, the entry of this row in `ChangeLog.md` and the two links to the archive file names the old pin or the two patches, and the book builds (T5).
- The six CI systems pass on the pushed commit (T6).

##### Dependencies And Decisions

The row depends on M32 (the report) and M34 (the pin it moves), which are Complete, and on D65. It has no G dependency. The owner decided on 2026-12-12 to record the results, to move the pin and to retire the two patches, and not to comment on the upstream pull request. The row is In progress since 2026-12-12 and Complete since 2026-12-13. The two test machines of T2 and T3 were shut down on the finished notices of 2026-12-12; the owner decided on 2026-12-12 to use them again for T4, so they are kept and are started again after the push of step 3 by a request to the peer session that provides the test machines, `OFFICE-cloud-provision`, which checks the capacity of its host before a start. That session started them on the request of 2026-12-12 and shut them down again on the finished notices of 2026-12-13.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-12, the owner in chat, for the plan and the checks as written here
Implementation Authorization: 2026-12-12, the owner in chat, for the pin move and the retirement of the two patches (steps 1 and 2) and for the module cycle on the two kept test machines (step 4); each commit and push of steps 3 and 5 needs its own authority
Superseded Plan Artifacts: none

1. Run the fix checks on `1fe8fb6` with `opcua-CONFIG_OPCUA` only: the 100 Valgrind runs on each test machine, the fault cases of M33, the 30 runs without Valgrind, and the upstream end-to-end tests on an AddressSanitizer build (T2, T3). Done before this row was written.
2. Set the pin, remove the rules, the list entries and the files of the two patches, and bring the documents to the new state (T1, T5). The two patch files are tracked, so they leave with `git rm` in the commit of step 3.
3. Commit and push under the separate commit and push authority, because the module cycle and the CI need the commit on `origin/master`.
4. Run `tools/module-check/cycle.bash opcua OPCUA <commit of step 3>` on both test machines (T4) and read the six CI systems (T6).
5. Record the results and the landing, and complete the row.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Patch | in a clean clone of `opcua` at `1fe8fb6`: `patch --dry-run --fuzz=0 -p0` and apply of `patch/opcua-CONFIG_OPCUA.p0.patch`, the revert with `tools/revert_patch.bash`, a second apply; `make -n patch` and `make -n patch.revert` | local | every step ends with status 0 without fuzz and offset, no `.orig` or `.rej` file remains, the revert leaves the clone clean, the second apply gives the same diff, and `make -n patch` names `opcua-CONFIG_OPCUA` as the only patch of `opcua` |
| T2 | Fault cases under Valgrind | the module built at `1fe8fb6` with `opcua-CONFIG_OPCUA` and the trial trace of M32: 100 runs of `verify_fixture_opcua` under Valgrind on each machine; `e-run.bash` of M33 with `ins` and `add12` (3 runs each), `same`, `swap`, `add3` (1 run each), `e2` (2 runs) and `e3` (1 run); as a control the cases `ins` and `add12` (3 runs each) on `62e4918` with the three patches | Debian 13 (Valgrind 3.24.0) and Rocky Linux 8.10 (Valgrind 3.22.0) test machines | every IOC ends with status 0 and without a core dump; no Valgrind log names a frame of `opcua` or open62541 in an error; at least one run has a notification for the structure item while the subscriptions are deleted; the structure member is read again after each reconnection; the control gives the same result as `1fe8fb6` |
| T3 | Repeated runs and upstream tests | 30 runs of `verify_fixture_opcua` without Valgrind on each machine; the class `TestCustomStructure` (3 runs) and the whole `end2endTest` directory (1 run) of `1fe8fb6` on an AddressSanitizer build without source change | both test machines; the local Debian 13 host for the upstream tests | 30 of 30 runs with the first and the last `ioc sim exit status` 0 and no core file; the upstream tests pass without a sanitizer report |
| T4 | Module cycle | `tools/module-check/cycle.bash opcua OPCUA <commit>` | Debian 13 and Rocky Linux 8.10 test machines | `CYCLE-DONE opcua <commit>` with status 0, the link `modules/opcua -> ./opcua-1fe8fb6` and `opcua-CONFIG_OPCUA` as the only patch of `opcua` in the lists |
| T5 | Documents | `git grep` for `62e4918`, `disconnect-type-order` and `type-reload-cache` outside `docs/archive` and this document; `mdbook build docs` | local | the only hits are the entry of this row in `ChangeLog.md` and the two links to the archive file in `patch/README.md` and `docs/README.md`; the book builds with status 0 |
| T6 | CI | the six OS workflows on the pushed commit | GitHub Actions | all end with success |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-12T09:31Z | local, a clean clone of `opcua` at `1fe8fb63431128a68923be3d9e560577945eef69`, the working tree of this repository with the changes of step 2 | Pass: the dry run, the apply, the revert and the second apply ended with status 0 without fuzz and offset; no `.orig` or `.rej` file; the clone was clean after the revert; both applies give the same diff (sha256 `31bb53abd948a0cd…`); `make -n patch` names `opcua-CONFIG_OPCUA.p0.patch` as the only patch of `opcua`, and `make -n patch.revert` ended with status 0 | `work/tmp/m41/t1.log` (local, not tracked) |
| T2 | 2026-12-11T20:52Z to 2026-12-12T02:33Z; the control 2026-12-12T08:32Z to 08:38Z | Debian 13 (Valgrind 3.24.0) and Rocky Linux 8.10 (Valgrind 3.22.0) test machines, the checkout at `1149ef0` with the pin overridden to `1fe8fb6` in `configure/RELEASE.local`, `opcua-CONFIG_OPCUA` and the trial trace of M32 applied, the library loaded from `modules/opcua-1fe8fb6` | Pass: on each machine 100 of 100 runs (runs 101 to 200) have the first and the last `ioc sim exit status` 0 and no core file, and 400 trace lines, 4 in each run. A notification arrived while the subscriptions were deleted in 9 runs on Debian 13 and in 7 runs on Rocky Linux 8.10, with 3 and 1 item lines of a custom type. Of the 612 Valgrind logs of each machine, which include 2 rehearsal runs, 306 are of IOC processes and hold an `ERROR SUMMARY` line; on Debian 13 all 306 report 0 errors, and on Rocky Linux 8.10 102 report 0 errors and 204 report errors, all of them in `read_history_range` of `libreadline.so.7.0`; no log names a frame of `opcua` or open62541. The other 306 logs of Debian 13 hold only the 6 header lines of a child process of an IOC process; this was not read on Rocky Linux 8.10. The 12 cases of `e-run.bash` on Rocky Linux 8.10 (2026-12-11T20:52Z to 21:10Z) ended with status 0 of the IOC and 0 logs with a frame of `opcua` or open62541; `SIM:Udt:Int` was 42 after each of the 9 reconnections to a model and after each `SIGCONT`, and the 20 cycles of `e3` each read a value. The control on `62e4918` with the three patches (the module rebuilt at 2026-12-12T08:32Z, no trace) gave the same result in 6 of 6 runs | `work/opcua-1fe8fb6/summary-<os>.txt`, `ab-read-<os>.log`, `vg-nosum-debian13.log`, `cd-series-rocky8.log`, `ctrl-build-<os>.log`, `ctrl-series-rocky8.log` and `guest-evidence/ev-<os>.tgz` (local, not tracked) |
| T3 | 2026-12-12T05:45Z to 07:18Z (the 30 runs); 2026-12-11T22:27Z to 22:37Z (the upstream tests) | the same test machines and build for the 30 runs; the local Debian 13 host, gcc 14.2.0, an AddressSanitizer build of `1fe8fb6` without source change and with `detect_leaks=0`, for the upstream tests | Pass: on each machine 30 of 30 runs (runs 201 to 230) have the first and the last `ioc sim exit status` 0 and no core file; the 120 trace lines of each machine report 0 notifications while the subscriptions were deleted, so these runs did not meet the condition of the fault. `TestCustomStructure` ended with 5 passed in 3 of 3 runs and the directory `end2endTest` with 82 passed and 4 xfailed, without a sanitizer log. Not shown: on the source of the pull request before the fix (`27e0865`) with the merged tests, `test_queued_value_with_new_types` failed in 1 run with a timeout and without a sanitizer report, so its ability to detect the fault is not confirmed; the unit tests did not build | `work/opcua-1fe8fb6/summary-<os>.txt`, `e-read-<os>.log`, `g-main-1` to `g-main-3`, `f-e2e-1`, `g-ctrl-1` (local, not tracked) |
| T4 | 2026-12-12T23:58Z to 2026-12-13T00:12Z | Debian 13 and Rocky Linux 8.10 test machines, the two machines of T2 and T3 started again; before the run each had the checkout at `1149ef0`, the link `modules/opcua -> ./opcua-62e4918` and `opcua-src` at `62e4918` with the three patches | Pass: `tools/module-check/cycle.bash opcua OPCUA 08510ee` ended with `CYCLE-DONE opcua 08510ee` and status 0, and each of its 15 logs ends with `rc=0`: build (`UPDATE-DONE opcua 08510ee`, link `modules/opcua -> ./opcua-1fe8fb6`, and `opcua-CONFIG_OPCUA.p0.patch` the only patch applied to `opcua-src`, on both), patch round trip (on Debian 13: `init rc=0`, `patch rc=0`, `revert rc=0`, no status line in any tree), consumers (on both: `run_all rc=0`, 0 FAIL lines, 322 records, the minimal IOC with exit status 0, 37 modules inspected and in agreement, with `verify_fixture_opcua` among the scripts), installed tree (on both: RPATH in 0 of 105 executable files and in 0 of 95 shared libraries, 0 findings, no reverse dependency). After the run `libopcua.so.0.12` in `modules/opcua-1fe8fb6` of each machine is the build of the cycle (2026-12-13T00:08Z and 00:07Z) and holds no string of the trial trace of T2 | `work/opcua-bump-1fe8fb6/` and `work/tmp/m41/t4-cycle.out` (local, not tracked); the state before the run and the read of `libopcua.so.0.12` after it were command output of the session and are kept in no file |
| T5 | 2026-12-13T00:27Z | local, the checkout at `08510ee` with a clean working tree | Pass: the search at `08510ee` finds 3 lines outside `docs/archive` and this document: the entry of this row in `ChangeLog.md` and the links to the archive file in `patch/README.md` and `docs/README.md`; `mdbook build docs` ended with status 0. The same search and build had passed on the working tree on 2026-12-12, before the commit | the commands of the Method |
| T6 | 2026-12-12T23:57Z to 2026-12-13T00:27Z | GitHub Actions, commit `08510ee` | Pass: the six OS workflows ended with success: Debian 12 (run 49042952593), Debian 13 (49042952712), Rocky 8 (49042952647), Rocky 10 (49042952598), Ubuntu 24.04 (49042952603) and Ubuntu 26.04 (49042952641). Linter Run and Deploy Docs also ended with success | `gh run list -R jeonghanlee/EPICS-env --commit 08510ee90ed00313326b4752b07a5a2747c75ff2`, read at 2026-12-13T00:27Z |

##### Closure Evidence

- Landing: commit `08510ee` (the pin, the rules, the removal of the two patch files, the documents, the archive record, `ChangeLog.md` and the plan of this row) is on `origin/master`. After `git fetch` at 2026-12-12T23:57:12Z, `origin/master` is `08510ee90ed00313326b4752b07a5a2747c75ff2`. The assistant committed and pushed it under the commit and push delegations of the owner at 2026-12-12T23:57Z.
- Retired patches: `opcua-disconnect-type-order` and `opcua-type-reload-cache`; their record is `docs/archive/opcua-site-patches-62e4918.md`. `opcua-CONFIG_OPCUA` stays and applies at `1fe8fb6` (T1, T4).
- Owner decisions: the pin move and the retirement, and no comment on `epics-modules/opcua#231` (D65, 2026-12-12).
- Not covered: the six risks named under Scope (not tracked, `docs/CLOSED_DOORS.md`, K23), a leak check and the upstream unit tests.
- Test machines: the two machines are shut down since the finished notices of 2026-12-13, which state that they are not needed; their removal is the decision of the owner through the session that provides them.

##### GitHub Projection

Title: none
Labels: none
GitHub Milestone: none
Observed State: none
Observed Labels: none
Observed Milestone: none
Last Compared: never

#### M42 - Move sequencer to R2-2-10

Origin: 441e2e0 / M42
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The pin of sequencer is `tags/R2-2-9` (version 2.2.9). The upstream project tagged `R2-2-10` (tag object `c67d231`, commit `16ac5cf`) and published its release on 2026-12-15T14:01:11Z, the first release since the move of the module to `epics-modules` on GitHub. `R2-2-10` is 20 commits ahead of `R2-2-9` and changes 24 files (`gh api repos/epics-modules/sequencer/compare/R2-2-9...R2-2-10`, read on 2026-12-15). Its release notes name three changes: the member `varSize` of `struct seqProgram` uses `size_t` (`src/seq/seq_snc.h`), which needs every existing sequencer program to be compiled again; `seq_queue` uses `epicsAtomic` operations and memory barriers (`src/seq/seq_queue.c`, with its test); and the prototypes of `lemon` have their missing arguments, so that it compiles under C23, the default of GCC 15 (`src/lemon/lemon.c`). This repository carries no sequencer patch. `configure/CONFIG_MODS_DEPS` lists `build.sequencer` for sscan, calc, asyn, std, mca, measComp and motor, and names sequencer (`support/lemon/lemon.c`) among the modules that build with the C17 bridge on Ubuntu 26.04.

##### Scope

Judge `R2-2-10` against the Base pin that M7 lands, `tags/R7.0.11` (D68), and record the decision with the owner; move `SRC_TAG_SNCSEQ` and `SRC_VER_SNCSEQ` in `configure/RELEASE`; bring the documents that name the installed version `2.2.9` to the new version (`docs/src/reference/module-pins.md`, `docs/src/concepts/installed-tree.md`, `docs/maintainer/concepts/module-set.md`, `docs/maintainer/procedures/run-ioc-with-outside-modules.md`); add one entry to `ChangeLog.md`; add to the loader suite a fixture that runs a sequencer program of a dependent module in an IOC of the installed tree, and name it in the scripts that `tools/module-check/cycle.bash` runs for sequencer; and run the module cycle, which rebuilds the modules that depend on sequencer.

Out of scope: the sequencer programs of the dependent modules other than the one of the fixture, which are rebuilt and not run; the removal of sequencer from the C17 bridge list of `configure/CONFIG_MODS_DEPS`, which is a decision of its own after a build on Ubuntu 26.04 without the bridge; the rebuild of site applications and IOCs outside the installed tree that are built against the sequencer; other module updates.

##### Completion Criteria

- `SRC_TAG_SNCSEQ` names `tags/R2-2-10` and `SRC_VER_SNCSEQ` the version of that tag, and no document outside `docs/archive`, `docs/source-inventory-1.5.0.tsv` and this register names `2.2.9` as the installed version.
- The module cycle of sequencer passes on the Debian 13 and Rocky Linux 8.10 test machines, with every module that lists `build.sequencer` rebuilt.
- A sequencer program of a dependent module runs in an IOC of the installed tree after the cycle, and the tests of the upstream release pass on the Base of both machines.
- The six OS workflows, the macOS workflow, `Linter Run` and `Deploy Docs` pass on the pushed commit.

##### Dependencies And Decisions

D68 (2026-12-16) places the item after M7 and M8: it starts when both are Complete, and its module cycle runs on the tree of the Base pin that M7 lands. The owner added the item on 2026-12-15 after the announcement of the release. The change of `varSize` breaks the binary interface between the sequencer library and the programs built against it, so a module built against 2.2.9 is not loaded with 2.2.10 without a rebuild; the cycle rebuilds the dependents inside the installed tree. The item needs the two test machines, which the session that provides them starts again on a new request after a capacity check; this is not a gate of this repository. Owner decisions of 2026-12-20, after the plan review: the Debian 13 side runs on a guest and not on the local host, because `cycle.bash` reaches every machine over SSH and the local host does not accept its own login, so the Debian 13 guest gets one whole build first; and the item gains two checks of a running sequencer program, the tests of the upstream release in a build of the upstream form and a new fixture of the loader suite, because the cycle alone rebuilds the programs and runs none. `OFFICE-cloud-provision` created the Debian 13 guest on 2026-12-20 and recorded for it and for the Rocky Linux 8.10 guest of M7 a use until 2026-12-22T08:00Z. Read on 2026-12-20 on the tree of M7 on the local host: `make runtests` in `sequencer-src` of the checkout fails for `test/compiler` and `test/validate`, because the tests look for `dbd/seqSoftIoc.dbd` and `snc` inside the source tree and this repository installs outside it; a clone of the tag `R2-2-9` built in the upstream form against the installed Base passes all of them (120, 16550 and 252 tests, about 2 minutes). The change of `varSize` from `unsigned` to `size_t` moves the members that follow it in `struct seqProgram` on a 64-bit system. The magic number of the structure is made from the release number by `src/common/seq_release.pl` (2002009 for 2.2.9, 2002010 for 2.2.10), so the 2.2.10 library refuses a program built against 2.2.9 with `seq: illegal magic number in state program.` before it reads any member; only a library whose magic was forced back to the old value reads the moved members (the program table of `std` then crashes `seqMacParse`, observed in a scratch build on 2026-12-20). D70 (2026-12-21) decides how the failed macOS check of T8 is investigated: by a run of `verify_fixture_seq_program` on the owner's Mac, which the owner starts, and not by a diagnostic change pushed to CI; the row stays In progress until that run shows the cause and T8 passes.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-20, the owner in chat, for the plan and the checks of this detail as rewritten on that day after the plan review and the two owner decisions (Dependencies And Decisions)
Implementation Authorization: 2026-12-20, the owner in chat, for the plan as accepted; each commit and each push needs its own delegation
Superseded Plan Artifacts: none

1. Prepare. Put the SSH destination of the new Debian 13 guest on the `debian13` line of `work/guest-hosts.env`, after a copy of the file to `work/tmp`, and check that both guests answer; when a guest is shut off or its time has passed, ask `OFFICE-cloud-provision` to start it again, and no run starts on it before the answer. Prepare the Debian 13 guest as `docs/procedures/release-procedure.md`, Test machines, says for a new guest: the host packages of the step `Install required packages` of `.github/workflows/debian13.yml` and the tools of the suite. Verify the repository-side claims: the pin and the version value, the dependents in `configure/CONFIG_MODS_DEPS`, the install directory `seq-<version>`, and the files that name `2.2.9`, by the search of `docs/procedures/module-bump-procedure.md`.
2. Read the 20 commits against the Base pin `tags/R7.0.11` (D68) by Stage 4 of `docs/procedures/module-bump-procedure.md`: for each changed source file what it changes for a module built against the library, and whether the installed names change. Record the reading in this row; the owner decided the move when the item was added, and a reading that speaks against it goes to the owner before step 4.
3. Write the fixture. A startup file under `examples/iocsh` loads the module `std`, loads the database `delayDo.db` of that module and starts its program `delayDo` with `seq`; `examples/iocsh/tests/verify_fixture_seq_program.bash` starts it through the installed `iocsh.bash` and reads the state that the program writes to its state PV. Add the script to `examples/iocsh/tests/run_all.bash`, to the scripts of sequencer in `tools/module-check/cycle.bash`, and to the documents that list the scripts of the suite (`examples/iocsh/tests/README.md`, `docs/procedures/module-bump-procedure.md`). Run T1 on the tree of M7 on the local host, where sequencer is 2.2.9.
4. Edit the pin and the version value, the four documents and `ChangeLog.md`, and run T2. Commit the fixture and the move as two commits under the owner's delegation: the first holds the fixture with the old pin and is the baseline commit, the second holds the move and is the candidate.
5. Prove on the local host that the fixture can fail (T3): the copy of the installed tree, the scratch build of `R2-2-10` and the changed record are made in scratch directories, and the installed tree of M7 is not changed; the copy is built by hand and the real update (`guest-update.bash`) is not used for it.
6. Tell `LAB-EPICS-env` of the move before the push, because a module built against sequencer 2.2.9 outside the installed tree needs a rebuild. Push under the owner's delegation; the test machines fetch the candidate from origin (`docs/procedures/release-procedure.md`, step 6).
7. Build the whole tree once on the Debian 13 guest at the baseline commit, with `INSTALL_LOCATION=<sandbox>/epics` in `configure/CONFIG_SITE.local` as on the Rocky Linux 8.10 guest (T4), and bring the checkout of the Rocky Linux 8.10 guest to the baseline commit; run T1 on both guests.
8. Run the cycle with `tools/module-check/cycle.bash` on the candidate (T5), then T6 and T7 on both guests, and read the workflows (T8).
9. Record. Write the result of each check and claim in Verification Results, each number read from the retained output when it is written, and fill the judgement part of `reverse-deps.md` of the cycle.

##### Test Plan

Objective: sequencer `R2-2-10` builds in the distribution on EPICS Base 7.0.11, the modules built against it are rebuilt in the installed tree, and a sequencer program runs with the new library.

Claims:

- C1: the documents and the version texts agree with the new pin (T2).
- C2: on both test machines sequencer and its seven dependents rebuild at the candidate, and the installed tree is sound afterwards (T4 as the baseline of the Debian 13 guest, T5, T7).
- C3: a program of a dependent module that was rebuilt against 2.2.10 runs in an IOC of the installed tree (T1 as the state before the move, T5 with the fixture after it, T3 as the proof that the fixture fails when the program and the library do not match; the state of T3 is built by hand in a copy, see T3).
- C4: the release `R2-2-10` passes its own tests on the Base and the compiler of both machines (T6).
- C5: the workflows pass on the candidate (T8).

Size: 8 checks; 1 whole build on the Debian 13 guest; 1 module cycle on each of the two guests, each with the rebuild of sequencer and of seven modules; 2 scratch builds of sequencer in the upstream form for T6, one on each guest; 1 proof on the local host (T3) with 5 runs on a scratch copy of the installed tree and 2 scratch builds of sequencer (`R2-2-10`, and `R2-2-10` with the magic forced back), which leaves the installed tree unchanged; 4 new or changed files of the suite (the startup file, the script, `run_all.bash`, `cycle.bash`) beside the documents. No rerun is planned.

Stop conditions: a check that fails is reported with its output and not run again; a failure of T5 caused by the module returns the item to the reading of step 2 (`docs/procedures/module-bump-procedure.md`, the rule on a failed Stage 6); a guest that does not answer stops the runs on that machine.

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Fixture on 2.2.9 | `tools/module-check/guest-suite.bash` with the one script `verify_fixture_seq_program` | the tree of M7 on the local host (step 3); the Debian 13 guest after T4 and the Rocky Linux 8.10 guest, both at the baseline commit (step 7) | the IOC starts, the state PV of the program reads the state that the program writes after its start, the script ends with `fail=0`, and the run prints `run_all rc=0` and `FAIL lines: 0` |
| T2 | Documents | `git grep` for `R2-2-9` and `2.2.9` outside `docs/archive`, `docs/source-inventory-1.5.0.tsv` and this register; `mdbook build docs` | local | the only hits are entries of `ChangeLog.md`; the book builds with status 0 |
| T3 | Proof that the fixture can fail | the run of T1 on a scratch copy of the installed tree of the local host, in which the directory `seq-2.2.9` holds the libraries of a scratch build of `R2-2-10` and its `cfg/build-record` and `cfg/build-record.sha256` are made to agree with them (a state built by hand: the real loader refuses the swapped libraries first with status 78, shown by the run before the record is changed); controls: the unchanged copy and the restored copy pass `ok=7 fail=0` | local Debian 13 host | the IOC starts and the library prints `seq: illegal magic number in state program.`, the state PV stays `init`, the IOC ends with status 0, the checks of banner, state and `seqShow` fail (`ok=2 fail=5`) and `run_all rc=1`; the cause (layout shift of `varSize`) is an explanation checked in a second scratch build whose magic was forced back to 2002009: the IOC ends with `SIGSEGV` in `seqMacParse` (status 139) |
| T4 | Baseline build | `tools/module-check/guest-baseline.bash` without `--rebuild` in `<sandbox>/EPICS-env` at the baseline commit; then `LC_ALL=C make exist LEVEL=1`, `make check.deps` and `make check.env` | Debian 13 guest | the last line of the build is `BUILD-END rc=0`, the install location ends in `7.0.11`, and the three checks end with status 0 |
| T5 | Module cycle | `tools/module-check/cycle.bash sequencer SNCSEQ <candidate>` | Debian 13 and Rocky Linux 8.10 guests | `CYCLE-DONE sequencer <candidate>` with status 0, the link `modules/seq -> ./seq-2.2.10`, the seven modules that list `build.sequencer` rebuilt, the scripts of the cycle with `verify_fixture_seq_program` among them ending with `fail=0`, and every log ending with `rc=0`. Recorded beside it, and not part of the result: whether the directory `seq-2.2.9` stays in `modules` |
| T6 | Upstream tests | a clone of the upstream repository at `R2-2-10` in a scratch directory of the sandbox, `EPICS_BASE` set to the installed Base in `configure/RELEASE.local`, `make` and `make runtests` | Debian 13 and Rocky Linux 8.10 guests | `make runtests` ends with status 0 and every test group prints `Result: PASS`; the control is the same build at `R2-2-9` on the local host, which passed on 2026-12-20 |
| T7 | Installed tree | `LC_ALL=C make exist LEVEL=1`, `make check.deps` and `make check.env` in the checkout after the cycle | Debian 13 and Rocky Linux 8.10 guests | the three end with status 0 |
| T8 | CI | the six OS workflows, `macOS installed IOC`, `Linter Run` and `Deploy Docs` on the candidate | GitHub Actions | all end with success; only the macOS workflow runs the loader suite and its tree also holds sequencer and std, so its log shows the new script with `fail=0`; on Linux the script runs in T1 and T5 on the guests |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-20T08:31Z (2026-12-20 00:31 PST) on the local host; 2026-12-21T05:15Z (2026-12-20 21:15 PST) on the Rocky Linux 8.10 guest; 2026-12-21T05:39Z (2026-12-20 21:39 PST) on the Debian 13 guest | the tree of M7 on the local Debian 13 host (sequencer 2.2.9, std `27b6967`); the Rocky Linux 8.10 guest and the Debian 13 guest, each with its checkout at the baseline commit `4eaf450` | Passed on the local host and on both guests | On both guests, `guest-suite.bash` with the one script `verify_fixture_seq_program` printed `SUMMARY ok=7 fail=0`, `run_all rc=0`, `FAIL lines: 0` and `iocRun lines: 1` (logs `work/sequencer-bump/m42-t1-rocky8.log` and `m42-t1-debian13.log`). On the local host: `verify_fixture_seq_program exit 0, SUMMARY ok=7 fail=0` and `run_all rc=0`: the IOC reports `Sequencer release 2.2.9`, the state record reads `idle` after the start, `disable` after `enable` is set to 0 and `idle` again after it is set to 1, `seqShow` lists `delayDo` with the state set `delayDoMain`, and the IOC ends with status 0. Deviation: the run used `examples/iocsh/tests/run_all.bash` with `IOCSH_TEST_REPO` as the working checkout, which holds the new script, and not `guest-suite.bash`, whose checkout must hold the script and the tree. The first run failed one check by a defect of the new script, which read the exit status of the IOC from a pipeline; the script was corrected (log kept as `fixture-2.2.9-local-run1-script-defect.log`). Log: `work/sequencer-bump/fixture-2.2.9-local-run3.log` |
| T2 | 2026-12-20T08:32Z | local checkout with the changes of step 4 | Passed | The search finds one line, the entry of `ChangeLog.md` on the update to 2.2.9; `make -s print-SRC_TAG_SNCSEQ print-SRC_VER_SNCSEQ` prints `tags/R2-2-10` and `2.2.10`, and the install directory ends in `seq-2.2.10`; `mdbook build docs` ends with status 0. Log: `work/sequencer-bump/t2-documents.log` |
| T3 | 2026-12-21T01:03Z to 01:11Z (2026-12-20 17:03 to 17:11 PST) | scratch copy of the installed tree of M7 on the local Debian 13 host (`~/sandbox/m42-proof`), libraries of a scratch build of `R2-2-10` (`work/tmp/m42-probe`); the installed tree and the checkout were not changed | Passed | Predictions were written before the runs (`work/sequencer-bump/proof-prediction.txt`). Control 1, unchanged copy: `ok=7 fail=0`, `run_all rc=0`. Libraries swapped, record untouched: the loader refuses before the IOC starts with status 78 (`2 of 8 module libraries differ from their build record`), `ok=0 fail=7`, `run_all rc=1`. Record made to agree with the libraries: the IOC starts, reports `Sequencer release 2.2.10`, the library prints `seq: illegal magic number in state program.`, the state record stays `init`, `seqShow` lists no program, the IOC ends with status 0, `ok=2 fail=5` (the checks of startup and stop pass), `run_all rc=1`. Control 2, originals restored: `ok=7 fail=0`, `run_all rc=0`. Cause check, scratch build with MAGIC forced back to 2002009: the IOC ends with status 139, `ok=1 fail=6`, `run_all rc=1`; the debugger shows `SIGSEGV` in `seqMacParse` called from `seq` (`seq_main.c:93`) with `macStr=0x1d00000003`, the old `numEvFlags` (3) and `options` (0x1d) read at the offset of the new `params`. Deviation: my prediction of a crash for the second state was wrong (the magic refuses first); the expected result of T3 was corrected before this record. The state of the second run is built by hand. Logs: `work/sequencer-bump/proof-*.log` hold the summary lines and the status of `run_all`; the IOC statuses, the library messages and the debugger stack are in `~/sandbox/m42-proof/logs-proof`, `logs-proof2`, `logs-proof3` and `gdb/gdb.out` of the local host |
| T4 | 2026-12-21T05:15Z to 05:39Z (2026-12-20 21:15 to 21:39 PST) | Debian 13 guest, `~/sandbox/EPICS-env` at the baseline commit `4eaf450`, `INSTALL_LOCATION` as `<sandbox>/epics` | Passed | The last line of the build log is `BUILD-END rc=0` with 75 `modules entries`; the install location is `/home/vmadmin/sandbox/epics/1.5.0/debian-13/7.0.11`; `make exist LEVEL=1`, `make check.deps` (ABSPATH 0 of 80, LOSTORG 0 of 80) and `make check.env` (`findings: 0`) end with `rc=0`. Logs: `work/sequencer-bump/m42-baseline-build-debian13.log` and `m42-t4-checks-debian13.log` |
| T5 | 2026-12-21T05:47Z to 05:57Z (2026-12-20 21:47 to 21:57 PST) | Debian 13 and Rocky Linux 8.10 guests, `cycle.bash sequencer SNCSEQ cfb4f5452ea922f5a3effd986c5454592b9b4944` | Passed | The run printed `CYCLE-DONE sequencer cfb4f5452ea922f5a3effd986c5454592b9b4944`; the 29 logs of `work/m42-cycle` all end with `rc=0`. On both guests the link is `modules/seq -> ./seq-2.2.10`, sequencer was built from the candidate (`build-<os>.log`), and its seven dependents were rebuilt: `std` in the form `new source tree` and `asyn`, `calc`, `mca`, `measComp`, `motor` and `sscan` in the form `distclean`. The consumers run printed `verify_install_metadata` `ok=13 fail=0`, `verify_dependency_graph` `ok=18 fail=0` and `verify_fixture_seq_program` `ok=7 fail=0`, then `run_all rc=0`, `FAIL lines: 0` and `iocRun lines: 1`. The directory `seq-2.2.9` stays in `modules` on both guests, and the five libraries of the dependents that name `libseq.so` (`libcalc.so`, `libmeasComp.so`, `libscanProgress.so`, `libstd.so` and `libtestEpicsSupport.so`) have the `RUNPATH` entry `seq-2.2.10` (the judgement of the reverse dependencies is in `work/m42-cycle/reverse-deps.md`, and the readout in `work/m42-t7/reverse-deps-links-*.log`) |
| T6 | up to 2026-12-21T18:02Z (2026-12-21 10:02 PST), the time of the last write of the logs | Debian 13 and Rocky Linux 8.10 guests, a clone at `R2-2-10` in `~/sandbox/m42-t6`, made from the checkout `~/sandbox/EPICS-env/sequencer-src` of the guest (its `origin` is `https://github.com/epics-modules/sequencer`) and not from the upstream address, `EPICS_BASE` the installed Base of 7.0.11 | Passed | On both guests `make` and `make runtests` end with `rc=0` and the three test groups print `Result: PASS`: `Files=1, Tests=120`, `Files=50, Tests=16550` and `Files=1, Tests=252`, the same counts as the control at `R2-2-9` on the local host. Logs: `work/m42-t6/t6-upstream-tests-debian13.log` and `t6-upstream-tests-rocky8.log` |
| T7 | 2026-12-21T18:02Z (2026-12-21 10:02 PST) | Debian 13 and Rocky Linux 8.10 guests, `~/sandbox/EPICS-env` at `cfb4f54` after the cycle | Passed | On both guests `LC_ALL=C make exist LEVEL=1`, `make check.deps` and `make check.env` end with `rc=0`; ABSPATH, LOSTORG and RPATH count 0 (Debian 13: 84 libraries and 94 programs, Rocky Linux 8.10: 97 libraries and 109 programs) and `check.env` prints `findings: 0`. Logs: `work/m42-t7/t7-installed-tree-debian13.log` and `t7-installed-tree-rocky8.log` |
| T8 | 2026-12-21T05:09Z to 05:39Z (2026-12-20 21:09 to 21:39 PST) | GitHub Actions, the pushed candidate `cfb4f54` | Failed | The six OS workflows, `Deploy Docs` and `Linter Run` ended with success. `macOS installed IOC` (run 50733073916) failed in the step `Run installed loader and simulator tests` with `Darwin scripts: PASS=17 FAIL=1 SKIP=2`: `verify_fixture_seq_program` printed `ok=6 fail=1`, and the one failed check is `program: seqShow lists delayDo with its state set` (pattern `^delayDo .*delayDoMain`); the other six checks of the script passed on macOS. This run does not show the cause, because the job log holds the name of the check and not the output of `seqShow`, which stays in the `loader-logs` directory of the runner; the cause was found on 2026-12-22 (below). Log copy: `work/m42-t6/macos-job.log` |
| T8, the failed check on the owner's Mac (D70) | 2026-12-22T20:06:50Z to 20:06:56Z (2026-12-22 12:06 PST) | macOS 26.7.3, arm64, a fresh clone at `c1aae87` installed in `~/m42`, run by the EPICS-env session on that Mac at the request of the owner | Failed, as in CI | `verify_fixture_seq_program` printed `ok=6 fail=1` with the same failed check. The IOC log does not hold the typed command `seqShow`: the header of its output (`Program Name ...`) follows the prompt on the same line, and the row that the check looks for, `delayDo ... delayDo delayDoMain`, is there at the start of its own line |
| T8, on the corrected scripts | 2026-12-22T20:41Z to 21:23Z (2026-12-22 12:41 to 13:23 PST) | GitHub Actions, `de5247a` | Passed | `gh run list --commit de5247ad3c7f9c4f04e9b2567e39a78f4cc473f3`: the six OS workflows, `Linter Run` and `macOS installed IOC` (run 51164597224) end with success. The macOS suite prints `PASS=18 FAIL=0 SKIP=2` with `verify_fixture_seq_program` `ok=7 fail=0`, and its checks after the move of the tree pass. `Deploy Docs` does not run for this commit, because no file of the book changes; its success on `cfb4f54` stands. The macOS workflow of `3da5d4b` (run 51161105206) ran no step, because GitHub gave it no runner. Log: `work/m42-mac/macos-de5247a.log` |

Cause of the failed check, found on 2026-12-22: the check as committed in `4eaf450` first looked for the line `> seqShow` in the IOC log and then for the row of `delayDo` after it. On Linux the IOC shell prints the commands that it reads from the FIFO of the test (`iocsh_test_ioc_start` in `examples/iocsh/tests/common.bash`), and on macOS it does not, so the search never started. Sequencer 2.2.10 and the program run correctly on macOS; the defect was in `examples/iocsh/tests/verify_fixture_seq_program.bash`. On six saved Linux logs a search for the row alone gives the same result as that check (three good runs found, three runs of T3 with a program that did not start not found). The reason is the error number of `tcgetattr` on a FIFO. When the input is not a terminal, GNU readline 8.3 echoes a command only for `ENOTTY`, `EINVAL` and `ENOTSUP` (`rl_prep_terminal` in `rltty.c`). A small program that calls `tcgetattr` and `readline` on a FIFO gets 102 (`EOPNOTSUPP`) on that Mac and echoes nothing, and gets 25 (`ENOTTY`) on Debian 13 and echoes the command; on an anonymous pipe and on a file both systems give `ENOTTY` and echo.

Owner decision of 2026-12-22: the check is corrected, and the correction is agreed with the EPICS-env session on the Mac first. This ends the condition of D70 that the fixture is not changed.

Correction, agreed with that session on 2026-12-22: the check looks for the row of `delayDo` alone, and the output of `seqShow` is printed into the log of the script.

| Run of the corrected script | Observed At | Result |
| --- | --- | --- |
| Local Debian 13 host, sequencer 2.2.9 | 2026-12-22T20:11:46Z (2026-12-22 12:11 PST) | Passed, `ok=7 fail=0` |
| The same with a copy that does not send `seqShow`, so that the check must fail | 2026-12-22T20:11:49Z (2026-12-22 12:11 PST) | Failed as intended, `ok=6 fail=1`, this check alone |
| Debian 13 guest, sequencer 2.2.10 | 2026-12-22T20:12:05Z (2026-12-22 12:12 PST) | Passed, `ok=7 fail=0` |
| Rocky Linux 8.10 guest, sequencer 2.2.10 | 2026-12-22T20:12:07Z (2026-12-22 12:12 PST) | Passed, `ok=7 fail=0` |
| The owner's Mac (macOS 26.7.3, arm64), sequencer 2.2.10, the installed tree after its move | 2026-12-22T20:19:11Z (2026-12-22 12:19 PST) | Passed, `ok=7 fail=0` |

Logs of the guests: `work/m42-mac/`.

The other macOS checks of `c1aae87` on the same Mac, reported by that session (2026-12-22T19:43Z to 20:19Z (2026-12-22 11:43 to 12:19 PST)):

| Check | Result |
| --- | --- |
| `make patch.revert` after `prepare`, then `make patch` | Passed: no changed tracked file and no `.rej` or `.orig` file in a source after the revert, and none of the two after the second apply |
| `scripts/install-macos.bash install` and `verify` | Passed: 144 Mach-O files, 0 findings |
| The whole loader suite with the script before the correction | `PASS=17 FAIL=1 SKIP=2`; the one failed check is the known one of `verify_fixture_seq_program` |
| The installed tree after its move: `verify` and `verify_elf_inspection` | Passed: 0 findings, `ok=4 fail=0` |

Line 55 of `examples/iocsh/tests/verify_fixture_ioc_demo.bash` also looked for a typed command and printed `records: 0` on macOS for the same reason; it is a print and not a check. Commit `de5247a` counts the records without the typed command. With a pattern that took only a prompt of digits and points the script printed `records: 2` on both guests; the committed pattern takes any prompt without a space, ran on the local Debian 13 host and on the Mac, and printed `records: 2` on both.

The whole loader suite with both corrections ran on the owner's Mac, reported by its session (2026-12-22T20:38Z to 20:48Z (2026-12-22 12:38 to 12:48 PST)): `PASS=18 FAIL=0 SKIP=2`, exit status 0, `records: 2`. The two scripts had the SHA-256 of those in `de5247a`.

Reading of the 20 commits (step 2), finished on 2026-12-22 from `work/sequencer-bump/stage4-compare.json`. It gives no reason against the move:

- Three files under `src/` change. In `src/seq/seq_snc.h` the member `varSize` of `struct seqProgram` becomes `size_t`; a program built against 2.2.9 has to be compiled again, and the library refuses one that was not (T3). `src/lemon/lemon.c` gets the arguments of six prototypes and changes no behavior. `src/seq/seq_queue.c` reads and writes its indexes with `epicsAtomic` and memory barriers; taking an element from a queue that is not empty used no mutex in 2.2.9 either.
- The installed names do not change: `libseq.so` (92) and `libpv.so` (20) export the same names in a build of 2.2.9 and of 2.2.10, the lists of files below `bin`, `include`, `lib` and `dbd` are the same (`cfg`, `configure`, `db` and `html` were not compared), and among the installed headers only `seq_snc.h` and `seq_release.h` differ.
- One difference in `seqQueuePutF`, found by reading and not reproduced: it reads the read index before it takes the mutex and does not read it again. When a program takes an element between the two, a put on a full queue can replace the last element although a place is free. No program of the module sources in this checkout uses a queue (`syncq` or `pvGetQ`, searched in the `*-src` directories without `sequencer-src`), so the distribution does not run this code; a site program with `syncq` does.
- The other commits change the documentation, the CI of the upstream project, its tests, and the release targets of its top `Makefile`.

##### Closure Evidence

- Landing: the commits `4eaf450` (the fixture), `cfb4f54` (the move), `3da5d4b` and `de5247a` (the corrections for macOS) are on `origin/master`. After `git fetch` at 2026-12-22T21:25Z (2026-12-22 13:25 PST), `origin/master` is `de5247ad3c7f9c4f04e9b2567e39a78f4cc473f3`, and `git merge-base --is-ancestor` holds for each of the four.
- Completion criteria: T1 to T7 passed on the guests and on the local host, and T8 passed on `de5247a`, with `Deploy Docs` from `cfb4f54` (Verification Results).
- Notice: `LAB-EPICS-env` was told of the move before the push of `cfb4f54` (2026-12-21T05:09Z (2026-12-20 21:09 PST)).
- GitHub issue: none.
- Test machines: no finished notice was sent for the Debian 13 and Rocky Linux 8.10 guests; they are valid until 2026-12-25T08:00Z (2026-12-25 00:00 PST).

#### M43 - Survey the upstream fixes after R7.0.11 for the Base carry

Origin: 441e2e0 / M43
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

M7 moves the pin of EPICS Base to `tags/R7.0.11` and settles the patches that are carried today. The fixes that the upstream project merged after that tag are a separate question: on 2026-12-16 the upstream branch `7.0` is 18 commits ahead of `R7.0.11` and its head is `2acd9ec` of 2026-12-15 (`gh api repos/epics-base/epics-base/compare/R7.0.11...7.0`), no release tag above `R7.0.11` exists, and the upstream milestone "Merge for 7.0.12" has 3 closed and 11 open items and no due date. `docs/procedures/upstream-fix-carry-procedure.md` decides which of them are carried, and it requires that the carry of pvxs is surveyed and refreshed in the same pass.

##### Scope

Run stages 1 to 6 of `docs/procedures/upstream-fix-carry-procedure.md` for EPICS Base on the range from `R7.0.11` to the head of the upstream branch `7.0` on the day of the survey, and the refresh of the pvxs carry in the same pass; present the full scored table to the owner; and, for the set that the owner adopts, generate, name and wire the patches, add their rows to `patch/README.md`, and write the decision record.

Out of scope: the 23 patches that M7 settles, a move of the Base pin, the move of pvxs to another version (M36), and a report to the upstream project.

##### Completion Criteria

- The decision record states the funnel of the survey (enumerated, removed, deferred, scored, met the rule, added or removed by the owner, selected) for EPICS Base and for pvxs.
- Every adopted Base patch applies and reverts on the pinned source, has its row in `patch/README.md`, and the summary agreement of the procedure holds; the adopted pvxs commits are carried and checked by M36 (D75).
- The module checks pass on both test machines and the six OS workflows pass on the pushed commit; when the owner adopts nothing, the decision record alone closes the row.

##### Dependencies And Decisions

D69 (2026-12-17) opens the item and places it after M7 and M8. It waits for M7, because the survey starts from the pin that M7 lands, and for M8, because the refresh of pvxs starts from the pin and the patches that M8 settles. It follows M42 (D69): the order is M7, M8, M42, M43, and no check of this item needs the result of M42. D70 (2026-12-21) relaxes that order: this item may start before M42 is Complete. pvxs has the release 1.5.4 above its pin `tags/1.5.3` (`git ls-remote --tags`, read on 2026-12-17). D71 (2026-12-21) moves that pin to 1.5.4 in M36 and carries `70e3c0a` and `1db6f24` there, so the refresh of pvxs in this item runs on the pin `tags/1.5.4` with the range `1.5.4...master`, and M36 generates the patches of those two commits; this item records the scored table of that range and the decision on every commit of it in its decision record. The first survey of the range on 2026-12-21 is kept in `work/pvxs-carry-154/`. Owner decisions of 2026-12-21, after the plan review: the panel of Stage 3 runs as the procedure says, five reviewers on the full surviving set of each track, which is at most 19 commits for EPICS Base and 19 for pvxs on 2026-12-21 (`gh api repos/epics-base/epics-base/compare/R7.0.11...7.0` and `repos/epics-base/pvxs/compare/1.5.3...master`, head `70c074b` and `291e2d0`) before the removals of Stage 2; and the use of the two test machines is extended, by a request to `OFFICE-cloud-provision`, only after the owner has adopted a set of patches, because T3 builds the whole tree only then (the use was extended on 2026-12-22 (2026-12-21 PST) from 2026-12-22T08:00Z to 2026-12-25T08:00Z (2026-12-25 00:00 PST)). D71, the same day, moved the pvxs baseline to 1.5.4: the pvxs track then has the 6 commits of `1.5.4...master` (5 after the removal of Stage 2) and the panel of Stage 3 runs on them; the Base track is unchanged. D75 (2026-12-22) places the patch of the adopted pvxs commit `340fecb` in M36 and limits the completion criterion on the adopted patches to Base; the owner decided it in chat, and the rest of the accepted plan is unchanged.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-21, the owner in chat, for the plan and the checks of this detail with the two decisions of Dependencies And Decisions
Implementation Authorization: 2026-12-21, the owner in chat, for the plan as accepted; each commit and each push needs its own delegation
Superseded Plan Artifacts: none

1. Stage 1: enumerate the range for EPICS Base and for pvxs and record the snapshot of each (the head commit and its date). For pvxs the pin of this survey is `tags/1.5.4`, the release that M36 moves the pin to (D71, Dependencies And Decisions), so the range is `1.5.4...master`.
2. Stages 2 and 2b: remove what is exclusively documentation, CI or test code, judged from the diff, and establish the dependencies between the fixes.
3. Stages 3 and 4: run the panel of five reviewers on the full surviving set and compute the rule outcome.
4. Stage 5: present the complete table and record the owner's decision.
5. Stage 6 and the patch work for the adopted set, then the checks of the Test Plan.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Patch set | on a fresh clone of the candidate: `make init`, `make patch`, `make patch.revert`, `make patch` | local Debian 13 host | each `make` ends with status 0, every adopted patch prints its `patching file` lines, and after the revert no `.orig` or `.rej` file exists |
| T2 | Summary agreement | the three counts of the Verification section of `docs/procedures/upstream-fix-carry-procedure.md` for each changed track | local checkout | the three numbers of each track agree |
| T3 | Module checks | `tools/module-check/guest-baseline.bash` without `--rebuild` in a fresh sandbox checkout of the candidate, as in M7 / T7 and M7 / T8, then `tools/module-check/guest-suite.bash` with every script on that tree | Debian 13 and Rocky Linux 8.10 test machines | the last line of the build is `BUILD-END rc=0`, and the suite prints `run_all rc=0` and `FAIL lines: 0` on both |
| T4 | CI | the pushed candidate | the six OS workflows | all end with success |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-22T00:50Z to 00:54Z (2026-12-21 16:50 to 16:54 PST) | local Debian 13 host, sandbox clone of the pushed candidate `2bc8de7` | Passed | `make init`, `make patch`, `make patch.revert`, a second `make patch` and a second `make patch.revert` ended with status 0; seven Base `Patching` lines in the order `01 02 03 04 site01 site03 site04` and two pvxs lines, identical in both applies; no `.orig` or `.rej`; `git status` of `epics-base-src` and `pvxs-src` empty after the revert; the statuses of the first four commands are in `work/m43-t1/t1.out`, the `Patching` lines in `patch1.log` and `patch2.log` and the output of the second revert in `revert2.log` beside it |
| T2 | 2026-12-22 (2026-12-21 PST) | local checkout of `2bc8de7` | Passed | Base carry: 4 files, 4 table rows, heading (4); Base site: 3 files, 3 subsections, heading (3); `patch/darwin/` holds 3 files outside the glob; the pvxs track is unchanged at `1.5.3` (2 files, 2 rows, heading (2)) |
| T3 | 2026-12-22T00:56Z to 02:29:42Z (2026-12-21 16:56 to 18:29 PST) | Debian 13 and Rocky Linux 8.10 test machines, fresh checkout of `2bc8de7` with its own install location | Passed | `guest-baseline.bash` ended with `BUILD-END rc=0` on both (Rocky 2026-12-22T01:20:02Z, Debian 2026-12-22T01:22:01Z); `make exist LEVEL=1`, `make check.deps` and `make check.env` ended with status 0 on both; `guest-suite.bash` ran all 17 scripts on both with `run_all rc=0` and `FAIL lines: 0` (Debian finished 02:29:42Z, Rocky 02:28:18Z), among them `verify_make_rules` with `ok=33 fail=0` and `verify_fixture_seq_program` with `ok=7 fail=0`; logs `work/m43-t3/` |
| T4 | 2026-12-22T00:47Z (2026-12-21 16:47 PST), read on 2026-12-22 (2026-12-21 PST) | GitHub workflows on `2bc8de7` (`gh run list --commit 2bc8de7f239dbe33595e9d94edaf5fc8f508572b`) | Passed | The six OS workflows (Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04), `Linter Run` and `Deploy Docs` ended with success. Outside the six, `macOS installed IOC` ended with failure: all its checks passed except `verify_fixture_seq_program` (`ok=6 fail=1`), the failure that D70 records for `cfb4f54`; the failed check line is `program: seqShow lists delayDo with its state set`, the same check as for `cfb4f54` |

Completion review of `docs/procedures/upstream-fix-carry-procedure.md`, 2026-12-22T05:45Z to 06:13Z (2026-12-21 21:45 to 22:13 PST), run by the assistant in the working session and called by the owner; every finding is resolved.

| Review | Target | Passes | Findings and disposition |
| --- | --- | --- | --- |
| Third-person | the complete patch result of `2bc8de7`: the four Base carry patches, the three Base site patches, the retired `7.0.11-site02`, the apply order and `patch/README.md` | 2; the second had no must-fix or minor finding | No defect in a patch. One minor finding, corrected: `patch/README.md` did not say whether a fix was deferred at the applicability gate (none was). One suggestion, applied on the word of the owner: the `Tested` cell of `7.0.11-site01` names the run on `R7.0.11`. One observation outside the target, corrected on the word of the owner: the apply-selection lists of both decision records had no overlap column |
| Second-person | the resulting documents: `docs/base-carry-7.0.11.md`, `docs/pvxs-carry-1.5.4.md`, the Base sections of `patch/README.md`, and the passages of `2bc8de7` in `docs/src/tutorial/first-environment.md` and `docs/maintainer/concepts/upstream-patch-carry.md` | 2; the second had no finding | One must-fix finding, corrected: the Base record named the variable `SRC_VER_EPICS_BASE`, which does not exist, for `SRC_VER_BASE`. Two minor findings, corrected: neither record named the procedure whose stages it cites, and the Base record said that the run-time effect of the fixes was not exercised, which the third-person review had done |

Evidence of the third-person review, on the local Debian 13 host: the hunks of the four carry patches equal those of the upstream commits for the carried files; the seven patches apply in order without fuzz or offset, revert to a clean source, and a second revert ends with status 0; a Base `R7.0.11` build without patches ends with status 139 on the case of each carried fix and the build with the seven patches does not (table in `docs/base-carry-7.0.11.md`, Verification); `make runtests` of Base ends with status 0 with the patches. The comparison was not run on Rocky Linux 8.10. Builds and logs: `work/m43-3rd/`.

##### Closure Evidence

- Landing: the commits `2bc8de7` (the four Base carry patches, the retired site patch `7.0.11-site02` and the documents), `bbd8204` (the decision records) and `ca2e3e8` (the corrections and the record of the Completion review) are on `origin/master`. After `git fetch` at 2026-12-22T06:14Z (2026-12-21 22:14 PST), `origin/master` is `ca2e3e831c07842ceb13395cef2009520e503848`, and `git merge-base --is-ancestor` holds for each of the three. The assistant committed and pushed `bbd8204` and `ca2e3e8` under the commit and push delegations of the owner.
- Completion criteria: the funnel of each track is in `docs/base-carry-7.0.11.md` and `docs/pvxs-carry-1.5.4.md`; the four Base patches apply and revert, have their rows, and the summary agrees (T1, T2); the module checks pass on both test machines (T3) and the six OS workflows pass on `2bc8de7` (T4). The two later commits change no patch file.
- Completion review: both reviews are in Verification Results, with every finding resolved.
- Carried by M36: the patches of the pvxs commits `70e3c0a`, `1db6f24` and `340fecb` (D71, D75).
- Not covered: the comparison of the fixes at run time on Rocky Linux 8.10; the macOS workflow, which failed on `verify_fixture_seq_program`; M42 found the cause and commit `3da5d4b` corrects the script.
- Test machines: no finished notice was sent for the Debian 13 and Rocky Linux 8.10 guests; they are valid until 2026-12-25T08:00Z (2026-12-25 00:00 PST).

#### M44 - Move measComp to the next pin of the fork

Origin: 441e2e0 / M44
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

M40 set the pin of measComp to `c5f4c30` of the branch `site` of the fork `jeonghanlee/measComp`, and this item moves it to `1f3d7ad`, the head of `site`, six commits after it (`gh api repos/jeonghanlee/measComp/compare/c5f4c30...1f3d7ad`, observed 2026-12-23T20Z). One of the six changes code: `f5a90aa` (issue `jeonghanlee/measComp#18`, closed), which reaches `site` through the merge `017ec97`; the other five change the register of the fork or merge. Its effect is:

- The driver no longer writes the thermocouple type and the open detection by itself at a connection. The records of `measCompTemperatureInReconnect.template` are the only writer. An IOC that does not load that template no longer gets the two settings back when the unit loses them in a power cycle. The driver still writes the rejection frequency and the calibration table again.
- The PINI of `TCType`, `OpenTCDetect`, `Scale` and `Filter` in `measCompTemperatureIn.template` is the macro `$(PINI=YES)`. The fork asks for `PINI=NO` where the reconnect template is loaded; with YES each of the four records is written twice at an IOC start with the unit on.

The changed files outside the register of the fork are `drvMultiFunction.cpp`, the two templates, `docs/reconnection.md`, `docs/source/measCompMultiFunctionDoc.rst` and the fixture (`tests/README.md`, `tests/reconnect_ioc.cpp`, `tests/test_reconnect.pl`); no header, no Makefile and no file under `configure` changes. The fork adds the cases `temperature-write-count-on` and `temperature-write-count-off`, each with the limit 120s in its README. Its register records 49 cases with 1235 checks passed on `f5a90aa` with simulated units on 2026-12-16, and no run on a real unit.

##### Scope

Set `SRC_TAG_MEASCOMP` and `SRC_VER_MEASCOMP` to `1f3d7ad` in `configure/RELEASE`, following `docs/procedures/module-bump-procedure.md`. Bring to `1f3d7ad` the row of measComp in `docs/src/reference/module-pins.md` and the lines 137, 145 and 151 of `examples/iocsh/tests/verify_elf_inspection.bash`. Add the two new cases to the table of `tools/module-check/guest-meascomp-reconnect.bash`, set the number of cases in its row of `docs/maintainer/reference/tools-and-scripts.md` to 49, and add one entry under `### Unreleased` in `ChangeLog.md` that states the two effects of the Summary. The carry patch `patch/measComp-CONFIG_MEASCOMP.p0.patch` stays when T1 and T2 show that it applies and reverts.

Out of scope: a change of the fork; the session on the real TC32 (M35); the PINI and the templates of a site database (the `tcmd` repository); the vendor library; and the installation of `1f3d7ad` into the lab tree, which `LAB-EPICS-env` decides with its owner.

##### Completion Criteria

- `SRC_TAG_MEASCOMP` and `SRC_VER_MEASCOMP` name `1f3d7ad`, and the carry patch of measComp applies and reverts at it.
- The module cycle, the measComp reconnection check with its 49 cases, and the whole loader suite pass on both test machines.
- No tracked file outside `docs/archive` and the register names `c5f4c30` as the pin, apart from its entry in `ChangeLog.md`; the book builds, and the six OS workflows pass on the pushed commit.
- `LAB-EPICS-env` has the commit and the build commands for the Base 7.0.10 tree of the session of M35.

##### Dependencies And Decisions

M40 landed the pin `c5f4c30`, which this item replaces. D69 (2026-12-17) added the item as Deferred, and D76 (2026-12-23) returns it to Not started with the pin `1f3d7ad`. M35 depends on it. The owner decided IN on 2026-12-24 (2026-12-23 PST) after T1 (stage 5 of the procedure).

The two test machines are the Debian 13 and the Rocky Linux 8.10 guests that served M36, M42 and M43. They were shut off on 2026-12-23 with their disks kept, and `OFFICE-cloud-provision` started them again for this item at 2026-12-23T20:22Z (2026-12-23 12:22 PST). They are shut down again since 2026-12-24T02:33Z (2026-12-23 18:33 PST), after the tests. This is not a gate of this repository. The checks use the sandbox `~/sandbox/m43` of each machine, whose installed tree was built from `dc805a4`: from that commit to `944cf95` only documents and scripts of the loader suite change (`git diff --stat dc805a4 944cf95`), so the tree holds every pin of `944cf95` (EPICS Base 7.0.11, pvxs 1.5.4, sequencer 2.2.10), and measComp is still at `c5f4c30` in it until T2. No site module is installed in it.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-24 (2026-12-23 PST), the owner in chat, after two second-person passes on the plan
Implementation Authorization: 2026-12-24 (2026-12-23 PST), the owner in chat, for the plan as accepted; the edit of the pin waits for IN (step 3), and each commit and push needs its own delegation
Superseded Plan Artifacts: none

1. Confirm that both guests answer; when one is shut off or its time has passed, ask `OFFICE-cloud-provision` to start it again or to extend its time. In `~/sandbox/m43` of each, confirm that `git -C EPICS-env status --porcelain` prints nothing, that the directory that `make -s print-INSTALL_LOCATION_EPICS` prints in `EPICS-env` (`~/sandbox/m43/epics/1.5.0/debian-13/7.0.11` and `~/sandbox/m43/epics/1.5.0/rocky-8.10/7.0.11`) holds `base` and `modules/measComp-c5f4c30`, and that the volume has at least 10 GB free.
2. Run stages 1 to 4 of the bump procedure for measComp and record them in `work/meascomp-bump-20261223/` (T1). Present the result to the owner for IN or HOLD (stage 5).
3. After IN, edit the files of the Scope. Run `git diff --check`, ShellCheck on the two scripts, and `mdbook build docs`. Commit and push under the separate delegations of the owner; the pushed commit is the candidate.
4. Run the module cycle on both machines (T2), then the reconnection check (T3), then the whole loader suite (T4). When a check fails because of measComp, the owner decides IN or HOLD again (stage 6 of the procedure); on HOLD a new commit puts `c5f4c30` back.
5. Search for the old pin (T5) and read the workflows of the candidate (T6).
6. Send `LAB-EPICS-env` the build for the session of M35: a checkout of a commit from `1149ef0` to `1bdbf90`, which pins `tags/R7.0.10`, with `SRC_TAG_MEASCOMP=1f3d7ad SRC_VER_MEASCOMP=1f3d7ad` on every `make` command line, the form that M40 / T1 used for `c5f4c30`; and the check that the build record has the line `base=7.0.10`.
7. Record the results here, copy the logs from the guests, and send the finished notice for them.

##### Test Plan

Each check runs once on each machine that it names. A check that fails is not run again before its cause is known.

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Survey | stages 1 to 4 of the bump procedure: `tools/update-release.bash check`; the diff `c5f4c30..1f3d7ad`; the headers and build files in it; `patch --dry-run -p0 --fuzz=0` of the carry patch at `1f3d7ad`; the search for modules that depend on measComp; and the list `%CASES` of `tests/test_reconnect.pl` of the fork compared with the table of `tools/module-check/guest-meascomp-reconnect.bash`, where the case `reconnect` of the list is the line `default` of the table | local checkout and a clone of the fork in `work/meascomp-bump-20261223/` | no header or build file changes, the patch applies, no module depends on measComp, and the list has 49 cases, of which the table lacks exactly the two write-count cases |
| T2 | Module cycle | `GUEST_SANDBOX='~/sandbox/m43' tools/module-check/cycle.bash measComp MEASCOMP <candidate> '' work/meascomp-bump-20261223/cycle` | Debian 13 and Rocky Linux 8.10 test machines | every row passes with `rc=0` and the run ends with `CYCLE-DONE measComp <candidate>` |
| T3 | Reconnection check | `tools/module-check/guest-meascomp-reconnect.bash ~/sandbox/m43/EPICS-env ~/sandbox/m43/reconnect` on each machine through `guest-run.bash` with the label `reconnect` and the log directory `work/meascomp-bump-20261223/reconnect`, with the checkout at the candidate | the same machines | `cases: 0 of 49 failed`, the exit loop reports 150 of 150 runs passed, and the last line is `RECONNECT-END rc=0` |
| T4 | Loader suite | `tools/module-check/guest-suite.bash ~/sandbox/m43/EPICS-env ~/sandbox/m43/iocsh-tests/full-meascomp` with every script, on the tree of T2, through `guest-run.bash` with the label `suite` and the log directory `work/meascomp-bump-20261223/suite` | the same machines | `run_all rc=0` and `FAIL lines: 0`, with the counts of the Expected results table of `examples/iocsh/tests/README.md` |
| T5 | Documents | `git grep -n -F c5f4c30 -- . ':!docs/archive' ':!docs/milestone-441e2e0.md'` and `mdbook build docs` | local checkout | only the entry of `c5f4c30` in `ChangeLog.md` is found, and the book builds without a warning |
| T6 | CI | the workflows of the pushed candidate | GitHub | the six OS workflows, Linter Run and Deploy Docs pass; the macOS workflow, which does not build measComp, passes or is recorded as not run when GitHub gives it no runner |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-24T01:28Z (2026-12-23 17:28 PST) | local checkout, a clone of the fork at `1f3d7ad954257f0497cb2ee3db68de0577bd6f25`, and the installed trees of both test machines (read only) | Pass | `tools/update-release.bash check` exit 0 (MEASCOMP `c5f4c30` to `1f3d7ad`); the range has 6 commits and 9 files, with no header, no dbd file, no Makefile and no file under `configure`; the dry run of the carry patch ends with exit 0 without offset or fuzz; no module depends on measComp: no line of `configure/CONFIG_MODS_DEPS` lists `build.measComp`, and in both trees only the two programs of measComp itself need `libmeasComp.so`; the list of the fork has 49 cases, and the table lacks `temperature-write-count-on` and `temperature-write-count-off`. Record in `work/meascomp-bump-20261223/t1-local.md`, not tracked |
| T2 | 2026-12-24T01:50Z to 01:58Z (2026-12-23 17:50 to 17:58 PST) | Debian 13 and Rocky Linux 8.10 test machines, checkout at `7b3accf`, Base 7.0.11 | Pass | every log ends with `rc=0` and the run with `CYCLE-DONE measComp 7b3accf1d0669af2bc4d09a98b98c5bcea147f45`; the build records name `source=1f3d7ad954257f0497cb2ee3db68de0577bd6f25`; the patch round trip on Debian 13 ends with 0 status lines in all trees; on both machines 37 modules agree with the effective configuration, no library has an RPATH (0 of 96), `make check.env` has 0 findings, and no module depends on measComp. Logs in `work/meascomp-bump-20261223/cycle/`, not tracked |
| T3 | 2026-12-24T01:58Z to 02:14Z (2026-12-23 17:58 to 18:14 PST) | the same machines, simulated units | Pass | on both machines `cases: 0 of 49 failed`, every case in its first attempt, the exit loop 150 of 150 runs passed, `RECONNECT-END rc=0`. The two write-count cases count 32 type writes and 32 open detection writes at the start and at the recovery, and one of each for a put of the held value. Logs in `work/meascomp-bump-20261223/reconnect/`, not tracked |
| T4 | 2026-12-24T02:14Z to 02:31Z (2026-12-23 18:14 to 18:31 PST) | the same machines, the tree of T2 | Pass | on both machines `run_all rc=0` and `FAIL lines: 0`; the counts equal the Expected results table of `examples/iocsh/tests/README.md`, and the three scripts without counts give the expected output (322 records, `32` before `ioc tc exit status 0`, the cut library 135, 0, 0 on Debian 13 and 0, 0, 0 on Rocky Linux 8.10). Logs in `work/meascomp-bump-20261223/suite/`, not tracked |
| T5 | 2026-12-24T02:32Z (2026-12-23 18:32 PST) | local checkout at `7b3accf` | Pass | the search finds only the entry of `c5f4c30` in `ChangeLog.md`; `mdbook build docs` exit 0 without a warning |
| T6 | 2026-12-24T02:32Z (2026-12-23 18:32 PST) | GitHub, `7b3accf` | Pass | Debian 12 (51485909420), Debian 13 (51485909358), Rocky 8 (51485909579), Rocky 10 (51485909502), Ubuntu 24.04 (51485909400), Ubuntu 26.04 (51485909621), Linter Run (51485909421), Deploy Docs (51485909399) and the macOS workflow (51485909511) all end with success |

##### Closure Evidence

- Landing: `7b3accf` is on `origin/master`; after `git fetch` on 2026-12-24 (2026-12-23 PST) `HEAD` and `origin/master` are both `7b3accf1d0669af2bc4d09a98b98c5bcea147f45`. The assistant committed and pushed it with the approval of the owner in chat.
- Build for M35: `LAB-EPICS-env` confirmed on 2026-12-24 (2026-12-23 PST) that it has the commit and the commands and that the targets exist at `1bdbf90`. It named two conditions on its side, which its owner decides: its checkout is at `8c330ad` and has to move to a commit from `1149ef0` to `1bdbf90` (or a separate clone is used), and `VENDOR_ULDAQ_PATH`, which the first message of this session left out, has to name the directory of the uldaq build in the lab tree. The second point was sent as a correction on the same day. The patch file of `1bdbf90` applies to the source of `1f3d7ad` in a dry run without offset or fuzz.
- Commands of that build, corrected on 2026-12-24 after `LAB-EPICS-env` ran them in a new clone: `<tree>` is the lab tree that the session uses. First run `make print-INSTALL_LOCATION_EPICS` in the checkout; it must print `<tree>`. When it does not, set `INSTALL_LOCATION=<parent>` in `configure/CONFIG_SITE.local`, where `<parent>` is the part of `<tree>` before `/1.5.0/<os>/7.0.10`, which the configuration adds itself; without that line a new clone uses `${HOME}/epics`. Then move an existing `measComp-src` aside and run in this order `make reconf.modules`, `make conf.release.modules` (it writes the `RELEASE.local` above the module sources; without it measComp takes the `EPICS_BASE` of its own `configure/RELEASE` and the build stops), `make MEASCOMP`, `make patch.measComp.apply`, `make conf.measComp`, `make check.module-deps MODULE=measComp`, `make build.measComp` with one `-o build.<dep>` for each of `asyn`, `calc`, `sscan`, `busy`, `scaler`, `sequencer`, `autosave`, `std` and `mca` (without them make also builds these nine modules, stops when their sources are missing, and installs them again into the tree when they are present), and `make symlink.measComp` (which moves the link `modules/measComp` to the new build; it was left out in the lab tree), each with `SRC_TAG_MEASCOMP=1f3d7ad SRC_VER_MEASCOMP=1f3d7ad VENDOR_ULDAQ_PATH=<dir>` on its command line. `<dir>` holds `lib/` and `include/` of the build of `uldaq-env` `5bf26d9`; it is `<tree>/vendor` when `<tree>/vendor/cfg/uldaq/build-record` exists and its `source` line begins with `5bf26d9`. Check: `<tree>/modules/measComp-1f3d7ad/cfg/build-record` has the lines `base=7.0.10` and `source=1f3d7ad954257f0497cb2ee3db68de0577bd6f25`, and `ldd` of the installed `libmeasComp.so` takes `libuldaq.so.1` from `<dir>/lib`. Apart from the two corrections the order is that of `tools/module-check/guest-update.bash`.
- Lab build: `LAB-EPICS-env` reported on 2026-12-24 that it built `1f3d7ad` from a new clone at `1bdbf90` and installed it as `modules/measComp-1f3d7ad` in the lab tree on EPICS Base 7.0.10, with the permission of its owner; its build record has `base=7.0.10` and `source=1f3d7ad954257f0497cb2ee3db68de0577bd6f25`, and `ldd` takes `libuldaq.so.1` from `<tree>/vendor/lib`. The link `modules/measComp` and the other measComp directories are unchanged. This is its report and was not read here.
- Not covered here: a run of `1f3d7ad` on EPICS Base 7.0.10 and on a real unit; the session of M35 did both on 2026-12-24.
- Test machines: 1065 files were copied from each guest and every sha256 matched; the finished notice was sent, and both guests are shut down since 2026-12-24T02:33Z (2026-12-23 18:33 PST) with their disks kept.

#### M45 - Add snmp3 as a module beside snmp

Origin: 441e2e0 / M45
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

The distribution holds the module `snmp` at `tags/v1.1.0.4ja` of `jeonghanlee/snmp`. `jeonghanlee/snmp3` is another module, device support for SNMP v1, v2c and v3 on EPICS 7. Its library in the IOC uses no Net-SNMP: one worker program, `snmp3Worker`, runs for each device address and does the network work. The release 0.2.0 was published on 2026-12-18 (`gh api repos/jeonghanlee/snmp3/releases`), at the commit `547eed7807e6136152bf82ac0c883c2f3f120f07`.

snmp3 0.2.0 does not build on the Base of this repository. `snmp3App/src/BaseVersion.h` stops the build on every version other than EPICS Base 7.0.10, and this repository pins `tags/R7.0.11`. Observed on 2026-12-25 (2026-12-24 PST) on the local Debian 13 host with clones of the tag in `work/snmp3-add-20261225/`: the unchanged source stops at that check; with only the check changed to 7.0.11 the whole build ends with status 0. No IOC was run. `origin/master` of snmp3 holds the same check on that day.

##### Scope

Add snmp3 at `tags/0.2.0` as a new module, following `docs/maintainer/procedures/add-or-bump-module.md`:

- `configure/RELEASE`: the block of the key `SNMP3` with `SRC_BASE_SNMP3=$(SRC_URL_JEONGHANLEE)`, not on macOS, because snmp3 supports Linux only.
- `configure/CONFIG_MODS_DEPS` (`snmp3_DEPS:=null.base`) and `configure/CONFIG_MODS_TYPES` (`snmp3_CONF_TYPE:=auto`). `configure/CONFIG_MODS_IOCSH` names the two libraries that an IOC maps, `snmp3Wire` and `snmp3`; the DBD is the default `snmp3.dbd`.
- A patch for the version check, with its apply and revert rules and its row in the patch inventory, because 0.2.0 refuses Base 7.0.11. It goes away with the release of snmp3 that accepts 7.0.11.
- One loader test, `examples/iocsh/tests/verify_snmp3.bash`, and its row in the README of the tests.
- The documents that list the modules: `docs/src/reference/module-pins.md`, `docs/src/reference/make-targets.md`, `docs/src/tutorial/first-environment.md` and `docs/maintainer/concepts/module-set.md`; and one entry in `ChangeLog.md`.

`snmp` stays as it is.

Out of scope: the removal or the replacement of `snmp`, a change of snmp3 itself, SNMP devices, SNMPv3 keys, and a site IOC that uses it.

##### Completion Criteria

- `configure/RELEASE` pins snmp3 at the release 0.2.0 beside `snmp`, and the audit of module dependencies reports no finding for it.
- On both test machines the module builds and installs, and an IOC started through `iocsh.bash` with the module snmp3 reads a value of the fixture agent of snmp3 through the installed worker.
- The whole loader suite passes on both test machines with `snmp` and snmp3 in the tree.
- The book builds and the six OS workflows pass on the pushed commit.

##### Dependencies And Decisions

D69 (2026-12-17) added the item and decided that `snmp` stays. D77 (2026-12-25) returns it to Not started with the release 0.2.0; a later release such as 0.2.1 changes the pin, and removes the patch of the Base version check with its rules when that release accepts the pinned Base.

`LAB-snmp3` answered on 2026-12-25 (2026-12-24 PST): the check states the version on which snmp3 was tested, and it found no code that needs an internal of 7.0.10; no IOC and no test of snmp3 ran on 7.0.11; no release 0.2.1 is planned yet, and `master` of snmp3 has changes after 0.2.0 that are still under test; Linux `aarch64` is untested, with no code known to be specific to `x86_64`. The plan therefore carries a patch for the check, and the checks T2 to T4 and T6 run snmp3 on 7.0.11. `LAB-snmp3` then reported that its owner means snmp3 to work on Base 7.0.10 and later, and asked for a run of the tests of snmp3 on 7.0.11 here (T6); the check in the snmp3 repository changes after that result, and a run on real units stays with `LAB-snmp3`.

The directory of the MIB files is compiled into `libsnmp3.so` as an absolute path of the install location, so MIB names in a tree that was moved need `mibDirs` or the system directories. Numeric object identifiers do not use it. This is read from `snmp3App/src/Makefile` and was not run.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-25, the owner in chat, for the plan and the checks as written here
Implementation Authorization: 2026-12-25, the owner in chat, for the steps 1 to 3; the commit, the push and the test machines need their own approval
Superseded Plan Artifacts: none

1. Make the patch of the version check: it accepts EPICS Base 7.0.10 and later and changes nothing else. Run the tests of snmp3 on a clone with that change (T6) and send the result to `LAB-snmp3`. When a test fails because of Base 7.0.11, stop and report to the owner.
2. Edit the files of the Scope except the loader test. On the local Debian 13 host, build and install snmp3 into a tree under `work/snmp3-add-20261225/` (T1).
3. Write `verify_snmp3.bash`. It starts `snmp3NativeAgent` of the installed module on the loopback address, starts an IOC through `iocsh.bash` with the module snmp3 and the installed `snmp3Worker`, and compares the value of one `longin` record with the value of the agent. Run it locally, and once with a wrong worker path, where it has to fail (T2). Name it in `run_all.bash`, `tools/module-check/cycle.bash` and `tools/module-check/plan-facts.pl`.
4. Commit and push under the separate delegations of the owner; the pushed commit is the candidate.
5. Ask `OFFICE-cloud-provision` to start the Debian 13 and the Rocky Linux 8.10 test machines. Run the module cycle (T3) and then the whole loader suite (T4) on both.
6. Read the workflows of the candidate (T5). With the trigger of the owner, run the Debian 13 workflow once by hand, which includes the `aarch64` entry; when snmp3 does not build there, the owner decides whether it is left out on `aarch64`. Record the results here, copy the logs, and send the finished notice for the machines. When M46 is ready by step 5, the two items share the machines and one run of T4.

##### Test Plan

Each check runs once on each machine that it names. A check that fails is not run again before its cause is known.

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Build | `make SNMP3`, the apply of the patch, `make conf.snmp3`, `make check.module-deps MODULE=snmp3`, `make build.snmp3`; the patch applied and reverted twice | local Debian 13 host, Base 7.0.11 | the build ends with status 0, the audit has no finding, the second apply and the second revert change nothing, and the metadata of the loader names the libraries that an IOC maps and `snmp3.dbd` |
| T2 | Loader, real worker | `verify_snmp3.bash`, and the same script with a wrong worker path | the tree of T1 | the record holds the value of the agent without an alarm; with the wrong path the script fails |
| T3 | Module cycle | `tools/module-check/cycle.bash` for snmp3 at the candidate | Debian 13 and Rocky Linux 8.10 test machines | every row passes and the run ends with `CYCLE-DONE snmp3 <candidate>` |
| T4 | Loader suite | the whole suite through `tools/module-check/guest-suite.bash`, with `verify_snmp3.bash` in it, on the tree of T3 | the same machines | `run_all rc=0` and `FAIL lines: 0`, with `snmp` and snmp3 in the tree |
| T5 | CI and documents | `mdbook build docs`, and the workflows of the pushed candidate | local checkout and GitHub | the book builds without a warning; the six OS workflows, Linter Run and Deploy Docs pass; the macOS workflow, which does not build snmp3, passes or is recorded as not run |
| T6 | Tests of snmp3 | in a clone of the tag 0.2.0 with the version check changed as in the patch, each once: `test_r5_components`, `test_records`, `test_record_ca`, `test_record_shutdown`, `test_reply_driven`, `test_recovery`, `test_request_sizing`, `test_getbulk`, `test_set_contract`, `test_message_size`, `test_localized_key`, `test_module_state` and `test_supervisor_ioc` (`.bash`), `test_qualification.py`, and `test_native.py --phase adapter`, all of `tests/rewrite`, against the fixture agent on the loopback address | local Debian 13 host, Base 7.0.11 with the patches of this repository | every program ends with status 0 and no FAIL line; `test_config.bash`, `test_lifecycle.bash`, `build_apcpdu.py` and `run_independence.py` are left out, because they check for the text 7.0.10 themselves |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-25T09:49Z (01:49 PST) | local Debian 13 host; a clone of this repository at `a2cf4b0` with the changed files of this item, installing under `work/snmp3-add-20261225/`; EPICS Base R7.0.11 with its patches | Pass | without the patch `make build.snmp3` stops at the version check with status 2; the patch applies and reverts, and the second apply and the second revert change nothing; the audit of the dependencies has no finding; the build ends with status 0, and the loader metadata names `libsnmp3.so` and `snmp3.dbd`, which was the expected result at that time. `libsnmp3Wire.so`, which an IOC maps too, was missing in it; T3 found that, and with the entry in `configure/CONFIG_MODS_IOCSH` the metadata names both libraries (Debian 13 test machine, 2026-12-25T11:26Z, 03:26 PST). The first form of the apply rule failed on the second apply and was changed before this result. Log `work/snmp3-add-20261225/t1.log` |
| T2 | 2026-12-25T09:52Z to 09:56Z (01:52 to 01:56 PST) | the tree of T1 with pvxs 1.5.4, `snmp` and the loader added | Pass | `verify_snmp3.bash`: 9 of 9 checks; the copy with a wrong worker path: 7 of 9 checks fail, and the two that pass state that something is absent. An IOC with the modules `snmp` and `snmp3` together reaches the end of `iocInit` and ends with status 0. Logs `t2-good.log`, `t2-bad.log` and `both.log` in `work/snmp3-add-20261225/` |
| T3 | 2026-12-25T19:29Z to 19:38Z (11:29 to 11:38 PST) | Debian 13 and Rocky Linux 8.10 test machines, candidate `6e48ce2` | Pass | every row passes on both machines and the run ends with `CYCLE-DONE snmp3 6e48ce2`: the build, the patch round trip (Debian 13), 38 modules inspected and agreeing, `verify_dependency_graph` 18 of 18, `verify_snmp3` 9 of 9, RPATH 0 of 99, no finding in the installed tree, and no module that depends on snmp3. The first run, on `b7640d1` (ended at 11:23Z, 03:23 PST), failed on both machines with 17 of 18 checks of `verify_dependency_graph`, because an IOC maps `libsnmp3Wire.so` and the loader metadata did not name it; `6e48ce2` holds the entry. `guest-update.bash` expects the source tree of an earlier pin, so a module that is new to a machine needs `make SNMP3` there once before the cycle. Logs `work/snmp3-add-20261225/cycle3/`, first run `cycle2/` |
| T4 | 2026-12-25T19:38Z to 19:57Z (11:38 to 11:57 PST) | the same machines, the tree of T3 | Pass | `run_all rc=0` and `FAIL lines: 0` on both, with every script of the suite and the counts of the Expected results table of `examples/iocsh/tests/README.md`; `records listed: 322`. The run lowered the free space by about 7.5 GB on Debian 13 and 9.6 GB on Rocky Linux 8.10. Logs `work/snmp3-add-20261225/suite/` and `guest-logs/` |
| T5 | 2026-12-25T20:06Z (12:06 PST) | local checkout and GitHub, `6e48ce2` | Pass | the book builds without a warning; the six OS workflows, Linter Run and the macOS workflow passed; the macOS workflow printed `SKIP verify_snmp3` and passed its 18 other scripts. Deploy Docs passed on `b7640d1` and did not start for `6e48ce2`, which changes no page of the published book |
| T6 | 2026-12-25T09:39Z to 09:48Z (01:39 to 01:48 PST) | local Debian 13 host; a clone of the tag 0.2.0 with the patch file of this repository; EPICS Base R7.0.11 with its patches | Pass | all 15 programs end with status 0 and without a FAIL line. An earlier run of the same day, on a Base built from `ffefbf0` without the four upstream patches, gave the same result. `LAB-snmp3` was told of both runs. Summary `work/snmp3-add-20261225/t6b/summary.txt` |

##### Closure Evidence

- Landing: `b7640d1` adds the module and `6e48ce2` its second loader entry; both are on `origin/master` (a fetch at 2026-12-25T20:06Z, 12:06 PST).
- Test machines: both were shut down after T4 with their disks kept, and the logs are copied.
- Linux `aarch64`: the Debian 13 workflow, started by hand on `6e48ce2` (run 51841372055, ended 2026-12-25T20:34Z, 12:34 PST), built and installed the distribution with snmp3 on `aarch64` and on `x86_64`, with no finding of `make check.env`. It starts no IOC, so snmp3 was not run on `aarch64`.
- Not covered: real SNMP units, SNMPv3 keys, and MIB names in a tree that was moved.
- At the next release of snmp3: change the pin; when that release accepts the pinned Base, remove `patch/snmp3-base-version.p0.patch`, its three rules in `configure/RULES_PATCH`, its two names in `configure/RULES_SRC`, and its rows in `patch/README.md`, `upstream-patch-carry.md` and `make-targets.md`.

#### M46 - Move measComp to the fix of PollTimeMS

Origin: 441e2e0 / M46
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

In the session of M35 the record `PollTimeMS` kept its last value without an alarm while the unit was off. The driver at `1f3d7ad` does not mark that parameter at a lost connection. The fork fixes it (G7). This item moves the pin from `1f3d7ad` to the commit that holds the fix.

Read on 2026-12-26T01Z (2026-12-25 17 PST) from the branch `fix-poll-time-status` at `3da6e60`, five commits after `1f3d7ad`: the driver changes by three lines of `drvMultiFunction.cpp`, which mark `PollTimeMS` as disconnected at a failed connection and at a disconnection and as valid again in the poll loop; `measCompTemperatureIn.template` gets a comment and no other change; the documents of the fork follow; and the fixture gets one case, `poll-time-status`, with the limit 120s, so its list has 50 cases. No header and no build file changes. The carry patch applies to it in a dry run with `--fuzz=0`. A site database needs no change.

On the real units, as `LAB-tcmd` reported on 2026-12-25 for `2a21850`: in a power-off of about 2 min, `PollTimeMS` turned INVALID at the loss and returned without an alarm and without an IOC restart, on the TC32 and on the E-TC.

##### Scope

`<pin>` below is `2a4d74f`, the commit of `site` that merges the fix (G7). Following `docs/procedures/module-bump-procedure.md`:

- `configure/RELEASE`: `SRC_TAG_MEASCOMP` and `SRC_VER_MEASCOMP` are `<pin>`.
- `docs/src/reference/module-pins.md`: the row of measComp.
- `examples/iocsh/tests/verify_elf_inspection.bash`: the lines 137, 145 and 151, which name the pin.
- `tools/module-check/guest-meascomp-reconnect.bash`: the case `poll-time-status` with the limit 120s in the table; `docs/maintainer/reference/tools-and-scripts.md`: 50 cases in its row.
- `ChangeLog.md`: one entry under `### Unreleased` that states the effect on `PollTimeMS`. The entry of `1f3d7ad` stays.

The carry patch `patch/measComp-CONFIG_MEASCOMP.p0.patch` stays when T1 and T2 show that it applies and reverts.

Out of scope: a change of the fork, and the real TC32, on which `LAB-measComp` checks the fix with `LAB-tcmd` before the merge.

##### Completion Criteria

- Both variables name `<pin>`, and the carry patch of measComp applies and reverts at it.
- The module cycle, the measComp reconnection check with its 50 cases, and the whole loader suite pass on both test machines.
- No tracked file outside `docs/archive` and the register names `1f3d7ad` as the pin, apart from its entry in `ChangeLog.md`; the book builds, and the six OS workflows pass on the pushed commit.

##### Dependencies And Decisions

D78 (2026-12-25) adds the item. M44 supplied the pin that it replaces. The two test machines of M45 serve it again; the Rocky Linux 8.10 machine needs at least 10 GB of free space before the whole loader suite and had about 7.3 GB when the item began (M45, T4). The suite starts with 6 GB, so it does not stop for this by itself. The item was Blocked by G7, which is complete since 2026-12-26; it returned to Not started on that day.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-26, the owner in chat, for the plan and the checks as written here
Implementation Authorization: 2026-12-26, the owner in chat, for the plan, with the deletion of the folder that step 3 names; each commit and push needs its own delegation
Superseded Plan Artifacts: none

1. Run stages 1 to 4 of the bump procedure in `work/meascomp-bump-20261225/` (T1). When `<pin>` changes code that the Summary does not name, stop and report to the owner.
2. Edit the files of the Scope. Run `git diff --check`, ShellCheck on the two scripts, and `mdbook build docs`. Commit and push under the separate delegations of the owner; the pushed commit is the candidate.
3. Ask `OFFICE-cloud-provision` to start the two test machines. On the Rocky Linux 8.10 machine free the space that the suite needs: the owner approves the folder to delete, and `~/sandbox/m43/iocsh-tests/full-meascomp/trash` (8.1 GB, the tree copies of the suite run of M44) is enough.
4. Run the module cycle (T2), then the reconnection check (T3), then the whole loader suite (T4) on both machines. When a check fails because of measComp, the owner decides IN or HOLD again (stage 6 of the procedure); on HOLD a new commit puts `1f3d7ad` back.
5. Search for the old pin (T5) and read the workflows of the candidate (T6).
6. Record the results here, copy the logs, and send the finished notice for the machines. Tell `LAB-EPICS-env` the commit and the build for the lab tree on Base 7.0.10 (M44, Closure Evidence); when it is installed there, tell `LAB-tcmd`, which then runs the TC32 for 24 h on it. The install and that run belong to their owners and are not a check of this item.

##### Test Plan

Each check runs once on each machine that it names. A check that fails is not run again before its cause is known.

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Survey | stages 1 to 4 of the bump procedure: the diff `1f3d7ad..<pin>`; the headers and build files in it; `patch --dry-run -p0 --fuzz=0` of the carry patch at `<pin>`; the search for modules that depend on measComp; and the list `%CASES` of `tests/test_reconnect.pl` of the fork compared with the table of `guest-meascomp-reconnect.bash`, where the case `reconnect` of the list is the line `default` of the table | local checkout and a clone of the fork in `work/meascomp-bump-20261225/` | the code change is the one of the Summary, no header or build file changes, the patch applies, no module depends on measComp, and the list has 50 cases, of which the table before the edit lacks exactly `poll-time-status` |
| T2 | Module cycle | `GUEST_SANDBOX='~/sandbox/m43' bash tools/module-check/cycle.bash measComp MEASCOMP <candidate> '' work/meascomp-bump-20261225/cycle` | Debian 13 and Rocky Linux 8.10 test machines | every row passes, both machines print `FAIL lines: 0`, and the run ends with `CYCLE-DONE measComp <candidate>` |
| T3 | Reconnection check | `bash tools/module-check/guest-meascomp-reconnect.bash ~/sandbox/m43/EPICS-env ~/sandbox/m43/reconnect` on each machine through `guest-run.bash`, with the checkout at the candidate | the same machines | `cases: 0 of 50 failed`, the exit loop reports 150 of 150 runs passed, and the last line is `RECONNECT-END rc=0` |
| T4 | Loader suite | `guest-suite.bash` with every script, on the tree of T2, through `guest-run.bash` | the same machines, at least 10 GB free on the Rocky Linux 8.10 machine | `run_all rc=0` and `FAIL lines: 0`, with the counts of the Expected results table of `examples/iocsh/tests/README.md` |
| T5 | Documents | `git grep -n -F 1f3d7ad -- . ':!docs/archive' ':!docs/milestone-441e2e0.md'` and `mdbook build docs` | local checkout | only the entry of `1f3d7ad` in `ChangeLog.md` is found, and the book builds without a warning |
| T6 | CI | the workflows of the pushed candidate | GitHub | the six OS workflows, Linter Run and Deploy Docs pass; the macOS workflow, which does not build measComp, passes or is recorded as not run when GitHub gives it no runner |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-26T10:05Z (02:05 PST) | local checkout and a clone of the fork | Pass | `1f3d7ad..2a4d74f`: the code change is the three lines of `drvMultiFunction.cpp` and a comment in `measCompTemperatureIn.template`; no header, no Makefile and no file under `configure` changes; the carry patch applies in a dry run with `--fuzz=0`; no `_DEPS` line names `build.measComp`; the list of the fork has 50 cases and the table 49, and the difference is `poll-time-status`. `tools/update-release.bash check` names `2a4d74f` as the latest commit |
| T2 | 2026-12-26T10:16Z to 10:27Z (02:16 to 02:27 PST) | Debian 13 and Rocky Linux 8.10 test machines, candidate `d585fae` | Pass | every row passes on both and the run ends with `CYCLE-DONE measComp d585fae`: the build, the patch round trip (Debian 13), 38 modules inspected and agreeing, `FAIL lines: 0`, RPATH 0 of 100, no finding in the installed tree. Logs `work/meascomp-bump-20261225/cycle/` |
| T3 | 2026-12-26T10:27Z to 10:43Z (02:27 to 02:43 PST) | the same machines, simulated units | Pass | on both `cases: 0 of 50 failed`, `poll-time-status` in its first attempt, the exit loop 150 of 150 runs passed, `RECONNECT-END rc=0`. One case on each machine passed in its second attempt: `bounds-e1608-online` on Debian 13 (`polling stopped before no-sample check`) and `bounds-e1608-offline` on Rocky Linux 8.10 (`startup A0 raw 32768 reached device path`). They are not caused by this pin: run alternately 15 times for each case, machine and driver, `1f3d7ad` failed 7 of 60 runs and `2a4d74f` 10 of 60, with the same two messages, ended 11:21Z (03:21 PST). The second message fits an order fault of the test: the simulated unit already returns 32768 before the check sets it, so a sample that was in flight is taken as the new one (read in `test_reconnect.pl` and `E1608.pm`, not proved by a changed test). `LAB-measComp` was told of both on 2026-12-26. Logs `reconnect/` and `guest/control2-*.log` in `work/meascomp-bump-20261225/` |
| T4 | 2026-12-26T10:43Z to 11:03Z (02:43 to 03:03 PST) | the same machines, the tree of T2 | Pass | `run_all rc=0` and `FAIL lines: 0` on both, with every script and the counts of the Expected results table; `records listed: 322`. The free space fell from 8.2 GB to 0.7 GB on Debian 13 and from 15.7 GB to 6.1 GB on Rocky Linux 8.10. Logs `work/meascomp-bump-20261225/suite/` and `guest-logs/` |
| T5 | 2026-12-26T11:22Z (03:22 PST) | local checkout at `d585fae` | Pass | the search finds only the entry of `1f3d7ad` in `ChangeLog.md`, and the book builds without a warning |
| T6 | 2026-12-26T10:47Z (02:47 PST) | GitHub, `d585fae` | Pass | the six OS workflows, Linter Run and Deploy Docs passed; the macOS workflow, which does not build measComp, did not run, because GitHub gave its job no runner |

##### Closure Evidence

- Landing: `d585fae` is on `origin/master` (a fetch at 2026-12-26T11:22Z, 03:22 PST).
- Lab tree: `LAB-EPICS-env` reported on 2026-12-26 that `2a4d74f` is installed as `modules/measComp-2a4d74f` in the tree on EPICS Base 7.0.10 (`source=2a4d74f8976351e695379eae93cfdeed4de95104`, `base=7.0.10`) and that `LAB-tcmd` has the path; the link `modules/measComp` is unchanged. The run of 24 h on the TC32 belongs to the owner of `tcmd` and is open.
- Test machines: both are shut down since 2026-12-26, the logs are copied, and no work is planned on them, so they can be removed when the owner approves it. A later check asks for a new guest. When one of the two is used again, it needs at least 10 GB of free space before a whole suite run: about 0.6 GB are free on Debian 13 and 6 GB on Rocky Linux 8.10.

#### M47 - Apply every downstream patch through the apply tool of the skill

Origin: 441e2e0 / M47
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

`make patch.revert` goes through `tools/revert_patch.bash`, a copy of the revert tool of the skill `patch`, and can run twice. The apply rules call `patch` directly, so a second `make patch` stops with `Reversed (or previously applied) patch detected` and leaves a `.rej` file in the source. The skill holds the counterpart, `scripts/apply_patch.bash`, which tries a patch in both directions, applies an unapplied one, says `Already applied` for an applied one, and stops with status 3 before any change when it cannot tell. This item makes every apply rule use that tool, so that this repository and the skill apply a patch the same way (D79).

Trial of 2026-12-26 to 2026-12-27 UTC on the local Debian 13 host with GNU patch 2.8: the apply tool with the sha256 `af93c7a8a9692b0907efcad1b42dbcdaa61ce744b43b36739abdb3918906832d` was run on copies of the pinned sources, for all 34 patches that the rules use (31 on Linux and three on Darwin: `darwin/7.0.11-site05-dylib-runpath`, `mca-libnet` and `darwin/opcua-version-header`).

- First apply: status 0 for all 34, and every source tree is byte for byte the tree that the direct calls give.
- Second apply: `Already applied` for 33. The tool stopped with status 3 for `1.2.1-02-6ea15c7-rtc-status` of linStat, because that patch creates `statApp/src/tblRTC.cpp`, which the later patch `1.2.1-site01-rtc-parse-dst` changes. No tree changed, and no `.orig` or `.rej` file was left.

The two Base patches that stopped the same trial on 2026-11-16 (K21 of `docs/CLOSED_DOORS.md` at `59ad1c2`) were retired with the Base pin R7.0.10. M48 removes the case of linStat.

##### Scope

- `tools/apply_patch.bash` and `tools/apply_patch.bash.source`: an unchanged copy of the tool from a clean checkout of the skill, and its record with the four required lines and the callers, in the form of `tools/revert_patch.bash.source`.
- `configure/RULES_FUNC`: a variable `APPLY_PATCH` beside `REVERT_PATCH`, and the ten family apply macros (EPICS Base, pvxs, autosave, linStat, lua, modbus, StreamDevice, sscan, ADCore, pyDevSup) call it in place of `patch`. The `Patching <source> with the file : <patch>` line and the stop at the first failure stay; the loop ends with the status of the tool (`|| exit $$?` in place of `|| exit 1`), so that make reports `Error 3` for a state that the tool cannot classify.
- `configure/RULES_PATCH`: the named apply recipes call it: `mca`, `opcua`, `feed-core`, `QPC`, `measComp`, `StreamDevice`, `StreamDevice.dbd-tab`, `snmp3.base-version` and the Darwin recipe `opcua.version-header`. The last two lose the check of their own for an applied patch. The commented pvxs recipes stay as they are.
- `examples/iocsh/tests/verify_make_rules.bash`: a check that a second `make patch.base.pr.apply` on the patched source ends with status 0, says `Already applied` for each of the 7 Base patches, changes no source tree and leaves no `.rej` file.
- `docs/CLOSED_DOORS.md`: K21 goes, because its verdict no longer holds; its number is not used again.
- The text that states the direct call or its output: `docs/src/tutorial/first-environment.md`, `docs/maintainer/concepts/upstream-patch-carry.md`, `docs/maintainer/procedures/add-module-site-patch.md`, `docs/maintainer/procedures/carry-upstream-fix.md`, `docs/maintainer/reference/tools-and-scripts.md`, `docs/procedures/upstream-fix-carry-procedure.md` and `patch/README.md`.
- `ChangeLog.md`: one entry under `### Unreleased`.

Out of scope: every patch file, the order of the patches, the revert rules, the tool itself (a change of it is made in the skill), and the linStat pin (M48).

##### Completion Criteria

- No active apply rule of `configure/RULES_FUNC` and `configure/RULES_PATCH` calls `patch` directly, and `check-copy.bash` of the skill reports both tool copies as the same.
- The first `make patch` gives the same source trees as the commit before the change.
- A second apply changes nothing and says `Already applied` for every patch except `1.2.1-02-6ea15c7-rtc-status`, which waits for M48.
- `verify_make_rules.bash` passes on both test machines, the book builds, and the six OS workflows and the macOS workflow pass on the pushed commit.

##### Dependencies And Decisions

D79 opens the item and replaces the verdict of K21. The item needs no other row. The order M47, M48 is a work order: until M48 lands, a second `make patch` stops at linStat with status 3 and, unlike today, leaves no `.rej` file. The two test machines of M46 are shut down and have about 0.6 GB (Debian 13) and 6 GB (Rocky Linux 8.10) free; the owner decides before step 6 whether they are used again after a cleanup or replaced by new ones. T5 needs an installed tree on each.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-27, the owner in chat, for the plan and the checks as written here
Implementation Authorization: 2026-12-27, the owner in chat, for the plan; each commit and push needs its own delegation, and the use of the test machines its own decision
Superseded Plan Artifacts: none

1. Copy the tool from a clean checkout of the skill, write its record, and run `check-copy.bash`.
2. Change the rules of `configure/RULES_FUNC` and `configure/RULES_PATCH`. Run T1 to T4 in fresh clones on the local host, before the documents are edited.
3. Add the check to `verify_make_rules.bash` and run ShellCheck on it.
4. Edit the documents, remove K21, add the `ChangeLog.md` entry, and run `git diff --check` and `mdbook build docs`. Run one second-person pass on the changed text.
5. Commit and push under the separate delegations of the owner; the pushed commit is the candidate.
6. Obtain the two test machines through `OFFICE-cloud-provision`, as the owner decides, run T5 on both, and read the workflows (T6). The machines stay for M48.
7. Record the results here. Tell the session of `dev-env` that this repository now applies through the tool, so that the skill can correct its page on EPICS-env.

##### Test Plan

| Label | Check | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | The same patched sources | `make init` and `make patch` in a fresh clone of the commit before the change and in one with the change; a sha256 over every file of each source tree | local Debian 13 | both runs end with status 0, and the digest of every source tree is the same |
| T2 | Second apply | `make -k patch` on the patched clone of T1 | local Debian 13 | 26 `Already applied` lines, one stop with `Error 3` at `patch.linStat.commit.apply`, the digests of T1, and no `.orig` or `.rej` file |
| T3 | Round trip | `make patch.revert`, `make patch.revert` again, `make patch` | local Debian 13 | each ends with status 0, the sources are clean after the reverts, and the digests of T1 return |
| T4 | An unclear state stops | one file of the applied patch `7.0.11-site04-makerpath-perl` put back to the pin in the clone, then `make patch.base.pr.apply` | local Debian 13 | the target stops with `Error 3` and names the patch, and no file changes |
| T5 | Loader suite, make rules | `verify_make_rules.bash` through `run_all.bash`; the new check is also run once against the direct `patch` call of the commit before the change | Debian 13 and Rocky Linux 8.10 test machines | every check passes on both, and the new check fails with the direct call |
| T6 | Workflows | the runs of the pushed commit | GitHub Actions | the six OS workflows, the macOS workflow with its three Darwin patches, the linter and the book pass |

##### Verification Results

| Label | Date | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-27T09:18Z to 09:28Z (01:18 to 01:28 PST) | local Debian 13, GNU patch 2.8, two fresh clones of `59ad1c2`, one with the changed rules and the tool laid over it | Pass | `make init` and `make patch` ended with status 0 in both clones, each with 31 `Patching` lines. The digests of all 39 source trees are the same, and neither clone holds an `.orig` or `.rej` file. |
| T2 | 2026-12-27T09:18Z to 09:28Z (01:18 to 01:28 PST) | local Debian 13, GNU patch 2.8, two fresh clones of `59ad1c2`, one with the changed rules and the tool laid over it | Pass | `make -k patch`: 26 `Already applied` lines and one stop, `Cannot classify apply state` for `1.2.1-02-6ea15c7-rtc-status` with `patch.linStat.commit.apply] Error 3`. The digests are those of T1, and no `.orig` or `.rej` file exists. Control on the clone without the change: a second `make patch` stopped at `patch.base.pr.apply` with `Error 1` and left one `.rej` file. |
| T3 | 2026-12-27T09:18Z to 09:28Z (01:18 to 01:28 PST) | local Debian 13, GNU patch 2.8, two fresh clones of `59ad1c2`, one with the changed rules and the tool laid over it | Pass | `make patch.revert`, a second `make patch.revert` and `make patch` ended with status 0. After the reverts `git status --short --ignored` printed nothing in any source tree, and the digests of T1 returned after the apply. |
| T4 | 2026-12-27T09:18Z to 09:28Z (01:18 to 01:28 PST) | local Debian 13, GNU patch 2.8, two fresh clones of `59ad1c2`, one with the changed rules and the tool laid over it | Pass | With `configure/CONFIG_BASE` of the Base source put back to the pin, `make patch.base.pr.apply` said `Already applied` for the first six patches and stopped at `7.0.11-site04-makerpath-perl` with `Error 3`. No file changed, and no `.rej` file was left. |
| T5 | 2026-12-27T22:21Z to 22:23Z (14:21 to 14:23 PST), cause of the extra failures after it | new Debian 13 (GNU patch 2.8) and Rocky Linux 8.10 (GNU patch 2.7.6) test machines, whole tree built from `a36c79e` | Pass | `verify_make_rules.bash` through `guest-suite.bash`: 36 checks pass and none fails on each machine, with the three new checks of the second apply. Control with `configure/RULES_FUNC` and `configure/RULES_PATCH` of `59ad1c2` in the same checkouts: the three new checks fail on both machines, and `dbYacc.y.rej` is left. The control also failed five checks of the truncated library. They come from the second run of the script in one checkout and not from the rules: with the new rules a further run on Debian 13 failed the same five, and on Rocky Linux 8.10, after `make build.StreamDevice`, all 36 passed. The patch round trip at the end of the script gives the StreamDevice sources a new time, so the next `make install.StreamDevice` links again and stops at the cut library before the metadata step. The script now runs `make install.StreamDevice` before it cuts the library. With that change (sha256 `803910f290d9ebe2` of the script, laid over `a36c79e`), three runs in a row passed all 37 checks on each machine, 2026-12-27T22:45Z to 22:47Z (14:45 to 14:47 PST); in the second and the third run the new step did the link. |
| T6 | 2026-12-27T22:01Z (14:01 PST) | GitHub Actions, `a36c79e` | Pass | Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04, macOS installed IOC, Linter Run and Deploy Docs end with success. The macOS run (52174634803) applied 26 patches through the tool, the three Darwin patches among them, and its loader scripts ended with 18 passed, 0 failed and 3 skipped. |

##### Closure Evidence

- Landing: `a8ed1df` (the tool, the rules, the check and the documents) and `a36c79e` (this plan and the decisions) are on `origin/master` (a fetch at 2026-12-27T21:32Z, 13:32 PST).
- The change that lets `verify_make_rules.bash` run again in the same checkout (T5), which the owner asked for on 2026-12-27, and its expected count of 37 in `examples/iocsh/tests/README.md` are in the commit that carries this record. At `a36c79e` the script has 36 checks and passes only once in a checkout.
- `check-copy.bash` of the skill reports `tools/apply_patch.bash` and `tools/revert_patch.bash` as the same as the originals.
- Test machines: both stay for M48. Their checkouts are at `a36c79e` with no changed tracked file.

#### M48 - Move linStat to df0f547 and retire its five carry patches

Origin: 441e2e0 / M48
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

linStat is pinned at the tag `1.2.1` with five carry patches and one site patch. The upstream repository `mdavidsaver/linStat` has no newer tag. Its `master` holds six commits after `1.2.1` and ends at `df0f547` (2026-07-21), read on 2026-12-27 UTC with `git log 1.2.1..origin/HEAD` in a clone. Five of the six are the commits that this repository carries (`78b6138`, `6ea15c7`, `7576edc`, `e48e077`, `df0f547`), so the move to `df0f547` retires all five patches.

The sixth, `8e6d08a`, comes in with the move. It removes the use of `std::filesystem` and the link of `stdc++fs` for GCC 8, and it rewrites the directory reader `ReadDir`, which the hwmon records and the count of open files of the process use. The carry decision of 1.5.0 left it for a later version (`docs/archive/linstat-carry-1.5.0.md`). It is the only change of code against the patched 1.2.1: a comparison of the patched `1.2.1` with `df0f547` plus the site patch differs in the six files of that commit and in no other.

The site patch `1.2.1-site01-rtc-parse-dst` is not upstream and stays. On a copy of `df0f547` the apply tool applied it, and a second apply said `Already applied`. With the five patches gone, no downstream patch is left that the apply tool cannot classify, so `make patch` can run twice.

##### Scope

Following `docs/procedures/module-bump-procedure.md` and the Bump obligation of `docs/procedures/upstream-fix-carry-procedure.md`:

- `configure/RELEASE`: `SRC_TAG_LINSTAT` and `SRC_VER_LINSTAT` are `df0f547`, so the module installs as `linStat-df0f547`.
- `patch/`: the five files `1.2.1-01` to `1.2.1-05` are removed, and the site patch is renamed with `git mv` to `df0f547-site01-rtc-parse-dst.p0.patch`.
- `patch/README.md`: the carry section of linStat goes, and the site section and the table of kinds name the new pin.
- `tools/linstat-carry/verify.pl`: its commit `PIN` and its patch prefix name the new pin, and it expects one site patch and no carry. The RTC check compares the source with and without the site patch. The checks of netstat, the MSI databases and the configuration compare the pin with and without the five carries, which the new pin holds, and go.
- The loader suite, which names the installed version: `verify_elf_inspection.bash`, `verify_failure_diagnostics.bash`, `verify_make_rules.bash`, `verify_multiple_versions.bash` and `verify_resolved_paths.bash` under `examples/iocsh/tests/`. The pattern `linStat-[0-9.]*` of `verify_resolved_paths.bash` does not match a version that is a commit and changes with them.
- `verify_make_rules.bash`: a check that a second `make patch` ends with status 0, changes no source tree and leaves no `.rej` file; and the expected check count of the script in `examples/iocsh/tests/README.md`.
- The documents that name the version: `docs/src/reference/module-pins.md`, `docs/src/procedures/set-up-shell.md`, `docs/maintainer/concepts/upstream-patch-carry.md` and `docs/maintainer/reference/tools-and-scripts.md`.
- `ChangeLog.md`: one entry under `### Unreleased`.

Out of scope: a report of the RTC fix to the upstream project, the OPI files, and the records under `docs/archive`.

##### Completion Criteria

- Both variables name `df0f547`, and `patch/` holds one linStat patch, which applies and reverts.
- `make patch` ends with status 0 twice in a row, and the second run changes nothing.
- The module cycle, the check of the linStat records and the whole loader suite pass on both test machines.
- No tracked file outside `docs/archive`, `docs/source-inventory-1.5.0.tsv`, `ChangeLog.md` and the register names `1.2.1` as the pin of linStat; the book builds, and the six OS workflows and the macOS workflow pass on the pushed commit.

##### Dependencies And Decisions

D80 opens the item. M47 supplies the apply tool that the second `make patch` needs. The checks run on the two test machines that M47 obtained.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-27, the owner in chat, for the plan and the checks as written here, with the expected check count in the Scope added the same day
Implementation Authorization: 2026-12-28 (2026-12-27 PST), the owner in chat, after the stage 1 to 4 results, with the decision IN; each commit and push needs its own delegation
Superseded Plan Artifacts: none

1. Run stages 1 to 4 of the bump procedure (T1): read the upstream state again, the consumers, and `8e6d08a` line by line. When the upstream head is no longer `df0f547`, stop and report to the owner. The owner decides IN or HOLD (stage 5).
2. Edit the files of the Scope. Run `git diff --check`, ShellCheck on the changed scripts, `tools/linstat-carry/verify.pl` (T2), the double apply (T3) and `mdbook build docs`. Run one second-person pass on the changed text.
3. Commit and push under the separate delegations of the owner; the pushed commit is the candidate.
4. On the two test machines of M47, confirm that `linStat-1.2.1` is installed, or install it from the commit before the change, and record the values of T5 with it. When the machines have no hwmon sensor, do the same on the local host in a fresh clone under `work/` with `INSTALL_LOCATION` set to a directory beside it: install EPICS Base, pvxs and `linStat-1.2.1` there. The trees under `~/epics` are not changed.
5. Run the module cycle (T4), the record check with `linStat-df0f547` (T5) and the whole loader suite (T6) on both test machines. When step 4 used the local host, install `linStat-df0f547` from the candidate into the same local tree and repeat the hwmon part of T5 there. When a check fails because of linStat, the owner decides IN or HOLD again; on HOLD a new commit puts `1.2.1` and its patches back.
6. Read the workflows (T7), record the results here, copy the logs, and send the finished notice for the machines.

##### Test Plan

| Label | Check | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Upstream state and change | stages 1 to 4 of the bump procedure; comparison of the patched `1.2.1` with `df0f547` plus the site patch | local host | the head is `df0f547`, the difference is the six files of `8e6d08a`, and no consumer of a changed interface exists |
| T2 | RTC site patch | `tools/linstat-carry/verify.pl` with the pinned source and an installed Base | local Debian 13 | the RTC cases pass with the patch, and the cases of its row in `patch/README.md` fail without it |
| T3 | `make patch` twice | `make init`, `make patch`, `make patch`, `make patch.revert` in a fresh clone | local Debian 13 | each ends with status 0; the second run says `Already applied` for all 26 patches and changes no file; the sources are clean after the revert |
| T4 | Module cycle | `tools/module-check/cycle.bash` for linStat | Debian 13 and Rocky Linux 8.10 test machines | the build, the installation and the checks of the cycle pass; the library needs no `libstdc++fs` on GCC 8 |
| T5 | Records | an IOC with the host, process, NIC and filesystem parts of linStat, once with `linStat-1.2.1`, before the new version is installed, and once with `linStat-df0f547` on the same machine | both test machines; the hwmon records also in the local tree of step 4 when the machines have no sensor | the same record names load, no record that was valid becomes invalid, and the count of open files is the same with both versions for the same startup file |
| T6 | Loader suite | `examples/iocsh/tests/run_all.bash` through `tools/module-check/guest-suite.bash` | both test machines | FAIL 0, with the check of the second `make patch` |
| T7 | Workflows | the runs of the pushed commit | GitHub Actions | the six OS workflows, the macOS workflow, the linter and the book pass |

##### Verification Results

| Label | Date | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-27T23:46Z to 23:58Z (15:46 to 15:58 PST) | local Debian 13 host and both test machines, in scratch directories | Pass | `git ls-remote`: the head of `master` is `df0f547`, the newest tag is `1.2.1`, and the last upstream CI run on `df0f547` ended with success. Six commits follow the tag; the only one not carried here, `8e6d08a`, changes six files, no record and no database. No module of `configure/RELEASE` uses linStat: `linStat_DEPS` is `null.base`, no other module source names it, and the installed tree on Rocky Linux 8.10 has no object that needs `liblinStat.so` and no `dep=linStat` line outside the module. linStat installs no header. The open upstream issue 19 concerns the example application, which `conf.linStat` does not build. Both versions, each with its patches, were also built on the three machines, with GCC 14.2.0 on Debian 13 and GCC 8.5.0 on Rocky Linux 8.10, and run in one IOC each with the host, process, NIC and filesystem records: on every machine the 322 record names, the records with an INVALID alarm and the count of open files are the same. On the local host, which has hwmon sensors, both IOCs ran at the same time, and the highest temperature, the name of its sensor and the fan counts were equal in 8 of 8 samples. |
| T2 | 2026-12-28 (2026-12-27 PST) | local Debian 13, source `df0f547`, EPICS Base 7.0.10 | Pass | `tools/linstat-carry/verify.pl` ends with status 0: all 20 RTC cases pass with the patch. Without it, a local time in summer gives a difference of 3600 s and an invalid date or time ends with a null pointer error. `verify_prerequisites.pl` passes its 6 tests. |
| T3 | 2026-12-28T00:35Z to 00:39Z (2026-12-27 16:35 to 16:39 PST) | local Debian 13, GNU patch 2.8, a fresh clone of `408d01b` with the change laid over it | Pass | `make init` takes linStat at `df0f547186ab0bd69281a4ec414c36b8a1c3ce64`. The first `make patch` applies 26 patches, the second says `Already applied` for all 26 and changes no file, and both end with status 0. No `.orig` or `.rej` file exists. After `make patch.revert` with status 0, `git status --short --ignored` prints nothing in any source tree. |
| T4 | 2026-12-28T01:34Z to 01:44Z (2026-12-27 17:34 to 17:44 PST) | Debian 13 (GCC 14.2.0) and Rocky Linux 8.10 (GCC 8.5.0) test machines, candidate `046824c` | Pass | `cycle.bash` ends with `CYCLE-DONE` and status 0. The rows build, patch-round-trip, consumers and installed-tree pass: one linStat patch applies, 26 patches apply and revert and leave every source clean, the link names `linStat-df0f547`, the four consumer scripts have no FAIL line, 38 modules agree with the configuration, no library has an RPATH finding, and no module depends on linStat. The build on Rocky Linux 8.10 has no `-lstdc++fs`. |
| T5 | 2026-12-28T01:33Z to 01:44Z (2026-12-27 17:33 to 17:44 PST) for the test machines; T1 for the local host | Debian 13 (GCC 14.2.0) and Rocky Linux 8.10 (GCC 8.5.0) test machines, candidate `046824c`, the installed tree through `iocsh.bash`; the local host for hwmon | Pass | The same startup file with the host, process, NIC and filesystem records ran with `linStat-1.2.1` before the cycle and with `linStat-df0f547` after it. On both machines all 322 records answer, the names and the records with an INVALID alarm (27) are the same, and `FD_CNT` is 34 with both versions. The test machines have no hwmon sensor. The hwmon records were compared on the local host in T1 with both versions built in scratch directories on the installed EPICS Base 7.0.10, and not in a local tree of the candidate as step 4 describes. Without `/sys/class/hwmon` both versions print six linStat error lines, the number that the suite page names. |
| T6 | 2026-12-28T01:44Z to 02:01Z (2026-12-27 17:44 to 18:01 PST) | Debian 13 (GCC 14.2.0) and Rocky Linux 8.10 (GCC 8.5.0) test machines, candidate `046824c` | Pass | The whole suite ends with `run_all rc=0` and 0 FAIL lines on both machines, with the counts of `examples/iocsh/tests/README.md` for every script; `verify_make_rules.bash` passes its 40 checks, with the three of the second `make patch`. `records listed: 322`, `none` under the suspicious lines, and `32` in the update command check. The truncated library gives 135, 0, 0 on Debian 13 and 0, 0, 0 on Rocky Linux 8.10. |
| T7 | 2026-12-28T02:08Z (2026-12-27 18:08 PST) | GitHub Actions, `046824c` | Pass | Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04, macOS installed IOC, Linter Run and Deploy Docs end with success. |

##### Closure Evidence

- Landing: `87d1dea` (the pin, the patches, the loader suite, the verifier and the documents) and `046824c` (the results of T1 to T3) are on `origin/master` (a fetch at 2026-12-28T01:31Z, 2026-12-27 17:31 PST).
- A search for `1.2.1` outside `docs/archive`, `docs/source-inventory-1.5.0.tsv`, `ChangeLog.md` and this register finds linStat only in the evidence of an entry of `docs/CLOSED_DOORS.md`, which names the copy that was tested on 2026-10-04, and in the sentence of `patch/README.md` on the retired patches.
- Test machines: both hold the whole tree of `046824c` and have about 40 GB free. Their request ends on 2026-12-31T22:00Z (14:00 PST).

#### M49 - Add a PCAS site patch so that access rules can check the client IP

Origin: 441e2e0 / M49
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

libCom has the switch `asCheckClientIP` (default 0), and the IOC server obeys it. PCAS at `e075fd4` does not refer to it and passes to the access rules the host name that the client claims, so a `HAG` rule of a CA gateway can be passed by claiming what a permitted host is listed as: its name with the switch at 0, and its address with the switch set, because libCom then stores each entry as an address. This item adds a site patch of `src/pcas/generic/casStrmClient.cc`: with the switch set, the host name of a client is the numeric address of its connection, and a claimed name does not replace it. With the switch at 0 the access rules get the same name as before (D81). The patch also gives the debug output of a TCP search a buffer of its own, which had written the peer name over the host name.

##### Scope

Following `docs/maintainer/procedures/add-module-site-patch.md`:

- `patch/pcas-check-client-ip.p0.patch`, which also defines `CAS_HAS_CHECK_CLIENT_IP` in `src/pcas/generic/casdef.h`. ca-gateway compiles its option for the switch only when that macro exists, so a change of its name is agreed with the session of `epics-gateway-env` first.
- `configure/RULES_PATCH`: the targets `patch.pcas.check-client-ip.make`, `.apply` and `.revert`; `configure/RULES_SRC`: their registration in `patch:` and `patch.revert:`.
- `patch/README.md`: the site patch section of PCAS.
- The two book pages that list the patch targets.
- `ChangeLog.md`: one entry under `### Unreleased`.

Out of scope: the option of ca-gateway that sets the switch, the setup and tests of the gateway, a distribution release, a report to the upstream project, and a local build on another operating system.

##### Completion Criteria

- The patch applies and reverts through its targets, and `make patch.revert` and `make patch` end with status 0.
- EPICS Base 7.0.11 and the patched PCAS build on Debian 13.
- The change is committed and pushed, the continuous integration workflows pass on a pushed commit that holds the patch, and the `Tested` row of `patch/README.md` names them.

##### Dependencies And Decisions

D81 opens the item. No other row is needed. The test of the behaviour through a gateway is made by the session of `epics-gateway-env` against the installed tree.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-28, the owner in chat, for the scope and the checks as stated in chat; the macro `CAS_HAS_CHECK_CLIENT_IP`, added by the requesting session afterwards, and the change of the debug output are not part of that statement, and neither is the completion criterion on the workflows with T4, added on 2026-12-28 by the procedure for a site patch, nor T5, which the owner asked for on 2026-12-28 after that acceptance
Implementation Authorization: 2026-12-28, the owner in chat, for the patch, the records and a build on the local host; commit, push and release need their own word
Superseded Plan Artifacts: none

1. In a fresh clone under `work/`, with `INSTALL_LOCATION` beside it, take the sources at the present pins (EPICS Base 7.0.11) and apply the downstream patches. The existing source trees and `~/epics` are not changed.
2. Add the patch and its targets and records by the procedure.
3. Run T1 to T3 and report the installed tree to the session of `epics-gateway-env`.

##### Test Plan

| Label | Layer | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Patch targets | `make patch.pcas.check-client-ip.revert` and `.apply` with `git status` of `pcas-src` between them | local Debian 13 | the revert leaves the file at the pin, and the apply restores the change |
| T2 | All downstream patches | `make patch.revert` and `make patch` | local Debian 13 | both end with status 0 |
| T3 | Build | build of EPICS Base 7.0.11 and PCAS by their make targets | local Debian 13 | both build and the installed library holds the change |
| T4 | Workflows | the runs of a pushed commit that holds the patch | GitHub Actions | the OS workflows, the macOS workflow, the linter and the book pass |
| T5 | Behaviour through a gateway | ca-gateway `34efd32` with `asCheckClientIP = 1` set at the start of `main`, one `HAG` rule for one address, `caput` from containers, the value read from the IOC itself; once with PCAS without the patch and once with it | local Debian 13, containers | without the patch a client that claims the permitted address writes and the permitted host is refused; with it only the permitted address writes |

##### Verification Results

| Label | Observed At | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-28T20:55Z (12:55 PST) | local Debian 13, a fresh clone of `3753354` with the change laid over it | Pass | `make patch.pcas.check-client-ip.revert` and `.apply` end with status 0; after the revert `git status` of `pcas-src/src` is empty, and after the apply it lists `casStrmClient.cc` and `casdef.h`. |
| T2 | 2026-12-28T20:55Z (12:55 PST) | local Debian 13, the same clone | Pass | `make patch`, a second `make patch` (`Already applied` for all 27), `make patch.revert` and `make patch` end with status 0. No `.rej` or `.orig` file. |
| T3 | 2026-12-28T20:36Z to 20:55Z (12:36 to 12:55 PST) | local Debian 13, EPICS Base R7.0.11, PCAS `e075fd4` | Pass | `make build.base` and `make build.pcas` end with status 0. The installed `casdef.h` defines `CAS_HAS_CHECK_CLIENT_IP`, and `libcas.so` refers to `asCheckClientIP`. |
| T4 | 2026-12-28T21:39Z to 2026-12-29T09:26Z (2026-12-28 13:39 to 2026-12-29 01:26 PST) | GitHub Actions, `774c8b3` and `79947f2`, which hold the patch commit `c43bf39` and differ only in this register and `patch/README.md` | Pass | On `774c8b3`: Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04, Linter Run and Deploy Docs end with success. The macOS installed IOC run 52391156276 of that commit got no hosted runner in two attempts. On `79947f2`: the macOS installed IOC run 52444198591 ends with success; its source preparation applies `pcas-check-client-ip.p0.patch`, the loader and simulator tests give PASS=18 FAIL=0 SKIP=3, and the relocation test gives PASS=1 FAIL=0 SKIP=0. Linter Run ends with success. |
| T5 | 2026-12-28T21:19Z to 21:20Z (13:19 to 13:20 PST) | local Debian 13, EPICS Base R7.0.11, PCAS `e075fd4`, the library of the final patch | Pass | Without the patch: the client that claims the permitted address writes, the permitted host and another client with its own name are refused. With the patch: the permitted address writes, and both others are refused. |

##### Closure Evidence

- `c43bf39` (the patch, the rules and the documents) and `774c8b3` (the first record of this item) are on `origin/master` since 2026-12-28.
- The workflows pass with the patch (T4), and the `Tested` row of `patch/README.md` names them. T1, T2, T3 and T5 pass.
- The session of `epics-gateway-env` reported on 2026-12-28 that 18 checks of ca-gateway `46a3093` with its uncommitted option passed against the tree of T3 before the change of the debug output. This session did not run them.
- Evidence of two upstream report drafts on the client address check, as the session of `epics-gateway-env` reported it on 2026-12-30. This session did not run it, and neither report was posted then. The reports are (1) for `epics-modules/pcas`, that PCAS passes the host name of the client even when `asCheckClientIP` is set, and (2) for `epics-extensions/ca-gateway`, an option `-check_client_ip`. The runs were made on Debian 13 with g++ 14.2.0 and EPICS Base R7.0.11 (`9d60f8d0d`, no local patches) unless named, between 2026-12-30T07:31Z and 09:33Z (2026-12-29 23:31 to 2026-12-30 01:33 PST). Builds: P0 is PCAS `v4.13.4` (`2970abf`), P1 is `jeonghanlee/pcas` `a067a78`, one commit on P0; G0 is ca-gateway `master` `46a3093`, G1 is `jeonghanlee/ca-gateway` `ccc4f84`, one commit on G0.
  1. P0, a test server with `asCheckClientIP` 1 and a rule for `192.0.2.60`: a client at `192.0.2.61` that sends the name `192.0.2.60` writes, and the host at `192.0.2.60` that sends another name is refused. P1 and a soft IOC give the opposite in both cases.
  2. A client always at `127.0.0.1` sends the name `192.0.2.60` or `other-host`. With the switch at 1, P1 and the IOC refuse both names when the rule lists `192.0.2.60`, and let both names write when the rule lists `127.0.0.1`. With the switch at 0, P1, P0 and the IOC let only the name `192.0.2.60` write when the rule lists `192.0.2.60`, and refuse both names when the rule lists `127.0.0.1`. P0 gave with the switch at 1 the same four results as at 0.
  3. `make runtests`: P0 110 tests and P1 114 tests, all passed. The new `casCheckClientIPTest` on the library of P0: 1 of 4 fails and 2 are skipped; without the skip condition 3 of 4 fail.
  4. P1 with EPICS Base 7.0.3 builds, and `make runtests` passes with 2 tests skipped.
  5. The commit of P1 applies to the PCAS `master` `e8ca505` and to the heads of the pull requests 24 and 27 of `epics-modules/pcas`; on `master`, `make runtests` passes with 147 tests.
  6. At debug level 7 with a search over TCP, P0 passes to `createChannel()` the string `<IPA>`, which `ipAddrToDottedIP` of libCom writes when its buffer is too small, and P1 passes the right host.
  7. A client that connected before the switch was set keeps the name that it sent (P1).
  8. G1 with P1 and `-check_client_ip`: the listed address writes and a sent name does not, and the put log shows the address. G1 with P0 stops with `Bad option: -check_client_ip`, exit status 255.
  9. G1 with P1 and a host name in the rule: a changed address counts only after the access file is read again.
  10. The pytest suite of ca-gateway without `test_uid_gid.py`: 339 passed and 11 failed for G0 with P0 and for G1 with P1, the same 11 (`test_caputlog`, built without caPutLog).
  - Not run: other systems and other compilers.

#### M50 - Move measComp to 4.4-1 and ULDAQ to 1.2.2-3

Origin: 441e2e0 / M50
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

A network TC-32 refuses a write of a thermocouple type that follows another one too closely. ULDAQ with the patch of `uldaq-env` `1.2.2-2` returns success for such a write, so the type is lost without an error. Two changes fix this together:

- `uldaq-env` `1.2.2-3` (`d359f98`, one commit after `1.2.2-2`) reports the refusal as `ERR_DEV_NOT_READY`. The version of libuldaq stays 1.2.2 and the name of the patch file stays `1.2.2-net-timeout.p0.patch`.
- measComp `4.4-1` (`22fc011`, 14 commits after `2a4d74f`) sends a refused write again after 50 ms, at most four more times, and then returns the error.

The tag of measComp is the first one of the fork: `4.4` is the upstream version that it is based on, and `1` is the serial number of the fork. Read on 2026-12-29 with the comparison of GitHub, the range `2a4d74f..4.4-1` changes `drvMultiFunction.cpp`, four files of the tests and three documents. No record, template, header or build file changes, so a site database needs no change. The range also holds `cc07591`, which removes two timing races from the E-1608 cases of the test; these made cases pass only in a second attempt in M46 / T3.

Results that exist before this item:

- Run by this session on the two test machines with the code of `4.4-1` (`a4de240`, whose driver, records and tests are equal) and ULDAQ `d359f98`, both built outside the installed tree, 2026-12-28T21:29Z to 21:47Z (13:29 to 13:47 PST): 52 of 52 cases passed in the first attempt and the exit loop passed 150 of 150 runs on both. As a control, the two new cases failed with ULDAQ `1.2.2-2`. The bounds cases with the test fix `cc07591` failed in 0 of 60 runs, against 14 of 60 at `2a4d74f`.
- Reported by `LAB-measComp` and `LAB-tcmd`, not checked here: on the real TC-32 on 2026-12-29 the driver wrote the type 288 times and the unit refused none; a plain ULDAQ client was refused 59 of 210 times, each time with the new error, and each of these writes was taken at the second attempt after 50 ms. The repeat inside the driver has therefore been seen on the simulated unit only. The run of 24 h with `2a4d74f` passed.

##### Scope

Following `docs/procedures/module-bump-procedure.md`:

- `configure/RELEASE`: `SRC_TAG_MEASCOMP` is `tags/4.4-1`, `SRC_VER_MEASCOMP` is `4.4.1`, the form that every other tag pin has, and `VENDOR_ULDAQ_TAG` is `1.2.2-3`. The module installs as `measComp-4.4.1`.
- `docs/src/reference/module-pins.md`: the row of measComp. `docs/src/reference/configuration-variables.md`: the default and the description of `VENDOR_ULDAQ_TAG`.
- `examples/iocsh/tests/verify_elf_inspection.bash`: the lines 137, 145 and 151, which name the installed version.
- `tools/module-check/guest-meascomp-reconnect.bash`: the script accepts only a pin that is an abbreviated commit and stops at `tags/4.4-1`; it also accepts a tag, checks that the checkout is the commit of that tag, and prints the commit. The table gets the cases `temperature-type-refused` and `temperature-type-retry`, each with the limit 120s and the temperature template.
- `docs/maintainer/reference/tools-and-scripts.md`: 52 cases and the two forms of the pin in the row of that script.
- `ChangeLog.md`: one entry under `### Unreleased` for both pins. It says that the two belong together: with the older library the driver cannot see a refused write.

The carry patch `patch/measComp-CONFIG_MEASCOMP.p0.patch` stays when T1 and T2 show that it applies and reverts.

Out of scope: a change of the fork or of `uldaq-env`; the merge of the measComp entries of `ChangeLog.md`, which belongs to the release; the lab tree; and a further run on the real TC-32.

##### Completion Criteria

- The three variables name the new pins, and the carry patch of measComp applies and reverts.
- On both test machines the installed library has the vendor record of `1.2.2-3`, and the module cycle, the reconnection check with its 52 cases and the whole loader suite pass.
- No tracked file outside `docs/archive`, `ChangeLog.md` and the register names `2a4d74f` or `1.2.2-2` as a pin; the book builds, and the six OS workflows pass on the pushed commit.

##### Dependencies And Decisions

D82 opens the item. M46 supplied the pin that it replaces. The two test machines of M47 and M48 serve it; they are requested until 2026-12-31T22:00Z (14:00 PST), and a later run needs an extension from `OFFICE-cloud-provision`. They hold the tree of `046824c`, which has no PCAS patch (M49), so PCAS is built again on them first.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-29, the owner in chat, for the plan and the checks as written here
Implementation Authorization: 2026-12-29, the owner in chat, with the decision IN for both pins; each commit and push needs its own delegation
Superseded Plan Artifacts: none

1. Run stages 1 to 4 of the bump procedure in `work/meascomp-bump-20261229/` (T1). When a tag no longer names the commit of the Summary, or the range changes code that the Summary does not name, stop and report to the owner.
2. Edit the files of the Scope. Run `git diff --check`, ShellCheck on the two scripts and `mdbook build docs`. Run one second-person pass on the changed text when the owner calls it. Commit and push under the separate delegations of the owner; the pushed commit is the candidate.
3. Set `GUEST_HOSTS_FILE` to `work/m47-guest/hosts.env`, the hosts file of the two test machines of M47 and M48, for every call of `cycle.bash` and `guest-run.bash` in T2 to T5; the default `work/guest-hosts.env` names the two older machines, which are shut down. When the file is missing, ask `OFFICE-cloud-provision` for the addresses of the two machines and write it in the form that the header of `guest-run.bash` gives. Give each call a log directory under `work/meascomp-bump-20261229/`, because `guest-run.bash` does not overwrite a log and the default directory of the cycle holds the logs of an earlier one. On both test machines, build PCAS with its patch through `guest-update.bash pcas PCAS <candidate>`, then run the module cycle of measComp (T2). The cycle builds the new driver against the old library; the next step replaces the library and builds the module again. The other order would build the old source under the new version name.
4. Install ULDAQ `1.2.2-3` through `guest-vendor-update.bash`, which also builds measComp again (T3). Then run the reconnection check (T4) and the whole loader suite (T5). When a check fails because of measComp or ULDAQ, the owner decides IN or HOLD again; on HOLD a new commit puts both old pins back.
5. Search for the old pins (T6) and read the workflows (T7).
6. Record the results here and copy the logs. Tell `LAB-EPICS-env`, `LAB-measComp` and `LAB-tcmd` the commit; the installation in the lab tree and a run on the real unit belong to their owners.

##### Test Plan

Each check runs once on each machine that it names. A check that fails is not run again before its cause is known.

| Label | Check | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Survey | stages 1 to 4 of the bump procedure: the commits of both tags; the ranges `2a4d74f..4.4-1` and `1.2.2-2..1.2.2-3`; `patch --dry-run -p0 --fuzz=0` of the carry patch at `4.4-1`; the modules that depend on measComp; the case list of `tests/test_reconnect.pl` compared with the table of the script | local checkout and clones of the two repositories | the tags name `22fc011` and `d359f98`, the code change is the one of the Summary, no header or build file of measComp changes, the patch applies, no module depends on measComp, and the table before the edit lacks exactly the two cases of the Scope |
| T2 | Module cycle | `tools/module-check/cycle.bash measComp MEASCOMP <candidate> '' work/meascomp-bump-20261229/cycle` with the hosts file of step 3, after the build of PCAS | Debian 13 and Rocky Linux 8.10 test machines | every row passes, `FAIL lines: 0` on both, and the run ends with `CYCLE-DONE measComp <candidate>` |
| T3 | Vendor library | `guest-vendor-update.bash uldaq-env <conf_target>` through `guest-run.bash`, `conf` on Debian and `conf.rocky8` on Rocky Linux | the same machines | `BUILD-END rc=0`; the vendor record has `tag=1.2.2-3`, a source that begins with `d359f98` and `patch=1.2.2-net-timeout.p0.patch` |
| T4 | Reconnection check | `guest-meascomp-reconnect.bash` through `guest-run.bash`, on the tree of T3 | the same machines, simulated units | the output names the pin `tags/4.4-1` and the commit `22fc011`, `cases: 0 of 52 failed`, the exit loop passes 150 of 150 runs, and the last line is `RECONNECT-END rc=0`. The check compiles the driver of the fork into its own IOC and links it to the installed ULDAQ. The two new cases pass only with the new library, so they show that the installed ULDAQ is the new one; they do not run the installed `libmeasComp.so` |
| T5 | Loader suite | `guest-suite.bash` with every script through `guest-run.bash`, on the tree of T3 | the same machines, at least 10 GB free | `run_all rc=0` and `FAIL lines: 0`, with the counts of the Expected results table of `examples/iocsh/tests/README.md` |
| T6 | Documents | `git grep -n -e 2a4d74f -e '1\.2\.2-2' -- . ':!docs/archive' ':!docs/milestone-441e2e0.md'` and `mdbook build docs` | local checkout | only entries of `ChangeLog.md` are found, and the book builds without a warning |
| T7 | Workflows | the runs of the pushed candidate | GitHub Actions | the six OS workflows, Linter Run and Deploy Docs pass. No push starts the macOS workflow (D83), and it builds neither measComp nor ULDAQ, so it is not part of this check |

##### Verification Results

| Label | Date | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-29T09:52Z to 09:54Z (01:52 to 01:54 PST) | local checkout and clones of the two repositories | Pass | `4.4-1` names `22fc011`, the head of `site`, and `1.2.2-3` names `d359f98`; the two commits after it on `master` of `uldaq-env` change its milestone document only. `2a4d74f..4.4-1` has 14 commits and changes the eight files of the Summary, no header, template or build file, and its driver, configuration and tests equal `a4de240`. `1.2.2-2..1.2.2-3` has one commit; its patch adds the check of the frame status to the two type writes in `AiETc32.cpp` and changes only comments in `uldaq.h`. The carry patch applies in a dry run with `--fuzz=0`. No `_DEPS` line names `build.measComp`, and no Makefile or DBD of another module source names measComp. The fork has 52 cases and the table 50; the difference is the two cases of the Scope. |
| T2 | 2026-12-29T10:02Z to 10:13Z (02:02 to 02:13 PST) | Debian 13 (GCC 14.2.0) and Rocky Linux 8.10 (GCC 8.5.0) test machines, candidate `b9af662` | Pass | PCAS was built again with its patch first (`UPDATE-DONE pcas b9af662` on both). `cycle.bash` ends with `CYCLE-DONE measComp b9af662` and every row passes on both machines: `modules/measComp` names `measComp-4.4.1`, 27 patches apply and revert and leave every source clean (Debian 13), the consumer scripts have `FAIL lines: 0`, 38 modules agree with the configuration, no library has an RPATH finding, and no module depends on measComp. |
| T3 | 2026-12-29T10:13Z to 10:15Z (02:13 to 02:15 PST) | the same machines | Pass | `BUILD-END rc=0` on both. The vendor record has `tag=1.2.2-3`, `source=d359f9834489e358f98a1a8e810077bd2324aa19` and `patch=1.2.2-net-timeout.p0.patch`, where it had `tag=1.2.2-2` before. |
| T4 | 2026-12-29T10:15Z to 10:32Z (02:15 to 02:32 PST) | the same machines, simulated units, the tree of T3 | Pass | The output names the pin `tags/4.4-1` and the commit `22fc0116cfc35fc3788e0f9e90d4024dea830d60`. `cases: 0 of 52 failed` on both, every case in its first attempt, the two new ones included; the exit loop passed 150 of 150 runs, and `RECONNECT-END rc=0`. |
| T5 | 2026-12-29T10:32Z to 10:50Z (02:32 to 02:50 PST) | the same machines, the tree of T3 | Pass | `run_all rc=0` and `FAIL lines: 0` on both, with the count of the Expected results table for every script. `records listed: 322`, `none` under the suspicious lines, and `32` in the update command check. The truncated library gives 135, 0, 0 on Debian 13 and 0, 0, 0 on Rocky Linux 8.10. |
| T6 | 2026-12-29T10:50Z (02:50 PST) | local checkout at `b9af662` | Pass | The search finds only the entry of `2a4d74f` and the entry that introduced the vendor tags in `ChangeLog.md`, and the book builds without a warning. |
| T7 | 2026-12-29T10:32Z (02:32 PST) | GitHub Actions, `b9af662` | Pass | Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04, Linter Run and Deploy Docs end with success. |

##### Closure Evidence

- Landing: `b9af662` is on `origin/master` (a fetch at 2026-12-29T10:50Z, 02:50 PST).
- The repeat of a refused write inside the driver is shown on the simulated unit only. The installation in the lab tree and a run on the real TC-32 belong to their owners and are not a check of this item.
- Test machines: both hold the whole tree of `b9af662` with ULDAQ `1.2.2-3` and have about 30 GB free. Their request ends on 2026-12-31T22:00Z (14:00 PST).

#### M51 - Move PCAS to v4.13.4 and write its site patch again

Origin: 441e2e0 / M51
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

PCAS is pinned at `e075fd4`, seven commits after `v4.13.3`. The upstream project released `v4.13.4` (`2970abf`) on 2026-12-29, 27 commits after the pin, and recommends it for production systems and a new build of every CA gateway. Read on 2026-12-29 in a clone and in the release notes:

- The server checks the message sizes, element counts and names that a client sends before it uses them. A malformed message could make it access memory out of bounds or allocate very large amounts of memory. A client that sends one is disconnected.
- The server keeps answering UDP searches after an invalid datagram, releases the subscriptions of a client that disconnects while in flow control, and sizes the buffer of a multi-dimensional array correctly.
- The release notes state no ABI change. One public header changes, `gddI.h`, whose assignment operator is the default one for C++11 and later. The build gets the directory `src/pcas/test` with five test programs.
- The release notes also name a change of the beacon address list. That change is already in the pin.

The site patch `pcas-check-client-ip` (M49) does not apply to `v4.13.4`: in a dry run with `--fuzz=0` two of its four parts in `casStrmClient.cc` fail, at the include lines and in `hostNameAction`, where the upstream change edited lines beside them. The part in `casdef.h` applies. Upstream does not refer to `asCheckClientIP`, so the patch is still needed.

`master` has one more fix after the tag, `f9bfea9`: a client that reads a value with at most one element while it is an empty array gets an arbitrary number, or stops the server when the value is a string.

##### Scope

Following `docs/procedures/module-bump-procedure.md`, the Bump obligation of `docs/procedures/upstream-fix-carry-procedure.md` and `docs/maintainer/procedures/add-module-site-patch.md`:

- `configure/RELEASE`: `SRC_TAG_PCAS` is `tags/v4.13.4` and `SRC_VER_PCAS` is `4.13.4`. The module installs as `pcas-4.13.4`.
- `patch/pcas-check-client-ip.p0.patch`: written again on `v4.13.4` with the same effect. Its name, its targets and the macro `CAS_HAS_CHECK_CLIENT_IP` stay. In `hostNameAction` the address of the connection is kept after the upstream check of the name, so a malformed name still disconnects the client. The part in `searchAction` stays too: without it a debug level above 6 writes the peer name over the host name that the access rules see.
- `patch/README.md`: the heading of the PCAS section names the new pin, and its `Tested` row holds the new results.
- `docs/src/reference/module-pins.md`: the row of pcas.
- `ChangeLog.md`: one entry under `### Unreleased` for the move, with the advice to build a CA gateway again. The entry of the site patch names `e075fd4` and becomes part of it.

Out of scope: `f9bfea9`, unless the owner decides to carry it; the option of ca-gateway that sets the switch; the build and the tests of the production gateway, which belong to the session of `epics-gateway-env`; and a report of the patch to the upstream project.

##### Completion Criteria

- Both variables name the release, and the patch applies and reverts through its targets with `--fuzz=0` and no offset.
- With the switch set, only the permitted address writes through a gateway; the five upstream test programs pass with the patch.
- The module cycle and the whole loader suite pass on both test machines.
- No tracked file outside `docs/archive`, `docs/source-inventory-1.5.0.tsv` and the register names `e075fd4`; the book builds; the six OS workflows pass on the pushed commit, and on a commit that holds the change the macOS workflow passes, or the installation, `scripts/install-macos.bash verify` and the whole loader suite pass on a local Mac (D86).

##### Dependencies And Decisions

D84 opens the item, and D86 changes its criterion on macOS. M49 supplied the patch. Two sessions share the work (the owner, 2026-12-29): `HOME-EPICS-env`, which wrote the patch and works beside the session of `epics-gateway-env`, does the steps 1 to 4 with T1 to T4; `OFFICE-EPICS-env`, which reaches the test machines, does the steps 5 to 7 with T5 to T8. Only one of them edits this register and the files of the Scope at a time: `HOME-EPICS-env` from the push of this plan until its candidate is pushed, `OFFICE-EPICS-env` after that. The two test machines of M50 serve it; they are requested until 2026-12-31T22:00Z (14:00 PST), and a later run needs an extension from `OFFICE-cloud-provision`. The macOS workflow does not start at a push (D83): it needs a manual run, which the owner delegates, or its next scheduled run on 2027-01-01T09:00Z (01:00 PST).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-29, the owner in chat, for the plan and the checks as written here, after `HOME-EPICS-env` confirmed the text
Implementation Authorization: 2026-12-29, the owner in chat, with the decision IN; each commit and push needs its own delegation, in the window of the session that makes it
Superseded Plan Artifacts: none

Steps 1 to 4, `HOME-EPICS-env`:

1. Fast-forward to the commit of this plan. Run stages 1 to 4 of the bump procedure in `work/pcas-bump-20261229/` (T1). When a newer tag exists, stop and report to the owner.
2. Write the patch again in a clone of `v4.13.4` and compare it with the old one line by line. Edit the files of the Scope. Run `git diff --check` and `mdbook build docs`.
3. In a fresh clone under `work/`, with `INSTALL_LOCATION` beside it, run T2 and T3 on the local host. The trees under `~/epics` are not changed. Build ca-gateway `46a3093` against this tree and run T4 in containers. Enter the results in the `Tested` row of `patch/README.md` and the results of T1 to T4 below.
4. Run one second-person pass on the changed text when the owner calls it. Commit and push under the separate delegations of the owner; the pushed commit is the candidate. Send its hash to `OFFICE-EPICS-env` and to the session of `epics-gateway-env`, so that the gateway is built and tested again there.

Steps 5 to 7, `OFFICE-EPICS-env`:

5. Fast-forward to the candidate, and check the patch and the results of T1 to T4 against this plan before the machine runs. A finding goes to `HOME-EPICS-env`. Set `GUEST_HOSTS_FILE` to `work/m47-guest/hosts.env` and run the module cycle (T5) and the whole loader suite (T6) on both test machines, with a log directory under `work/pcas-bump-20261229/`. When a check fails because of PCAS, the owner decides IN or HOLD again; on HOLD a new commit puts `e075fd4` and the old patch back.
6. Search for the old pin (T7) and read the workflows (T8).
7. Record the results of T5 to T8 here, enter the workflows that pass with the patch in the `Tested` row of `patch/README.md`, and copy the logs. `HOME-EPICS-env` checks these records before the item is closed. Tell `LAB-EPICS-env` and `HOME-EPICS-env` the result.

##### Test Plan

Each check runs once on each machine that it names. A check that fails is not run again before its cause is known.

| Label | Check | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Survey | stages 1 to 4 of the bump procedure: the newest tag and its commit; the range `e075fd4..v4.13.4` with its headers and build files; the modules that use `cas` or `gdd` | local checkout and a clone | the newest tag is `v4.13.4` at `2970abf`, the changes are those of the Summary, and no module of `configure/RELEASE` uses the libraries |
| T2 | Patch | `make init`, `make patch`, `make patch`, `make patch.revert` in a fresh clone; `patch --dry-run --fuzz=0` of the new patch | local Debian 13 | each ends with status 0, the second run says `Already applied` for all 27 patches, no `.rej` or `.orig` file exists, the sources are clean after the revert, and the dry run reports no offset |
| T3 | Build and upstream tests | `make build.base` and `make build.pcas` with the patch, then `make runtests` in `pcas-src` | local Debian 13 | both builds end with status 0, `libcas.so` refers to `asCheckClientIP`, the installed `casdef.h` defines the macro, and the five test programs pass |
| T4 | Behaviour through a gateway | the method of M49 / T5: ca-gateway with `asCheckClientIP = 1` at the start of `main`, one `HAG` rule for one address, `caput` from containers, the value read from the IOC itself; once with the unpatched `v4.13.4` and once with the patch; with the patch also once with the switch at 0 | local Debian 13, containers | without the patch a client that claims the permitted address writes; with it only the permitted address writes; with the switch at 0 a rule for a host name permits the client that sends this name, as before |
| T5 | Module cycle | `tools/module-check/cycle.bash pcas PCAS <candidate> '' work/pcas-bump-20261229/cycle` | Debian 13 and Rocky Linux 8.10 test machines | every row passes, `FAIL lines: 0` on both, and the run ends with `CYCLE-DONE pcas <candidate>` |
| T6 | Loader suite | `guest-suite.bash` with every script through `guest-run.bash`, on the tree of T5 | the same machines, at least 10 GB free | `run_all rc=0` and `FAIL lines: 0`, with the counts of the Expected results table of `examples/iocsh/tests/README.md` |
| T7 | Documents | `git grep -n -F e075fd4 -- . ':!docs/archive' ':!docs/milestone-441e2e0.md' ':!docs/source-inventory-1.5.0.tsv'` and `mdbook build docs` | local checkout | nothing is found, and the book builds without a warning |
| T8 | Workflows | the runs of the pushed candidate, and on a commit that holds the change one run of the macOS workflow, or its steps on a local Mac (D86) | GitHub Actions, or a local Mac | the six OS workflows, Linter Run and Deploy Docs pass; the macOS run passes; it builds PCAS at the pin and also `v4.13.3` as a second version, and selects each (`examples/iocsh/tests/darwin/verify.pl`) |

##### Verification Results

| Label | Date | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-29T21:31Z to 21:36Z (13:31 to 13:36 PST) | local Debian 13, the checkout and a fresh clone with the new pin | Pass | The newest tag is `v4.13.4` at `2970abf`; 27 commits follow the pin, and 3 follow the tag on `master`. One public header differs, `gddI.h`. `build.pcas` is in no `_DEPS` line, and two searches over the 39 source trees at the present pins find no link of `cas` or `gdd` and no include of their headers outside `pcas`. |
| T2 | 2026-12-29T21:31Z to 21:32Z (13:31 to 13:32 PST) | local Debian 13, a fresh clone of `aa526aa` with the new pin and patch laid over it | Pass | `make init`, `make patch`, `make patch` and `make patch.revert` end with status 0. The first `make patch` applies 27 patches and the second says `Already applied` for all 27. No `.rej` or `.orig` file, no tracked file of a source tree changed after the revert, and the dry run with `--fuzz=0` reports no offset. |
| T3 | 2026-12-29T21:32Z to 21:36Z (13:32 to 13:36 PST) | local Debian 13, EPICS Base R7.0.11, PCAS `v4.13.4` with the patch | Pass | `make build.base`, `make build.pcas` and `make runtests` in `pcas-src` end with status 0; the five test programs run 110 tests, all successful. `libcas.so` refers to `asCheckClientIP`, and the installed `casdef.h` defines `CAS_HAS_CHECK_CLIENT_IP`. |
| T4 | 2026-12-29T21:37Z to 21:38Z (13:37 to 13:38 PST) | local Debian 13, containers, ca-gateway `46a3093` | Pass | Without the patch: the client that claims the permitted address writes, and the permitted host and another client with its own name are refused. With the patch: only the permitted address writes. With the patch and the switch at 0: the client that sends the listed host name writes, and a client with another name is refused. |
| T5 | 2026-12-29T22:34Z to 22:46Z (14:34 to 14:46 PST) | Debian 13 and Rocky Linux 8.10 test machines, candidate `df46f19` | Pass | `cycle.bash` ends with `CYCLE-DONE pcas df46f19` and every row passes on both machines: `modules/pcas` names `pcas-4.13.4`, 27 patches apply and revert and leave every source clean (Debian 13), the consumer scripts have `FAIL lines: 0`, 38 modules agree with the configuration, no library has an RPATH finding, and only the earlier installation of pcas itself names its libraries. Before the run the patch of the candidate was compared with a second version written independently from the old patch: the two files are identical. |
| T6 | 2026-12-29T22:46Z to 23:04Z (14:46 to 15:04 PST) | the same machines, the tree of T5 | Pass | `run_all rc=0` and `FAIL lines: 0` on both, with the count of the Expected results table for every script. `records listed: 322`, `none` under the suspicious lines, and `32` in the update command check. The truncated library gives 135, 0, 0 on Debian 13 and 0, 0, 0 on Rocky Linux 8.10. |
| T7 | 2026-12-29T23:04Z (15:04 PST) | local checkout at `df46f19` | Pass | The search finds nothing, and the book builds without a warning. |
| T8 | 2026-12-29T22:52Z (14:52 PST) for GitHub; 2026-12-30T02:18Z to 02:49Z (2026-12-29 18:18 to 18:49 PST) for the Mac | GitHub Actions, `df46f19`; a Mac of the owner, macOS 26.7.3 on arm64, a fresh clone of `64ed45e`, which holds the change | Pass | GitHub: Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04, Linter Run and Deploy Docs end with success. The macOS installed IOC run 52627144920, started by hand, got no hosted runner and ran no step. Mac, as the session that ran it reported: `install-macos.bash prepare` and `install` end with status 0; `make patch` applies 27 patches, and a second one says `Already applied` for all 27; `verify` checks 144 Mach-O files with 0 findings; `run_all.bash` gives PASS=18 FAIL=0 SKIP=3, the counts of the last run that passed on GitHub. After the tree was moved, `verify` and `verify_elf_inspection` pass. The build record of PCAS names `tags/v4.13.4`, `casdef.h` defines `CAS_HAS_CHECK_CLIENT_IP`, and `v4.13.3` was built as the second version and selected. The behaviour of the switch was not run on macOS. |

##### Closure Evidence

- `a73f967` (the pin, the patch and the documents) and `df46f19` (the results of T1 to T4) are on `origin/master` (a fetch at 2026-12-29T23:04Z, 15:04 PST).
- The macOS part of T8 rests on the run on the Mac of the owner and not on a GitHub run (D86).
- `HOME-EPICS-env` checked the records of T5 to T8 at `1d2f0d4` on 2026-12-30 (2026-12-29 PST) and reported no finding (step 7). At that commit T8 held the GitHub runs only; the result of the Mac was added after the check, and `HOME-EPICS-env` has not checked it. It did not read the logs of T5 and T6 and did not repeat the book build of T7.

#### M52 - Move measComp to 4.4-2 and ULDAQ to 1.2.2-4

Origin: 441e2e0 / M52
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

Both repositories have a new tag since M50, and both changes concern the E-TC only:

- measComp `4.4-2` (`d3a3e41`, six commits after `4.4-1`) reads the two cold-junction temperatures of an E-TC in every poll. `ETC.substitutions` loads two new records for them, `UnitColdJunction0` and `UnitColdJunction1`. The template `measCompTemperatureCJC.template` gets the macro `N`, which is empty by default, so the record names of a TC-32 stay as they are.
- `uldaq-env` `1.2.2-4` (`df3beb4`, three commits after `1.2.2-3`) corrects the selection of the factory calibration table of an E-TC. The library cleared the bit of the open thermocouple detection in place of the calibration bit, so the field table stayed selected and the open detection was switched on. The version of libuldaq and the name of the patch file stay.

The two belong together: the case `etc-calibration` of the fork at `4.4-2` requires the corrected result, and at `4.4-1` it requires the old one. Read on 2026-12-29 in clones of both repositories: no header or build file of measComp changes, the carry patch applies to `4.4-2` in a dry run with `--fuzz=0`, and the reconnection test has 53 cases; the new one is `etc-cold-junction`.

The site database of `tcmd` already has two E-TC cold-junction records, as `LAB-tcmd` reported on 2026-12-29, and `4.4-1` does not serve them.

Reported by `LAB-measComp` on 2026-12-29, not checked here: 53 of 53 cases passed on Debian 13 with EPICS Base 7.0.10 and a build of `df3beb4`, and both changes were checked on the real E-TC.

Run by this session on the two test machines with both tags, built outside the installed tree on EPICS Base 7.0.11, 2026-12-29T22:16Z to 22:34Z (14:16 to 14:34 PST): 53 of 53 cases passed in the first attempt and the exit loop passed 150 of 150 runs on both. As a control, `etc-calibration` failed with ULDAQ `1.2.2-3`.

##### Scope

Following `docs/procedures/module-bump-procedure.md`:

- `configure/RELEASE`: `SRC_TAG_MEASCOMP` is `tags/4.4-2`, `SRC_VER_MEASCOMP` is `4.4.2` and `VENDOR_ULDAQ_TAG` is `1.2.2-4`. The module installs as `measComp-4.4.2`.
- `docs/src/reference/module-pins.md`: the row of measComp. `docs/src/reference/configuration-variables.md`: the default and the description of `VENDOR_ULDAQ_TAG`.
- `examples/iocsh/tests/verify_elf_inspection.bash`: the three lines that name the installed version.
- `tools/module-check/guest-meascomp-reconnect.bash`: the case `etc-cold-junction` with the limit 120s and the temperature template, as the other E-TC cases have. `docs/maintainer/reference/tools-and-scripts.md`: 53 cases in its row.
- `ChangeLog.md`: one entry under `### Unreleased` for both pins. It names the two new records of `ETC.substitutions` and says that an E-TC now uses the factory table when it is selected.

The carry patch `patch/measComp-CONFIG_MEASCOMP.p0.patch` stays when T1 and T2 show that it applies and reverts.

Out of scope: a change of the fork or of `uldaq-env`; the merge of the measComp entries of `ChangeLog.md`, which belongs to the release; the lab tree; and a run on a real unit.

##### Completion Criteria

- The three variables name the new pins, and the carry patch of measComp applies and reverts.
- On both test machines the installed library has the vendor record of `1.2.2-4`, and the module cycle, the reconnection check with its 53 cases and the whole loader suite pass.
- No tracked file outside `docs/archive`, `ChangeLog.md` and the register names `4.4-1`, `4.4.1` or `1.2.2-3` as a pin; the book builds, and the six OS workflows pass on the pushed commit.

##### Dependencies And Decisions

D85 opens the item. M50 supplied the pins that it replaces. The machine checks of M51 (T5 and T6) are done, so the two test machines are free; they hold the tree of `df46f19` with ULDAQ `1.2.2-3` and have about 20 GB free. They are requested until 2026-12-31T22:00Z (14:00 PST), and a later run needs an extension from `OFFICE-cloud-provision`.

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-30 (2026-12-29 PST), the owner in chat, for the plan and the checks as written here
Implementation Authorization: 2026-12-30 (2026-12-29 PST), the owner in chat, with the decision IN for both pins; each commit and push needs its own delegation
Superseded Plan Artifacts: none

1. Run stages 1 to 4 of the bump procedure in `work/meascomp-bump-20261229-2/` (T1). When a tag no longer names the commit of the Summary, stop and report to the owner.
2. Edit the files of the Scope. Run `git diff --check`, ShellCheck on the two scripts and `mdbook build docs`. Run one second-person pass on the changed text when the owner calls it. Commit and push under the separate delegations of the owner; the pushed commit is the candidate.
3. Set `GUEST_HOSTS_FILE` to `work/m47-guest/hosts.env` and give every call a log directory under `work/meascomp-bump-20261229-2/`. Run the module cycle of measComp (T2), then install ULDAQ `1.2.2-4` through `guest-vendor-update.bash`, which also builds measComp again (T3), then the reconnection check (T4) and the whole loader suite (T5). When a check fails because of measComp or ULDAQ, the owner decides IN or HOLD again; on HOLD a new commit puts both old pins back.
4. Search for the old pins (T6) and read the workflows (T7).
5. Record the results here and copy the logs. Tell `LAB-measComp` the result of the cases on EPICS Base 7.0.11, and `LAB-EPICS-env` and `LAB-tcmd` the commit; the installation in the lab tree and a run on a real unit belong to their owners.

##### Test Plan

Each check runs once on each machine that it names. A check that fails is not run again before its cause is known.

| Label | Check | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Survey | stages 1 to 4 of the bump procedure: the commits of both tags; the ranges `4.4-1..4.4-2` and `1.2.2-3..1.2.2-4`; `patch --dry-run -p0 --fuzz=0` of the carry patch at `4.4-2`; the case list of `tests/test_reconnect.pl` compared with the table of the script | local checkout and clones of the two repositories | the tags name `d3a3e41` and `df3beb4`, the changes are those of the Summary, the patch applies, and the table before the edit lacks exactly `etc-cold-junction` |
| T2 | Module cycle | `tools/module-check/cycle.bash measComp MEASCOMP <candidate> '' work/meascomp-bump-20261229-2/cycle` | Debian 13 and Rocky Linux 8.10 test machines | every row passes, `FAIL lines: 0` on both, and the run ends with `CYCLE-DONE measComp <candidate>` |
| T3 | Vendor library | `guest-vendor-update.bash uldaq-env <conf_target>` through `guest-run.bash`, `conf` on Debian and `conf.rocky8` on Rocky Linux | the same machines | `BUILD-END rc=0`; the vendor record has `tag=1.2.2-4`, a source that begins with `df3beb4` and `patch=1.2.2-net-timeout.p0.patch` |
| T4 | Reconnection check | `guest-meascomp-reconnect.bash` through `guest-run.bash`, on the tree of T3 | the same machines, simulated units | the output names the pin `tags/4.4-2` and the commit `d3a3e41`, `cases: 0 of 53 failed`, the exit loop passes 150 of 150 runs, and the last line is `RECONNECT-END rc=0`. `etc-calibration` passes only with the new library |
| T5 | Loader suite | `guest-suite.bash` with every script through `guest-run.bash`, on the tree of T3 | the same machines, at least 10 GB free | `run_all rc=0` and `FAIL lines: 0`, with the counts of the Expected results table of `examples/iocsh/tests/README.md` |
| T6 | Documents | `git grep -n -e '4\.4-1' -e 'measComp[- ]4\.4\.1' -e '1\.2\.2-3' -- . ':!docs/archive' ':!docs/milestone-441e2e0.md'` and `mdbook build docs` | local checkout | only entries of `ChangeLog.md` are found, and the book builds without a warning |
| T7 | Workflows | the runs of the pushed candidate | GitHub Actions | the six OS workflows, Linter Run and Deploy Docs pass. No push starts the macOS workflow (D83), and it builds neither measComp nor ULDAQ, so it is not part of this check |

##### Verification Results

| Label | Date | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-30T00:46Z (2026-12-29 16:46 PST) | local checkout and clones of the two repositories | Pass | `4.4-2` names `d3a3e41` and `1.2.2-4` names `df3beb4`; one commit follows the first on `site` and two follow the second on `master`, and they change milestone documents only. `4.4-1..4.4-2` has six commits: the driver, three template or substitution files, the tests and the documents change, and no header or build file. `1.2.2-3..1.2.2-4` has three commits; its patch changes one line of `AiETc.cpp`. The carry patch applies in a dry run with `--fuzz=0`. No `_DEPS` line names `build.measComp`. The table lacked exactly `etc-cold-junction` before the edit, and the two lists are equal after it. |
| T2 | 2026-12-30T01:57Z to 02:04Z (2026-12-29 17:57 to 18:04 PST) | Debian 13 and Rocky Linux 8.10 test machines, candidate `64ed45e` | Pass | `cycle.bash` ends with `CYCLE-DONE measComp 64ed45e` and every row passes on both machines: `modules/measComp` names `measComp-4.4.2`, 27 patches apply and revert and leave every source clean (Debian 13), the consumer scripts have `FAIL lines: 0`, 38 modules agree with the configuration, no library has an RPATH finding, and no module depends on measComp. A first start at 2026-12-30T01:16Z (2026-12-29 17:16 PST) ended before the checkout, because the name service of the network of the machines did not answer; it changed nothing on them. |
| T3 | 2026-12-30T02:04Z to 02:07Z (2026-12-29 18:04 to 18:07 PST) | the same machines | Pass | `BUILD-END rc=0` on both. The vendor record has `tag=1.2.2-4`, `source=df3beb4d1911bed5511ec6c8e51aef5323e45628` and `patch=1.2.2-net-timeout.p0.patch`. |
| T4 | 2026-12-30T02:07Z to 02:23Z (2026-12-29 18:07 to 18:23 PST) | the same machines, simulated units, the tree of T3 | Pass | The output names the pin `tags/4.4-2` and the commit `d3a3e41e75803b933a7988ed839c08d345712b21`. `cases: 0 of 53 failed` on both, every case in its first attempt, `etc-cold-junction` and `etc-calibration` included; the exit loop passed 150 of 150 runs, and `RECONNECT-END rc=0`. |
| T5 | 2026-12-30T02:23Z to 02:41Z (2026-12-29 18:23 to 18:41 PST) | the same machines, the tree of T3 | Pass | `run_all rc=0` and `FAIL lines: 0` on both, with the count of the Expected results table for every script. `records listed: 322`, `none` under the suspicious lines, and `32` in the update command check. The truncated library gives 135, 0, 0 on Debian 13 and 0, 0, 0 on Rocky Linux 8.10. |
| T6 | 2026-12-30T02:41Z (2026-12-29 18:41 PST) | local checkout at `64ed45e` | Pass | The search finds only the entry of `4.4-1` in `ChangeLog.md`, and the book builds without a warning. |
| T7 | 2026-12-30T01:46Z (2026-12-29 17:46 PST) | GitHub Actions, `64ed45e` | Pass | Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04, Linter Run and Deploy Docs end with success. |

##### Closure Evidence

- Landing: `64ed45e` (the pins) and `1d2f0d4` (the plan and T1) are on `origin/master` (a fetch at 2026-12-30T02:41Z, 2026-12-29 18:41 PST).
- Both changes are shown here on simulated units only. The installation in the lab tree and a run on a real unit belong to their owners and are not a check of this item.
- Not taken: `0bd4151` of the measComp fork, which has no tag. It prints one line at the start and one at the end of a failure of an analog input, in place of one line for each poll, and adds the case `analog-read-error`. The owner decided on 2026-12-30 (2026-12-29 PST) to go on with `4.4-2`.
- Test machines: both hold the whole tree of `64ed45e` with ULDAQ `1.2.2-4`. About 13 GB are free on Debian 13 and 10 GB on Rocky Linux 8.10, so space must be freed before another run of the whole suite. Their request ends on 2026-12-31T22:00Z (14:00 PST).

#### M53 - Move snmp3 to 0.2.1 and retire its site patch

Origin: 441e2e0 / M53
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

snmp3 is pinned at `0.2.0` with a site patch, because that release stops the build on every EPICS Base other than 7.0.10. The tag `0.2.1` (`fd1774d`, 60 commits after `0.2.0`) accepts 7.0.10 and every later 7.0 release. The patch is therefore not needed, and it does not apply to `0.2.1` (dry run with `--fuzz=0`, 2026-12-30). snmp3 is new in the next release of this environment, so that release then carries it without a patch.

What `0.2.1` changes for a user, read in its `CHANGELOG.md`:

- A GET or GETBULK whose reply cannot be parsed is sent again at once, and a unit that stopped answering is asked with its smallest requests first.
- The records of a subscription process with each reply and no longer all after the last one. A database that relies on `PHAS` across the records of more than `maxVarbinds` objects must be checked.
- A declared group above the frame limit, counted with the full size of a result record, is rejected with a message, where it was read in two requests before.

The libraries and their SONAME stay. As its `CHANGELOG.md` states, not checked here: the test matrix passed on Debian 13 with EPICS Base 7.0.10 and 7.0.11, and on Rocky Linux 8.10 with 7.0.10; with 7.0.11 only some negative controls ran on Rocky Linux 8.10. Two laboratory units were read with it on Base 7.0.11.

##### Scope

Following `docs/procedures/module-bump-procedure.md`, D77 and the Closure Evidence of M45:

- `configure/RELEASE`: `SRC_TAG_SNMP3` is `tags/0.2.1` and `SRC_VER_SNMP3` is `0.2.1`. The module installs as `snmp3-0.2.1`.
- `patch/snmp3-base-version.p0.patch` is removed with `git rm`, with its three rules in `configure/RULES_PATCH` and its two names in `configure/RULES_SRC`. 26 patches are left on Linux.
- `patch/README.md`: the section of snmp3 goes.
- `docs/maintainer/concepts/upstream-patch-carry.md`: its row and its number in the list of the apply targets go, and the number after it moves up. `docs/src/reference/make-targets.md`: the name `snmp3.base-version` goes.
- `docs/src/reference/module-pins.md`: the row of snmp3.
- `docs/src/procedures/build-and-install.md`: the number of `Patching` lines goes; it was the one of release 1.5.0.
- `ChangeLog.md`: the entry that adds snmp3 names `0.2.1` and no patch.

Out of scope: a change of snmp3, SNMP devices, SNMPv3 keys, a site IOC that uses the module, and `snmp`, which stays.

##### Completion Criteria

- Both variables name `0.2.1`, no file of this repository outside `docs/archive` and the register names the patch or its targets, and `make patch` and `make patch.revert` end with status 0 with 26 patches.
- On both test machines the module cycle, with `verify_snmp3.bash`, and the whole loader suite pass; on Rocky Linux 8.10 the tests of snmp3 pass with EPICS Base 7.0.11.
- The book builds, and the six OS workflows pass on the pushed commit.

##### Dependencies And Decisions

D87 opens the item, and D77 names what goes with the move. The two test machines were created again on 2026-12-30 for the release and serve this item first; they are empty and are requested until 2027-01-06T22:00Z (14:00 PST).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-30, the owner in chat, for the plan and the checks as written here
Implementation Authorization: 2026-12-30, the owner in chat, with the decision IN; each commit and push needs its own delegation
Superseded Plan Artifacts: none

1. Run stages 1 to 4 of the bump procedure in `work/snmp3-bump-20261230/` (T1). When a newer tag exists, stop and report to the owner.
2. Edit the files of the Scope. Run `git diff --check` and `mdbook build docs`, and run T2 in a fresh clone.
3. In the meantime prepare both test machines: install the packages as `docs/procedures/release-procedure.md`, Test machines, states, clone this repository into `~/sandbox/EPICS-env` at the commit before the change, and write `INSTALL_LOCATION=` with the resolved path of `~/sandbox/epics` into `configure/CONFIG_SITE.local`, because the build script does not set it. Then build the whole tree with `tools/module-check/guest-baseline.bash`, with the argument `conf` on Debian 13 and `conf.rocky8` on Rocky Linux 8.10. The build is good when its last line is `BUILD-END rc=0` and `make exist LEVEL=1`, `make check.deps` and `make check.env` end with status 0. The module cycle needs this tree and the source of the earlier pin.
4. Run one second-person pass on the changed text when the owner calls it. Commit and push under the separate delegations of the owner; the pushed commit is the candidate.
5. Set `GUEST_HOSTS_FILE` to `work/m47-guest/hosts.env` and give every call a log directory under `work/snmp3-bump-20261230/`. Run the module cycle (T3), the tests of snmp3 on Rocky Linux 8.10 (T4) and the whole loader suite (T5). When a check fails because of snmp3, the owner decides IN or HOLD again; on HOLD a new commit puts `0.2.0` and its patch back.
6. Search for the old names (T6) and read the workflows (T7).
7. Record the results here and copy the logs. Tell `LAB-snmp3` the results of T3 and T4, and `LAB-EPICS-env` the commit.

##### Test Plan

Each check runs once on each machine that it names. A check that fails is not run again before its cause is known.

| Label | Check | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Survey | stages 1 to 4 of the bump procedure: the newest tag and its commit; the range `0.2.0..0.2.1` with its headers and build files; the version check of the module; the modules that use snmp3 | local checkout and a clone | the newest tag is `0.2.1` at `fd1774d`, its check accepts 7.0.11, and no module of `configure/RELEASE` uses snmp3 |
| T2 | Patches | `make init`, `make patch`, `make patch`, `make patch.revert` in a fresh clone with the change | local Debian 13 | each ends with status 0, 26 patches apply, the second run says `Already applied` for all 26, no `.rej` or `.orig` file exists, and the sources are clean after the revert |
| T3 | Module cycle | `tools/module-check/cycle.bash snmp3 SNMP3 <candidate> '' work/snmp3-bump-20261230/cycle` | Debian 13 and Rocky Linux 8.10 test machines | every row passes, with `verify_snmp3` 9 of 9 and `FAIL lines: 0` on both, and the run ends with `CYCLE-DONE snmp3 <candidate>` |
| T4 | Tests of snmp3 | in a clone of the tag `0.2.1`, each once: the 15 programs that T6 of M45 names, against the fixture agent on the loopback address | Rocky Linux 8.10 test machine, EPICS Base 7.0.11 of the tree of T3 | every program that exists in the tag ends with status 0 and no FAIL line; a program that the tag renamed or removed is named in the result |
| T5 | Loader suite | `guest-suite.bash` with every script through `guest-run.bash`, on the tree of T3 | both test machines, at least 10 GB free | `run_all rc=0` and `FAIL lines: 0`, with the counts of the Expected results table of `examples/iocsh/tests/README.md` |
| T6 | Documents | `git grep -n -e 'snmp3[.-]base-version' -e 'snmp3 0\.2\.0' -e 'snmp3-0\.2\.0' -e 'tags/0\.2\.0' -- . ':!docs/archive' ':!docs/milestone-441e2e0.md'` and `mdbook build docs` | local checkout | nothing is found, and the book builds without a warning |
| T7 | Workflows | the runs of the pushed candidate | GitHub Actions | the six OS workflows, Linter Run and Deploy Docs pass. No push starts the macOS workflow (D83), and snmp3 is not built on macOS, so it is not part of this check |

##### Verification Results

| Label | Date | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-30T18:33Z (10:33 PST) | local checkout and a clone | Pass | The newest tag is `0.2.1` at `fd1774d`. `0.2.0..0.2.1` has 60 commits. Of the build files only a comment of the top `Makefile` changes; the changed headers belong to the module and its worker, and no DBD changes. `BaseVersion.h` accepts EPICS Base 7.0.10 and later within 7.0. No `_DEPS` line names `build.snmp3`. The patch does not apply to the tag in a dry run with `--fuzz=0`. |
| T2 | 2026-12-30T18:33Z to 18:37Z (10:33 to 10:37 PST) | local Debian 13, a fresh clone of `574fc22` with the change laid over it | Pass | `make init` takes snmp3 at `0.2.1`. The first `make patch` applies 26 patches, the second says `Already applied` for all 26 and changes no source tree, and `make patch.revert` puts every tree back; all end with status 0. No `.rej` or `.orig` file, and `git status --short --ignored` prints nothing in any source tree after the revert. |
| T3 | 2026-12-30T19:06Z to 19:13Z (11:06 to 11:13 PST) | Debian 13 and Rocky Linux 8.10 test machines, candidate `dce9eaf` | Pass | The whole tree was built first at `574fc22` on both machines, with `BUILD-END rc=0` and status 0 of `make exist`, `make check.deps` and `make check.env`. `cycle.bash` ends with `CYCLE-DONE snmp3 dce9eaf` and every row passes: `modules/snmp3` names `snmp3-0.2.1`, 26 patches apply and revert and leave every source clean (Debian 13), `verify_snmp3` passes 9 of 9, the consumer scripts have `FAIL lines: 0`, 38 modules agree with the configuration, no library has an RPATH finding, and only the earlier installation of snmp3 itself names its libraries. |
| T4 | 2026-12-30T19:24Z to 19:34Z (11:24 to 11:34 PST) | Rocky Linux 8.10 test machine, EPICS Base 7.0.11 of the tree of T3, Net-SNMP 5.8, Python 3.9.25, the tag `0.2.1` | Pass | All 15 programs exist in the tag and end with status 0, without a FAIL or INCOMPLETE line. Two earlier runs of the same day are not counted, because programs failed on the setup of the test and not on the module: in the first the test programs were not built, which needs `make -C tests/rewrite` after `make`; in the second the helper `udp_fault.py` stopped, because it needs Python 3.7 and the `python3` of the system is 3.6.8. `python39` was added on the test machine for the tests; the module does not use Python. |
| T5 | 2026-12-30T19:34Z to 19:51Z (11:34 to 11:51 PST) | both test machines, the tree of T3 | Pass | `run_all rc=0` and `FAIL lines: 0` on both, with the count of the Expected results table for every script. `records listed: 322`, `none` under the suspicious lines, and `32` in the update command check. The truncated library gives 135, 0, 0 on Debian 13 and 0, 0, 0 on Rocky Linux 8.10. |
| T6 | 2026-12-30T19:51Z (11:51 PST) | local checkout at `dce9eaf` | Pass | The search finds nothing, and the book builds without a warning. |
| T7 | 2026-12-30T19:16Z (11:16 PST) | GitHub Actions, `dce9eaf` | Pass | Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04, Linter Run and Deploy Docs end with success. |

##### Closure Evidence

- Landing: `0197da8` (the pin and the removal of the patch) and `dce9eaf` (the plan, T1 and T2) are on `origin/master` (a fetch at 2026-12-30T20:00Z, 12:00 PST).
- Not covered: real SNMP units, SNMPv3 keys, and the rest of the test matrix of snmp3 on Rocky Linux 8.10 with EPICS Base 7.0.11.
- Test machines: both hold the whole tree of `dce9eaf` and have 58 GiB (Debian 13) and 56 GiB (Rocky Linux 8.10) free. They are requested until 2027-01-06T22:00Z (14:00 PST) for the release.

#### M54 - Move opcua to v0.12.0

Origin: 441e2e0 / M54
Identity History: none
GitHub Issue: none
Status: Complete

##### Summary

opcua is pinned at the upstream commit `1fe8fb6` (M41). The upstream project published the release `v0.12.0` (`9ee9233`) on 2026-12-30T14:52Z (06:52 PST), 37 commits after the pin; the pin is in its history. The next release of this environment, 1.6.0, then names a release of opcua and not a commit.

What `v0.12.0` changes for a user against the present pin, read in the release notes, the source and the history:

- After `opcuaDisconnect` a session stays disconnected until `opcuaConnect`. A session that was connected once always connects again after a loss.
- The new record type `opcuaMethod` calls an OPC UA method; the upstream project marks it as a technical preview. An application that includes `devOpcua.dbd` directly, and not `opcua.dbd`, must add `opcuaMethodRecord.dbd`.
- Several faults are repaired, among them a crash on an invalid time stamp and lost reconnections.

The present pin already holds these changes against `v0.11.2`, the pin of release 1.5.0. This item does not bring them, but they are new for a user who comes from that release:

- A record that is linked to an element of a structure processes only when its element or the status changed (`51b856d`). The link option `update=always` gives the old behavior.
- The revocation lists of the trusted certificate authorities are used (`75c7e56`).
- The link option `bn` names a node by its browse path (`62e4918`), and the output of `opcuaShow` changed.

open62541 1.3 stays supported, so `VENDOR_OPEN62541_TAG` does not change. Both patches of opcua apply to the tag with `--fuzz=0`; the one for macOS applies 2 lines away from its place.

T4 found a fault that is older than this move. When a record reads a member of a structure and the server comes back with a structure that does not have the member, the module prints `element <name> not found` in the IOC log and keeps the position and the type that the member had. The record then shows the value at that position without an alarm. The lines that read the position are the same in `v0.11.2` and in `1fe8fb6`, by reading the source; neither was run. A write uses the same position and changes another member, as the control of T4 showed. No report of it was found among the issues of the upstream project (2026-12-31T02:26Z, 2026-12-30 18:26 PST).

##### Scope

Following `docs/procedures/module-bump-procedure.md`:

- `configure/RELEASE`: `SRC_TAG_OPCUA` is `tags/v0.12.0`, `SRC_VER_OPCUA` is `0.12.0`, and the date line of opcua follows. The module installs as `opcua-0.12.0`.
- `patch/darwin/opcua-version-header.p0.patch` is written again on the tag, with the same change and no offset. `patch/opcua-CONFIG_OPCUA.p0.patch` stays as it is.
- `docs/src/reference/module-pins.md`: the row of opcua. `docs/maintainer/concepts/upstream-patch-carry.md`: the row of the macOS patch names the new pin.
- `ChangeLog.md`: the entry of `1fe8fb6` becomes one entry for `0.12.0`, which names the retirement of the site patch `opcua-anon-ns-export` of release 1.5.0 and the changes of both lists of the Summary, because its reader comes from release 1.5.0.
- `patch/opcua-missing-member.p0.patch`, a site patch (D89), with the rules `patch.opcua.missing-member.make`, `.apply` and `.revert` in `configure/RULES_PATCH` and, as `docs/maintainer/procedures/add-module-site-patch.md` says, its apply name at the end of the list `patch:` and its revert name at the start of the list `patch.revert:` of `configure/RULES_SRC`. It changes the four files `DataElementOpen62541Leaf` and `DataElementOpen62541Node` (`.cpp` and `.h`) in `devOpcuaSup/open62541` and has these effects on a member that the structure of the server does not have, also when it lies in a nested structure:
  - its record gets the alarm READ of severity INVALID, by the way the module already takes for an absent optional member;
  - a write to it is refused and its record stays INVALID, and data written before the structure changed is dropped, so no other member changes. A record that is linked to an `opcuaItem` record gets the alarm WRITE, and nothing is sent. A record that is linked to the subscription directly sends the structure with the values last read, as the module does after every refused write of such a record, and ends with the alarm WRITE too;
  - a completed write of another member does not clear its alarm.
- With this patch 27 patches apply on Linux. `patch/README.md` gets a section for it, `docs/maintainer/concepts/upstream-patch-carry.md` a row and a place in the list of the apply targets, `docs/src/reference/make-targets.md` its name, and the opcua entry of `ChangeLog.md` a sentence.
- `docs/CLOSED_DOORS.md`, K23: the result of T4, and that D89 decides otherwise for this fault.
- A report of the fault for the upstream project, prepared as a draft; the owner posts it. D90 takes this out of the item.

Out of scope: any other change of opcua, a test of `opcuaMethod` and of the `bn` option, the Unified Automation SDK, a move of open62541, the simulator pin of the fixture, and the cases of K23 other than a removed and a renamed member.

##### Completion Criteria

- Both variables name the release, and `make patch`, run twice, and `make patch.revert` end with status 0 with 27 patches; the macOS patch applies without offset.
- On both test machines the module cycle with `verify_fixture_opcua`, 10 more runs of that fixture and the whole loader suite pass.
- A structure member that the server removed or renamed between two connections does not show a value without an alarm, a write to it changes nothing on the server, and no run ends with a crash or with a memory error that names opcua or open62541.
- The book builds, the six OS workflows pass on the pushed commit, and the installation on macOS passes at a commit that holds the change.

##### Dependencies And Decisions

D88 opens the item, D89 adds the site patch, and D90 closes it without the upstream report. M41 set the present pin. K23 asks for a recheck when the pin moves past a change of the reconnection code; `v0.12.0` changes that code (`SessionOpen62541.cpp`), so T4 runs the two cases that K23 names as the cheapest check. The two test machines hold the whole tree of `edbc606` and are requested until 2027-01-06T22:00Z (14:00 PST).

##### Implementation Plan

Plan Status: accepted
Plan Acceptance: 2026-12-31, the owner in chat, for the changed plan and the checks as written here
Implementation Authorization: 2026-12-31, the owner in chat, for steps 1 to 6; each commit and push needs its own delegation
Superseded Plan Artifacts: the plan of commit `b03a153`, accepted on 2026-12-30, whose steps 1 to 3 are done and whose T3, T4 and T7 ran without the site patch

The pin, the documents and the macOS patch are on `origin/master` since `4b896c7`. Steps 1 to 6 are done (2026-12-31), without the report of step 6 (D90); the owner chose a local Mac for the macOS check of step 5. The steps:

1. Extend the trial files of T4 as the setup below says and run the control (T4, first part) on the Rocky Linux 8.10 test machine, which still has the library without the site patch.
2. Add the rules and list entries of the patch. In a fresh clone under `work/opcua-bump-20261230/` with these edits laid over it, run `make init`, apply the draft `work/opcua-bump-20261230/opcua-missing-member.p0.patch`, which compiles on both test machines, to `opcua-src` with `patch --fuzz=0 -p0`, and run `make patch.opcua.missing-member.make`, as `add-module-site-patch.md` says. The file it writes holds the changes of the draft and becomes `patch/opcua-missing-member.p0.patch`. Then edit the documents of the Scope except K23, run `git diff --check` and `mdbook build docs`, and run T2 in another fresh clone.
3. Run one second-person pass on the changed text when the owner calls it. Commit and push under the separate delegations of the owner; the pushed commit is the candidate.
4. Set `GUEST_HOSTS_FILE` to `work/m47-guest/hosts.env` and give every call a new log directory under `work/opcua-bump-20261230/`. Run the module cycle and the repeated fixture runs (T3), then T4 with the patch, then the whole loader suite (T5). When a check fails because of the patch, stop and report to the owner.
5. Search for the old pins (T6), read the workflows (T7), and take the macOS check (T8) from the next scheduled run of the macOS workflow, Tuesday and Friday at 09:00 UTC, when it starts after the push. When that run fails to start or the item cannot wait for it, the owner chooses between a local Mac and a run of the workflow by hand.
6. Record the results here and in K23, prepare the upstream report, and tell `HOME-EPICS-env` and `LAB-EPICS-env` the commit.

Setup of T4 on the Rocky Linux 8.10 test machine:

1. Work in `~/sandbox/opcua-t4/`, with copies of the untracked files `work/opcua-weak/e-run.bash` and `work/opcua-weak/mk-model.pl`. The originals name an earlier fixture directory and the tree of Base 7.0.10, so in the copy of `e-run.bash` set `work` to `~/sandbox/opcua-t4`, `fixture` to the `fixture_opcua-<time>` directory in `~/sandbox/iocsh-tests/m54-r10/` that the last run of T3 left, and `IOCSH_TEST_TREE` to `~/sandbox/epics/1.5.0/rocky-8.10/7.0.11`.
2. Add three variants to the copy of `mk-model.pl`: `drop` removes the field `udtInt` of the structure `"udtData"`, `rename` gives it the name `udtIntNew`, and `drop-nested` removes the field `udtTime`, a structure whose member `YEAR` the record `SIM:Udt:Year` uses. In the copy of `e-run.bash` add `e1-drop`, `e1-rename` and `e1-drop-nested` to the pattern of the case that starts the server with a second model.
3. Copy `ioc/st.cmd` of the simulator source in the fixture directory to `~/sandbox/opcua-t4/st.cmd`, add the line `dbLoadRecords("$(HOME)/sandbox/opcua-t4/t4.db")` before `iocInit()`, and let the function `ioc_start` of the copy of `e-run.bash` start this file. Write `t4.db` with these records, all with `DTYP` `OPCUA`:
   - `CHK:Udt`, an `opcuaItem` record with the `INP`, `SCAN` and `DEFACTN` of `SIM:Udt` in `composite.db` of the simulator, so it is a second item on the same node;
   - the `longin` records `CHK:Int`, `CHK:IntNew`, `CHK:Bool` and `CHK:Year` with `SCAN` `I/O Intr` and the `INP` `@CHK:Udt element=<member>` for the members `udtInt`, `udtIntNew`, `udtBool` and `udtTime.YEAR`. They get their values from the server and not from the record that writes;
   - `DIR:Int`, a `longout` record with the default `SCAN` `Passive`, linked to the subscription directly: the node of `SIM:Udt` after `@SUB1`, then `element=udtInt`.
4. Let the copy of `e-run.bash` do this after it notes `after reconnect`: write 0 to `SIM:Udt:Int`, 0 to `DIR:Int`, 2020 to `SIM:Udt:Year` and 2020 to it once more. The `SIM:Udt` records scan on `I/O Intr`, so a put of their value does not process them: a write to one is a put of the value and then a put of 1 to its `PROC` field. A write to `DIR:Int` is a put of the value alone. The last write changes nothing on the server, so only its completion reaches the records. Before the first write and 5 s after each write it prints value, `SEVR` and `STAT` of these three records, of the four `CHK` records and of `SIM:Static:Int`. In `drop` the start value of `udtBool` is true and lies at the earlier position of `udtInt`, so a write of 0 to that position shows as false.
5. For the runs the last line of the function `start_ioc` in the installed `base/bin/linux-x86_64/iocsh.bash`, `exec "$@"`, becomes `exec ${IOCSH_TRIAL_WRAPPER:-} "$@"`, as in M32; `e-run.bash` sets that variable to the Valgrind command. The file is put back with `cp -p` after the runs and its sha256 compared with the one before; T5 starts only when both agree.
6. Run `e-run.bash <case> <label>` with a new label for each run, because the script refuses a used one: `control-<variant>` for the control and `patched-<variant>-<n>` with the patch.

##### Test Plan

Each check runs once on each machine that it names, unless the table gives a number. A check that fails is not run again before its cause is known.

| Label | Check | Method | Environment | Expected Result |
| --- | --- | --- | --- | --- |
| T1 | Survey | stages 1 to 4 of the bump procedure: the newest tag and its commit; the range `1fe8fb6..v0.12.0` with its headers, DBD and build files; the modules that use opcua | local checkout and a clone | the newest tag is `v0.12.0` at `9ee9233`, and no module of `configure/RELEASE` uses opcua |
| T2 | Patches | in a fresh clone with the change: `make init`, `make patch`, `make patch`, `make patch.revert`; in a clean clone of the tag: the macOS patch with `patch --fuzz=0 -p0`, then its revert | local Debian 13 | every command ends with status 0, 27 patches apply, the second run says `Already applied` for all 27, no `.rej` or `.orig` file exists, the sources are clean after the revert, and `patch` reports no offset for the macOS patch |
| T3 | Module cycle and repeated runs | `tools/module-check/cycle.bash opcua OPCUA <candidate> '' work/opcua-bump-20261230/cycle-patched`, then 10 runs of `verify_fixture_opcua` through `guest-suite.bash` with the log directories `~/sandbox/iocsh-tests/m54-r1` to `m54-r10` | Debian 13 and Rocky Linux 8.10 test machines | the cycle ends with `CYCLE-DONE opcua <candidate>` and every row passes; all 10 runs on each machine have `FAIL lines: 0` and leave no core file |
| T4 | Changed structure | the setup above, each IOC under Valgrind; first, without the site patch, one run each of `drop` and `rename` as the control; then, with it, 2 runs each of `same`, `drop`, `rename` and `drop-nested` | Rocky Linux 8.10 test machine | Control: `SIM:Udt:Int` shows a value without an alarm, and the write of 0 to it turns `CHK:Bool` to 0 in `drop` and `CHK:IntNew` to 0 in `rename`; when a write does not show this, the write part of the check proves nothing and the run stops there. With the patch: every IOC ends with status 0, every run has a Valgrind log of its IOC with an `ERROR SUMMARY` line, and no error names a frame of opcua or open62541. Each record of a member that is gone is INVALID in every print, in the print that follows a write to it with the alarm WRITE. The writes to a member that is gone change no `CHK` record. Each record of a member that is left has no alarm, and what is written to it arrives in its `CHK` record. A `CHK` record whose member the structure of the server does not have is INVALID, also when the member was never there, as `CHK:IntNew` in `same`, `drop` and `drop-nested`; in `rename`, `CHK:IntNew` has a value and no alarm after the reconnection. `SIM:Static:Int` is 42 without an alarm |
| T5 | Loader suite | `guest-suite.bash` with every script through `guest-run.bash`, on the tree of T3 | both test machines, at least 10 GB free | `run_all rc=0` and `FAIL lines: 0`, with the counts of the Expected results table of `examples/iocsh/tests/README.md` |
| T6 | Documents | `git grep -n -e 1fe8fb6 -e 62e4918 -- . ':!docs/archive' ':!docs/milestone-441e2e0.md'` and `mdbook build docs` | local checkout | only K23 in `docs/CLOSED_DOORS.md` names `1fe8fb6`, only the links to `opcua-site-patches-62e4918.md` in `docs/README.md` and `patch/README.md` name `62e4918`, and the book builds without a warning |
| T7 | Workflows | the runs of the pushed candidate | GitHub Actions | the six OS workflows, Linter Run and Deploy Docs pass |
| T8 | macOS | the installation of `docs/src/procedures/install-macos.md`, `scripts/install-macos.bash verify` and the whole loader suite on a local Mac, or one run of the macOS workflow, scheduled or by hand | a local Mac or GitHub Actions, at a commit that holds the change | the installation and `verify` end with status 0, and the suite, where it runs, has no FAIL line; the macOS patch is applied without offset |

##### Verification Results

| Label | Date | Environment | Result | Evidence |
| --- | --- | --- | --- | --- |
| T1 | 2026-12-31T01:27Z (2026-12-30 17:27 PST) | local checkout and a clone | Pass | The newest tag is `v0.12.0` at `9ee9233`; the default branch is one commit further (`cc2e461`, the version of the next development). `1fe8fb6..v0.12.0` has 37 commits and changes 77 files, among them the build files of the module for the new record type `opcuaMethod` and headers that only the module itself uses. No `_DEPS` line names `build.opcua`, and no other source tree links the library or includes a header of opcua. |
| T2 without the site patch | 2026-12-31T01:28Z to 01:31Z (2026-12-30 17:28 to 17:31 PST) | local Debian 13, a fresh clone of `1596791` with the change laid over it; a clean clone of the tag | Pass | `make init` takes opcua at `v0.12.0`. The first `make patch` applies 26 patches, the second says `Already applied` for all 26 and changes no source tree, and `make patch.revert` puts every tree back; all end with status 0. No `.rej` or `.orig` file, and `git status --short --ignored` prints nothing in any source tree after the revert. On the clean tag the macOS patch applies with `--fuzz=0` without offset, and its revert leaves the clone clean. |
| T2 with the site patch | 2026-12-31T03:22Z to 03:26Z (2026-12-30 19:22 to 19:26 PST) | local Debian 13, a fresh clone of `b03a153` with the change laid over it | Pass | `make init` takes opcua at `v0.12.0`. The first `make patch` applies 27 patches, the second says `Already applied` for all 27 and changes no source tree, and `make patch.revert` puts every tree back; all end with status 0. No `.rej` or `.orig` file, and `git status --short --ignored` prints nothing in any source tree after the revert. The patch file that `make patch.opcua.missing-member.make` writes is equal to the draft. The macOS patch is unchanged since the earlier run of this check. |
| T3 without the site patch | 2026-12-31T01:37Z to 02:15Z (2026-12-30 17:37 to 18:15 PST) | Debian 13 and Rocky Linux 8.10 test machines, candidate `b03a153` | Pass | `cycle.bash` ends with `CYCLE-DONE opcua b03a153` and every row passes: `modules/opcua` names `opcua-0.12.0`, 26 patches apply and revert and leave every source clean (Debian 13), `FAIL lines: 0`, 322 records, 38 modules agree with the configuration, no library has an RPATH finding, and no module names the library of opcua. In 10 more runs on each machine `verify_fixture_opcua` passes 31 of 31, and no core file is left. |
| T3 | 2026-12-31T05:14Z to 05:50Z (2026-12-30 21:14 to 21:50 PST) | Debian 13 and Rocky Linux 8.10 test machines, candidate `edbc606` | Pass | `cycle.bash` ends with `CYCLE-DONE opcua edbc606` and every row passes: `modules/opcua` names `opcua-0.12.0`, 27 patches apply and revert and leave every source clean (Debian 13), `FAIL lines: 0`, 322 records, 38 modules agree with the configuration, no library has an RPATH finding, and no module names the library of opcua. In 10 more runs on each machine `verify_fixture_opcua` passes 31 of 31, and no core file is left. |
| T4, first run, without the site patch | 2026-12-31T02:15Z to 02:26Z (2026-12-30 18:15 to 18:26 PST) | Rocky Linux 8.10 test machine, the tree of T3, Valgrind 3.22.0 | Fail | 2 runs each, equal in both. Same model: `SIM:Udt:Int` is 42 without an alarm. `udtInt` removed: it is 1 without an alarm, the value at its earlier position, where `udtBool` now lies. `udtInt` renamed: it is 42 without an alarm. INVALID was expected in both cases. The IOC log names the element as not found. `SIM:Static:Int` is 42 without an alarm in every run, every IOC ends with status 0, and the 6 Valgrind logs report 0 errors. The installed `iocsh.bash` has its earlier sha256 again. |
| T4, control, without the site patch | 2026-12-31T03:17Z to 03:22Z (2026-12-30 19:17 to 19:22 PST) | Rocky Linux 8.10 test machine, the tree of T3, Valgrind 3.22.0 | Pass | One run each. `udtInt` removed: `SIM:Udt:Int` is 1 without an alarm, and the write of 0 to it turns `CHK:Bool` to 0. `udtInt` renamed: it is 42 without an alarm, and the write of 0 turns `CHK:IntNew` to 0. So both the read and the write fault are shown by a run. Both IOCs end with status 0, both Valgrind logs report 0 errors, and the installed `iocsh.bash` has its earlier sha256 again. |
| T4 with the site patch, before the commit | 2026-12-31T03:35Z to 03:47Z (2026-12-30 19:35 to 19:47 PST) | Rocky Linux 8.10 test machine, the tree of T3 with `opcua` built from its source with the uncommitted patch, Valgrind 3.22.0 | Pass | 2 runs each of `same`, `drop`, `rename` and `drop-nested`, equal in both. A record of a member that is gone is INVALID in every print, also in the nested structure; a write to it shows WRITE and changes no `CHK` record; a completed write of another member keeps it INVALID. A record of a member that is left has no alarm, and what is written arrives. Every IOC ends with status 0, the 8 Valgrind logs report 0 errors, and the installed `iocsh.bash` has its earlier sha256 again. The expected result then named READ for `DIR:Int` after its write; it shows WRITE, because a record keeps the first of two alarms of equal severity within one processing, and the expected result is corrected. |
| T4 with the site patch | 2026-12-31T05:51Z to 06:02Z (2026-12-30 21:51 to 22:02 PST) | Rocky Linux 8.10 test machine, the tree of T3 built from `edbc606`, Valgrind 3.22.0 | Pass | 2 runs each of `same`, `drop`, `rename` and `drop-nested`, judged by a script that reads value, severity and status of every record in every print: 518 checks, none failed. The same script fails on the log of the control without the patch. A record of a member that is gone is INVALID in every print and shows WRITE after a write to it, no write to it changes a `CHK` record, and the records of the members that are left are read and written without an alarm. Every IOC ends with status 0, the 8 Valgrind logs report 0 errors, and the installed `iocsh.bash` has its earlier sha256 again. |
| T5 | 2026-12-31T06:02Z to 06:19Z (2026-12-30 22:02 to 22:19 PST) | both test machines, the tree of T3 | Pass | `run_all rc=0` and `FAIL lines: 0` on both, with the count of the Expected results table for every script. `records listed: 322`, `none` under the suspicious lines, and `32` in the update command check. The truncated library gives 135, 0, 0 on Debian 13 and 0, 0, 0 on Rocky Linux 8.10. |
| T6 | 2026-12-31T05:14Z (2026-12-30 21:14 PST) | local checkout at `edbc606` | Pass | The search finds only K23 in `docs/CLOSED_DOORS.md` for `1fe8fb6` and the two links to the archive file for `62e4918`, and the book builds without a warning. |
| T7 without the site patch | 2026-12-31T02:15Z (2026-12-30 18:15 PST) | GitHub Actions, `b03a153` | Pass | Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04, Linter Run and Deploy Docs end with success. |
| T7 | 2026-12-31T05:50Z (2026-12-30 21:50 PST) | GitHub Actions, `edbc606` | Pass | Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04, Linter Run and Deploy Docs end with success. |
| T8 | 2026-12-31T07:12Z to 07:43Z (2026-12-30 23:12 to 23:43 PST) | the Mac of the owner, macOS 26.7.3 on arm64, a fresh clone at `9aec81a` with a new install location | Pass | As the session on that Mac reported: the source preparation, the installation and `verify` end with status 0, with 144 Mach-O files and no finding. `make patch` applies 28 patches and says `Already applied` for all 28 at a second run, and the macOS patch of opcua applies with `--fuzz=0` without offset. The loader suite ends with status 0, `PASS=18 FAIL=0 SKIP=3` (`verify_snmp3`, `verify_dev_loader`, `observe_truncated_library`), and `verify_fixture_opcua` passes 31 of 31. In the tree moved to a path with a space, `verify` and `verify_elf_inspection` pass. The changed structure of T4 was not run there. |

##### Closure Evidence

- Landing: `4b896c7` (the pin) and `2aab6be` (the site patch) are on `origin/master` (a fetch at 2026-12-31T05:14Z, 2026-12-30 21:14 PST).
- The checks T3 to T7 ran on `edbc606`, and T8 on `9aec81a`, which differs from it in documents only.
- Not covered: `opcuaMethod`, the `bn` option, the behaviour of `opcua-missing-member` on macOS, and the report to the upstream project (D90).

## Backlog

No item is unassigned: M22, M23 and M27 moved to the Milestone on 2026-11-23 (D39).

### Work

| ID | Work unit | Type | Status | Ready | Deps | Done when / Evidence |
| --- | --- | --- | --- | --- | --- | --- |

### Backlog Details

## History

| Reset Date | Prior State Commit |
| --- | --- |
| 2026-11-11 | 441e2e08467b3af7668a605c1447f5d07d23bce9 |
