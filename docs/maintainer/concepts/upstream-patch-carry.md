# Upstream patch carry

EPICS-env builds Experimental Physics and Industrial Control System (EPICS)
base and each module from a pinned upstream tag or commit. A downstream
patch is a patch file under `patch/` that EPICS-env applies to the cloned
source during the `patch` stage. A carry patch holds an upstream fix that
was merged after the pin. A site patch holds a fix for a bug in the module
itself that no upstream release contains yet. A local build patch adapts the build
of a module. The pin in `configure/RELEASE` stays unchanged; a downstream
patch and a version bump are separate changes.
[Carry an upstream fix as a patch](../procedures/carry-upstream-fix.md) adds a carry patch,
[Add a module site patch](../procedures/add-module-site-patch.md) adds a site patch to a module,
[Verify a fix against an installed tree](../procedures/verify-fix-against-installed-tree.md)
tests one, and
[Upstream patch targets](../../src/reference/make-targets.md#upstream-patch-targets)
lists the targets.

## Patch file families and names

The file name decides which target applies a patch and to which source tree:

| Family | File name | Apply target | Source tree |
| --- | --- | --- | --- |
| EPICS base carry, merged pull request | `<base_version>-pr<NNNN>-<slug>.p0.patch` | `patch.base.pr.apply` | `epics-base-src` |
| EPICS base carry, direct commit | `<base_version>-<NN>-<sha7>-<slug>.p0.patch` | `patch.base.pr.apply` | `epics-base-src` |
| pvxs carry | `<pvxs_version>-<NN>-<sha7>-<slug>.p0.patch` | `patch.pvxs.commit.apply` | `pvxs-src` |
| autosave carry | `<autosave_version>-<NN>-<sha7>-<slug>.p0.patch` | `patch.autosave.commit.apply` | `autosave-src` |
| linStat carry | `<linstat_version>-<NN>-<sha7>-<slug>.p0.patch` | `patch.linStat.commit.apply` | `linStat-src` |
| linStat site patch | `<linstat_version>-site<NN>-<slug>.p0.patch` | `patch.linStat.commit.apply` | `linStat-src` |
| lua site patch | `<lua_version>-site<NN>-<slug>.p0.patch` | `patch.lua.commit.apply` | `lua-src` |
| modbus carry | `<modbus_version>-<NN>-<sha7>-<slug>.p0.patch` | `patch.modbus.commit.apply` | `modbus-src` |
| sscan carry | `<sscan_version>-<NN>-<sha7>-<slug>.p0.patch` | `patch.sscan.commit.apply` | `sscan-src` |
| ADCore carry | `<adcore_version>-<NN>-<sha7>-<slug>.p0.patch` | `patch.ADCore.commit.apply` | `ADCore-src` |
| pyDevSup carry | `<pydevsup_version>-<NN>-<sha7>-<slug>.p0.patch` | `patch.pyDevSup.commit.apply` | `pyDevSup-src` |
| StreamDevice carry | `<stream_version>-<NN>-<sha7>-<slug>.p0.patch` | `patch.StreamDevice.commit.apply` | `StreamDevice-src` |
| EPICS base site patch | `<base_version>-site<NN>-<slug>.p0.patch` | `patch.base.pr.apply` | `epics-base-src` |
| Module site patch | `<module>-<slug>.p0.patch` | `patch.<name>.apply` | One module |
| Local build patch | `<module>-<slug>.p0.patch` | `patch.<name>.apply` | One module |

The placeholders in the names mean:

- `<base_version>`, `<pvxs_version>`, `<autosave_version>`, `<linstat_version>`,
  `<lua_version>`, `<modbus_version>`, `<sscan_version>`, `<adcore_version>`,
  `<pydevsup_version>` and `<stream_version>` are the values of `SRC_VER_BASE`,
  `SRC_VER_PVXS`, `SRC_VER_AUTOSAVE`, `SRC_VER_LINSTAT`, `SRC_VER_LUA`,
  `SRC_VER_MODBUS`,
  `SRC_VER_SSCAN`, `SRC_VER_ADCORE`, `SRC_VER_PYDEVSUP` and `SRC_VER_STREAM`,
  such as `7.0.11`, `1.5.4`, `6.0.0`, `df0f547`, `01aa7a1`, `3.5.0`, `ce9660c`, `ee039d2`,
  `2.1.0` and `2.8.26`.
- `<NNNN>` is the number of the upstream pull request (PR) that merged the
  fix, written with four digits.
- `<NN>` is a two-digit sequence number, and `<sha7>` is the first seven
  characters of the upstream commit.
- `<slug>` is a short description of the fix.

For the pins in `configure/RELEASE`, `patch/` holds four EPICS base carry
patches for `7.0.11`, which fix a crash of the database loader, a stack overflow of
`dbReportDeviceConfig`, a crash on an unknown field, and a crash of the tab completion of the IOC shell; the source of `7.0.11` holds every fix that was carried on `7.0.10`.
It also holds three pvxs carry patches for `1.5.4`, which skip a name server
that does not resolve, accept an address list without a valid entry with a warning,
and guard a pva link whose initialization did not complete. It also holds
two autosave carry patches for `6.0.0`, one linStat site patch for `df0f547`, one lua
site patch for `01aa7a1`, one sscan
carry patch for `ce9660c`, one ADCore carry patch for `ee039d2`, two pyDevSup carry patches for `2.1.0`, and one StreamDevice carry patch for `2.8.26`. A site patch
holds a fix for a bug in the module itself that no upstream release contains
yet, and its name has no pull request number and no commit. An EPICS base site
patch applies and reverts with the carry patches of EPICS base. There are four
EPICS base site patches. `7.0.11-site01-dbyacc-eof.p0.patch` keeps the database
loader from ending with a segmentation fault or reading a freed buffer when a
file ends inside an open construct. `7.0.11-site03-lsi-udf.p0.patch` clears the
undefined flag `UDF` of a `lsi` record that reads a value from a link.
`7.0.11-site04-makerpath-perl.p0.patch` replaces the one Python script of
EPICS base, `makeRPath.py`, with a Perl script, so a build needs no Python.
`darwin/7.0.11-site05-dylib-runpath.p0.patch` applies on macOS only and lets a
moved tree load its own libraries.
The module site patch
`StreamDevice-dbd-tab.p0.patch` indents three recipe lines of StreamDevice
with a tab. Without it the StreamDevice build leaves three dependency files
empty on EPICS base 7.0.10 and stops on 7.0.11. `patch/README.md` records each
case, the reproduction, and the tested versions.

## Version-anchored names that drop on a bump

The carry targets select their files with a pattern that starts with the
pinned version:

| Target | Pattern |
| --- | --- |
| `patch.base.pr.apply` | `patch/$(SRC_VER_BASE)-*.p0.patch`, on macOS also `patch/darwin/$(SRC_VER_BASE)-*.p0.patch` |
| `patch.pvxs.commit.apply` | `patch/$(SRC_VER_PVXS)-*.p0.patch` |
| `patch.autosave.commit.apply` | `patch/$(SRC_VER_AUTOSAVE)-*.p0.patch` |
| `patch.linStat.commit.apply` | `patch/$(SRC_VER_LINSTAT)-*.p0.patch` |
| `patch.lua.commit.apply` | `patch/$(SRC_VER_LUA)-*.p0.patch` |
| `patch.modbus.commit.apply` | `patch/$(SRC_VER_MODBUS)-*.p0.patch` |
| `patch.sscan.commit.apply` | `patch/$(SRC_VER_SSCAN)-*.p0.patch` |
| `patch.ADCore.commit.apply` | `patch/$(SRC_VER_ADCORE)-*.p0.patch` |
| `patch.pyDevSup.commit.apply` | `patch/$(SRC_VER_PYDEVSUP)-*.p0.patch` |
| `patch.StreamDevice.commit.apply` | `patch/$(SRC_VER_STREAM)-*.p0.patch` |

When the pin of EPICS base, pvxs, autosave, linStat, lua, modbus, sscan, ADCore, pyDevSup or StreamDevice moves to another version, its pattern
matches no file, and the whole set for that source, carry patches and site
patches, stops applying without a message. The two local StreamDevice patches
are the exception: they have their own rules, keep applying after a pin change
and fail `make patch` where the source differs. A local patch whose change the
new pin already contains can still apply without error, as
`StreamDevice-dbd-tab` does against `f473f4d6`, and is then dropped by hand.
Every downstream patch then
needs a review against the release that the pin names. A patch that stays
moves to the name of the new version, and a patch never reaches a version
it was not written for.

The hyphen after the version keeps the carry pattern apart from the files
of the earlier form `<version>.base.p0.patch`, which no target reads. The
pvxs pattern `1.5.4-*` also never matches the file `pvxs-1.3.1.p0.patch`.

## Sorted apply and exact reverse revert

A carry target applies its files in the sorted order of their names, and the
matching revert target removes them in the exact reverse order. Patches that
touch the same file then apply and revert against the source state each one
expects.

Revert targets classify each whole patch with noninteractive dry-runs.
They skip confirmed unapplied patches and reverse confirmed applied patches.
Conflicts, partial application, required-input absence, and unresolved states
stop the invocation; earlier completed reversals remain in effect.

Later carry patches can depend on context from earlier patches. Classification
can prepare that context in a private copy of real source files, preserving
the original tree. For supported single-hunk static C function patches, it
also checks the named function to distinguish similar code in other functions.
Private hunk search positions follow that function when independent source
edits move it. Patch contents must match inside the function; an absent or
duplicate function leaves the state unresolved. A line that ends with a
semicolon is a declaration of the function and does not count as a second
definition.

Sorting compares names as text. Within the EPICS base set, the two-digit
commit form sorts before the pull request form, because a digit sorts before
`p`. A set that holds both forms therefore applies its commit form patches first,
followed by the pull request patches in ascending number. A site patch named
`<base_version>-site<NN>-<slug>.p0.patch` sorts after both, because `s`
sorts after `p`: it applies on top of the upstream fixes and reverts first.
A site patch that must apply before the pull request patches takes the name
`<base_version>-<NN>-site-<slug>.p0.patch` instead, with a sequence number
that places it among the two-digit names.

Each file goes through `tools/apply_patch.bash apply <source_tree> <patch>`,
and each revert goes through `tools/revert_patch.bash`. Both tools try the
patch in both directions with `patch --dry-run` before they change a file.
The carry targets stop at the first file that fails, so a later success cannot
hide an earlier failure. Neither tool leaves an `.orig` backup file when a
patch applies at an offset.

Both directions can run again on the same source. An apply target says
`Already applied` for a patch that the source carries, changes nothing, and
applies only the patches that are missing, for example one that was added to
the set. A revert target skips a patch that the source does not carry. Both end
with status 0.

A tool that cannot tell whether the source carries a patch stops with status 3
before it changes a file, and no `.rej` file is left. Make reports `Error 3` for
an apply target and `Error 1` for the revert target of a family.
This happens when the source does not match the patch in either direction, and
when only a part of a patch is applied. It also happens at a second apply of a
patch whose lines a later patch of the same family changes. No patch of the
present pins does that, so `make patch` can run twice.
To apply the whole set again, run `make patch.revert` and then `make patch`.

A partly applied patch stops the revert as well. The message of the tool names
the source tree and the patch. Put each file that the patch changes back to the
pin with `git -C <source_tree> checkout -- <file>`, remove each file that the
patch creates (its `---` line in the patch is `/dev/null`), and run
`make patch.revert` and `make patch` again.

The `patch` aggregate applies every family in a fixed order, and
`patch.revert` lists the same targets in the exact reverse order:

1. `patch.base.pr.apply`
2. `patch.mca.apply`
3. `patch.measComp.apply`
4. `patch.opcua.apply`
5. `patch.feed-core.apply`
6. `patch.QPC.apply`
7. `patch.pvxs.commit.apply`
8. `patch.autosave.commit.apply`
9. `patch.linStat.commit.apply`
10. `patch.lua.commit.apply`
11. `patch.modbus.commit.apply`
12. `patch.sscan.commit.apply`
13. `patch.ADCore.commit.apply`
14. `patch.pyDevSup.commit.apply`
15. `patch.StreamDevice.commit.apply`
16. `patch.StreamDevice.apply`
17. `patch.StreamDevice.dbd-tab.apply`
18. `patch.pcas.check-client-ip.apply`
19. `patch.opcua.missing-member.apply`

## Module patches with their own target

A module patch, site or local build, has no version in its name, and one
dedicated target pair applies and reverts it. It keeps applying after the
module pin changes, until it fails to apply to the changed source and
`make patch` stops.

The module site patches are:

| File | Target | Change |
| --- | --- | --- |
| `StreamDevice-dbd-tab.p0.patch` | `patch.StreamDevice.dbd-tab` | Indents three dependency-file recipes of `src/Makefile` with a tab; without it the build leaves three dependency files empty on EPICS base 7.0.10 and stops on 7.0.11, which writes a `.dbd.d` file only when its recipe succeeds |
| `pcas-check-client-ip.p0.patch` | `patch.pcas.check-client-ip` | With the libCom switch `asCheckClientIP` set, gives the access rules of a PCAS server the peer address in place of the host name that the client claims |
| `opcua-missing-member.p0.patch` | `patch.opcua.missing-member` | Gives a record of a structure member that the server no longer has an INVALID alarm and refuses a write to it, in place of using the position that the member had |

The local build patches are:

| File | Target | Change |
| --- | --- | --- |
| `measComp-CONFIG_MEASCOMP.p0.patch` | `patch.measComp` | Installs `cfg/CONFIG_MEASCOMP`, so a module that names `MEASCOMP` inherits `ULDAQ_DIR` |
| `opcua-CONFIG_OPCUA.p0.patch` | `patch.opcua` | Derives the open62541 library and include directories from `OPEN62541` in the installed `CONFIG_OPCUA` |
| `darwin/opcua-version-header.p0.patch` | `patch.opcua.version-header` | On macOS, lets Base's expansion tool keep an identical version header at pin `v0.12.0`, so a repeat installation preserves the recorded dylib |
| `feed-core-libonly.p0.patch` | `patch.feed-core` | Trims the build to the library and drops the `busy`, `asyn`, and `autosave` references of the unused bundled application |
| `QPC-dataonly.p0.patch` | `patch.QPC` | Removes module references from the unbuilt example application `Makefile` |
| `StreamDevice-no-vxi11.p0.patch` | `patch.StreamDevice` | Removes the vxi11 driver registration, which asyn builds only with `DRV_VXI11=YES` |
| `mca-libnet.p0.patch` | `patch.mca` | Acts only on macOS; the target does nothing on Linux |

The `Target` column names the prefix of the `.apply`, `.revert`, and `.make`
targets.

The `feed-core` and `QPC` patches remove module references from `Makefile`
files that the module dependency audit `check.module-deps` reads. On the
current pins, the strict
audit passes in all four combinations: both patches applied, only `feed-core`
applied, only `QPC` applied, and neither applied. These patches define the
selected build content; passing the audit does not require them.
[Build and install verification gates](verification-gates.md#static-module-dependency-audit)
describes that audit.

## Patch file format

Every patch file is a unified diff with no path prefix, the form that
`git diff --no-prefix` writes. Paths in the file start at the top of the
source tree, such as `modules/database/src/std/rec/mbbiRecord.c` for EPICS
base, and the `-p0` option applies them from there. The `.p0.patch` suffix
marks this format.

The `.make` targets write a patch from the current changes in a source tree:

- `patch.<name>.make` writes the patch of one module, site or local build,
  from the current changes in its source tree, limited for most modules to
  the files that patch covers.

No make target writes the carry patch files of EPICS base, pvxs, autosave,
linStat, lua, modbus, sscan, ADCore, pyDevSup or StreamDevice, or an EPICS base site patch. An EPICS base site patch is written by hand as the
`git diff --no-prefix` output for the files of the fix alone. When a patch that applies earlier changes one
of those files, take the difference against the file with that patch
applied.

## Inactive patch files

Some files under `patch/` match no active target on a Linux build of the
pinned versions:

| File | Why it does not apply |
| --- | --- |
| `pvxs-1.3.1.p0.patch` | No active target names it, and the pvxs carry pattern does not match it |
| `mca-libnet.p0.patch` | Its targets act only on macOS |
| `darwin/7.0.11-site05-dylib-runpath.p0.patch` | The EPICS base pattern takes the files of `darwin/` only on macOS |
| `darwin/opcua-version-header.p0.patch` | Its targets exist only on macOS |
| `darwin/open62541-vendor-record.patch` | No make target names it; `scripts/install-macos.bash` applies it on macOS |
