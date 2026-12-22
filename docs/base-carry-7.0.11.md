# EPICS Base 7.0.11 carry decision for EPICS-env

Decision date: 2026-12-21. The Maintainer selected four upstream commits merged
after `R7.0.11` as carry patches and kept the other twelve scored commits out.
Of the two site patches that the carried commits overlap, one is retired and
one stays as it is. The source pin stays `tags/R7.0.11`. This record covers the
survey, the selection, the patch work and the checks of the candidate commit
`2bc8de7`. The labels `M43`, `T1` to `T4` and `D70` to `D75` are the item, its
checks and the decisions of the work register,
[`milestone-441e2e0.md`](milestone-441e2e0.md). The stages and the rule named here
are those of
[the carry procedure](procedures/upstream-fix-carry-procedure.md).

## Source range

- Upstream: `https://github.com/epics-base/epics-base`, branch `7.0`.
- Baseline `R7.0.11`: `9d60f8d0d383dd54a3f02695bfdfcb4fad29586d`.
- Survey snapshot: `70c074b456a4fc2015b8b71cef9df31f3fdc8781`, committer date
  2026-12-18T17:42:54Z (2026-12-18 09:42 PST); `gh api repos/epics-base/epics-base/compare/R7.0.11...7.0` reports 19 commits ahead.
- Latest release tag observed on 2026-12-21: `R7.0.11`; no newer release tag.
- All commits below are upstream changes after the baseline, not local patches.

## Selection funnel

| Stage | Count | Basis |
| --- | ---: | --- |
| Enumerated | 19 | Entire range `R7.0.11...7.0` |
| Removed as exclusively documentation, CI or comment | 3 | `92c97d0` (release notes and checklist), `425f104` (GitHub workflow), `e9b6948` (comments of `chfPlugin.h`; no non-comment line changed) |
| Deferred at the applicability gate | 0 | Commits that do not apply alone were scored with the commit they depend on |
| Scored | 16 | Every surviving commit, including the version bump and the submodule pointer |
| Met the rule | 5 | `8f182c0`, `70c074b`, `159430d`, `a25ba58`, `5225007` |
| Added by Maintainer decision | 0 | none |
| Removed by Maintainer decision | 1 | `5225007` |
| Selected for carry (Stage 6 list) | 4 | `a25ba58`, `159430d`, `8f182c0`, `70c074b` |

The rule is `total >= 40 OR bug >= 5 OR safety >= 5 OR urgency >= 5` on the
per-axis median of five reviewers; it is a recommendation. Eleven scored
commits did not meet it and were not carried.

## Commits of the range

| Commit | Change | Classification | Total /80 | Outcome |
| --- | --- | --- | ---: | --- |
| `8f182c0` | Fix crash if a record uses an unknown field and has no device support | code | 40 | Carry |
| `70c074b` | Fix IOC shell tab completion of record names | code | 38 | Carry: source hunk only |
| `159430d` | Fix possible stack overflows in `dbReportDeviceConfig` | code | 35 | Carry: commit as is, without the release note file |
| `a25ba58` | dbYacc `yyerror` avoids `*NULL` | code | 34 | Carry |
| `5225007` | db: local link test uses Create | code | 26 | Not carried: rule on bug 5 only |
| `851a4df` | RTEMS/score: allow overriding microseconds per tick | code, RTEMS | 19 | Not carried: RTEMS only |
| `2acd9ec` | RTEMS: allow a build-time file descriptor limit override | code, RTEMS | 19 | Not carried: RTEMS only |
| `473509a` | Fix `-rpath` when `FINAL_LOCATION` is used and `LINKER_USE_RPATH=YES` | build configuration | 18 | Not carried, see D73 below |
| `eae0024` | Add support for the loongarch64 architecture | build configuration | 17 | Not carried: target not supported |
| `937207f` | rsrv: add the `casmatch` command | feature with a refactor | 16 | Not carried |
| `317b919` | configure: add support for MVME5100 on RTEMS | build configuration, RTEMS | 16 | Not carried: RTEMS chain |
| `f72c17d` | Fix parallel build race in the RTEMS ppcboot `MUNCH_CMD` | build configuration, RTEMS | 13 | Not carried: RTEMS chain |
| `79f11a5` | configure: use compiler defaults for linux-loong64 | build configuration | 12 | Not carried: target not supported |
| `153b04c` | configure/os: fix include file name for common ppcboot config | build configuration, RTEMS | 12 | Not carried: RTEMS chain |
| `bc9c95f` | Update core version numbers after tagging | version bump | 9 | Not carried |
| `c277e97` | Update submodules | submodule pointer | 2 | Not carried: not applicable with `patch` |
| `92c97d0`, `425f104`, `e9b6948` | documentation, CI, comment | removed at Stage 2 | none | Excluded |

