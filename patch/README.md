# Patch Set

Patches applied to the fetched module sources by `make patch` and removed
by `make patch.revert` ([`configure/RULES_SRC`](../configure/RULES_SRC),
[`configure/RULES_PATCH`](../configure/RULES_PATCH)).
All files are `p0` diffs generated with `git diff --no-prefix` and applied
with `patch -p0 --ignore-whitespace` from the module source root (the pvxs, autosave, linStat, lua, modbus, sscan,
ADCore, pyDevSup and StreamDevice rules add `--no-backup-if-mismatch`).

The patch tracks and file kinds are:

| Kind | File pattern | Applied by | Lifecycle key |
| :-- | :-- | :-- | :-- |
| Carry patch, epics-base | `7.0.10-pr<NNNN>-<slug>.p0.patch` (PR unit) or `7.0.10-<NN>-<sha>-<slug>.p0.patch` (direct-commit unit) | `patch.base.pr.apply`, glob `$(SRC_VER_BASE)-*.p0.patch`, C-locale ascending | base pin 7.0.10 |
| Carry patch, pvxs | `<pvxs_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.pvxs.commit.apply`, ascending `NN` = upstream merge order | pvxs pin 1.5.3; two post-release commits carried |
| Carry patch, autosave | `<autosave_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.autosave.commit.apply`, ascending `NN` = upstream merge order | autosave pin R6-0, version 6.0.0; two post-release commits carried |
| Carry patch, linStat | `<linstat_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.linStat.commit.apply`, ascending `NN` = upstream merge order | linStat pin 1.2.1; five post-release commits carried |
| Site patch, linStat | `<linstat_version>-site<NN>-<slug>.p0.patch` | `patch.linStat.commit.apply`, same version glob after the carries | linStat pin 1.2.1; RTC parse and DST correction |
| Site patch, lua | `<lua_version>-site<NN>-<slug>.p0.patch` | `patch.lua.commit.apply`, version glob | lua pin 01aa7a1; one patch for the database hook |
| Carry patch, modbus | `<modbus_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.modbus.commit.apply`, ascending `NN` = upstream merge order | modbus pin R3-5, version 3.5.0; no post-release commit carried |
| Carry patch, sscan | `<sscan_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.sscan.commit.apply`, ascending `NN` = upstream merge order | sscan pin ce9660c; one post-pin commit carried |
| Carry patch, ADCore | `<adcore_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.ADCore.commit.apply`, ascending `NN` = upstream merge order | ADCore pin ee039d2; one post-pin commit carried |
| Carry patch, pyDevSup | `<pydevsup_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.pyDevSup.commit.apply`, ascending `NN` = upstream merge order | pyDevSup pin 2.1.0; two post-release commits carried |
| Carry patch, StreamDevice | `<stream_version>-<NN>-<sha>-<slug>.p0.patch` | `patch.StreamDevice.commit.apply`, ascending `NN` = upstream merge order, before the two local StreamDevice patches | StreamDevice pin 2.8.26; one post-release commit carried |
| Site patch, epics-base | `7.0.10-site<NN>-<slug>.p0.patch`; `7.0.10-<NN>-site-<slug>.p0.patch` when it must apply before the PR units | `patch.base.pr.apply`, the same glob; the `site<NN>` form sorts after the carry patches | base pin 7.0.10 |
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
The full score tables, the swept and deferred fixes, and the maintainer
decisions are in [`docs/archive/base-carry-1.3.0.md`](../docs/archive/base-carry-1.3.0.md);
the table below summarizes the outcome per file. The retired pvxs carry patches
keep their record in [`docs/archive/pvxs-carry-1.3.0.md`](../docs/archive/pvxs-carry-1.3.0.md).
The retired modbus carry patch keeps its record in [`docs/archive/modbus-carry-1.5.0.md`](../docs/archive/modbus-carry-1.5.0.md).
The current pvxs selection, including the Maintainer-requested sixth
assessment, is recorded in
[`docs/archive/pvxs-carry-1.5.0.md`](../docs/archive/pvxs-carry-1.5.0.md).

Downstream patches are recorded against the pinned version exactly. When a
pin moves, every downstream patch is re-examined (a carry patch dropped if
upstream now contains it, a site patch dropped if upstream now has the fix,
either one re-based if the region moved) before the new version ships; see
"Bump obligation" in
[`docs/procedures/upstream-fix-carry-procedure.md`](../docs/procedures/upstream-fix-carry-procedure.md)
and "Base-bump obligation" in
[`docs/archive/base-carry-1.3.0.md`](../docs/archive/base-carry-1.3.0.md).

