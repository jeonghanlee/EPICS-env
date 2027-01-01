# Patch Set

Patches applied to the fetched module sources by `make patch` and removed
by `make patch.revert` ([`configure/RULES_SRC`](../configure/RULES_SRC),
[`configure/RULES_PATCH`](../configure/RULES_PATCH)).
All files are `p0` diffs generated with `git diff --no-prefix` and applied
from the module source root by `tools/apply_patch.bash`, which skips a patch
that the source already carries.

The patch tracks and file kinds are:

| Kind | File pattern | Applied by | Lifecycle key |
| :-- | :-- | :-- | :-- |
| Carry patch, epics-base | `7.0.11-pr<NNNN>-<slug>.p0.patch` (PR unit) or `7.0.11-<NN>-<sha>-<slug>.p0.patch` (direct-commit unit) | `patch.base.pr.apply`, glob `$(SRC_VER_BASE)-*.p0.patch`, C-locale ascending | base pin 7.0.11; four fixes merged after the release are carried |
| Carry patch, pvxs | `<pvxs_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.pvxs.commit.apply`, ascending `NN` = upstream merge order, except `1.5.4-03` (see the pvxs section) | pvxs pin 1.5.4; three post-release commits carried |
| Carry patch, autosave | `<autosave_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.autosave.commit.apply`, ascending `NN` = upstream merge order | autosave pin R6-0, version 6.0.0; two post-release commits carried |
| Carry patch, linStat | `<linstat_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.linStat.commit.apply`, ascending `NN` = upstream merge order | linStat pin df0f547; no later commit carried |
| Site patch, linStat | `<linstat_version>-site<NN>-<slug>.p0.patch` | `patch.linStat.commit.apply`, same version glob after the carries | linStat pin df0f547; RTC parse and DST correction |
| Site patch, lua | `<lua_version>-site<NN>-<slug>.p0.patch` | `patch.lua.commit.apply`, version glob | lua pin 01aa7a1; one patch for the database hook |
| Carry patch, modbus | `<modbus_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.modbus.commit.apply`, ascending `NN` = upstream merge order | modbus pin R3-5, version 3.5.0; no post-release commit carried |
| Carry patch, sscan | `<sscan_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.sscan.commit.apply`, ascending `NN` = upstream merge order | sscan pin ce9660c; one post-pin commit carried |
| Carry patch, ADCore | `<adcore_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.ADCore.commit.apply`, ascending `NN` = upstream merge order | ADCore pin ee039d2; one post-pin commit carried |
| Carry patch, pyDevSup | `<pydevsup_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.pyDevSup.commit.apply`, ascending `NN` = upstream merge order | pyDevSup pin 2.1.0; two post-release commits carried |
| Carry patch, StreamDevice | `<stream_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.StreamDevice.commit.apply`, ascending `NN` = upstream merge order, before the two local StreamDevice patches | StreamDevice pin 2.8.26; one post-release commit carried |
| Site patch, epics-base | `7.0.11-site<NN>-<slug>.p0.patch`; `7.0.11-<NN>-site-<slug>.p0.patch` when it must apply before the PR units | `patch.base.pr.apply`, the same glob; the `site<NN>` form sorts after the carry patches | base pin 7.0.11 |
| Site patch, other module | `<module>-<slug>.p0.patch` | one named `patch.<name>.apply` rule each, such as `patch.StreamDevice.dbd-tab.apply` | the module pin it targets |
| Local build patch | `<module>-<slug>.p0.patch` | one named `patch.<name>.apply` rule each, such as `patch.measComp.apply` | the module pin it targets |