## Panel method

Five fresh-context reviewers assessed every full diff independently and did not
read one another's scores. They were sub-agents; separate contexts do not
imply different model families or statistical confidence. The reviewers
read the diffs from local copies of the patch files made from the upstream
commits and from `gh api`, which are the same diffs. Each axis is an integer
from 0 to 10: security (reduced remote exposure), safety (memory safety and
robustness), bug (functional correctness), perf (runtime performance), ops
(facility value), urgency (harm before the next bump), fit (baseline
applicability and regression surface), and locality (narrow impact scores
higher). The median was computed per axis in code and the medians summed. An
earlier run of the same survey did not score every surviving commit; its
scores are not carried here, because the scores of runs with different
membership are not combined.

### Median of five reviewers

| Commit | security | safety | bug | perf | ops | urgency | fit | locality | Total /80 | Rule basis |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `8f182c0` | 1 | 7 | 5 | 0 | 4 | 4 | 10 | 9 | 40 | total+bug+safety |
| `70c074b` | 0 | 7 | 6 | 0 | 4 | 4 | 8 | 9 | 38 | bug+safety |
| `159430d` | 2 | 7 | 3 | 0 | 3 | 4 | 8 | 8 | 35 | safety |
| `a25ba58` | 1 | 6 | 3 | 0 | 2 | 3 | 10 | 9 | 34 | safety |
| `5225007` | 0 | 3 | 5 | 0 | 3 | 3 | 7 | 5 | 26 | bug |
| `2acd9ec` | 0 | 0 | 0 | 0 | 0 | 0 | 9 | 10 | 19 | none |
| `851a4df` | 0 | 0 | 0 | 0 | 0 | 0 | 9 | 10 | 19 | none |
| `473509a` | 0 | 0 | 3 | 0 | 2 | 1 | 6 | 6 | 18 | none |
| `eae0024` | 0 | 0 | 0 | 0 | 0 | 0 | 8 | 9 | 17 | none |
| `317b919` | 0 | 0 | 0 | 0 | 0 | 0 | 7 | 9 | 16 | none |
| `937207f` | 0 | 1 | 0 | 0 | 4 | 1 | 5 | 5 | 16 | none |
| `f72c17d` | 0 | 0 | 1 | 0 | 0 | 0 | 3 | 9 | 13 | none |
| `153b04c` | 0 | 0 | 1 | 0 | 0 | 0 | 2 | 9 | 12 | none |
| `79f11a5` | 0 | 0 | 0 | 0 | 0 | 0 | 3 | 9 | 12 | none |
| `bc9c95f` | 0 | 0 | 0 | 0 | 0 | 0 | 6 | 3 | 9 | none |
| `c277e97` | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 2 | 2 | none |

## Dependencies and review findings

Apply checks on a clean `R7.0.11` clone, each commit alone and all of them
cumulatively in range order: every commit applies cumulatively except
`c277e97`, a submodule pointer that `patch` cannot apply. Three commits do not
apply alone and depend on earlier commits: `79f11a5` on `eae0024`
(loongarch64), `f72c17d` on `317b919`, and `153b04c` on `f72c17d` (the RTEMS
chain, in that order). A cumulative build of
`R7.0.11` with the 15 applicable commits ended with `make` status 0 and no
warning or error, with the patched files compiled. None of the dependent chains
is selected.

Reviewer findings on the selected commits:

- `159430d` changes the output format of `dbReportDeviceConfig` (a header line,
  a narrower DTYP column with an ellipsis, `cvt` on a second line). No file of
  this repository parses that output (`git grep`), and the Maintainer accepts
  the change. The upstream release note file `PR-930.md` is not carried.