## epics-base 7.0.10 carry (18)

Apply order is the file-name sort order. `Basis` lists the adoption
conditions met by the per-axis median; `maintainer` marks a maintainer
decision. `Record` names the run without the identifier of an item in a
release record: `1.3.0 initial run` for the initial run
([`docs/archive/base-carry-1.3.0.md`](../docs/archive/base-carry-1.3.0.md)) or the refresh's label and date
(`Carry refresh 2026-09-03`).

| File | Upstream | Total /80 | Basis | Record |
| :-- | :-- | :--: | :-- | :-- |
| `7.0.10-01-b2d2758-putnotify-type-check` | commit `b2d2758` (no PR) dbPutNotifyBlocker type check | 39 | bug, safety | Carry refresh 2026-08-21 |
| `7.0.10-pr0817-mbbi-cosv-aftc` | epics-base/epics-base#817 mbbiRecord COSV/LALM + AFTC (record hunk only) | 37 | bug, urgency | 1.3.0 initial run |
| `7.0.10-pr0837-maclib-delim` | epics-base/epics-base#837 macLib mismatched delimiters | 39 | bug, urgency | 1.3.0 initial run |
| `7.0.10-pr0870-strprintescaped-unterminated` | epics-base/epics-base#870 epicsStrPrintEscaped OOB read | 38 | bug, safety, urgency | 1.3.0 initial run |
| `7.0.10-pr0890-makerpath-failhard` | epics-base/epics-base#890 configure: fail hard when makeRPath errors | 25 | bug; maintainer (guards the empty `$ORIGIN` runpath trap) | 1.3.0 initial run |
| `7.0.10-pr0904-carepeater-uaf` | epics-base/epics-base#904 caRepeaterThread use-after-free | 42 | total, bug, safety | 1.3.0 initial run |
| `7.0.10-pr0913-histogram-oob` | epics-base/epics-base#913 histogramRecord heap OOB write | 51 | total, bug, safety, urgency | 1.3.0 initial run |
| `7.0.10-pr0914-printf-ls-overflow` | epics-base/epics-base#914 printfRecord `%ls` VAL overflow | 46 | total, bug, safety, urgency | 1.3.0 initial run |
| `7.0.10-pr0915-ringbytes-hwm` | epics-base/epics-base#915 epicsRingBytes high-water-mark operands | 30 | bug | 1.3.0 initial run |
| `7.0.10-pr0918-iocsh-onerror-wait` | epics-base/epics-base#918 iocsh `on error wait` parse | 39 | bug, urgency | 1.3.0 initial run |
| `7.0.10-pr0919-dbconvert-uint64-string` | epics-base/epics-base#919 dbConvert UInt64 to String truncation | 37 | bug, urgency | 1.3.0 initial run |
| `7.0.10-pr0920-dbstatic-uint64` | epics-base/epics-base#920 dbStaticLib UINT64 read through 32-bit pointer | 46 | total, bug, safety, urgency | 1.3.0 initial run |
| `7.0.10-pr0922-dbjlink-assign-compare` | epics-base/epics-base#922 dbJLink assignment-instead-of-compare | 37 | bug, urgency | 1.3.0 initial run |
| `7.0.10-pr0932-ca-input-validation` | epics-base/epics-base#932 database/CA client input validation | 46 | total, bug, safety, urgency | 1.3.0 initial run |
| `7.0.10-pr0934-rsrv-msg-validation` | epics-base/epics-base#934 RSRV message validation | 52 | total, bug, safety, urgency | 1.3.0 initial run |
| `7.0.10-pr0935-caget-null` | epics-base/epics-base#935 caget missing NULL check | 35 | safety | 1.3.0 initial run |
| `7.0.10-pr0948-dbchannel-put-timestring` | epics-base/epics-base#948 dbChannel_put DBR_TIME_STRING | 37 | bug | Carry refresh 2026-08-21 |
| `7.0.10-pr0949-rsrv-scalar-string-put` | epics-base/epics-base#949 RSRV scalar-string PUT (fixes epics-base/epics-base#943, a regression of the carried epics-base/epics-base#934) | 51 | total, bug, safety, urgency | Carry refresh 2026-09-03 |

