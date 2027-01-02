# Run the fragment verification suite

Check the common iocsh fragments of an installed tree against running
Experimental Physics and Industrial Control System (EPICS) input/output
controllers (IOCs). The suite has two parts in `examples/commonIocsh`:
`verify_caputlog.pl` checks `caPutLog.iocsh` through an IOC that the installed
`iocsh.bash` starts, and the scripts in `tests/` check every fragment through an external test IOC
named tc32sim.
[Common iocsh fragments](../../src/concepts/common-iocsh-fragments.md) explains
what each fragment does.

## Prerequisites

- An installed tree built with `make install`; see
  [Build and install the environment](../../src/procedures/build-and-install.md).
- An EPICS-env clone, which holds the verifiers and the IOC startup file in
  `examples/commonIocsh`. No IOC has to be built.
- Perl on `PATH`.
- `ioc-runner` and `procServ` on `PATH`, and a user systemd session. Install
  `ioc-runner` by the guides of
  <https://github.com/jeonghanlee/epics-ioc-runner>, which also name the
  `procServ` version it needs. The
  verifiers start and stop each IOC with `ioc-runner --local`. Set
  `IOC_RUNNER` to the `ioc-runner` path when it is not on `PATH`. Each IOC
  is installed under a name that starts with `caputlog-` and is removed at the
  end of its case; `ioc-runner` keeps its configuration under
  `~/.config/procServ.d`. The verifiers were tested with `ioc-runner` 1.4.1
  and 1.4.2.
- Transmission Control Protocol (TCP) port 7004 free on the local host.
  `verify_caputlog.pl` fails a case that finds another process on that port.
- For the optional `tests/` scripts in step 3: a checkout of
  <https://github.com/jeonghanlee/tc32sim>, `socat`, `ss`, and free TCP ports
  7011 and 7013.

In this procedure `<example_dir>` is the `examples/commonIocsh` directory of the
EPICS-env clone, and `<installed_tree>` is the path that
`make print-INSTALL_LOCATION_EPICS` prints in the EPICS-env clone that built
the tree.

1. Change to the installed tree, so that the script arguments stay short:

   ```bash
   cd <installed_tree>
   ```