- `a25ba58` and the site patch `7.0.11-site01-dbyacc-eof` overlap. `a25ba58`
  replaces the line number with -1 when `pinputFileNow` is NULL and leaves the
  `yytext` print path as it was; see the site patch section below.
- `70c074b` changes `dbCompleteRecord.cpp` and adds tests and a release note;
  only the source hunk is carried.

Reviewer findings on commits that are not carried: `5225007` has no test in the
commit and changes the link-initialization path of every CA link, with a
misleading comment after an early return; `f72c17d` leaves
`CONFIG.Common.RTEMS-mvme5100` including a file that does not exist until
`153b04c` repairs it; `bc9c95f` would relabel the pinned `7.0.11` source as a
development snapshot.

## Decisions of the Maintainer

| Commit | Decision | Reason |
| --- | --- | --- |
| `8f182c0` | Carry | Rule on total, bug and safety |
| `70c074b` | Carry, source hunk only | Rule on bug and safety; tests and release note are not part of the fix |
| `159430d` | Carry as is | Rule on safety; output-format change accepted |
| `a25ba58` | Carry | Rule on safety; carried as upstream wrote it, beside `7.0.11-site01`, which stays |
| `5225007` | Not carried | Rule on bug 5 only; touches every CA link initialization and has no test in the commit; taken with the next Base release |
| `473509a` | Not carried | Changes only the `LINKER_USE_RPATH=YES` branch; this environment uses `ORIGIN`. The Maintainer expects a problem at the next Base release (D73): the commit edits `configure/os/CONFIG.Common.linuxCommon`, which runs `$(MAKERPATH)`, the tool that site patch `7.0.11-site04` replaces through `configure/CONFIG_BASE`; the two change no common file, and the next Base bump needs a re-examination and a thorough test of both together |
| `851a4df`, `2acd9ec` | Not carried | RTEMS only; not built in this environment |
| `937207f` | Not carried | New command with a refactor of the rsrv core |
| `eae0024`, `79f11a5` | Not carried | loongarch64 is not a supported target |
| `317b919`, `f72c17d`, `153b04c` | Not carried | RTEMS chain; not a supported target |
| `bc9c95f` | Not carried | Version bump |
| `c277e97` | Not carried | Submodule pointer; not applicable with `patch` |

## Site patches that the carried commits duplicate

Where an adopted upstream commit carries the same fix as a site patch, the site
patch is retired, or kept as it is when the upstream commit does not cover all
of it, and the carry patch stays as upstream wrote it (D72).

- `7.0.11-site02-dbstatic-device-menu` is retired. Its fix is `8f182c0`; a
  reproduction (`calc` record, then an `ai` record with `INP`) ends without a
  crash on the build that carries `8f182c0`. Its number is not reused (D74).
- `7.0.11-site01-dbyacc-eof` stays. An executed reproduction (`recordtype(x) {`
  in `x.dbd`) shows that `a25ba58` without the site patch exits with status 0
  but prints `at or before` followed by garbage read from a freed scanner
  buffer, and with the site patch prints `ERROR: syntax error` and ` at end of
  input` without garbage. The drop condition in `patch/README.md` names this
  case.
- `7.0.11-site03` and `7.0.11-site04` are unchanged. The next free site number
  for Base is `site06`, because `site05` is the Darwin patch (D74).

## Ordered apply-selection list

| Order | Commit | Patch file | Total /80 | Basis | Overlap with selected set |
| --- | --- | --- | ---: | --- | --- |
| 1 | `a25ba58` | `7.0.11-01-a25ba58-dbyacc-yyerror-null.p0.patch` | 34 | safety | none |
| 2 | `159430d` | `7.0.11-02-159430d-dbreportdeviceconfig-overflow.p0.patch` | 35 | safety | none |
| 3 | `8f182c0` | `7.0.11-03-8f182c0-unknown-field-no-devsup.p0.patch` | 40 | total, bug, safety | none |
| 4 | `70c074b` | `7.0.11-04-70c074b-tab-completion.p0.patch` | 38 | bug, safety | none |

Each of the four changes a different file. Outside the list, `7.0.11-01` and the
site patch `7.0.11-site01` both change `dbYacc.y`; the site patch applies after it.