Deferred at the applicability gate (no target code at R7.0.10; re-enter on a
base bump): epics-base/epics-base#917 errlog OOB read, epics-base/epics-base#856 dbCa iocInit wait. Scored and
dropped: commit `6cf9fe9d8` Repeater announcement silence (total 22).

## pvxs 1.5.3 carry (2)

Apply order is the file-name sort order. Totals are the sum of per-axis
medians across five independent reviewers and the Executor's frozen sixth
assessment, as requested by the Maintainer; the five-reviewer comparison is
in the [decision record](../docs/archive/pvxs-carry-1.5.0.md).

| File | Upstream | Total /80 | Basis | Record |
| :-- | :-- | :--: | :-- | :-- |
| `1.5.3-01-7176098-single-put-marked-value` | commit `7176098` single PUT writes only a marked value | 46.5 | total, bug, urgency | 1.5.0 initial run |
| `1.5.3-02-96345dd-tcp-listener-backlog` | commit `96345dd` adjust TCP listener backlog | 36.5 | maintainer (increase pending-connection capacity on non-RTOS targets) | 1.5.0 initial run |

Scored and not carried: `a9f8b7b` (13.5) and `d23de00` (31), deferred as a
configuration pair because the latter needs the former and the refactor
exposes a malformed-name-server path requiring runtime verification. The
documentation-only commits `61e4230` (20) and `4311a85` (18.5) were scored by
request but remain excluded from code carries. No selected patch has an
unmet applicability prerequisite. Build and runtime acceptance remains for
the module cycle; see the decision record's verification status.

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

## linStat 1.2.1 carry (5)

The version-anchored glob `$(SRC_VER_LINSTAT)-*.p0.patch` applies these five
carries before the RTC site correction below. Revert uses the exact reverse
order. Totals use per-axis medians from five independent reviewers; the
[decision record](../docs/archive/linstat-carry-1.5.0.md) preserves the complete set.

| File | Upstream | Total /80 | Basis | Record |
| :-- | :-- | :--: | :-- | :-- |
| `1.2.1-01-78b6138-netstat-path` | commit `78b6138` simplify netstat path storage | 21 | maintainer (include small cleanup) | 1.5.0 initial run |
| `1.2.1-02-6ea15c7-rtc-status` | commit `6ea15c7` add RTC status | 13 | maintainer (RTC monitoring, site correction required) | 1.5.0 initial run |
| `1.2.1-03-7576edc-host-opi` | commit `7576edc` update Host OPI | 16 | maintainer (display selected RTC monitoring) | 1.5.0 initial run |
| `1.2.1-04-e48e077-install-config` | commit `e48e077` separate-install configuration | 28 | bug | 1.5.0 initial run |
| `1.2.1-05-df0f547-nic-prefix` | commit `df0f547` independent NIC P prefix | 30 | bug | 1.5.0 initial run |

All six post-pin commits were scored; none was removed as documentation, CI,
tests or a missing target. The remaining `8e6d08a` filesystem refactor (25)
is excluded. The OPI requires the RTC producer; RTC does not require the
excluded filesystem refactor. Full module/IOC and visual acceptance remain
for the module cycle. Re-examine both carries and the site patch on a pin change.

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

## linStat 1.2.1 site patches (1)

### 1.2.1-site01-rtc-parse-dst

`1.2.1-site01-rtc-parse-dst.p0.patch` changes `statApp/src/tblRTC.cpp`
after the upstream RTC addition. Both changes are local corrections to
the selected RTC feature, not additional scored upstream commits.

| Item | Content |
| :-- | :-- |
| Case | Malformed RTC date/time, or an RTC using local time during DST |
| Effect without the patch | Failed strptime is dereferenced; native execution reports null-load UB. A correct local DST input reports a false 3600-second difference. |
| Change | Check the parse pointer and complete conversion before use; set tm_isdst to -1 for the local mktime candidate. |
| Result with the patch | Invalid/incomplete inputs omit delta/ref without crashing. Summer local time reports zero difference; UTC, winter and nonambiguous transition cases pass. |
| Reproduction | Run `tools/linstat-carry/verify.pl` with the pinned source, an installed Base and a new work directory; the decision record provides the command. The compiler must link with `-fsanitize=undefined`, so `libubsan` (Rocky Linux, Red Hat) or `libubsan1` (Debian, Ubuntu) must be installed; the verifier checks this first and names the package. |
| Tested | Real RTC factory/lookup/Transaction source with Base 7.0.10 on the local Linux host, 2026-10-30. Only filesystem inputs and the OS clock boundary are controlled. |
| Upstream | Local correction to 6ea15c7; absent from surveyed tip df0f547. No upstream submission is claimed. |

