# PVXS 1.5.4 carry decision for EPICS-env

Decision date: 2026-12-21. The survey runs on the release `1.5.4`, the pin
that the item M36 moves pvxs to. The Maintainer selected three upstream commits
merged after `1.5.4` and kept two scored commits out. The item M36 moves the pin
in `configure/RELEASE` from `tags/1.5.3` to `tags/1.5.4` and adds the patches of
all three in the same change (D71, D75). The labels `M36`, `D71` and `D75` are
the item and the decisions of the work register,
[`milestone-441e2e0.md`](milestone-441e2e0.md). The stages and the rule named
here are those of
[the carry procedure](procedures/upstream-fix-carry-procedure.md).

## Source range

- Upstream: `https://github.com/mdavidsaver/pvxs`.
- Baseline `1.5.4`: `0512b148cd3537308eb83f87cdd2e8408eb48004`.
- Survey snapshot: `291e2d09ee296afc9dc0fb5c432f42dd87e095b2`, committer date
  2026-12-18T23:28:47Z (2026-12-18 15:28 PST); `gh api repos/mdavidsaver/pvxs/compare/1.5.4...master` reports 6 commits ahead.
- Latest release tag observed on 2026-12-21: `1.5.4`; no newer release tag.
- All commits below are upstream changes after the baseline, not local patches.
- A first run of the survey used the pin `tags/1.5.3` as the baseline and a
  range of 19 commits; the 13 commits of that range that the release `1.5.4`
  already holds are not part of this record, and its scores are not carried
  here, because the scores of runs with different membership are not combined.

## Selection funnel

| Stage | Count | Basis |
| --- | ---: | --- |
| Enumerated | 6 | Entire range `1.5.4...master` |
| Removed as exclusively documentation, CI or test | 1 | `291e2d0` (`.ci-local/abicheck.yml` and `.github/workflows/release.yml`) |
| Deferred at the applicability gate | 0 | Every commit applies alone and cumulatively on `1.5.4` |
| Scored | 5 | Every surviving commit |
| Met the rule | 3 | `70e3c0a`, `340fecb`, `1db6f24` |
| Added by Maintainer decision | 0 | none |
| Removed by Maintainer decision | 0 | none |
| Selected for carry | 3 | `70e3c0a`, `1db6f24`, `340fecb`, all carried by M36 |

The rule is `total >= 40 OR bug >= 5 OR safety >= 5 OR urgency >= 5` on the
per-axis median of five reviewers; it is a recommendation.

## Commits of the range

| Commit | Change | Classification | Total /80 | Outcome |
| --- | --- | --- | ---: | --- |
| `70e3c0a` | client: skip name servers that do not resolve | code | 42 | Carry, by M36 |
| `340fecb` | ioc: mitigate incomplete initialization of pvalink | code | 37 | Carry, by M36 |
| `1db6f24` | Demote empty address list from error to warning | code | 31 | Carry, by M36 |
| `d81ca89` | ioc: improve error messaging during iocInit | code | 29 | Not carried |
| `5c88079` | ioc: skip the slow `roles()` lookup when there is no ACF | code | 28 | Not carried |
| `291e2d0` | GHA: add abicheck | CI | none | Excluded at Stage 2 |

## Panel method

The panel is the one of [the Base record](base-carry-7.0.11.md): five fresh-context sub-agent
reviewers, the same eight axes from 0 to 10, per-axis medians summed in code,
and the same rule. The reviewers read the diffs from local copies of the patch
files made from the upstream commits and from `gh api`, which are the same
diffs.

### Median of five reviewers

| Commit | security | safety | bug | perf | ops | urgency | fit | locality | Total /80 | Rule basis |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| `70e3c0a` | 0 | 2 | 8 | 0 | 8 | 6 | 9 | 9 | 42 | total+bug+urgency |
| `340fecb` | 0 | 6 | 4 | 0 | 4 | 4 | 10 | 9 | 37 | safety |
| `1db6f24` | 0 | 0 | 6 | 0 | 6 | 4 | 7 | 8 | 31 | bug |
| `d81ca89` | 0 | 3 | 3 | 0 | 5 | 2 | 8 | 8 | 29 | none |
| `5c88079` | 0 | 1 | 2 | 6 | 5 | 3 | 6 | 5 | 28 | none |

