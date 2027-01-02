# commonIocsh Fragment Verification Procedure

## Scope

This document records the reproducible verification procedure and expected
results for each `commonIocsh` service fragment, using `tc32sim` as the test
IOC on an installed EPICS-env distribution. The runnable form of every check
lives in `examples/commonIocsh/tests/` (see its README).

**Out of scope:** the serial application-level octet clean echo and a
parity-mismatch case, which the owner decided not to pursue (physical baud
correctness is covered at the end of the serial section below);
the site-owned `ioc_stats.db` iocStats fragment;
log-server end-to-end reception where a dedicated external service is
required; and the community module implementations themselves.

## Prerequisites

- An EPICS-env distribution tree for the target OS, providing `base` and the
  service modules under `.../<os>/<base-ver>/modules`.
- The `tc32sim` test IOC, with `configure/RELEASE.local` pointing `EPICS_BASE`
  at the distribution and enabling the per-service module macros.
- The `commonIocsh` fragments, reached through `IOCSH_TOP`, which names the
  directory that holds `iocsh`: the EPICS-env working tree `commonIocsh`
  directory, or the installed `modules/commonIocsh`. Fragments load as
  `$(IOCSH_TOP)/iocsh/<fragment>.iocsh`.
- Host tools: `socat`, `ss`, `timeout`, `perl`, and the EPICS Base
  `iocLogServer`; free TCP ports 7011 and 7013.
- For `verify_caputlog.sh`: `ioc-runner` and `procServ` on `PATH`, and a user
  systemd session. Set `IOC_RUNNER` to the `ioc-runner` path when it is not on
  `PATH`. Install `ioc-runner` by the guides of
  <https://github.com/jeonghanlee/epics-ioc-runner>, which also name the
  `procServ` version it needs.

## Common Setup

Every `verify_*.sh` script sources `examples/commonIocsh/tests/common.sh`, whose only
default is `COMMONIOCSH`, the commonIocsh directory of the repository that holds the
script; `DIST_TOP` and `TC32SIM` have none. Export all three before any **Run:**
command below:

```bash
export DIST_TOP=<dist> TC32SIM=<tc32sim> COMMONIOCSH=<dist>/modules/commonIocsh
```

Every `verify_*.sh` script except `verify_caputlog.sh` writes
`configure/RELEASE.local` of `tc32sim` with the modules its fragment needs and
rebuilds it, unless `SKIP_REBUILD=1`; an edit made by hand is
lost at the next script. For a manual run, enable the modules a given fragment
needs in `configure/RELEASE.local` (kept out of version control), then rebuild:

```bash
# configure/RELEASE.local (example)
EPICS_BASE = <dist>/base
LINSTAT     = $(MODULES)/linStat
RECCASTER   = $(MODULES)/recsync
AUTOSAVE    = $(MODULES)/autosave
devIocStats = $(MODULES)/iocStats
```

A RELEASE change requires a clean rebuild so the generated `dbd` picks up the
new module:

```bash
make -C /path/to/tc32sim clean
make -C /path/to/tc32sim
```

Each test startup sets `IOCSH_TOP` to the commonIocsh location and `IOC` to the
record-name prefix, loads the fragment with `iocshLoad`, then runs `iocInit`.
Fragments load before `iocInit`. The caPutLog check starts an IOC with the installed `iocsh.bash`,
whose `iocBoot/caPutLog-shell.cmd` takes the same `IOCSH_TOP` and loads
`$(IOCSH_TOP)/iocsh/caPutLog.iocsh`.

## Per-Service Verification

### linStat (Host, Proc, NIC, FS)

**Run:** `bash examples/commonIocsh/tests/verify_linstat.sh`

Load the aggregate `linStat.iocsh` (host and process by default; NIC and FS via
their toggles) or the individual fragments, then list the records:

```bash
# in the IOC startup, before iocInit:
# iocshLoad("$(IOCSH_TOP)/iocsh/linStat.iocsh","IOC=$(IOC),NICENABLE=,NIC=lo,FSENABLE=,FSID=ROOT,DIR=/")
# after iocInit:
# dbl > records.out
```

Expected: `$(IOC):SYS_*` and `$(IOC):NET:HOST:*` (host), `$(IOC):IOC_*` (proc),
`$(IOC):NET:<nic>:*` (per enabled NIC), and `$(IOC):<FSID>:*` (per enabled
filesystem). The FS records confirm the IOC-based prefix wraps the module `P`
macro (`P=$(IOC):$(FSID)`).

### reccaster