The verifier confirms the controlled clock reaches the actual Transaction,
reproduces both upstream failures, and passes 20 corrected RTC cases. It does
not run an IOC or prove hardware behavior. DST's repeated local hour remains
ambiguous without an offset, and impossible calendar dates are not newly
validated by this narrow correction. These limits remain explicit in the
decision record.

## epics-base 7.0.10 site patches (4)

A site patch holds a fix for a bug in the module itself, or a change that
removes a build requirement, that no upstream release contains yet, and its name
has no PR number and no commit. It applies and
reverts with the carry patches and, like them, stops applying when the base
pin moves.

### 7.0.10-site01-dbyacc-eof

`7.0.10-site01-dbyacc-eof.p0.patch` changes `yyerror` in
`modules/database/src/ioc/dbStatic/dbYacc.y`.

| Item | Content |
| :-- | :-- |
| Case | A database definition or database file ends inside an open construct, for example `recordtype(x) {` without its closing brace, `field(` without its end, or `device(ai, CONSTANT, devX` without `)`. The parser reports the error after the last input file is closed, and `yyerror` reads `pinputFileNow->line_num` through a null pointer. |
| Effect without the patch | `softIoc` and `softIocPVX` print `ERROR: syntax error` and end with a segmentation fault, status 139. A syntax error before the end of the file is reported normally. `softIocPVA` ends the same way. The text printed after `at or before` is random bytes, because `yytext` points into a freed buffer. |
| Reproduction | Write the one line `recordtype(x) {` to `x.dbd`, write `dbLoadDatabase("x.dbd")` to `x.cmd`, and run `softIoc -D <base>/dbd/softIoc.dbd x.cmd < /dev/null`. A record definition also reproduces it: write `record(ai, "x"){` to `x.db` and run `softIoc -d x.db`. |
| Change | At the end of input the reader closes and frees the last input file and sets `pinputFileNow` to NULL, and the scanner frees its input buffer; `yyerror` then reads `pinputFileNow->line_num` and prints `yytext`. The report shows in `gdb` that `pinputFileNow` and the scanner's `yy_current_buffer` are both NULL at the crash. When no input file is open, the patched `yyerror` prints ` at end of input` and returns; it reads neither `yytext`, which no longer holds input text at that point, nor the line buffer. |
| Result with the patch | The same commands print `ERROR: syntax error` and ` at end of input`; with `on error break` the startup ends with status 2 and `iocInit` does not run. |
| Tested | EPICS base R7.0.10 with the carry patches, on Debian 13 with GCC 14.2.0 and on Rocky Linux 8.10 with GCC 8.5.0, 2026-10-04. |
| Upstream | The read was added by commit `f9e53dded658b21bbf93155766fe34085ec47099`, "show buffered line along with DB parse error", first released in R7.0.9; the `7.0` branch held the same code on 2026-10-04. R7.0.8 and earlier do not have it. The report states that R7.0.9, R7.0.10, R7.0.11 and the `7.0` tip crash on Debian 13 with GCC 14.2.0 in `softIoc`, `softIocPVA` and, linked against R7.0.10, `softIocPVX` of PVXS 1.5.2, and that R7.0.8.1 prints the error and exits with status 2. Reported upstream as `epics-base/epics-base#1033`; R7.0.11 (published 2026-10-27) and the `7.0` branch tip `c277e97` still held the same code on 2026-10-31. The patch can be dropped when a base release runs the Reproduction without a segmentation fault. |

### 7.0.10-site02-dbstatic-device-menu

`7.0.10-site02-dbstatic-device-menu.p0.patch` changes the field-name
suggestion of `dbRecordField` in
`modules/database/src/ioc/dbStatic/dbLexRoutines.c`.