The numbers follow the merge order of the commits in the range. Each file is
the `git diff --no-prefix` output of the commit, limited as the table of
decisions says. The family glob `$(SRC_VER_BASE)-*.p0.patch` picks them
up before the site patches in the C-locale sort order, so the apply order is
`01 02 03 04 site01 site03 site04`; the Darwin patch is in `patch/darwin/`.
[The patch summary](../patch/README.md) has one row per file. Re-examine all
four at the next Base pin change; a commit that the new release holds is
removed with its row.

## Verification

Checks of the candidate commit `2bc8de7f239dbe33595e9d94edaf5fc8f508572b`
(M43 / T1 to T4):

| Check | Observed result |
| --- | --- |
| Patch round trip (T1), 2026-12-22T00:50Z to 00:54Z (2026-12-21 16:50 to 16:54 PST), fresh clone on the local Debian 13 host | `make init`, `make patch`, `make patch.revert`, a second `make patch` and a second `make patch.revert` end with status 0; seven Base `Patching` lines in the order above, identical in both applies; no `.orig` or `.rej`; `git status` of `epics-base-src` and `pvxs-src` empty after the revert |
| Summary agreement (T2), local checkout | Base carry: 4 files, 4 table rows, heading (4); Base site: 3 files, 3 subsections, heading (3); the pvxs track is unchanged |
| Module checks (T3), fresh checkout of the candidate on the Debian 13 and the Rocky Linux 8.10 test machines | `guest-baseline.bash` ends with `BUILD-END rc=0` on both (2026-12-22T01:22:01Z and 01:20:02Z; 2026-12-21 17:22 and 17:20 PST); `make exist LEVEL=1`, `make check.deps` and `make check.env` end with status 0; the whole loader suite runs 17 scripts on both with `run_all rc=0` and `FAIL lines: 0`, including `verify_make_rules` with `ok=33 fail=0` (2026-12-22T02:12:41Z to 02:29:42Z; 2026-12-21 18:12 to 18:29 PST) |
| CI (T4), commit `2bc8de7`, 2026-12-22T00:47Z (2026-12-21 16:47 PST) | The six OS workflows (Debian 12, Debian 13, Rocky 8, Rocky 10, Ubuntu 24.04, Ubuntu 26.04), `Linter Run` and `Deploy Docs` end with success. `macOS installed IOC` ends with failure: every check passes except `verify_fixture_seq_program` (`ok=6 fail=1`), the failure that D70 records for the sequencer move (M42) |

The CI failure of the macOS workflow is not a result of the Base patches: the
same check failed in the run of `cfb4f54`, the sequencer move, which does not
hold them. Its cause is looked for on a Mac (D70). The Linux modules and the
loader suite pass with the same sequencer fixture.

Run-time effect of the carried fixes, from a Base `R7.0.11` build without patches
and one with the seven Base patches, on the local Debian 13 host
(2026-12-22T05:50Z to 06:01Z, 2026-12-21 21:50 to 22:01 PST):

| Commit | Input | Without the patches | With the patches |
| --- | --- | --- | --- |
| `a25ba58`, with `7.0.11-site01` | a `.dbd` and a `.db` file that end inside an open construct | status 139 | prints ` at end of input`, no fault |
| `159430d` | `dbReportDeviceConfig` with a DTYP choice of 300 characters | status 139 | prints the shortened choice, status 0 |
| `8f182c0` | a field that the record type lacks, on each of the ten record types without device support | status 139 | prints the loader errors, status 2 |
| `70c074b` | the upstream test `dbCompleteRecordTest`, added to both builds | status 139 | 13 of 13 checks pass |

`make runtests` of Base ends with status 0 on the build with the patches. This
comparison was not run on Rocky Linux 8.10. The upstream tests of the commits are
not part of the patches.

## Raw score appendix

These rows preserve all original integer values of the five reviewers, `r1`
to `r5`; every reviewer scored all 16 commits. The median table above follows
from them by axis.