**Run:** `bash examples/commonIocsh/tests/verify_reccaster.sh`

Load `reccaster.iocsh` and confirm the status records are created:

```bash
# iocshLoad("$(IOCSH_TOP)/iocsh/reccaster.iocsh","IOC=$(IOC)")
# after iocInit, at the IOC shell: dbgrep "*:State-Sts" and dbgrep "*:Msg-I"
```

Expected: `$(IOC):State-Sts` and `$(IOC):Msg-I`. The fragment sets
`reccastTimeout`/`reccastMaxHoldoff` to its defaults (20.0 / 10.0); the script
checks only the two records. Delivery to a recceiver is checked by the next
section.

### reccaster delivery

**Run:** `bash examples/commonIocsh/tests/verify_reccaster_delivery.sh`

The script uses the published image `docker.io/jeonghanlee/debian13-epics-recceiver-test`,
pulled by its digest with `podman` when the machine does not store it (`CONTAINER_TOOL` names
the tool; only `podman` is tested and `docker` is not supported), starts it with no network and the announce address list
`127.0.0.1:5049` (`RECC_ADDRLIST`), mounts the checked `commonIocsh` directory read-only,
and starts the recsync `demo` IOC with `reccaster.iocsh` and `somerecords.db` under
`ioc-runner --container`. It needs neither `DIST_TOP` nor `TC32SIM` and is not part of
`run_all.sh`. Only the first run needs access to Docker Hub (about 295 MB to download, 917 MB on
disk); a run with the stored image needs no network and takes about 35 s.

Expected, 19 checks: the digest, the label `epics.recsync-ref`, the manifest commit and the
`recceiver` version of the image; the build record of the manifest (the base image digest equal to
its label, the `python3-venv`, `python3.13-venv` and venv Python versions, and the hash of
`pip-freeze.txt` equal to the file); process 1 of the container is `s6-svscan`; the IOC
starts; `State-Sts` reads `Done` and `Msg-I` reads `Synchronized` within `RECC_WAIT`
seconds (default 40); the recceiver log shows the announcer and one transaction from the
IOC; the log lists `RECCHK:State-Sts`, `RECCHK:Msg-I`, `RECCHK:li` and `RECCHK:lo`; and the
names of `dbl` on the IOC console equal the record and alias names of that log.

### caPutLog

**Run:** `bash examples/commonIocsh/tests/verify_caputlog.sh` with `DIST_TOP` set to an
installed tree and `TC32SIM` set to any path (`common.sh` requires the variable; this
script does not use it); no IOC is built.

Load `caPutLog.iocsh` with `LOG_INET` (and optional `LOG_INET_PORT`, `OPTION`).
The fragment registers `caPutLogInit` through `afterIocRunning`. Verification
drives CA puts to a test PV through an IOC that `iocsh.bash` starts and confirms the log server
records the value changes.

The script starts an iocLogServer and an IOC through the installed `iocsh.bash` on an isolated CA
port (started and stopped by `ioc-runner --local` through `tests/iocsh-launch.sh`), then issues
`caput` 17, 17 again, and 29 on `$(TEST_PREFIX)Value` (a TRAPWRITE record under
`test.acf`).

Expected: `new=17 old=0` and `new=29 old=17` in the server file; the repeated 17
adds no line (OPTION 0). caPutLog squashes bursts and flushes after roughly 10 s,
and iocLogServer writes its file on `SIGHUP`, so the script waits in real time
and flushes before checking. `verify_caputlog.pl` remains the wider
verifier for the other OPTION cases.

### autosave

**Run:** `bash examples/commonIocsh/tests/verify_autosave.sh`

Enable `AUTOSAVE`, load `autosave.iocsh` with `IOC` and a writable `AS_TOP`.
The IOC must include `system.dbd` from EPICS base, because the fragment creates
its directories with the iocsh `system` command; `tc32sim` includes it.
Verify restart retention by save, restart, restore, and a full sav comparison:

1. Start the IOC, change several target fields with `dbpf`, then `manual_save`
   the group (`values_pass1.req` for pass1 values, `settings.req` for the
   settings fields). This writes `AS_TOP/$(IOC)/save/<group>.sav`.
2. Start a fresh IOC whose save directory holds the baseline `.sav`; pass0/pass1
   restore reloads it. Re-save the restored state with `manual_save`.
3. Compare the value lines of the baseline and the re-saved file:

```bash
# baseline: AS_TOP/$(IOC)/save/<group>.sav written in step 1
# resaved:  the same <group>.sav re-written by the fresh IOC in step 2,
#           under a separate AS_TOP so the baseline stays intact
grep -vE '^#|^!|^<' "$BASELINE" | sort > b.txt
grep -vE '^#|^!|^<' "$RESAVED"  | sort > r.txt
diff b.txt r.txt
```

Expected: identical value lines. Verified groups: `values_pass1` (record `VAL`)
and `settings` (`PREC LOPR HOPR SCAN HIGH HIHI LOW LOLO HSV HHSV LSV LLSV`). The
restore log reports `<group>.sav: N of N PV's connected`.

### iocLog

**Run:** `bash examples/commonIocsh/tests/verify_ioclog.sh`

Load `iocLog.iocsh` with `LOG_INET` (and optional `LOG_INET_PORT`). The
fragment calls `iocLogInit()` directly (before `iocInit`), not through
`afterIocRunning`, so the errlog listener is registered before boot messages.

```bash
# start a receiver first (the runnable script uses the fixed port 7011):
EPICS_IOC_LOG_FILE_NAME=/path/ioclog.txt EPICS_IOC_LOG_PORT=7004 iocLogServer &
# run the IOC with LOG_INET=127.0.0.1, LOG_INET_PORT=7004
```

Expected: the IOC connects (`log client: connected to log server ...`) and the
boot errlog (`Starting iocInit`, `iocRun: All initialization complete`) appears
in the server file with the `proc=$(IOC)` prefix.

### iocStatsAdmin

**Run:** `bash examples/commonIocsh/tests/verify_iocstatsadmin.sh`

Enable `devIocStats`, load `iocStatsAdmin.iocsh` with `IOC`, and list records:

```bash
# iocshLoad("$(IOCSH_TOP)/iocsh/iocStatsAdmin.iocsh","IOC=$(IOC)")
# after iocInit, at the IOC shell: dbgrep "*:ACCESS", dbgrep "*:HEARTBEAT", dbgrep "*:UPTIME"
```

Expected: `iocAdminSoft.db` records under `$(IOC):` (`ACCESS`, `HEARTBEAT`,
`STARTTOD`, `TOD`, `UPTIME`, `SUSP_TASK_CNT`, ...). `IOC` can hold at most 21
characters here: the longest record name adds 39 characters, and a longer
`IOC` makes `dbLoadRecords` report `Failed to load` for `iocAdminSoft.db`.
The test IOC name `ioctestlab-tc32sim` has 18.

### serial (serial.iocsh + setSerialParams.iocsh)

**Run:** `bash examples/commonIocsh/tests/verify_serial.sh`

Create a virtual serial port with `socat`, attach an asyn serial port to it,
and load the serial entry fragment. The IOC-owned config file calls
`setSerialParams.iocsh` once per port:

```bash
socat pty,raw,echo=0,link=/tmp/ttyA pty,raw,echo=0,link=/tmp/ttyB &
# in the IOC startup:
# drvAsynSerialPortConfigure("S1","/tmp/ttyA",0,0,0)
# iocshLoad("$(IOCSH_TOP)/iocsh/serial.iocsh","SERIAL_ENABLE=,SERIAL_CONFIG=/path/serial-config.iocsh")
# serial-config.iocsh:
#   iocshLoad("$(IOCSH_TOP)/iocsh/setSerialParams.iocsh","PORT=S1,BAUD=19200,BITS=7,STOP=2,PARITY=odd")
```

Expected software-path results:

- Applied: `asynSetOption` runs for `baud`, `bits`, `stop`, `parity` with no
  error. The script checks the echoed command of each option and reads the
  stop bits and the odd-parity flag back from the pty with `stty` (`cstopb`
  and `parodd`). A Linux pty forces 8 data bits and no parity enable, so the
  character size and the parity enable cannot be verified on it.
- Omit: with `SERIAL_ENABLE` unset the entry line is commented out, iocsh
  reports `SERIAL_CONFIG` as undefined, and the IOC boots with no serial
  setup.
- Unreadable: a `SERIAL_CONFIG` path that does not exist makes `iocshLoad` fail
  with `Can't open ...: No such file or directory`.
- Multiple ports: each port in the config file gets its own independent
  `asynSetOption` set, with no cross-talk.