| Item | Content |
| :-- | :-- |
| Case | A database file sets a field that the record type does not have, on a record type that has no `device()` entries (`aSub`, `calc`, `compress`, `dfanout`, `fanout`, `permissive`, `sel`, `seq`, `state`, `sub`), with a value that is not empty and a field name that has a non-zero similarity to `DTYP` in the suggestion (`XYZ` does on all ten types, `NOFIELD` does not; `INP` does on eight, not on `compress`, which has an `INP` field, nor on `dfanout`, where the loader maps `INP` to its `DOL` field before it builds the suggestion); for example `record(calc, "x") { field(INP, "@x") }`. Loading a record whose name already exists with another record type is one way to reach the same code, not a requirement. |
| Effect without the patch | `softIoc` and `softIocPVX` print the loader errors and end with a segmentation fault, status 139, in `dbRecordField` at `dbLexRoutines.c:1345`. `softIocPVA` ends the same way. |
| Reproduction | Write `record(calc, "T:X") {}` to `a.db` and `record(ai, "T:X") { field(INP, "@x") }` to `b.db`, write `dbLoadRecords("a.db")` and `dbLoadRecords("b.db")` to `x.cmd`, and run `iocsh.bash x.cmd < /dev/null`. One record is enough: `record(calc, "x") { field(INP, "@x") }` in `x.db`, run as `softIoc -D <base>/dbd/softIoc.dbd -d x.db < /dev/null`, ends with the same fault without the patch. |
| Change | The suggestion walks the fields of the record type of the record being defined, or of the existing record type when the name was already defined with another one. For the device type field of a record type without device support the device menu is NULL; the patch takes no choices from a missing menu instead of reading it. `dbGetDeviceMenu()` creates no menu for a record type without `device()` entries, so the `ftPvt` of its `DTYP` field stays NULL. The suggestion first applies the list of commonly confused field names (`dbFieldConfusionMap`, for example `INP` to `DOL`); only when that list gives no field of the type does it rate the fields by `epicsStrSimilarity`, and reaches the device menu of `DTYP`. |
| Result with the patch | The same commands print the loader errors and `Failed to load` and end without a fault; the messages of the cases that did not fault are unchanged. |
| Tested | EPICS base R7.0.10 with the carry patches, on Debian 13 with GCC 14.2.0 and on Rocky Linux 8.10 with GCC 8.5.0, 2026-10-06. |
| Upstream | The `7.0` branch held the same code on 2026-10-05. The fault was introduced by commit `54ca2cb595ef736c2f8f958bff72fb13efc82f64`, "support menus and devsups" (committed 2025-10-08), first released in R7.0.10; the field-name suggestion itself is in R7.0.8 and later. The report states that R7.0.10, R7.0.11 and the `7.0` tip crash in `softIoc`, `softIocPVA` and `softIocPVX` on Debian 13 with GCC 14.2.0, and that R7.0.9 prints the hint and exits with status 2. Reported upstream as `epics-base/epics-base#1034`; R7.0.11 (published 2026-10-27) and the `7.0` branch tip `c277e97` still held the same code on 2026-10-31. On 2026-11-02 the upstream maintainer opened epics-base/epics-base#1035, a pull request against `7.0` that fixes #1034 differently: it ends the suggestion with `S_stdlib_noConversion` when the field has no `ftPvt`, before the menu is read. The patch can be dropped when a base release runs the Reproduction without a segmentation fault, whether by that change or by a NULL check of the device menu. |

### 7.0.10-site03-lsi-udf

`7.0.10-site03-lsi-udf.p0.patch` changes `read_string` in
`modules/database/src/std/dev/devLsiSoft.c`.