## Dependencies and review findings

On a clean `1.5.4` clone every commit applies alone and cumulatively. The test
hunk of `1db6f24` applies alone only with fuzz 2, because the test addition of
`70e3c0a` is its context; the two patches are applied in the order `70e3c0a`,
`1db6f24`, which the numbering gives.

Run-time evidence on Base `R7.0.11` (local Debian 13 host, 2026-12-21T20:09Z to
20:18Z, 2026-12-21 12:09 to 12:18 PST; the second T6 row of M36 in
the register): `softIocPVX` of `1.5.4` with a record that has a pva link
aborts (status 134) on a malformed `EPICS_PVA_NAME_SERVERS` token and crashes
(status 139) on an `EPICS_PVA_ADDR_LIST` without a valid entry. `1.5.3`,
`master`, `1.5.4` with `70e3c0a` and `1db6f24`, and the same with `340fecb`
all start and print `All initialization complete`. `70e3c0a` is the fix of
the abort; `1db6f24` is the fix of the crash.

With `340fecb` alone on `1.5.4` (local Debian 13 host, 2026-12-22T06:50Z,
2026-12-21 22:50 PST; T7 of M36 in the register) the IOC with a pva link also
starts on an address list without a valid entry, while the abort on a malformed
name server token stays. `1db6f24` removes the cause of that crash, the exception
in the pvxs setup; `340fecb` guards the pva link when the setup failed for any reason.

Reviewer findings on the commits that are not carried: `5c88079` throws
`std::logic_error` from the `Credentials` constructor when `asActive` is false
and `interruptAccept` is not yet set, and the comment justifies the ordering
for Base 7.0.14 only, so a new failure path is possible on Base `7.0.11`.
`d81ca89` improves messages and swallows exceptions. Reviewers also noted that
`1db6f24` leaves `firsterr` assigned and unused in `parseAddresses` and that an
address list that cannot be resolved at all no longer raises an error, only a
warning.

## Decisions of the Maintainer

| Commit | Decision | Reason |
| --- | --- | --- |
| `70e3c0a` | Carry, by M36 (D71) | Rule on total, bug and urgency; fixes the abort above |
| `1db6f24` | Carry, by M36 (D71) | Rule on bug; fixes the crash above; the upstream issue `pvxs#239` is still open |
| `340fecb` | Carry, by M36 (D75) | Rule on safety |
| `d81ca89` | Not carried | Diagnostics, and it swallows exceptions |
| `5c88079` | Not carried | The added throw is not verified for Base `7.0.11` |

## Ordered apply-selection list

| Order | Commit | Patch file | Total /80 | Basis | Overlap with selected set |
| --- | --- | --- | ---: | --- | --- |
| 1 | `70e3c0a` | `1.5.4-01-70e3c0a-skip-unresolved-name-servers.p0.patch` | 42 | total, bug, urgency | `1db6f24` in `test/testconfig.cpp` |
| 2 | `1db6f24` | `1.5.4-02-1db6f24-empty-address-list-warning.p0.patch` | 31 | bug | `70e3c0a` in `test/testconfig.cpp` |
| 3 | `340fecb` | `1.5.4-03-340fecb-pvalink-null-lset.p0.patch` | 37 | safety | none |

The numbers depart from the upstream merge order, in which `340fecb` comes
before `1db6f24`: D71 fixed the numbers 01 and 02 before `340fecb` was adopted,
so it takes the next number. `340fecb` changes one file,
`ioc/pvalink_jlif.cpp`, which the other two do not change.

Each file is the complete `git diff --no-prefix` output of its commit. The change
that moves the pin adds the three files to `patch/` with their rows in
[the patch summary](../patch/README.md) and removes the two `1.5.3` carry
patches, whose commits are in `1.5.4`.

## Verification

Checks of the three patch files on the local Debian 13 host, 2026-12-22T06:50Z to
06:52Z (2026-12-21 22:50 to 22:52 PST), before the change was committed:

| Check | Observed result |
| --- | --- |
| Apply and revert with the make rules, in a clone that holds the change | `make patch.pvxs.commit.apply` names the three files in order; the revert leaves `git status` of `pvxs-src` empty; a second revert skips each file; the apply after it succeeds; every command ends with status 0, and no `.orig` or `.rej` file exists |
| Summary agreement | 3 files, 3 table rows, heading (3) |
| Upstream test `testconfig` | with the three patches 36 of 36 checks pass; with the test hunks only it aborts (status 134) |
| `softIocPVX`, five client settings, with and without a pva link record | with the three patches all ten runs end with status 0 and print `All initialization complete` |

Checks of commit `dc805a4`, which moves the pin, on the Debian 13 and Rocky Linux
8.10 test machines and in CI, 2026-12-22T07:17Z to 07:47Z (2026-12-21 23:17 to
23:47 PST; T2 to T6 of M36 in the register):

| Check | Observed result |
| --- | --- |
| Module cycle | the build with the three patches, the rebuild of ADCore, the consumers and the checks of the installed tree pass on both machines; the patch round trip passes on Debian 13 |
| `softIocPVX` and `pvxget` with malformed client settings | on both machines the ten IOC runs end with status 0 and print `All initialization complete`; the eight `pvxget` runs end at their timeout of 3 s without a signal |
| Whole loader suite | no failed check on either machine |
| CI | the six Linux workflows end with success; the macOS workflow fails only on `verify_fixture_seq_program`, which it also did before this change (D70) |

## Raw score appendix

These rows preserve all original integer values of the five reviewers, `r1`
to `r5`; every reviewer scored all five commits.

| Reviewer | Commit | security | safety | bug | perf | ops | urgency | fit | locality |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| r1 | 70e3c0a | 0 | 3 | 8 | 0 | 7 | 6 | 10 | 9 |
| r1 | 340fecb | 0 | 6 | 4 | 0 | 4 | 3 | 10 | 9 |
| r1 | 1db6f24 | 0 | 1 | 4 | 0 | 4 | 3 | 8 | 6 |
| r1 | d81ca89 | 0 | 4 | 3 | 0 | 5 | 2 | 8 | 8 |
| r1 | 5c88079 | 0 | 1 | 3 | 6 | 6 | 3 | 6 | 5 |
| r2 | 70e3c0a | 0 | 2 | 8 | 0 | 7 | 6 | 10 | 9 |
| r2 | 340fecb | 0 | 6 | 4 | 0 | 3 | 4 | 10 | 9 |
| r2 | 1db6f24 | 0 | 0 | 5 | 0 | 5 | 3 | 8 | 8 |
| r2 | d81ca89 | 0 | 3 | 3 | 0 | 5 | 2 | 9 | 7 |
| r2 | 5c88079 | 0 | 0 | 1 | 5 | 4 | 2 | 6 | 6 |
| r3 | 70e3c0a | 0 | 1 | 9 | 0 | 8 | 7 | 9 | 9 |
| r3 | 340fecb | 0 | 6 | 4 | 0 | 4 | 4 | 9 | 9 |
| r3 | 1db6f24 | 0 | 0 | 6 | 0 | 6 | 4 | 7 | 8 |
| r3 | d81ca89 | 0 | 3 | 3 | 0 | 5 | 3 | 8 | 7 |
| r3 | 5c88079 | 0 | 1 | 2 | 6 | 5 | 3 | 7 | 5 |
| r4 | 70e3c0a | 0 | 1 | 9 | 0 | 8 | 7 | 9 | 9 |
| r4 | 340fecb | 0 | 6 | 4 | 0 | 4 | 3 | 10 | 9 |
| r4 | 1db6f24 | 0 | 0 | 6 | 0 | 6 | 4 | 7 | 8 |
| r4 | d81ca89 | 0 | 3 | 3 | 0 | 4 | 2 | 9 | 8 |
| r4 | 5c88079 | 0 | 1 | 1 | 6 | 5 | 2 | 6 | 5 |
| r5 | 70e3c0a | 0 | 2 | 8 | 0 | 8 | 6 | 9 | 8 |
| r5 | 340fecb | 0 | 6 | 4 | 0 | 4 | 4 | 9 | 9 |
| r5 | 1db6f24 | 0 | 0 | 6 | 0 | 6 | 4 | 6 | 6 |
| r5 | d81ca89 | 0 | 3 | 3 | 0 | 5 | 3 | 8 | 8 |
| r5 | 5c88079 | 0 | 2 | 2 | 6 | 5 | 3 | 7 | 5 |