Physical baud correctness (which a `socat` PTY cannot establish) was verified on
real hardware (2026-09-19), with an asyn serial port bound to an FTDI FT2232H
UART (NANDLAND Go Board, `/dev/ttyUSB1`). The fragment applied its
`asynSetOption` baud/bits/stop/parity on the real port (confirmed in the log).
Separately, at 115200 8N1 a raw paced round trip (3 ms between bytes) of a
31-byte string matched exactly (31/31); in separate runs at
9600/19200/38400/57600 (only the baud varied, framing held 8N1) a shorter burst
returned mismatched bytes. Together these show the physical baud rate governs
framing, which a PTY cannot. Parity was applied by the fragment and the matched case passed,
but a parity-mismatch case (for example 8E1) was not exercised, so parity is
applied-and-matched only, not proven by a mismatch. The application-level
`asynOctet` clean round trip through the configured port was not achieved: this
board's echo bitstream is half-duplex and drops bytes on an ungapped burst (a
board limitation, not the fragment). By owner decision it is not pursued
further - the software path and physical baud correctness are sufficient.

## Integrated (Global-iocsh) Verification

**Run:** `bash examples/commonIocsh/tests/verify_integrated.sh`

Boot the co-loadable services through one IOC (iocLog and serial loaded by the IOC; caPutLog
and autosave both through `afterIocRunning`; caPutLog, autosave, reccaster, and
linStat host/proc/NIC/FS loaded through `commonIocsh/iocsh/global.iocsh`) and confirm they coexist: each service's records appear, `iocInit`
completes, record names resolve, no duplicate-record collision occurs, iocLog
reaches the server, caPutLog initializes, and autosave saves. A restart restores
the autosave set, and a minimal boot with the defaults of the global file loads
only the reccaster and linStat process records. Case D boots with the defaults,
with only the linStat process part, and once for each of the seven services with
that service's switch off and the others on, and requires that exactly the
expected services appear and no record name repeats.

caPutLog requires an access security policy with TRAPWRITE, which the IOC owns;
the procedure supplies a minimal one so `caPutLogInit` succeeds.

iocStatsAdmin is not co-loaded with linStat. Under the same prefix,
`iocAdminSoft.db` shares record names with a different record type with both
`linStatHost.db` (such as `CPU_CNT`, `MEM_FREE`, `MEM_MAX`, `MEM_USED`,
`SYS_CPU_LOAD`) and `linStatProc.db` (such as `FD_CNT`, `IOC_CPU_LOAD`,
`SYSRESET`). With iocStatsAdmin loaded first, `dbLoadRecords` reports
`Failed to load` for the linStat databases; with linStat loaded first, the IOC
crashes while it loads `iocAdminSoft.db`. By owner decision, the integrated
startup loads linStat for system statistics and leaves iocStatsAdmin to IOCs
that do not use linStat.

Expected: `OVERALL: PASS`, each check passing. Run on each target operating
system; the procedure was run on Debian 13.

## Installed-Path Verification (Target-OS Distribution)

This verifies the fragments as installed in `modules/commonIocsh/iocsh`,
loaded through `IOCSH_TOP` set to `modules/commonIocsh`, against a built EPICS-env distribution on a target
OS. The fragments under test are the installed ones, not the working-tree copies
the per-service procedure above sources; the test scripts and the IOC startup file
still come from an EPICS-env source tree (the build's own source tree
suffices).

Environment: a target-OS host requested from cloud-provision, carrying an
EPICS-env distribution built from the release branch and installed at
`<install-root>/<env-version>/<os>/<base-version>/` (for example
`/opt/epics/<release>/debian-13/7.0.11`), holding `base` and `modules`
including the installed `commonIocsh`.

The verification scripts take the installed locations through their environment
contract (`examples/commonIocsh/tests/common.sh`):

| Variable | Installed-path value |
| --- | --- |
| `DIST_TOP` | the distribution root, `<install-root>/<env-version>/<os>/<base-version>` |
| `COMMONIOCSH` | `${DIST_TOP}/modules/commonIocsh` (installed fragments; sets `IOCSH_TOP`) |
| `TC32SIM` | a `tc32sim` checkout (the test IOC) |
| `ARCH` | target architecture, e.g. `linux-x86_64` |
| `SKIP_REBUILD` | `1` leaves `configure/RELEASE.local` of `tc32sim` unchanged and uses its built binary; default `0` |
| `IOC_RUNNER` | optional `ioc-runner` executable that `verify_caputlog.sh` uses to start and stop its IOC (`verify_caputlog.pl` reads it too); default `ioc-runner` on `PATH`; tested with 1.4.1 and 1.4.2 |
| `CAPUTLOG_CA_PORT` | optional Channel Access port for the first start of the IOC of `verify_caputlog.sh`; default a free port, and the script starts again on a new free port, up to three starts, when the IOC cannot bind it |
| `KEEP_WORKSPACE` | `1` keeps the temporary directory of `verify_caputlog.sh` and `verify_integrated.sh` at its original path instead of moving it to trash; default `0` |
| `COMMONIOCSH_TEST_TRASH` | optional trash directory; default `<repo>/work/trash`, retained for manual cleanup |