| Item | Content |
| :-- | :-- |
| Case | A `lsi` record with `DTYP="Soft Channel"` reads a value from a link that is not a constant, for example `INP="raw.VAL$"` from another `lsi`. |
| Effect without the patch | The value, `LEN`, and `TIME` are updated and `STAT` and `SEVR` stay `NO_ALARM`, but `UDF` stays 1. A `lsi` raises no `UDF_ALARM`, so only a read of the `UDF` field shows it. The input record contract in `dbCommonInput.dbd.pod` says that the soft device support sets `UDF` to `FALSE` when the link returned a value, and the soft device supports of the other input records do, for example `devSiSoft.c` of `stringin`. |
| Reproduction | Load `record(lsi, "raw") {field(SIZV, "256")}` and `record(lsi, "public") {field(SIZV, "256") field(DTYP, "Soft Channel") field(INP, "raw.VAL$")}`, write a 63-character string to `raw.VAL$`, process `public`, and read `public.UDF`. |
| Change | After a read that returned a value from a link that is not a constant, `read_string` sets `UDF` to `FALSE`. The condition is the one of `read_stringin` in `devSiSoft.c` plus `prec->len`: `dbGetLinkLS()` returns 0 without touching the buffer or `LEN` when the link is not connected (`dbGetLinkLS()` in `dbLink.c`), where `dbGetLink()` returns -1 with a `LINK` alarm, so the `stringin` condition alone would also clear `UDF` for an unconnected CA link. |
| Result with the patch | `public.UDF` is 0 after the read; `LEN` stays 63 and `STAT` stays `NO_ALARM`. For a constant `INP`, no `INP`, and an unconnected CA link, `UDF` is 0, 1, and 1, the same values a `stringin` shows in the same IOC. |
| Tested | The comparison above with the base rebuilt once with every downstream patch reverted and once with all applied: EPICS base R7.0.10 on Debian 13 with GCC 14.2.0, and R7.0.11 on Debian 13 and on Rocky Linux 8.10 with GCC 8.5.0, 2026-10-27. In each run `public.UDF` is 1 without the patch and 0 with it; the four link cases above were run on Rocky Linux 8.10 with R7.0.11. `make patch` and `make patch.revert` return the source to the pinned state. |
| Upstream | `devLsiSoft.c` of R7.0.11 has no `UDF` handling either; its read path has never cleared `UDF` since the record type was added in 2012 (e01a42805), and the two other callers of `dbGetLinkLS()` in base, `lsoRecord.c` and the `lsi` simulation path, clear `UDF` on a zero return without the length guard. Reported as epics-base/epics-base#1031 on 2026-10-27, asking whether the behavior is intended; the patch stays until a base release settles it. Tracked as issue #112 of this repository. |

### 7.0.10-site04-makerpath-perl

`7.0.10-site04-makerpath-perl.p0.patch` adds `src/tools/makeRPath.pl`, points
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

## opcua 62e4918 site patches (2)

Each patch is applied by its own rule, `patch.opcua.disconnect-type-order.apply`
and then `patch.opcua.type-reload-cache.apply`. When the opcua pin moves, a rule
fails `make patch` wherever its patch does not apply to the changed source.

### opcua-disconnect-type-order

`opcua-disconnect-type-order.p0.patch` changes `devOpcuaSup/open62541/SessionOpen62541.cpp`.