A carry patch holds an upstream fix merged after the pinned version, taken
from the module's upstream branch because no upstream release above the pin
contains it yet. Every carry patch is selected by the procedure in
[`docs/procedures/upstream-fix-carry-procedure.md`](../docs/procedures/upstream-fix-carry-procedure.md):
applicability gate at the pinned version, then a five-reviewer panel scoring
eight axes (security, safety, bug, perf, ops, urgency, fit, locality; 0-10
each, per-axis median), then the adoption rule (ADOPT when ANY of
`total >= 40/80`, `bug >= 5`, `safety >= 5`, `urgency >= 5` holds), then the
maintainer's decision, which may add or remove a fix with a recorded reason.
The 18 epics-base carry patches of the pin R7.0.10 are retired: R7.0.11 holds the
fix of each, and the two fixes that were deferred at R7.0.10 for lack of target
code (epics-base/epics-base#917 and epics-base/epics-base#856). Their score tables, the swept and
deferred fixes, and the maintainer decisions are in
[`docs/archive/base-carry-1.3.0.md`](../docs/archive/base-carry-1.3.0.md). The retired pvxs carry patches
keep their record in [`docs/archive/pvxs-carry-1.3.0.md`](../docs/archive/pvxs-carry-1.3.0.md)
and [`docs/archive/pvxs-carry-1.5.0.md`](../docs/archive/pvxs-carry-1.5.0.md).
The retired modbus carry patch keeps its record in [`docs/archive/modbus-carry-1.5.0.md`](../docs/archive/modbus-carry-1.5.0.md).
The two retired opcua site patches keep their record in [`docs/archive/opcua-site-patches-62e4918.md`](../docs/archive/opcua-site-patches-62e4918.md).
The current pvxs selection is recorded in
[`docs/pvxs-carry-1.5.4.md`](../docs/pvxs-carry-1.5.4.md).

Downstream patches are recorded against the pinned version exactly. When a
pin moves, every downstream patch is re-examined (a carry patch dropped if
upstream now contains it, a site patch dropped if upstream now has the fix,
either one re-based if the region moved) before the new version ships; see
"Bump obligation" in
[`docs/procedures/upstream-fix-carry-procedure.md`](../docs/procedures/upstream-fix-carry-procedure.md)
and "Base-bump obligation" in
[`docs/archive/base-carry-1.3.0.md`](../docs/archive/base-carry-1.3.0.md).

## pvxs 1.5.4 carry (3)

Apply order is the file-name sort order. The totals are the sum of per-axis
medians across five independent reviewers; the [decision record](../docs/pvxs-carry-1.5.4.md)
preserves the complete set.

| File | Upstream | Total /80 | Basis | Record |
| :-- | :-- | :--: | :-- | :-- |
| `1.5.4-01-70e3c0a-skip-unresolved-name-servers` | commit `70e3c0a` client: skip name servers that do not resolve | 42 | total, bug, urgency | Carry survey 2026-12-21 |
| `1.5.4-02-1db6f24-empty-address-list-warning` | commit `1db6f24` demote an empty address list from error to warning | 31 | bug | Carry survey 2026-12-21 |
| `1.5.4-03-340fecb-pvalink-null-lset` | commit `340fecb` ioc: mitigate incomplete initialization of pvalink | 37 | safety | Carry survey 2026-12-21 |

`1.5.4-02` applies after `1.5.4-01`, because its test hunk needs the test that
`1.5.4-01` adds. The numbers depart from the upstream merge order, in which
`340fecb` comes before `1db6f24`: `340fecb` was adopted after the first two
numbers were fixed, and it changes a file that the other two do not. Scored and
not carried: `d81ca89` (29, clearer messages of `iocInit`; it swallows
exceptions) and `5c88079` (28, a shorter access-security lookup; the exception
that it adds is not verified for EPICS base 7.0.11). None was deferred at the
applicability gate.

## autosave R6-0 carry (2)

File prefix `6.0.0` is `SRC_VER_AUTOSAVE` for `tags/R6-0`. The apply glob
`$(SRC_VER_AUTOSAVE)-*.p0.patch` follows filename order; revert reverses it.
Totals use five independent reviewers and the Executor's frozen sixth
assessment. The [decision record](../docs/archive/autosave-carry-1.5.0.md) preserves
the five-only comparison and the Maintainer's selection.

| File | Upstream | Total /80 | Basis | Record |
| :-- | :-- | :--: | :-- | :-- |
| `6.0.0-01-f5b7da3-unknown-errno` | commit `f5b7da3` add default error message | 38.5 | bug, safety | 1.5.0 initial run |
| `6.0.0-02-49159fc-configmenu-loaded-name` | commit `49159fc` update name on successful load | 31.5 | bug | 1.5.0 initial run |

Of 21 post-pin commits, five documentation-only changes were excluded and
all 16 remaining commits were scored. The other 14 scored commits are not
carried; all miss the rule. In particular, `dcb3206` and `520b4ae` have
unresolved array representation or buffer-sizing risks. None was removed at
the applicability gate, and neither selected patch needs another post-pin
commit. Build and IOC functional acceptance remain for the module cycle.

## sscan ce9660c carry (1)

File prefix `ce9660c` is `SRC_VER_SSCAN` for the pinned commit `ce9660c`. The
apply glob `$(SRC_VER_SSCAN)-*.p0.patch` follows filename order; revert reverses
it. Totals are per-axis medians from five independent reviewers. The
[decision record](../docs/archive/sscan-carry-1.5.0.md) preserves the complete set.

| File | Upstream | Total /80 | Basis | Record |
| :-- | :-- | :--: | :-- | :-- |
| `ce9660c-01-b28ac30-checkrwpermission-tmpfile-size` | commit `b28ac30d` fix path truncation due to hard-coded tmpfile size in checkRWpermission() | 36 | bug | 1.5.0 initial run |

Of four post-pin commits, two are merge commits represented by their
constituents and two were scored. The other scored commit, `f5f4c90d`, is not
carried; it misses the rule and matters in practice only for vxWorks. None was removed at
the applicability gate. Build and IOC functional acceptance remain for the
module cycle. Re-examine the carry on a pin change.

## ADCore ee039d2 carry (1)

File prefix `ee039d2` is `SRC_VER_ADCORE` for the pinned commit `ee039d2`. The
apply glob `$(SRC_VER_ADCORE)-*.p0.patch` follows filename order; revert reverses
it. Totals are per-axis medians from five independent reviewers. The
[decision record](../docs/archive/ADCore-carry-1.5.0.md) preserves the complete set.

| File | Upstream | Total /80 | Basis | Record |
| :-- | :-- | :--: | :-- | :-- |
| `ee039d2-01-ede4c22-circularbuff-softtrigger-clear` | commit `ede4c22` clear the soft trigger busy record when the circular buffer acquisition completes | 38 | bug, urgency | 1.5.0 initial run |

Of ten post-pin commits, four are merge commits represented by their
constituents, three change only CI configuration and were removed, and three
were scored. The patch carries the source line of `ede4c22` and leaves out its
unit test hunk. The other two scored commits, `3f07467` and `9cadb7f`, are not
carried; both miss the rule (an error message text, and a Windows-only include).
None was removed at the applicability gate. Build and IOC functional
acceptance remain for the module cycle. Re-examine the carry on a pin change.

## pyDevSup 2.1.0 carry (2)

File prefix `2.1.0` is `SRC_VER_PYDEVSUP` for `tags/2.1.0`. The apply glob
`$(SRC_VER_PYDEVSUP)-*.p0.patch` follows filename order; revert reverses it.
Totals are per-axis medians from five independent reviewers. The
[decision record](../docs/archive/pyDevSup-carry-1.5.0.md) preserves the complete set.

| File | Upstream | Total /80 | Basis | Record |
| :-- | :-- | :--: | :-- | :-- |
| `2.1.0-01-f0ad79d-test-record-cache-clear` | commit `f0ad79d` clear the record cache between unit test cases, and name the missing field in the `AttributeError` of `Record.__getattr__` | 30 | bug, safety | 1.5.0 initial run |
| `2.1.0-02-e3f5ae3-non-interactive-main-sleep` | commit `e3f5ae3` replace the deprecated `epicsThreadExitMain()` of the non-interactive `softIocPy` with a sleep loop | 36 | bug | 1.5.0 initial run |

Of 14 post-release commits, four are merge commits represented by their
constituents, three change only the changelog or CI configuration and were
removed, and seven were scored. Both patches carry the whole upstream commit,
including the unit tests of `f0ad79d`. The other five scored commits are not
carried; all miss the rule: the Python 3 port of the example applications
(`fcd5b60`, `ba45c0a` and `5a941d0`), a compiler warning cleanup (`b34594b`),
and the alarm status and message handling of `devsup.ptable` (`5d2130e`), which
changes what existing table users observe. None was removed at the
applicability gate. Build and IOC functional acceptance remain for the module
cycle. Re-examine the carry on a pin change.

## StreamDevice 2.8.26 carry (1)

File prefix `2.8.26` is `SRC_VER_STREAM` for `tags/2.8.26`. The apply glob
`$(SRC_VER_STREAM)-*.p0.patch` follows filename order; `patch.StreamDevice.commit.apply`
runs before the two local StreamDevice patches, which keep their own rules,
and revert reverses it. Totals are per-axis medians from five independent
reviewers. The [decision record](../docs/archive/streamdevice-carry-1.5.0.md) preserves the complete set.

| File | Upstream | Total /80 | Basis | Record |
| :-- | :-- | :--: | :-- | :-- |
| `2.8.26-01-562dd5a-scalcout-sval-size` | commit `562dd5ad` fix string truncation in scalcout SVAL | 41 | total, bug, urgency | 1.5.0 initial run |

Of 19 post-pin commits, six documentation or CI changes were excluded and the
remaining 13 were scored. The other 12 are not carried; all miss the rule. Two
of them touch what the local patches already cover: `e87e093c` would replace
`StreamDevice-no-vxi11` and cannot be applied with it, and `f473f4d6` repeats
the change of `StreamDevice-dbd-tab`. Both local patches stay. None was removed
at the applicability gate. Build and IOC functional acceptance remain for the
module cycle. Re-examine the carry and both local patches on a pin change.

## linStat df0f547 site patches (1)

### df0f547-site01-rtc-parse-dst

`df0f547-site01-rtc-parse-dst.p0.patch` changes `statApp/src/tblRTC.cpp`,
the RTC table that the pinned commit holds since `6ea15c7`. Both changes are
local corrections. The five commits that were carried on the pin 1.2.1 are in
`df0f547`; their [decision record](../docs/archive/linstat-carry-1.5.0.md)
keeps the scores.

| Item | Content |
| :-- | :-- |
| Case | Malformed RTC date/time, or an RTC using local time during DST |
| Effect without the patch | Failed strptime is dereferenced; native execution reports null-load UB. A correct local DST input reports a false 3600-second difference. |
| Change | Check the parse pointer and complete conversion before use; set tm_isdst to -1 for the local mktime candidate. |
| Result with the patch | Invalid/incomplete inputs omit delta/ref without crashing. Summer local time reports zero difference; UTC, winter and nonambiguous transition cases pass. |
| Reproduction | Run `tools/linstat-carry/verify.pl` with `--source <linStat checkout at the pin, without patches> --base <installed Base> --work-dir <new directory>`. The compiler must link with `-fsanitize=undefined`, so `libubsan` (Rocky Linux, Red Hat) or `libubsan1` (Debian, Ubuntu) must be installed; the verifier checks this first and names the package. |
| Tested | Real RTC factory/lookup/Transaction source with Base 7.0.10 on the local Linux host: the source of `df0f547` on 2026-12-28 (2026-12-27 PST), and the source of 1.2.1 with the carried `6ea15c7` on 2026-10-30. Only filesystem inputs and the OS clock boundary are controlled. |
| Upstream | Local correction to 6ea15c7; absent from `df0f547`, the head of the upstream `master` on 2026-12-27. No upstream submission is claimed. |

The verifier confirms the controlled clock reaches the actual Transaction,
reproduces both upstream failures, and passes 20 corrected RTC cases. It does
not run an IOC or prove hardware behavior. DST's repeated local hour remains
ambiguous without an offset, and impossible calendar dates are not newly
validated by this narrow correction. These limits remain explicit in the
decision record.

## epics-base 7.0.11 carry (4)

Apply order is the file-name sort order, which puts the carry patches before the site patches. The totals are the sum of per-axis medians across five independent reviewers; the scores are those of the survey of 2026-12-21. The [decision record](../docs/base-carry-7.0.11.md) preserves the complete set.

| File | Upstream | Total /80 | Basis | Record |
| :-- | :-- | :--: | :-- | :-- |
| `7.0.11-01-a25ba58-dbyacc-yyerror-null` | commit `a25ba58` dbYacc `yyerror` avoids a NULL `pinputFileNow` | 34 | safety | Carry survey 2026-12-21 |
| `7.0.11-02-159430d-dbreportdeviceconfig-overflow` | commit `159430d` fix possible stack overflows in `dbReportDeviceConfig`; the source file only, without the release note | 35 | safety | Carry survey 2026-12-21 |
| `7.0.11-03-8f182c0-unknown-field-no-devsup` | commit `8f182c0` fix crash if a record uses an unknown field and has no device support | 40 | total, bug, safety | Carry survey 2026-12-21 |
| `7.0.11-04-70c074b-tab-completion` | commit `70c074b` fix IOC shell tab completion of record names; the source file `dbCompleteRecord.cpp` only, without the test and the release note | 38 | bug, safety | Carry survey 2026-12-21 |

The site patch `7.0.11-site02-dbstatic-device-menu` is retired by the carry patch `7.0.11-03`, which guards the same pointer earlier. The site patch `7.0.11-site01-dbyacc-eof` stays beside `7.0.11-01`: `a25ba58` guards only the last `fprintf` of `yyerror`, and on a file that ends inside an open construct the earlier ` at or before` output still reads the freed scanner buffer and prints garbage bytes (run on 2026-12-21 on a build with the carry patches and without site01), which the early return of site01 avoids; site01 applies after `7.0.11-01` and, running first, makes its `-1` line unreachable. Scored and not carried: `5225007` (26, changes the link initialization of every CA link, no test in the commit), `473509a` (18, changes only the `LINKER_USE_RPATH=YES` branch; it edits `CONFIG.Common.linuxCommon`, which runs the `makeRPath` tool that site04 replaces, so the bump that brings it needs a test of the two together), and ten others of 19 or less (RTEMS and loongarch64 targets, the `casmatch` command, the version bump `bc9c95f`, and the submodule pointer commit `c277e97`, which no patch can apply). None was deferred at the applicability gate.

## epics-base 7.0.11 site patches (4)

A site patch holds a fix for a bug in the module itself, or a change that
removes a build requirement, that no upstream release contains yet, and its name
has no PR number and no commit. It applies and
reverts with the carry patches and, like them, stops applying when the base
pin moves. A site patch that applies on macOS only lies under `darwin/`.

### 7.0.11-site01-dbyacc-eof

`7.0.11-site01-dbyacc-eof.p0.patch` changes `yyerror` in
`modules/database/src/ioc/dbStatic/dbYacc.y`.

| Item | Content |
| :-- | :-- |
| Case | A database definition or database file ends inside an open construct, for example `recordtype(x) {` without its closing brace, `field(` without its end, or `device(ai, CONSTANT, devX` without `)`. The parser reports the error after the last input file is closed, and `yyerror` reads `pinputFileNow->line_num` through a null pointer. |
| Effect without the patch | `softIoc` and `softIocPVX` print `ERROR: syntax error` and end with a segmentation fault, status 139. A syntax error before the end of the file is reported normally. `softIocPVA` ends the same way. The text printed after `at or before` is random bytes, because `yytext` points into a freed buffer. |
| Reproduction | Write the one line `recordtype(x) {` to `x.dbd`, write `dbLoadDatabase("x.dbd")` to `x.cmd`, and run `softIoc -D <base>/dbd/softIoc.dbd x.cmd < /dev/null`. A record definition also reproduces it: write `record(ai, "x"){` to `x.db` and run `softIoc -d x.db`. |
| Change | At the end of input the reader closes and frees the last input file and sets `pinputFileNow` to NULL, and the scanner frees its input buffer; `yyerror` then reads `pinputFileNow->line_num` and prints `yytext`. The report shows in `gdb` that `pinputFileNow` and the scanner's `yy_current_buffer` are both NULL at the crash. When no input file is open, the patched `yyerror` prints ` at end of input` and returns; it reads neither `yytext`, which no longer holds input text at that point, nor the line buffer. |
| Result with the patch | The same commands print `ERROR: syntax error` and ` at end of input`; with `on error break` the startup ends with status 2 and `iocInit` does not run. |
| Tested | EPICS base R7.0.10 with the carry patches, on Debian 13 with GCC 14.2.0 and on Rocky Linux 8.10 with GCC 8.5.0, 2026-10-04. EPICS base R7.0.11 on Debian 13 with GCC 14.2.0, 2026-12-22 (2026-12-21 PST): `softIoc` ends with status 139 on both files of the Reproduction without the patches, and prints ` at end of input` without a fault with the four carry patches and the three site patches. |
| Upstream | The read was added by commit `f9e53dded658b21bbf93155766fe34085ec47099`, "show buffered line along with DB parse error", first released in R7.0.9; the `7.0` branch held the same code on 2026-10-04. R7.0.8 and earlier do not have it. The report states that R7.0.9, R7.0.10, R7.0.11 and the `7.0` tip crash on Debian 13 with GCC 14.2.0 in `softIoc`, `softIocPVA` and, linked against R7.0.10, `softIocPVX` of PVXS 1.5.2, and that R7.0.8.1 prints the error and exits with status 2. Reported upstream as `epics-base/epics-base#1033`; R7.0.11 (published 2026-10-27) and the `7.0` branch tip `c277e97` still held the same code on 2026-10-31. On 2026-11-02 the `7.0` branch received commit `a25ba58`, "dbYacc yyerror avoid *NULL", which guards only the last `fprintf` of `yyerror`; a build with it and without this patch runs the Reproduction without a segmentation fault but prints garbage bytes after ` at or before` from the freed scanner buffer (run on 2026-12-21). The patch can be dropped when a base release runs the Reproduction without a segmentation fault and without reading the freed buffer, which means that the output after ` at or before` is empty or the line is not printed. |

### 7.0.11-site03-lsi-udf

`7.0.11-site03-lsi-udf.p0.patch` changes `read_string` in
`modules/database/src/std/dev/devLsiSoft.c`.

| Item | Content |
| :-- | :-- |
| Case | A `lsi` record with `DTYP="Soft Channel"` reads a value from a link that is not a constant, for example `INP="raw.VAL$"` from another `lsi`. |
| Effect without the patch | The value, `LEN`, and `TIME` are updated and `STAT` and `SEVR` stay `NO_ALARM`, but `UDF` stays 1. A `lsi` raises no `UDF_ALARM`, so only a read of the `UDF` field shows it. The input record contract in `dbCommonInput.dbd.pod` says that the soft device support sets `UDF` to `FALSE` when the link returned a value, and the soft device supports of the other input records do, for example `devSiSoft.c` of `stringin`. |
| Reproduction | Load `record(lsi, "raw") {field(SIZV, "256")}` and `record(lsi, "public") {field(SIZV, "256") field(DTYP, "Soft Channel") field(INP, "raw.VAL$")}`, write a 63-character string to `raw.VAL$`, process `public`, and read `public.UDF`. |
| Change | After a read that returned a value from a link that is not a constant, `read_string` sets `UDF` to `FALSE`. The condition is the one of `read_stringin` in `devSiSoft.c` plus `prec->len`: `dbGetLinkLS()` returns 0 without touching the buffer or `LEN` when the link is not connected (`dbGetLinkLS()` in `dbLink.c`), where `dbGetLink()` returns -1 with a `LINK` alarm, so the `stringin` condition alone would also clear `UDF` for an unconnected CA link. |
| Result with the patch | `public.UDF` is 0 after the read; `LEN` stays 64, the 63 characters and the terminating NUL, and `STAT` stays `NO_ALARM`. `LEN` counts the NUL with and without the patch: `dbGetLinkLS()` in `dbLink.c` sets it to `strlen() + 1` for the reading record, and `special()` in `lsiRecord.c` does the same for the record that was written (both lines are in R7.0.10 and R7.0.11). For a constant `INP`, no `INP`, and an unconnected CA link, `UDF` is 0, 1, and 1, the same values a `stringin` shows in the same IOC. |
| Tested | The comparison above with the base rebuilt once with every downstream patch reverted and once with all applied: EPICS base R7.0.10 on Debian 13 with GCC 14.2.0, and R7.0.11 on Debian 13 and on Rocky Linux 8.10 with GCC 8.5.0, 2026-10-27. In each run `public.UDF` is 1 without the patch and 0 with it; the four link cases above were run on Rocky Linux 8.10 with R7.0.11. `make patch` and `make patch.revert` return the source to the pinned state. |
| Upstream | `devLsiSoft.c` of R7.0.11 has no `UDF` handling either; its read path has never cleared `UDF` since the record type was added in 2012 (e01a42805), and the two other callers of `dbGetLinkLS()` in base, `lsoRecord.c` and the `lsi` simulation path, clear `UDF` on a zero return without the length guard. Reported as epics-base/epics-base#1031 on 2026-10-27, asking whether the behavior is intended; the patch stays until a base release settles it. Tracked as issue #112 of this repository. |

### 7.0.11-site04-makerpath-perl

`7.0.11-site04-makerpath-perl.p0.patch` adds `src/tools/makeRPath.pl`, points
`MAKERPATH` in `configure/CONFIG_BASE` at it, and installs it instead of
`makeRPath.py` through `PERL_SCRIPTS` in `src/tools/Makefile`. It also adds
the unit test `test/tools/makeRPath.plt`, listed in `test/tools/Makefile`,
which `make runtests` of Base runs against the installed script: 24 cases
(the inputs of the build, the option forms, `EPICS_DEBUG_RPATH`, and the
symbolic link warning), each checked on stdout, exit status and stderr with
expected texts derived from the build rules.

| Item | Content |
| :-- | :-- |
| Case | A build with `LINKER_USE_RPATH=ORIGIN`, the setting of this repository, runs `$(PYTHON) $(TOOLS)/makeRPath.py` at every link of a library or program of Base and of every module. |
| Effect without the patch | The build needs a working `python` command at every link. The one Python script of Base is the only reason a build host needs Python for the build itself. |
| Reproduction | Put a `python` and a `python3` that exit with status 99 first on `PATH`, and run `make LINKER_USE_RPATH=ORIGIN LINKER_ORIGIN_ROOT=<root>` with `INSTALL_LOCATION=<root>/base` in the Base source. Without the patch the first link fails; with it the build finishes and neither command is called. |
| Change | `makeRPath.pl` follows the command line of `makeRPath.py` (options, abbreviations, `--`, exit status 2 for a usage error) and the path functions of Python's `posixpath` (`normpath`, `abspath`, `relpath`, `join`), and prints the same text. It improves on `makeRPath.py` in the six ways of the table below. It needs Perl 5.10.1 and the core module `Cwd`. |
| Result with the patch | Base builds with no Python call, and the dynamic section (`RUNPATH` and `NEEDED`) of every installed ELF file equals that of a build with `makeRPath.py`: 24 files on Debian 13 and 40 on Rocky Linux 8.10. The 139 `makeRPath` calls of the Base build (19 distinct) give the same text under Perl 5.40 and 5.10.1. `tools/makerpath/compare_makeRPath.pl` finds no difference to `makeRPath.py`, apart from the differences of the table below, in 118 chosen and 3000 generated command lines and 600 more with names that start with `..`; `tools/makerpath/scenario_makeRPath.pl` finds the text that the rules of the build give for 14 inputs and the recorded `RUNPATH` of every ELF file of an installed tree; and `tools/makerpath/link_makeRPath.pl` links, loads, and moves real libraries and a program with the printed flags in six layouts. |
| Tested | EPICS base R7.0.10 with the carry patches, on Debian 13 (Perl 5.40.1, Python 3.13.5) and Rocky Linux 8.10 (Perl 5.26.3, Python 3.9.25), and the script under Perl 5.10.1, 2026-11-12. The unit test passes its 72 checks through `make -C test/tools runtests` under Perl 5.40.1, 5.10.1 and 5.26.3, 2026-11-13. |
| Upstream | `makeRPath.py`, `src/tools/Makefile`, and `configure/CONFIG_BASE` are identical in R7.0.10 and R7.0.11. A Perl port was merged upstream in epics-base/epics-base#589 (`f4c474e`) and reverted by `a3d8531`. No upstream submission is claimed. |

Where `makeRPath.pl` differs from `makeRPath.py`, and why:

| Difference | Reason | Pinned by |
| :-- | :-- | :-- |
| It writes bytes unchanged whatever `-C` options `PERL` carries. | The `PERL` of Base is `perl -CSD`, which encodes the output as UTF-8 a second time: a build tree under a path with a non-ASCII character got a corrupted run path, where `makeRPath.py` printed it correctly. | `utf8-*` command lines of `compare_makeRPath.pl` under `perl -CSD` |
| It exits with status 1 when writing the result fails, also when stdout is closed. | A truncated list taken for a complete one links a program that does not load. `makeRPath.py` exits with 120 on a full device and with 0 on a closed stdout, and the build stops on a non-zero status only. | The write error block of `compare_makeRPath.pl` |
| It passes bytes that are not UTF-8 through. | A file name is bytes, and the linker should receive them as they are. `makeRPath.py` stops with exit status 1 in a UTF-8 locale. | `latin1-path-c-locale` and `invalid-*` lines of `compare_makeRPath.pl` |
| A directory directly below a root whose name starts with `..`, such as `..data`, gets a relative entry. | `makeRPath.py` takes any relative path that starts with `..` for the parent directory and prints an absolute entry, which no longer reaches its directory after the tree is moved. | `directory-named-with-leading-dots` of `link_makeRPath.pl` and the `..x` lines of `compare_makeRPath.pl` |
| It warns on stderr when a symbolic link makes a `$ORIGIN` entry reach another directory than the one printed for. | The loader resolves `$ORIGIN` to the physical directory of the file and walks `..` through the file system, but the entry is computed from the path names alone, so a link to a directory of another depth gives a program that does not load, with no message from either script. stdout is unchanged. | `version-link-different-depth` of `link_makeRPath.pl` |
| Its messages say what follows. The warning that the final directory is outside every root says that every entry is absolute and that the result does not move with the tree, and each error line is followed by the command line of the call. | A build log names a failing call only by its command, and a warning that does not name its consequence is passed over. Text and exit status of the reference are otherwise kept. | The make log block of `compare_makeRPath.pl`, which calls the script as the build does |

A directory name that starts with `..` is the only case of the table in which the printed entries differ from those of `makeRPath.py` for a line that `makeRPath.py` handles without error.

### 7.0.11-site05-dylib-runpath

`darwin/7.0.11-site05-dylib-runpath.p0.patch` changes
`configure/os/CONFIG.darwinCommon.darwinCommon`. It applies on macOS only:
`base_patches` in [`configure/RULES_FUNC`](../configure/RULES_FUNC) adds
`darwin/$(SRC_VER_BASE)-*.p0.patch` on a Darwin host.

| Item | Content |
| :-- | :-- |
| Case | A tree built on macOS is moved, or loaded from a path other than the one it was built for. |
| Effect without the patch | Base gives each dynamic library its absolute install path as the install name and links without run paths relative to the image, so a moved tree does not load its own module and vendor libraries. |
| Change | With `LINKER_USE_RPATH=ORIGIN` the install name is `@rpath/<name>`, and libraries and programs get `@loader_path` run paths from `makeRPath`. With `LINKER_USE_RPATH=YES` they get the dependency directories as run paths. |
| Result with the patch | The installed tree loads its libraries from where it lies. |
| Tested | 2026-12-31 (2026-12-30 PST), macOS 26.7.3 on arm64, a fresh clone at `9aec81a`: `make patch` applied 28 patches, the installation and `verify` ended with status 0, and in the tree moved to a path with a space `verify` and `verify_elf_inspection` passed. |
| Upstream | No upstream submission is claimed. |

## lua 01aa7a1 site patches (1)

### 01aa7a1-site01-database-hook-null-macros

`01aa7a1-site01-database-hook-null-macros.p0.patch` changes `myDatabaseHook` in
`luaApp/src/libs/ldatabaselib.cpp`, the hook that lua installs into
`dbLoadRecordsHook`. It skips `macParseDefns` when the macros are NULL.

| Item | Content |
| :-- | :-- |
| Case | A database load that gives the hook no macros: `dbLoadRecords "file"` in iocsh, and in Lua `db.loadRecords(file)`, `db.loadRecords(file, {})` and `db.loadTemplate(file, {{}})`. Base passes NULL for an omitted argument, and `l_loadRecords` and `l_loadTemplate` pass NULL when their macro string is empty. |
| Effect without the patch | The IOC ends with a segmentation fault: `macParseDefns` calls `strlen` on the NULL macros. Loads with an empty string or with macros are not affected. |
| Reproduction | Start an IOC with `iocsh.bash`, run `module lua`, then `dbLoadRecords "<file>"` without macros, or `luaRunString "require([[db]]).loadRecords([[<file>]])"`. |
| Change | `char** pairs = NULL;` and `if (macro) { macParseDefns(NULL, macro, &pairs); }`. The rest of the hook already handles a NULL pairs list. `dbLexRoutines.c`, `asLibRoutines.c` and `iocsh.cpp` in Base guard NULL before they call `macParseDefns`, so the correction is in the caller. |
| Result with the patch | The four calls complete, `iocInit` completes, and `caget` reads the record (42). Loads with `""` and with macros give the same record names as the unpatched module (for a record named `$(P=none:)TEST`: `x:TEST` with `P=x:`, `none:TEST` with an empty string), from iocsh and from Lua. Without the guard the same build ends with a segmentation fault in the four calls. |
| Tested | The installed lua `01aa7a1` against the same module built from the patched source, through the real `iocsh.bash` and `caget`, with Base 7.0.10 on Debian 13 and Rocky Linux 8.10, 2026-11-14. The patch applies to and reverts from a fresh checkout of lua `01aa7a1` through `make patch.lua.commit.apply` and `patch.lua.commit.revert` on Debian 13 and locally. |
| Upstream | The tip of `epics-modules/lua`, `b7ae5f7` of 2026-11-05, eight commits after the pin, holds the same code in this file. No upstream submission is claimed. |

## StreamDevice 2.8.26 site patches (1)

The patch is applied by its own rule, `patch.StreamDevice.dbd-tab.apply`.
When the StreamDevice pin moves, the rule fails `make patch` wherever the
patch does not apply to the changed source.

### StreamDevice-dbd-tab

`StreamDevice-dbd-tab.p0.patch` changes `src/Makefile`.

| Item | Content |
| :-- | :-- |
| Case | StreamDevice builds against EPICS base R7.0.10 and R7.0.11. The three recipe lines of `src/Makefile` that create `stream.dbd.d`, `stream-base.dbd.d`, and `stream-scalcout.dbd.d` begin with eight spaces, which make does not read as a recipe. |
| Effect without the patch | `dbdExpand.pl` runs without an input file and prints `No input files for ../O.Common/stream.dbd`, and the same for `stream-base.dbd` and `stream-scalcout.dbd`. With base R7.0.10 the build ends with status 0 and the three `.dbd.d` files stay empty, where they hold `stream.dbd: ../CONFIG_STREAM` and the like with the patch. With base R7.0.11 `make build.StreamDevice` ends with status 2: `No rule to make target 'stream.dbd.d', needed by 'build'`. R7.0.11 writes a `.dbd.d` file only when its recipe succeeds (upstream commit `d44ddf441`), where R7.0.10 left an empty file behind. |
| Reproduction | Build the pinned tree with base R7.0.10 or R7.0.11, remove every `O.*` directory of `StreamDevice-src`, and run `make build.StreamDevice` (observed 2026-10-27 with R7.0.10 on Debian 13 and with R7.0.11 on Debian 13 and Rocky Linux 8.10). |
| Change | The three recipe lines begin with a tab, and a three-line comment above the first rule says why. |
| Result with the patch | `make build.StreamDevice` ends with status 0 and prints no `No input files` line, the three `.dbd.d` files hold `stream.dbd: ../CONFIG_STREAM` and the like, and with base R7.0.11 the complete tree of 73 module entries passes `make check.deps` and `make check.env`. |
| Tested | `make patch.revert`, `make patch`, a second `make patch.revert` returning every source tree to its pin, and `make build.StreamDevice` with status 0, on Debian 13 and Rocky Linux 8.10 with base R7.0.11 and on Debian 13 with base R7.0.10, 2026-10-27. |
| Upstream | Fixed by StreamDevice commit `f473f4d6d` (2026-05-08, "fix wrong (non-tab) indent in Makefile"), which is 18 commits after the 2.8.26 tag and in no release tag; the patch stays until the pin includes that commit. |

## pcas 4.13.4 site patches (1)

The patch is applied by its own rule, `patch.pcas.check-client-ip.apply`.

### pcas-check-client-ip

`pcas-check-client-ip.p0.patch` changes `src/pcas/generic/casStrmClient.cc` and
`src/pcas/generic/casdef.h`.

| Item | Content |
| :-- | :-- |
| Case | A server built on PCAS sets the libCom switch `asCheckClientIP` and uses `HAG` rules to permit writes from named hosts. ca-gateway is such a server, but it has no option that sets the switch yet. |
| Effect without the patch | PCAS does not refer to the switch and passes to the access rules the host name that the client claims. With the switch set, libCom stores each `HAG` entry as an address, so a permitted host, which claims its name, is refused, and a client that claims the address of a permitted host is permitted. |
| Reproduction | ca-gateway has no option for the switch yet. Build it against PCAS without the patch, with `#include "asLib.h"` and `asCheckClientIP = 1;` at the start of `main`, and give it an access file with a `HAG` rule that permits writes from one address. Then write with `caput` from a container whose own address is not the permitted one, started with `docker run --hostname <permitted address>`, because a CA client sends the name that `gethostname` returns. The write is accepted. |
| Change | With the switch set, the host name of a client is the numeric address of its connection, and a claimed name does not replace it. With the switch at 0 the access rules get the same name as before. The debug output of a TCP search, at a debug level above 6, writes the peer name into a buffer of its own and no longer over the host name. `casdef.h` defines `CAS_HAS_CHECK_CLIENT_IP`, by which a server program can tell that the library obeys the switch. |
| Result with the patch | The permitted address writes, and another address is refused, also when it claims the permitted one. |
| Tested | 2026-12-29, Debian 13, EPICS Base 7.0.11, PCAS `v4.13.4`: the apply and revert through `make patch` and `make patch.revert`, a second `make patch`, a dry run with `--fuzz=0` without an offset, the build of PCAS, and its five upstream test programs with 110 tests, all passed. The reproduction above with ca-gateway `46a3093` gave the stated result without the patch and with it, and with the switch at 0 a rule for a host name permitted the client that sends this name. No check has run the debug output of the TCP search. On `df46f19`, which holds the patch, the Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04, Linter Run and Deploy Docs workflows passed on 2026-12-29. On `64ed45e`, on a Mac with macOS 26.7.3 on arm64, the patch applied, PCAS built with it, and the loader suite passed on 2026-12-30 (2026-12-29 PST); the behaviour of the switch was not run there, and the macOS workflow has not run on this version of the patch. |
| Upstream | No upstream submission is claimed. |

## opcua 0.12.0 site patches (1)

The patch is applied by its own rule, `patch.opcua.missing-member.apply`.

### opcua-missing-member

`opcua-missing-member.p0.patch` changes `DataElementOpen62541Leaf.cpp`,
`DataElementOpen62541Leaf.h`, `DataElementOpen62541Node.cpp` and
`DataElementOpen62541Node.h` in `devOpcuaSup/open62541`.

| Item | Content |
| :-- | :-- |
| Case | A record reads or writes a member of a structure (link option `element=`), and after a reconnection the structure type of the server does not have the member, because it was removed or renamed while the IOC ran. |
| Effect without the patch | The module prints `element <name> not found` and keeps the position and the type that the member had. The record shows the value at that position without an alarm, and a write to it changes what lies there. |
| Reproduction | Run the IOC of `opcua-server-sim` at `899bc67` (`ioc/st.cmd`), whose record `SIM:Udt:Int` is on the member `udtInt` of the structure `udtData`. Copy `models/s7-1500-composite`, remove `udtInt` from `udtData` in the copy of `plc.json`, and write the NodeSet of the copy with `tools/simatic-nodeset.pl --output <copy>/s7-1500-composite.NodeSet2.xml <copy>/plc.json`. Stop the server and start it on the copy with `scripts/run-model.bash --di <DI NodeSet> <copy>`, where the DI NodeSet is `deps/ua-nodeset/DI/Opc.Ua.Di.NodeSet2.xml` of the open62541 sources. `SIM:Udt:Int` then has a value without an alarm. The record scans on `I/O Intr`, so write 0 to it with a put of the value and then a put of 1 to `SIM:Udt:Int.PROC`. A record on `element=udtBool` of a second `opcuaItem` record on the same node then reads false. With `udtInt` renamed in place of removed, the write reaches the renamed member. Observed 2026-12-31 (2026-12-30 PST) on Rocky Linux 8.10 with `v0.12.0`. |
| Change | The record of such a member gets the alarm READ of severity INVALID, also when the member lies in a nested structure. A write to it is refused and changes no member, data written before the structure changed is dropped, and a completed write of another member keeps the alarm. A record that is linked to the subscription directly still sends the structure with the values last read, as after every refused write, and ends with the alarm WRITE too. |
| Result with the patch | A record of the removed or renamed member is INVALID, a write to it shows WRITE and changes no other member, and a completed write of another member keeps it INVALID. The other members are read and written as before. |
| Tested | 2026-12-31 (2026-12-30 PST): `make patch` twice with 27 patches and `make patch.revert` in a fresh clone on Debian 13, and a build of the module with the patch on Debian 13 and Rocky Linux 8.10. On Rocky Linux 8.10 a script that goes through the same sequence under Valgrind, with 2 runs each for an unchanged model, a removed member, a renamed member and a removed nested structure, gave the stated result without a Valgrind error. On `edbc606`, which holds the patch, the same runs passed on Rocky Linux 8.10, the whole loader suite passed on Debian 13 and Rocky Linux 8.10, and the Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04, Linter Run and Deploy Docs workflows passed on 2026-12-31 (2026-12-30 PST). |
| Upstream | No upstream submission is claimed. |

## Local build patches

| File | Target | Purpose | Rule |
| :-- | :-- | :-- | :-- |
| `feed-core-libonly` | feed-core | build the library only; drop the unused bundled applications and their module references | `patch.feed-core.apply` |
| `QPC-dataonly` | QPC | strip the module references of the unbuilt `qpcApp` example IOC | `patch.QPC.apply` |
| `measComp-CONFIG_MEASCOMP` | measComp | install `cfg/CONFIG_MEASCOMP` so a consumer naming `MEASCOMP` inherits `ULDAQ_DIR` | `patch.measComp.apply` |
| `opcua-CONFIG_OPCUA` | opcua | in the installed cfg (`CONFIG_OPCUA@`), derive the open62541 lib and include paths from `OPEN62541` instead of separate placeholders | `patch.opcua.apply` |
| `StreamDevice-no-vxi11` | StreamDevice | asyn R4-46 gates vxi11 behind `DRV_VXI11`; drop the vxi11 registrar from the example `asynRegistrars.dbd` | `patch.StreamDevice.apply` |
| `mca-libnet` | mca | macOS only: build the Canberra (libnet) targets only when `DARWIN_NET_INSTALLED` is `YES` | `patch.mca.apply` (Darwin) |
| `darwin/opcua-version-header` | opcua | macOS only: keep an identical version header, so a repeat installation preserves the recorded dylib | `patch.opcua.apply` (Darwin) |
| `darwin/open62541-vendor-record.patch` | open62541-env | macOS only: write the vendor record with Mach-O UUIDs; applied to a copy of `scripts/vendor-record.bash`, not to a source tree | `scripts/install-macos.bash install` |

Dormant history, not applied on the current pins: `pvxs-1.3.1` (its rule
block is commented out in [`configure/RULES_PATCH`](../configure/RULES_PATCH)).