2. Run the caPutLog checks against the installed fragment:

   ```bash
   CAPUTLOG_OUT="<evidence_dir>"
   mkdir -p "$(dirname "$CAPUTLOG_OUT")"
   verifier="<example_dir>/verify_caputlog.pl"
   args=(--base base --iocsh-top modules/commonIocsh --output "$CAPUTLOG_OUT")
   status=0
   perl "$verifier" "${args[@]}" > "$CAPUTLOG_OUT.log" 2>&1 || status=$?
   printf '%s\n' "$status" > "$CAPUTLOG_OUT.exit"
   cat "$CAPUTLOG_OUT.log"
   ```

   - `--base` names the EPICS base directory that provides `caput`,
     `iocLogServer`, and `iocsh.bash`. Its parent directory holds
     `setEpicsEnv.bash`, which the script sources for the IOC.
   - `--iocsh-top` names the `commonIocsh` directory that holds the `iocsh`
     directory of the fragments, and the script reads
     `iocsh/caPutLog.iocsh` below it. The default is `commonIocsh` of the
     clone that holds the script.
   - `<evidence_dir>` is the absolute path of a directory that does not
     exist; the script creates it and refuses an existing one.

   Require recorded exit 0 and inspect all six case results. The `.log` and
   `.exit` files sit beside the evidence directory. For distribution
   aggregation, use `<log_dir>/caputlog` as `<evidence_dir>`.

   Two more options have defaults: `--arch` sets the architecture directory
   of the base binaries, `linux-x86_64`, and `--timeout` sets the
   seconds to wait for each expected event, `30`. `--case <name>`, which can
   be repeated, runs only the named cases. `--ca-port <port>` sets the
   Channel Access port of the first start of each IOC; the default is a free
   port.

   If another process takes that port before the IOC binds it, the IOC prints
   `CAS: No TCP server started` and cannot start. The script then starts the
   IOC again on a new free port, up to three starts in all, and keeps the log
   of each failed start as `ioc.log.attempt<N>` in the case directory.

   The script prints one line per case and the evidence directory:

   ```
   [ PASS ] defaults: observed expected behavior
   [ PASS ] all_puts: observed expected behavior
   [ PASS ] unfiltered: observed expected behavior
   [ PASS ] disabled: observed expected behavior
   [ PASS ] invalid_option: observed expected behavior
   [ PASS ] missing_host: observed expected behavior
   Evidence: <evidence_dir>
   ```

   For each case, the script starts `iocLogServer` from EPICS base and an IOC
   through `iocsh.bash` with `iocBoot/caPutLog-shell.cmd`, which loads
   `iocsh/caPutLog.iocsh` below `--iocsh-top`. It
   then writes the test record with `caput` from EPICS base and reads what the
   log server received. It removes every inherited `EPICS_CA_*`,
   `EPICS_CAS_*`, and `EPICS_IOC_LOG_*` variable and gives each case its own
   Channel Access (CA) port on `127.0.0.1`. The cases are:

   | Case | Macros passed to `caPutLog.iocsh` | Expected behavior |
   | --- | --- | --- |
   | `defaults` | `LOG_INET=127.0.0.1` | Port 7004, option 0: puts of 17, 17, and 29 give `new=17 old=0` and `new=29 old=17`, and the repeated 17 adds no line |
   | `all_puts` | `LOG_INET`, a free `LOG_INET_PORT`, `OPTION=1` | The repeated 17 adds a line |
   | `unfiltered` | `LOG_INET`, a free `LOG_INET_PORT`, `OPTION=2` | The repeated 17 adds a line |
   | `disabled` | `LOG_INET`, a free `LOG_INET_PORT`, `OPTION=-1` | The IOC prints `caPutLogInit config: Disabled`, and the log server receives no line |
   | `invalid_option` | `LOG_INET`, a free `LOG_INET_PORT`, `OPTION=9` | The IOC prints `caPutLogInit config: Unknown (must be -1, 0, 1, or 2)`, and the log server receives no line |
   | `missing_host` | none | The IOC prints `macLib: macro LOG_INET is undefined`, and the log server receives no line |

   In the cases that log, the script also checks that `caPutLogInit` runs
   after `iocRun: All initialization complete`. A case that waits for a result
   fails after 30 seconds; a case that expects no line watches for 12
   seconds.

   The evidence directory holds `summary.json` and one directory per case.
   `summary.json` names the base, the `iocsh.bash` path, the fragment path, the
   Secure Hash Algorithm 256-bit (SHA-256) digest of the fragment, and each
   case result. Each case directory holds `inputs.json`, the IOC configuration
   `caputlog-<id>-<case>.conf`, `ioc.log`,
   `server.log`, `received.log`, and `clients.log`. The script exits with 0
   when every case passes and 1 when a case fails.