| Item | Content |
| :-- | :-- |
| Case | An IOC with the opcua module at `fe20f08` and open62541 1.3.15 exits while a session is connected and has a monitored item whose value has a custom structure type. `SessionOpen62541::disconnect()` calls `clearCustomTypeDictionaries()`, which frees the member arrays of the custom type descriptions, and then `deleteAllSubscriptions()`, which still processes every response that arrives. The order exists since the upstream commit `4b7954f`, which added the call `deleteAllSubscriptions()`. |
| Effect without the patch | A data notification for such an item that arrives while the subscriptions are deleted makes `UA_Variant_clear` in `DataElementOpen62541Node::setIncomingData` read the freed type description, and the IOC can end with a segmentation fault in `clearStructure` (`ua_types.c`) of open62541. A notification for an item of a built-in type does no harm. |
| Reproduction | Consecutive runs of `examples/iocsh/tests/verify_fixture_opcua.bash`. On Rocky Linux 8.10, 3 of 30 runs ended with exit status 139 of the IOC and the same backtrace; on Debian 13, 30 of 30 ended with status 0 (2026-12-01). Under Valgrind 3.22.0 on Rocky Linux 8.10, 1 of 100 runs had a notification for the structure item in that window and reported invalid reads at `ua_types.c:1209` and `ua_types.c:1210` inside blocks that `clearCustomTypeDictionaries()` freed; 11 runs had notifications only for items of built-in types and no error (2026-12-02). Under Valgrind 3.24.0 on Debian 13, 100 runs without the patch had no notification for the structure item in that window, 8 of them had one for an item of a built-in type, and no run reported an error (2026-12-03); the fault was not observed on Debian 13. |
| Change | `clearCustomTypeDictionaries()` moves after `deleteAllSubscriptions()` and `UA_Client_disconnect(client)`, before `UA_Client_delete(client)`, with a comment that says why. Not covered: `clearCustomTypeDictionaries()` is also called when the connection becomes inactive and when the session state returns to created. The cached values keep their type pointers there too; this patch does not change them, and `opcua-type-reload-cache.p0.patch` below covers them. |
| Result with the patch | With the change applied to the source by hand, 30 of 30 runs on Rocky Linux 8.10 and 30 of 30 runs on Debian 13 ended with status 0 and without a core dump (2026-12-02). |
| Tested | The patch file applies to a fresh checkout of opcua `fe20f08` with `--fuzz=0`, before and after `opcua-CONFIG_OPCUA` (2026-12-03). The runs above used a module built from the changed source on both systems. With the patch applied by `make patch`, the module built on Debian 13 and Rocky Linux 8.10 and `examples/iocsh/tests/verify_fixture_opcua.bash` ran 30 times on each system: 30 of 30 runs ended with status 0 of the IOC and without a core dump (2026-12-03). Under Valgrind, with the patch applied by `make patch` and a trial trace added to the source, the test ran 100 times on Rocky Linux 8.10 (Valgrind 3.22.0) and 100 times on Debian 13 (Valgrind 3.24.0): every run ended with status 0 of the IOC, a notification for the structure item arrived while the subscriptions were deleted in 1 run on Rocky Linux 8.10 and in 4 runs on Debian 13, and no IOC process reported an error with a frame of opcua or open62541 (2026-12-03). The only errors reported were on Rocky Linux 8.10, in `read_history_range` of `libreadline.so.7.0` called from `iocsh.cpp` of EPICS Base. At the pin `62e4918` the file applies without offset in the order of `make patch`, reverts in reverse order with the other two patches and applies again with the same result, and the module cycle (`tools/module-check/cycle.bash opcua OPCUA`) passed on Debian 13 and Rocky Linux 8.10, and `examples/iocsh/tests/verify_fixture_opcua.bash` ran 30 times on each system with the three patches applied by `make patch`: 30 of 30 runs ended with status 0 of the IOC and without a core dump (2026-12-04). |
| Upstream | The `master` of `epics-modules/opcua` at `62e4918`, read on 2026-12-03, holds the unpatched order, as `fe20f08` does. No upstream submission is claimed. |

### opcua-type-reload-cache

`opcua-type-reload-cache.p0.patch` changes `devOpcuaSup/open62541/DataElementOpen62541.h`, `DataElementOpen62541Leaf.cpp`, `DataElementOpen62541Leaf.h`, `DataElementOpen62541Node.cpp`, `DataElementOpen62541Node.h`, `ItemOpen62541.cpp`, `ItemOpen62541.h` and `SessionOpen62541.cpp` in the same directory. It applies after `opcua-disconnect-type-order.p0.patch`.