| Reviewer | Commit | security | safety | bug | perf | ops | urgency | fit | locality |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| r1 | 8f182c0 | 1 | 7 | 4 | 0 | 3 | 4 | 10 | 9 |
| r1 | 70c074b | 1 | 7 | 6 | 0 | 4 | 4 | 8 | 9 |
| r1 | 159430d | 2 | 8 | 3 | 0 | 3 | 5 | 8 | 8 |
| r1 | a25ba58 | 1 | 6 | 2 | 0 | 2 | 3 | 10 | 9 |
| r1 | 5225007 | 0 | 3 | 5 | 0 | 3 | 3 | 8 | 5 |
| r1 | 2acd9ec | 0 | 0 | 0 | 0 | 0 | 0 | 10 | 10 |
| r1 | 851a4df | 0 | 0 | 0 | 0 | 0 | 0 | 10 | 10 |
| r1 | 473509a | 0 | 0 | 2 | 0 | 1 | 0 | 7 | 6 |
| r1 | eae0024 | 0 | 0 | 0 | 0 | 0 | 0 | 7 | 8 |
| r1 | 317b919 | 0 | 1 | 0 | 0 | 0 | 0 | 7 | 8 |
| r1 | 937207f | 0 | 1 | 0 | 0 | 5 | 1 | 6 | 5 |
| r1 | f72c17d | 0 | 0 | 2 | 0 | 0 | 0 | 3 | 8 |
| r1 | 153b04c | 0 | 0 | 1 | 0 | 0 | 0 | 3 | 9 |
| r1 | 79f11a5 | 0 | 0 | 0 | 0 | 0 | 0 | 3 | 8 |
| r1 | bc9c95f | 0 | 0 | 0 | 0 | 0 | 0 | 6 | 3 |
| r1 | c277e97 | 1 | 0 | 1 | 0 | 1 | 0 | 0 | 5 |
| r2 | 8f182c0 | 0 | 8 | 6 | 0 | 4 | 6 | 10 | 9 |
| r2 | 70c074b | 0 | 6 | 5 | 0 | 4 | 4 | 10 | 10 |
| r2 | 159430d | 1 | 7 | 3 | 0 | 4 | 4 | 8 | 8 |
| r2 | a25ba58 | 0 | 6 | 3 | 0 | 2 | 3 | 10 | 10 |
| r2 | 5225007 | 0 | 3 | 5 | 0 | 3 | 3 | 8 | 6 |
| r2 | 2acd9ec | 0 | 0 | 0 | 0 | 0 | 0 | 10 | 10 |
| r2 | 851a4df | 0 | 0 | 0 | 0 | 0 | 0 | 10 | 10 |
| r2 | 473509a | 0 | 0 | 5 | 0 | 5 | 3 | 7 | 5 |
| r2 | eae0024 | 0 | 0 | 0 | 0 | 0 | 0 | 7 | 9 |
| r2 | 317b919 | 0 | 0 | 0 | 0 | 0 | 0 | 6 | 9 |
| r2 | 937207f | 0 | 0 | 0 | 0 | 4 | 1 | 6 | 6 |
| r2 | f72c17d | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 9 |
| r2 | 153b04c | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 9 |
| r2 | 79f11a5 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 9 |
| r2 | bc9c95f | 0 | 0 | 0 | 0 | 0 | 0 | 2 | 3 |
| r2 | c277e97 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 2 |
| r3 | 8f182c0 | 2 | 7 | 5 | 0 | 5 | 5 | 10 | 9 |
| r3 | 70c074b | 0 | 6 | 6 | 0 | 5 | 4 | 8 | 8 |
| r3 | 159430d | 2 | 7 | 3 | 0 | 3 | 3 | 7 | 7 |
| r3 | a25ba58 | 1 | 6 | 3 | 0 | 3 | 3 | 10 | 9 |
| r3 | 5225007 | 0 | 3 | 4 | 0 | 3 | 2 | 7 | 5 |
| r3 | 2acd9ec | 0 | 0 | 0 | 0 | 0 | 0 | 9 | 9 |
| r3 | 851a4df | 0 | 0 | 0 | 0 | 0 | 0 | 9 | 9 |
| r3 | 473509a | 0 | 0 | 4 | 0 | 5 | 3 | 6 | 4 |
| r3 | eae0024 | 0 | 0 | 0 | 0 | 0 | 0 | 8 | 9 |
| r3 | 317b919 | 0 | 0 | 0 | 0 | 0 | 0 | 6 | 9 |
| r3 | 937207f | 0 | 1 | 0 | 0 | 4 | 1 | 5 | 5 |
| r3 | f72c17d | 0 | 0 | 1 | 0 | 0 | 0 | 2 | 9 |
| r3 | 153b04c | 0 | 0 | 1 | 0 | 0 | 0 | 2 | 9 |
| r3 | 79f11a5 | 0 | 0 | 0 | 0 | 0 | 0 | 2 | 9 |
| r3 | bc9c95f | 0 | 0 | 0 | 0 | 0 | 0 | 5 | 2 |
| r3 | c277e97 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| r4 | 8f182c0 | 1 | 6 | 5 | 0 | 3 | 4 | 8 | 9 |
| r4 | 70c074b | 1 | 7 | 6 | 0 | 5 | 4 | 8 | 8 |
| r4 | 159430d | 2 | 6 | 3 | 0 | 3 | 3 | 7 | 8 |
| r4 | a25ba58 | 1 | 5 | 3 | 0 | 2 | 3 | 8 | 9 |
| r4 | 5225007 | 0 | 3 | 4 | 1 | 4 | 3 | 6 | 3 |
| r4 | 2acd9ec | 0 | 0 | 0 | 0 | 0 | 0 | 8 | 10 |
| r4 | 851a4df | 0 | 0 | 0 | 0 | 0 | 0 | 9 | 10 |
| r4 | 473509a | 0 | 0 | 3 | 0 | 2 | 1 | 6 | 8 |
| r4 | eae0024 | 0 | 0 | 0 | 0 | 0 | 0 | 8 | 10 |
| r4 | 317b919 | 0 | 0 | 0 | 0 | 0 | 0 | 8 | 10 |
| r4 | 937207f | 0 | 1 | 0 | 0 | 4 | 1 | 4 | 4 |
| r4 | f72c17d | 0 | 0 | 1 | 0 | 0 | 0 | 3 | 9 |
| r4 | 153b04c | 0 | 0 | 1 | 0 | 0 | 0 | 2 | 10 |
| r4 | 79f11a5 | 0 | 0 | 0 | 0 | 0 | 0 | 3 | 10 |
| r4 | bc9c95f | 0 | 0 | 0 | 0 | 0 | 0 | 7 | 3 |
| r4 | c277e97 | 1 | 1 | 1 | 0 | 1 | 1 | 0 | 2 |
| r5 | 8f182c0 | 1 | 7 | 6 | 0 | 4 | 4 | 9 | 9 |
| r5 | 70c074b | 0 | 8 | 6 | 0 | 4 | 4 | 8 | 9 |
| r5 | 159430d | 3 | 8 | 3 | 0 | 4 | 4 | 8 | 8 |
| r5 | a25ba58 | 1 | 6 | 4 | 0 | 3 | 3 | 10 | 9 |
| r5 | 5225007 | 0 | 3 | 5 | 1 | 4 | 3 | 6 | 5 |
| r5 | 2acd9ec | 0 | 0 | 1 | 0 | 0 | 0 | 9 | 10 |
| r5 | 851a4df | 0 | 0 | 1 | 0 | 0 | 0 | 9 | 10 |
| r5 | 473509a | 0 | 0 | 3 | 0 | 1 | 0 | 6 | 6 |
| r5 | eae0024 | 0 | 0 | 0 | 0 | 0 | 0 | 8 | 10 |
| r5 | 317b919 | 0 | 0 | 0 | 0 | 0 | 0 | 7 | 10 |
| r5 | 937207f | 0 | 1 | 0 | 0 | 4 | 1 | 5 | 6 |
| r5 | f72c17d | 0 | 0 | 2 | 0 | 0 | 0 | 3 | 10 |
| r5 | 153b04c | 0 | 0 | 2 | 0 | 0 | 0 | 2 | 10 |
| r5 | 79f11a5 | 0 | 0 | 0 | 0 | 0 | 0 | 3 | 10 |
| r5 | bc9c95f | 0 | 0 | 0 | 0 | 1 | 0 | 7 | 3 |
| r5 | c277e97 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 |