The caPutLog check needs no IOC build: `DIST_TOP` names the distribution, and
`verify_caputlog.sh` starts the IOC through its `iocsh.bash`, sourcing its
`setEpicsEnv.bash`.

From the release checkout, run the full suite against the installed distribution.
Use an absolute `<log_dir>` outside the installation and both source checkouts,
with no earlier commonIocsh logs. For a distribution run, use the loader suite's
`LOGS` directory:

```bash
export SRC_EPICS="$(readlink -f "<release_checkout>")"
cd "$SRC_EPICS"
mkdir -p "<log_dir>"
LOGS="$(readlink -f "<log_dir>")"
export DIST_TOP="<dist>" TC32SIM="<tc32sim>" ARCH=linux-x86_64
export COMMONIOCSH="$DIST_TOP/modules/commonIocsh"
status=0
bash examples/commonIocsh/tests/run_all.sh > "$LOGS/common-installed.log" 2>&1 || status=$?
printf '%s\n' "$status" > "$LOGS/common-installed.exit"
cat "$LOGS/common-installed.log"
```

Require recorded exit 0 and `OVERALL: PASS`. All eight scripts (the seven services
and the integrated check) must pass as specified above, confirming that the
installed fragments load through `IOCSH_TOP`. Run on each target operating system,
substituting the target `<os>` in the distribution paths above (for example
`rocky-8.10`).

## Isolated-Path Verification (No Source Tree)

On the same built target-OS VM, reuse `SRC_EPICS`, `DIST_TOP`, `TC32SIM`,
and `LOGS` from the installed-path run:

```bash
cd "$SRC_EPICS"
export TC32SIM_SRC="$TC32SIM"
status=0
bash examples/commonIocsh/tests/t3_run.sh > "$LOGS/common-isolated.log" 2>&1 || status=$?
printf '%s\n' "$status" > "$LOGS/common-isolated.exit"
cat "$LOGS/common-isolated.log"
```

Require recorded exit 0 and inspect the isolation preflight and each result.

This is the strictest installed-path check: the assertions run with no EPICS-env
or test-IOC source tree present, so nothing but the installed distribution and
the exported runtime can satisfy them.

Prerequisites: the target-OS distribution is installed at `DIST_TOP`, and the
`tc32sim` test IOC (all service modules) is already built from its source
tree; the caPutLog check needs no IOC build. Unlike the Installed-Path
run, the suite here does not rebuild, so `tc32sim` must be built beforehand. The
runner requires `DIST_TOP`; it defaults the source roots to `SRC_EPICS`
(`/opt/epics-env-src/EPICS-env`) and `TC32SIM_SRC` (`${HOME}/tc32sim`) and takes
overrides when those trees live elsewhere. It deletes no source root: it
renames each to `<root>.t3-hidden` for the run and renames it back when the run
ends, and it stops when an empty value, the filesystem root, the home
directory, or an earlier hidden copy is named. Its bundle directory `BUNDLE`
(`${HOME}/t3-bundle`) is moved into `<SRC_EPICS>/work/trash` before a new
bundle is created; an existing path without the bundle marker is refused.
The bundle includes `tools/test-trash.bash`, and its isolated tests preserve
their temporary data in `<bundle>/work/trash` unless overridden. Run it where `sudo` is available.

The runner assembles a runtime-only bundle from the example application files
(startup file, databases) and the built `tc32sim` test IOC (rewriting the test IOC `TOP` to the bundle), records a
SHA-256 manifest and the source-root inventory, then hides every recorded
source root. An isolation preflight confirms the source roots are absent, that
no runtime artifact references them, and that the manifest hashes still verify;
a failed preflight blocks the run. The suite then runs against the installed
`commonIocsh` through `IOCSH_TOP` with `SKIP_REBUILD=1`, so the prebuilt IOC is
used and no source is needed.

Expected: the isolation preflight passes and `run_all.sh` reports
`OVERALL: PASS`. Run on each target operating system.

## Notes

- `IOCSH_TOP` points at the working-tree `commonIocsh` during development and
  at the installed `modules/commonIocsh` for an installed tree; in both cases
  it names the directory that holds `iocsh`.
- The procedure above was run on Debian 13. Rocky Linux 8.10 uses the same
  steps against its own distribution tree.