| Item | Content |
| :-- | :-- |
| Case | An IOC with the opcua module at `fe20f08` and open62541 1.3.15 has a monitored item whose value has a custom structure type, and the server goes away and comes back while the IOC runs. When the connection is lost, `SessionOpen62541::clearCustomTypeDictionaries()` frees the member arrays of the custom type descriptions and clears the vector that holds them; after the reconnection `readCustomTypeDictionaries()` fills the vector again. The data elements of the item keep their cached value (`incomingData`, and the outgoing copy), which still points to the old descriptions. |
| Effect without the patch | The first data after the reconnection clears the old value in `DataElementOpen62541Node::setIncomingData` with whatever description now lies at the old address. When the server comes back with the same custom types, the description fits by chance. When its custom types changed, `clearStructure` (`ua_types.c`) of open62541 frees a pointer that is a string length, or reads a block that the vector freed when it grew, and the IOC can crash. |
| Reproduction | One IOC with the startup of the opcua fixture test, under Valgrind 3.22.0 on Rocky Linux 8.10, with `opcua-CONFIG_OPCUA` and `opcua-disconnect-type-order` applied: the simulation server is stopped and started again with a model whose structures differ. A new structure in the place of `"udtData"` gave `Invalid free()` in `clearStructure (ua_types.c:1213)` in 3 of 3 runs; 12 more structures in front of the others (21 to 33 custom types) gave invalid reads in `clearStructure` and `UA_Array_delete` inside a block freed by `std::vector<UA_DataType>` in 3 of 3 runs (2026-12-04). The same model, two structures swapped and 3 structures added in front gave no such error. |
| Change | A function `clearCachedData()` of the data elements clears the incoming and outgoing values of a node and of its children and resets the member map of a node; for a leaf it also drops the enum choices, which belong to the session. `ItemOpen62541::clearCachedData()` calls it on the root element under `dataTreeWriteLock` and clears the dirty flag, so a write that was not sent is dropped. `clearCustomTypeDictionaries()` calls it for every item of the session before it frees the descriptions, which covers the four callers: `disconnect()`, `connectionInactive()`, the return of the session state to created, and `readCustomTypeDictionaries()`. Not covered: updates already queued to a record that hold a copy of a value of a custom enum type. |
| Result with the patch | With this patch applied after the two others, the same two changed models gave no Valgrind error with a frame of opcua or open62541 in 3 of 3 runs each, and the IOC read the structure again after each reconnection; the same model, the two swapped structures, the 3 added structures, a server stopped with `SIGSTOP` (which calls `connectionInactive()`) and writes to a structure member during 20 server restarts gave none either (2026-12-04). |
| Tested | The patch file as made at `fe20f08`, before it was made again against `62e4918`, applies to a fresh checkout of opcua `fe20f08` with `--fuzz=0` after `opcua-CONFIG_OPCUA` and `opcua-disconnect-type-order`, the three patches revert in reverse order to a clean checkout and apply again with the same result, and `patch.opcua.type-reload-cache.make` writes the same file (2026-12-04). The runs above used the module built from the patched source on Rocky Linux 8.10 (2026-12-04). With the three patches applied by `make patch`, the module cycle (`tools/module-check/cycle.bash opcua OPCUA`) passed on Debian 13 and Rocky Linux 8.10, and `examples/iocsh/tests/verify_fixture_opcua.bash` ran 30 times on each system: 30 of 30 runs ended with status 0 of the IOC and without a core dump (2026-12-04). At the pin `62e4918` the file was made again with `patch.opcua.type-reload-cache.make`; after the two other patches it applies without offset and without a `.orig` backup, and the three patches revert in reverse order and apply again with the same result (2026-12-04). Under Valgrind 3.22.0 on Rocky Linux 8.10 at that pin, the cases `ins` and `add12` (3 runs each) reported no error of opcua or open62541 with the three patches, the only other errors being in `read_history_range` of `libreadline.so.7.0`, and the same cases (3 runs each) without this patch reported `Invalid free()` or invalid reads in `clearStructure` (2026-12-04). The module cycle passed on Debian 13 and Rocky Linux 8.10 at that pin, and the fixture test ran 30 times on each system with the three patches applied by `make patch`: 30 of 30 runs ended with status 0 of the IOC and without a core dump (2026-12-04). |
| Upstream | The `master` of `epics-modules/opcua` at `62e4918`, read on 2026-12-03, clears the custom types in the same places without clearing the cached item data. No upstream submission is claimed. |

## Local build patches

| File | Target | Purpose | Rule |
| :-- | :-- | :-- | :-- |
| `feed-core-libonly` | feed-core | build the library only; drop the unused bundled applications and their module references | `patch.feed-core.apply` |
| `QPC-dataonly` | QPC | strip the module references of the unbuilt `qpcApp` example IOC | `patch.QPC.apply` |
| `measComp-CONFIG_MEASCOMP` | measComp | install `cfg/CONFIG_MEASCOMP` so a consumer naming `MEASCOMP` inherits `ULDAQ_DIR` | `patch.measComp.apply` |
| `opcua-CONFIG_OPCUA` | opcua | in the installed cfg (`CONFIG_OPCUA@`), derive the open62541 lib and include paths from `OPEN62541` instead of separate placeholders | `patch.opcua.apply` |
| `StreamDevice-no-vxi11` | StreamDevice | asyn R4-46 gates vxi11 behind `DRV_VXI11`; drop the vxi11 registrar from the example `asynRegistrars.dbd` | `patch.StreamDevice.apply` |
| `mca-libnet` | mca | macOS only: build the Canberra (libnet) targets only when `DARWIN_NET_INSTALLED` is `YES` | `patch.mca.apply` (Darwin) |

Dormant history, not applied on the current pins: `pvxs-1.3.1` (its rule
block is commented out in [`configure/RULES_PATCH`](../configure/RULES_PATCH)).