3. Optional: to check every fragment through the tc32sim test IOC, run
   `run_all.sh` from the top of the EPICS-env clone:

   ```bash
   export DIST_TOP=<installed_tree> TC32SIM=<tc32sim_dir>
   export COMMONIOCSH=<installed_tree>/modules/commonIocsh
   bash examples/commonIocsh/tests/run_all.sh
   ```

   - `DIST_TOP` names the installed tree that provides `base`, the modules,
     `iocLogServer`, and `caput`.
   - `<tc32sim_dir>` is the tc32sim checkout.
   - `COMMONIOCSH` names the `commonIocsh` directory that holds the `iocsh`
     directory of the fragments. The scripts set `IOCSH_TOP` to it and load
     `$(IOCSH_TOP)/iocsh/<fragment>.iocsh`. `verify_integrated.sh` also loads
     `global.iocsh`, so the tree must be installed from a commit that holds
     that file; the script stops with a message when `global.iocsh` is missing.

   `DIST_TOP` and `TC32SIM` have no default, and a script stops with a
   message that names the missing variable. `COMMONIOCSH` defaults to the
   `commonIocsh` directory of the clone that holds the script. The scripts
   read them, and these optional variables,
   through `tests/common.sh`, except where the table says that a script reads
   the variable itself:

   | Variable | Default | Meaning |
   | --- | --- | --- |
   | `ARCH` | `linux-x86_64` | Architecture directory of the binaries |
   | `SKIP_REBUILD` | `0` | `1` leaves `configure/RELEASE.local` of tc32sim unchanged and uses its built binary |
   | `RECCASTER_MODULE` | `recsync` | The module under `$(MODULES)` that `verify_reccaster.sh` and `verify_integrated.sh` link as `RECCASTER`; the two scripts read it themselves |
   | `IOC_RUNNER` | `ioc-runner` on `PATH` | The `ioc-runner` executable that `verify_caputlog.sh` uses to start and stop its IOC |
   | `CAPUTLOG_CA_PORT` | a free port | The Channel Access port of the first start of the IOC of `verify_caputlog.sh`; the script starts again on a new free port, up to three starts, when the IOC cannot bind it |
   | `KEEP_WORKSPACE` | `0` | `1` keeps the temporary directory of `verify_caputlog.sh` and `verify_integrated.sh` at its original path instead of moving it to trash |
   | `COMMONIOCSH_TEST_TRASH` | `<repo>/work/trash` | Retains temporary files and workspaces in unique UTC-stamped directories for manual cleanup |

   The scripts use the tc32sim checkout as follows:

   - They run `<tc32sim_dir>/bin/<ARCH>/tc32sim` from
     `<tc32sim_dir>/iocBoot/ioctestlab-tc32sim`, whose `envPaths` sets `IOC`
     to `ioctestlab-tc32sim`.
   - Unless `SKIP_REBUILD=1`, each script except `verify_caputlog.sh`
     overwrites `<tc32sim_dir>/configure/RELEASE.local` with `EPICS_BASE` and
     the module macros it needs, then runs `make clean` and `make` in the
     checkout.
   - The tc32sim IOC must include `system.dbd` and asyn serial support, and
     `verify_autosave.sh` and `verify_integrated.sh` load its
     `iocsh/tc32sim.iocsh` device setup.
   - `verify_caputlog.sh` starts an IOC with the installed `iocsh.bash`
     instead of tc32sim.

   `run_all.sh` runs eight scripts in turn. Each script prints its `PASS:`
   and `FAIL:` lines and a `PASS=<n> FAIL=<m>` line, and `run_all.sh` prints
   a `RESULT` line after each script and an `OVERALL` line at the end:

   ```
   ==== verify_linstat.sh ====
   linStat: enabling module and rebuilding
   PASS: linStat host records present (ioctestlab-tc32sim:SYS_*)
   PASS: linStat host-net records present (ioctestlab-tc32sim:NET:HOST*)
   PASS: linStat proc records present (ioctestlab-tc32sim:IOC_*)
   PASS: linStat nic records present (ioctestlab-tc32sim:NET:lo*)
   PASS: linStat fs records present (ioctestlab-tc32sim:ROOT:*)
   --------------------
   PASS=5 FAIL=0
   RESULT verify_linstat.sh: PASS

   ==== verify_reccaster.sh ====
   reccaster: enabling module and rebuilding
   PASS: reccaster record present (ioctestlab-tc32sim:State-Sts)
   PASS: reccaster record present (ioctestlab-tc32sim:Msg-I)
   --------------------
   PASS=2 FAIL=0
   RESULT verify_reccaster.sh: PASS

   ==== verify_iocstatsadmin.sh ====
   iocStatsAdmin: enabling devIocStats and rebuilding
   PASS: iocStatsAdmin record present (ioctestlab-tc32sim:ACCESS)
   PASS: iocStatsAdmin record present (ioctestlab-tc32sim:HEARTBEAT)
   PASS: iocStatsAdmin record present (ioctestlab-tc32sim:STARTTOD)
   PASS: iocStatsAdmin record present (ioctestlab-tc32sim:UPTIME)
   --------------------
   PASS=4 FAIL=0
   RESULT verify_iocstatsadmin.sh: PASS

   ==== verify_autosave.sh ====
   autosave: enabling module and rebuilding
   PASS: autosave pass1 retained across restart (all lines identical)
   PASS: autosave settings retained across restart (all lines identical)
   --------------------
   PASS=2 FAIL=0
   RESULT verify_autosave.sh: PASS

   ==== verify_ioclog.sh ====
   iocLog: rebuilding (Base feature, no module macro)
   PASS: iocLog boot errlog received at server (proc=ioctestlab-tc32sim)
   --------------------
   PASS=1 FAIL=0
   RESULT verify_ioclog.sh: PASS

   ==== verify_serial.sh ====
   serial: rebuilding and starting virtual PTYs
   PASS: serial params applied via config (baud 19200 on S1)
   PASS: serial S1 issued the bits 7, stop 2, and parity odd option commands
   PASS: serial S1 pty holds two stop bits and odd parity (cstopb, parodd)
   PASS: serial skipped when SERIAL_ENABLE unset
   PASS: serial unreadable config reports error
   PASS: serial multiple ports get independent settings (S1 19200, S2 115200)
   PASS: serial ptys keep separate stop bits and parity (S1 cstopb parodd, S2 -cstopb -parodd)
   --------------------
   PASS=7 FAIL=0
   RESULT verify_serial.sh: PASS

   ==== verify_caputlog.sh ====
   caPutLog: orchestrating IOC shell on isolated CA port
   PASS: caPutLog logged value change 0 -> 17 (new=17 old=0)
   PASS: caPutLog logged value change 17 -> 29 (new=29 old=17)
   PASS: caPutLog OPTION 0 suppressed the unchanged put (only the 29 change logged)
   --------------------
   PASS=3 FAIL=0
   RESULT verify_caputlog.sh: PASS

   ==== verify_integrated.sh ====
   integrated: enabling all service modules and rebuilding
   Case A: aggregate boot of all services
   PASS: aggregate linStat host records present (:SYS_*)
   PASS: aggregate linStat proc records present (:IOC_*)
   PASS: aggregate linStat nic records present (:NET:lo*)
   PASS: aggregate linStat fs records present (:ROOT:*)
   PASS: aggregate reccaster records present (:State-Sts*)
   PASS: aggregate iocInit completed with all services loaded
   PASS: aggregate record names fully resolved (no macro cross-talk)
   PASS: aggregate loaded with no duplicate record collisions across services
   PASS: iocLog boot errlog reached server alongside other services
   PASS: caPutLog initialized in aggregate (coexists with autosave afterIocRunning)
   PASS: autosave afterIocRunning fired in aggregate (values_pass1.sav written)
   Case B: restart with autosave restore
   PASS: restart restored autosave values_pass1 set and reloaded all services
   Case C: minimal boot with optional services omitted
   PASS: minimal boot completed with only the default services of the global file
   Case D: switches of the global file
   PASS: boot defaults: services on exactly as expected, no repeated record names
   PASS: boot only-process: services on exactly as expected, no repeated record names
   PASS: boot all-on-except-CAPUTLOG: services on exactly as expected, no repeated record names
   PASS: boot all-on-except-AUTOSAVE: services on exactly as expected, no repeated record names
   PASS: boot all-on-except-RECCASTER: services on exactly as expected, no repeated record names
   PASS: boot all-on-except-LINSTATHOST: services on exactly as expected, no repeated record names
   PASS: boot all-on-except-LINSTATPROC: services on exactly as expected, no repeated record names
   PASS: boot all-on-except-LINSTATNIC: services on exactly as expected, no repeated record names
   PASS: boot all-on-except-LINSTATFS: services on exactly as expected, no repeated record names
   --------------------
   PASS=22 FAIL=0
   RESULT verify_integrated.sh: PASS

   --------------------
   OVERALL: PASS
   ```

   `verify_integrated.sh` loads iocLog and serial itself and caPutLog,
   autosave, reccaster, and linStat through `global.iocsh` in one IOC on
   port 7013, and leaves out iocStatsAdmin. Case D boots the IOC with the
   defaults of the global file, with only the process part of linStat, and
   once for each of the seven services with that service's switch off and
   the others on, and requires that exactly the expected services appear
   and that no record name repeats. `run_all.sh` exits with 0 only when every script passes.

## Verification

- Count the passing cases in the summary file of step 2:

  ```bash
  grep -c '"result": "Pass"' <evidence_dir>/summary.json
  ```

  All six cases pass:

  ```
  6
  ```
