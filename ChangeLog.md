
### Unreleased

* Update measComp to `4.4-2` and the uldaq library to the `uldaq-env` tag `1.2.2-4`, which belong together; both changes concern the E-TC. `ETC.substitutions` loads two new records, `UnitColdJunction0` and `UnitColdJunction1`, with the two cold-junction temperatures of the unit. Selecting the factory calibration table now takes effect, where the library left the field table selected and enabled the open thermocouple detection. The module directory is now `measComp-4.4.2`; add the new case of the fork to the reconnection check of `tools/module-check`
* Update measComp to `4.4-1` and the uldaq library to the `uldaq-env` tag `1.2.2-3`, which belong together: a network TC-32 refuses a thermocouple type write that follows another one too closely, and that type was lost without an error; the library now reports the refusal, and the driver sends the write again up to four times, 50 ms apart, before the record shows the error. With the older library the driver cannot see a refused write, so build both. The module directory is now `measComp-4.4.1`; add the two new cases of the fork to the reconnection check of `tools/module-check`, which now also accepts a tag as the pin
* Update PCAS to the upstream release `v4.13.4`, which checks the message sizes, element counts and names that clients send; build every CA gateway again against it. A site patch lets a server built on it obey the libCom switch `asCheckClientIP` when it sets that switch itself: with the switch set, the access rules see the address of the connection and not the host name that the client claims; with the switch at 0 they get the same name as before. `casdef.h` defines `CAS_HAS_CHECK_CLIENT_IP`, by which a server can tell that the library does this. ca-gateway has no option for the switch yet, so the patch alone does not change what ca-gateway checks
* Update linStat to `df0f547` and retire its five carry patches, whose commits it holds; the move also brings the upstream change that reads the hwmon and file descriptor directories without `std::filesystem`, so the library needs no `libstdc++fs` with GCC 8; the site patch for the RTC parse stays, and the module directory is now `linStat-df0f547`
* Apply every downstream patch through `tools/apply_patch.bash`, which skips a patch that the source already carries and stops before any change when it cannot tell, where a second `make patch` failed at the first patch and left a `.rej` file; the patched sources are the same as before
* Update measComp to `2a4d74f`, whose driver marks the poll duration `PollTimeMS` as invalid while a unit is disconnected, where it kept its last value without an alarm; add the new case of the fork to the reconnection check of `tools/module-check`
* Add snmp3 0.2.1, device support for SNMP v1, v2c and v3 that does the network work in a worker program outside the IOC, beside `snmp`, which stays; it is built on Linux only
* Update measComp to `1f3d7ad`, whose driver no longer writes the thermocouple type and the open detection by itself when a unit connects: only the records of `measCompTemperatureInReconnect.template` write them, so an IOC that does not load that template no longer restores the two settings after a power cycle of the unit; a database that loads it sets the new macro `PINI=NO` of `measCompTemperatureIn.template` so that each setting is written once at a start; add the two new cases of the fork to the reconnection check of `tools/module-check`
* Update pvxs to 1.5.4 and retire its two carry patches, whose fixes the release holds; carry three later fixes, without which a name server that does not resolve aborts an IOC, an address list without a valid entry crashes an IOC with a pva link, and a pva link is used after an incomplete initialization
* Update sequencer to 2.2.10, whose program structure changed, so that every program built against an earlier sequencer must be compiled again; the installed modules that use it are rebuilt with it, and the loader suite gains a fixture that runs a sequencer program of the std module in an IOC
* Carry four upstream fixes of EPICS base 7.0.11 as patches (a NULL guard of the database parser at the end of a file, the stack buffers of `dbReportDeviceConfig`, a crash on an unknown field of a record type without device support, and a crash of the tab completion before a database is loaded), and retire the site patch `7.0.11-site02-dbstatic-device-menu`, which the fix of the unknown field replaces; the site patch `7.0.11-site01-dbyacc-eof` stays, because the NULL guard alone leaves a read of a freed buffer on a file that ends inside an open construct
* Update EPICS base to 7.0.11 and retire the 18 carry patches, whose fixes the release holds; keep the four site patches under the names of the new pin and write the macOS dylib runpath patch again on the changed Darwin configuration file
* Update opcua to 0.12.0. A record that is linked to an element of a structure processes only when its element or the status changed; set `update=always` in its link, or in the link of its `opcuaItem` record, where a record must process with every update. After `opcuaDisconnect` a session stays disconnected until `opcuaConnect`, and a session that was connected once always connects again after a loss. The revocation lists of the trusted certificate authorities are used, so a server with a revoked certificate is refused. The output of `opcuaShow` changed. New are the link option `bn`, which names a node by its browse path, and the record type `opcuaMethod`, a technical preview; an application that includes `devOpcua.dbd` directly must also include `opcuaMethodRecord.dbd`. Among the repaired faults are a crash on an invalid OPC UA time stamp, a use of freed memory with structures of custom types at a disconnect or an IOC exit (epics-modules/opcua#230), and a session that did not connect again after the server reported an error for the connection. The site patch `opcua-anon-ns-export` is retired, because the release holds its fix. A new site patch, `opcua-missing-member`, gives a record of a structure member that the server no longer has an INVALID alarm and refuses a write to it, where the module went on using the position that the member had
* Support a native installation on macOS with Apple Silicon: EPICS base, the modules that run there, and the open62541 library install into one tree that can be moved, and `iocsh.bash` starts an IOC from it
* Support Linux on `aarch64`; pass `MODS_DEFAULT_EXCLUDES_RULES=ADVimba` to the make commands there, because the vendor libraries of ADVimba exist for `x86_64` only; the six OS workflows build for `aarch64` once a month and on a manual run (#149)
* Update measComp to `c5f4c30`, which fills the records processed once at the IOC start when the TC32 first connects, shows an alarm on the bank settings until the unit reports them, links the support library to ULDAQ itself, and takes the start values of the thermocouple type and open detection from the database (the shipped template gives type J with the detection disabled); `conf.measComp` no longer adds the ULDAQ link line, and the reconnection check of `tools/module-check` runs the nine new cases of the fork
* Update measComp to `f95e8a3`, which sends the saved thermocouple type again after a sensor write, processes the type and open detection records again when the TC32 connects through the new template `measCompTemperatureInReconnect.template`, and reads the E-TC channels in one request; add the eight new cases of the fork to the reconnection check of `tools/module-check`
* Add `dev_iocsh.bash`, a front end of `iocsh.bash` that starts an IOC with modules and vendor libraries built outside the installed tree; it writes the startup for the outside modules and the installed modules that depend on them, checks their symbols, build files, and build-ids, and refuses an unusable start with status 78; `install.iocsh` installs it (#143)
* Update modbus to R3-5 and retire its carry patch, whose fix the release holds (#141)
* Pin the wrapper repositories `uldaq-env` and `open62541-env` by tag, `1.2.2-2` and `1.3.15-2`, in `configure/RELEASE`, and add `tools/vendor-checkout.bash`, which clones them at that tag; the uldaq library now carries a patch that ends a failed command of a network TC32 or E-TC after a timeout of 3 s (#142, #145)
* Insert `on error break` into a startup file that `iocsh.bash` runs and that has a module directive and no `on error` line, so an IOC stops at the first failed command where it went on before; the start message names the line, and a file that sets `on error` itself is unchanged, so `on error continue` in the file keeps the old behavior
* Compare the build-id of each module library and vendor library with its build record before `iocsh.bash` starts an IOC, and refuse the start when a library differs from the installed build; every refused start now ends with status 78 and a wrong command line with status 64, where both ended with status 1 before, and the option `-l` shows the library search of the IOC process (#144)
* Add reccaster 1.9.7 beside recsync, which stays; an IOC loads only one of the two, because both install the same library, DBD, and database names (#101)
* Carry a site patch for lua, without which an IOC that loads lua ends with a segmentation fault when a database is loaded without macros (#137)
* Add `global.iocsh` to the common iocsh fragments, which loads caPutLog, autosave, reccaster, and the four parts of linStat with one `iocshLoad`, each behind a switch; only reccaster and the process part of linStat are on by default (#79)

### 1.5.0 2026-11-04 Jeong Han Lee <jeonghan.lee@gmail.com>

* Add `iocsh.bash` to run an IOC from installed `softIocPVX` and module directives without compiling an IOC executable; resolve dependency versions from installed metadata and reject stale metadata, version conflicts, dependency cycles, and invalid ELF dependencies before startup (#93)
* Add ADCore `ee039d2`, ADSimDetector `0ef1305`, ADGenICam `ba5b9b8`, and ADVimba R1-5 to the environment, bringing the inventory to EPICS base plus 36 modules; carry the ADCore circular-buffer soft-trigger reset fix (#129)
* Update pvxs to 1.5.3 and retire the twelve fixes incorporated upstream; carry two later fixes to preserve unmarked single-PUT values and increase the TCP listener backlog on non-RTOS targets (#102, #114)
* Update calc to R3-8, sscan to `ce9660c`, lua to `01aa7a1`, std to `27b6967`, busy to `a4a272d`, scaler to `baa8e1c`, motor to `4b22ac9`, caPutLog to R4.2, and pyDevSup to 2.1.0 (#97, #103, #104, #105, #106, #107, #108, #109, #110)
* Keep EPICS base at 7.0.10 with its existing upstream carry set and add site fixes for parser end-of-input crashes, record-type redefinition crashes, and the lsi soft-device UDF flag (#94, #95, #111)
* Add linStat RTC monitoring and its Host OPI, correct malformed RTC input and local-time DST handling, and carry the separate-install and independent NIC-prefix fixes (#118)
* Carry autosave error-message and configMenu loaded-name fixes, the modbus Float64Array uninitialized-offset fix, the sscan permission-check path-buffer fix, and the StreamDevice scalcout string-length fix; correct the StreamDevice DBD recipe indentation (#116, #119, #122, #125)
* Carry pyDevSup fixes for record-cache isolation between unit tests and non-interactive softIocPy startup on EPICS base 7.0.10 (#131)
* Make `LOGDISABLE=1` disable commonIocsh IOC logging through `setIocLogDisable`; document the autosave `system.dbd` requirement, the iocStatsAdmin IOC-name limit, and its record-name conflict with linStat (#90)
* Keep query-only make targets free of file writes, refresh module paths when local overrides change, preserve per-module Ubuntu 26 C17 flags, and restore std cleanup and partial patch reversal (#80, #83, #85, #88)
* Preserve caller shell state and unrelated path entries when setting or resetting an EPICS environment; install the reset script beside setup and validate tool inputs before execution (#86, #87)
* Align CI with Debian 12/13, Rocky Linux 8.10/10, and Ubuntu 24.04/26.04, and run installed dependency checks across all six OS workflows; update checkout and Bash lint actions (#78, #84)
* Provide module-cycle runners for EPICS-env and site checkouts, retain verification artifacts in timestamped trash, and cover the combined installation with patch round trips, the 17-script loader suite, and commonIocsh installed-path and isolated-path checks; document site installation into the shared tree with siteApps 0.1.0 and unidrv `e5a8561` (#91, #132)

### 1.4.0 2026-09-24 Jeong Han Lee <jeonghan.lee@gmail.com>

* Add the commonIocsh fragment set for the common site services (caPutLog, linStat, reccaster, autosave, iocLog, and iocStatsAdmin, which does not load together with linStat) with optional serial configuration, verified loading together in one IOC; the fragments install under modules/commonIocsh/iocsh and are reached through IOCSH_TOP, and a caPutLog example IOC shows the pattern (#72)
* Re-add pyDevSup at 4527ed0 with optional-dependency support in check.module-deps (#71)
* Adopt upstream MCoreUtils a86e5ed, whose CFLAGS fix keeps .debug_info out of the gz build flavor (#68)
* Carry the measComp TC-32 channel-count fix as a p0 patch: a TC-32 or E-TC32 without the EXP-32 expansion reports 32 thermocouple inputs instead of 64, until upstream measComp includes epics-modules/measComp#39 (#77)
* Restore StreamDevice in patch.revert so the patch round trip returns every source to its pin (#74)
* Remove Docker support (#73)
* Rewrite the documentation set against the shipped 1.3.0 environment (#56) and document the reproducible mdBook site build (#59)
* Reduce the upstream fix verification procedure to five steps and add tools/verify_fix_build.bash and tools/pv_snapshot.bash for its build and before/after checks
* EPICS base stays at 7.0.10; the other module pins are unchanged from 1.3.0

### 1.3.0 2026-09-09 Jeong Han Lee <jeonghan.lee@gmail.com>

* Carry eighteen post-R7.0.10 EPICS base fixes as p0 patches until the next upstream release: the fifteen-fix security and correctness wave (#52), the dbChannel_put DBR_TIME_STRING and dbPutNotify type-check refresh (#60), and the RSRV scalar-string PUT fix for the regression the carried message validation introduced (epics-base/epics-base#949); record every carry in patch/README.md with its decision basis
* Carry twelve post-1.5.2 pvxs fixes as p0 patches, managed together with the base carry (#53)
* Adopt asyn R4-46 with the vxi11 driver off (DRV_VXI11=NO, TIRPC=NO) and drop the vxi11 registrar from the StreamDevice example so it links (#61)
* Bump the module set for 1.3.0: calc (4217e83, including the sCalcout Pxx string-field fix), sscan, std, pscdrv and the five floor modules; motor stays pinned until the coordinated motor+pmac move (#21)
* Support Ubuntu 26.04 on GCC 15: a per-module C17 bridge for the sequencer, iocStats and nine others (#29), the opcua unnamed-namespace export fix (#30), and a module-library audit for the same mangling (#31)
* Add upstream feed-core to the module set and retire the site-layer feed copy (#37); publish qpc and rgamv2 as public repositories and adopt them into the layer-1 set with a data-only QPC patch (#64, #67)
* Release the companion layers at 1.3.0: EPICS-env-support with ADCore ee039d2 and NDPluginPvxs (#66) and alsu-site-modules with siteApps 0.1.0 and unidrv 0.5.1, feed/qpc/rgamv2 leaving that layer (#65)
* Install the CI vendors (uldaq, open62541) into the tree so check.deps gates strict in every workflow, and ship cfg/CONFIG_MEASCOMP so a measComp consumer inherits ULDAQ_DIR (#51); forward-port the 1.2.2 DT_RUNPATH flag and gate hardening (#47); harden check_deps.bash for empty bin dirs, dual RPATH/RUNPATH and flag forwarding (#49)
* Harden the make system against environment pickup and injection in the module path, name and SNCSEQ harvests (#38, #40, #41), insulate nested make reads from the caller (#35, #39), stop uninstall.modules and distclean.modules from deleting outside the install root (#42, #43), regenerate a stale MODULESGEN.mk after a branch switch (#48), and fix check.module-deps under GNU Make 4.2.1 (#28)
* Reverse patch.revert so stacked patches unapply in reverse order (#32); make the update-release survey distinguish a complete survey from a failed remote lookup and bind every module to its own URL (#62)
* Fix the CI workflows: ubuntu22/ubuntu24 now run make patch and make symlinks (#26, #33), actions/checkout moves to v5 (#34)
* Stop resetEpicsEnv.bash from terminating the sourcing shell when EPICS_MODULES is absent (#27)
* Modernize the documentation and publish it as an mdBook site (#54); correct two procedures that led to a silently wrong result (#57), the prep-vendors help and open62541 spelling (#58), the audit document's print query name (#36), and mark the 1.2.0/1.2.1 release records as superseded (#55)
* Ship Debian 12 in both distributions: the internal set is now Debian 12, Debian 13 and Rocky Linux 8.10, and the public gz set adds Debian 12 beside Debian 13, Rocky Linux 8.10 and 10, Ubuntu 24.04 and 26.04
* EPICS base stays at 7.0.10; DT_RUNPATH linking and the strict check_deps gate carry over from 1.2.2

### 1.2.2 2026-07-23 Jeong Han Lee <jeonghan.lee@gmail.com>

* Emit DT_RUNPATH instead of DT_RPATH on base and module shared libraries via SHRLIB_LDFLAGS/LOADABLE_SHRLIB_LDFLAGS -Wl,--enable-new-dtags, so the tree relocates on the RHEL/Rocky linker default (#44)
* Confirm the uldaq and open62541 vendor libraries emit DT_RUNPATH on the rebuild (#46)
* Make tools/check_deps.bash a strict gate by default: it now exits 2 on any RPATH or non-system absolute runpath, where it previously always exited 0; --report-only restores the non-failing behavior (#45)
* Wire check_deps.bash into CI as make audit.deps, a report-only post-install audit in the platform workflows (#50)
* EPICS base stays at 7.0.10 and the module set is unchanged from 1.2.1

### 1.2.1 2026-07-10 Jeong Han Lee <jeonghan.lee@gmail.com>

* Set PYTHON=python3 in the base CONFIG_SITE.local so EPICS base 7.0.10 builds on python3-only hosts (#18)
* Remove the bundled-libevent path from setEpicsEnv.bash and resetEpicsEnv.bash (#24)
* Fix the OS_NAME fallback bug and the configure/ Makefile typos that corrupted the install path (#20)
* Compare tag-pinned modules against the newest upstream tag in update-release.bash check (#22)
* Add tools/check_env.bash and make check.env / audit.env as the installed-environment guard
* Add make check.module-deps as a strict module dependency audit gate in make github.check
* EPICS base stays at 7.0.10 and the module set is unchanged from 1.2.0

### 1.2.0 2026-02-28 Jeong Han Lee <jeonghan.lee@gmail.com>

* Set EPICS base to 7.0.10 and refresh the module set to the then-current upstream versions
* Add a simple module dependency check and tools/prep-vendors.bash to automate the uldaq and open62541 vendor library setup
* Harden update-release.bash: a default option, better error handling, and user input for a specific tag or commit
* Add CI badges for Rocky 8 and Ubuntu 24.04 and update the install-app scripts

### 1.1.2 2025-09-10 Jeong Han Lee <jeonghan.lee@gmail.com>

* Add opcua with its open62541 vendor setup and the OPEN62541_PATH vendor path defaulting to /usr/local, and add linStat
* Create the tools/ directory, moving caget_pvs there and adding tools/README, and extend check_deps.bash with absolute-path detection, an RPATH counter, and bin/so size totals
* Upgrade pvxs to 1.4.0 and add a Rocky 10 build

### 1.1.1 2025-08-21 Jeong Han Lee <jeonghan.lee@gmail.com>

* Make the installed tree relocatable: carry RUNPATH and $ORIGIN handling for base and modules and drop RPATH from module executables
* Add make build.gz to compress ELF debug information and reduce binary size
* Use the system libevent instead of the pvxs bundle, since pscdrv requires it as well
* Add pscdrv, update snmp to 1.1.0.4ja, and prepare the Debian 13 build

### 1.1.0 2024-05-16 Jeong Han Lee <jeonghan.lee@gmail.com>

* Update Sequencer 2.2.9 with the community github repo
* Add pvxs 1.3.1 since we would like to use QSRV2 as our own default
* Use the libevent local version within pvxs 1.3.1
* Introduce the ALS-U EPICS ENV version in the installation folder
