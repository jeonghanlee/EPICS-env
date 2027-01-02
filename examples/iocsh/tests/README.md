# Loader Verification Suite

Scripts that check the `iocsh.bash` loader against one installed tree: the
installation and metadata, the directive forms, the dependency graph, the
refusals, the ELF inspection, the shell lifecycle, the development loader
`dev_iocsh.bash`, and the four example fixtures under `examples/iocsh/`. The repository maintainer guide
[Run the loader verification suite](../../../docs/maintainer/procedures/run-loader-verification-suite.md)
lists the prerequisites and the steps that build a candidate installation.

## Darwin coverage

Run the same `run_all.bash` command after the
[macOS prerequisites](../../../docs/maintainer/procedures/run-loader-verification-suite.md#native-macos).
Use a dedicated checkout and install location. The default set contains
the 32 active pins in the distribution. Each row describes the Darwin check.

| Entries | Darwin evidence |
| --- | --- |
| `verify_install_metadata` | Effective source pins, metadata, artifacts and native CPU UUIDs, followed by repeated installs. |
| `verify_directives`, `verify_dependency_graph` | All 18 directive forms using pcas, dependency order, and libraries mapped by a running IOC with every active module. |
| `verify_minimal_example`, `verify_relocated_tree` | CA reads and writes the tutorial busy record. After moving an APFS copy to a path with a space, the test checks the live IOC's busy, opcua and vendor open62541 libraries. Removing the copy's vendor directory must fail both the dependency check and loader preflight. |
| `verify_fixture_tc32sim`, `verify_readme_update_command` | Real TCP simulator, 32 temperatures, CA and PVA, autosave, caPutLog, and host PVs from iocStats. |
| `verify_fixture_ioc_demo`, `verify_fixture_opcua` | Training-device put/readback and offline alarm, then the pinned OPC UA server and IOC, secure session, restart and recovery. |
| `verify_multiple_versions`, `verify_resolved_paths`, `verify_make_rules` | A separate pcas v4.13.3 source build, exact selection, and publication and resolution of the default symlink in a private prefix. A running IOC retains its selected library after publication. |
| `verify_failure_diagnostics`, `verify_build_ids`, `verify_elf_inspection` | Missing versions and defaults, Mach-O UUIDs, static dependency resolution and runtime library paths including vendor open62541. |
| `verify_docs_and_tools`, `verify_shell_lifecycle` | Tutorial fixture contents, command locations, shell setup and reset, interactive IOC command and clean exit. |
| `verify_fixture_seq_program` | The sequencer program `delayDo` of the std module runs in an IOC and its state record follows it. |
| `verify_dev_loader`, `observe_truncated_library`, `verify_snmp3` | SKIP. The development loader is distributed on Linux. The fault observation tests the Linux ELF loader. The snmp3 module is built on Linux only. |

Native tests use `lsof`, `dwarfdump`, and the installed Mach-O inspector.
The Linux tests below also cover the interval before native exec using
`strace`, hide the build checkout during relocation, and exercise Linux
module build rules. The Darwin substitutions have the scope in the table.

## Linux run

```bash
IOCSH_TEST_TREE=<installed_tree> IOCSH_TEST_REPO=<repo> IOCSH_TEST_OUT=<log_dir> bash <repo>/examples/iocsh/tests/run_all.bash
```

| Variable | Meaning |
| --- | --- |
| `IOCSH_TEST_TREE` | Installed tree that holds `setEpicsEnv.bash`, such as `<install_location>/1.5.0/debian-13/7.0.11` |
| `IOCSH_TEST_REPO` | EPICS-env checkout the tree was built from; it holds `examples/iocsh` and the configuration |
| `IOCSH_TEST_OUT` | Directory for one log per script, `<script>.log` |
| `IOCSH_TEST_SITE_REPO` | Optional: the site module checkout whose modules are installed in the tree; `verify_install_metadata.bash` reads its pins and counts its modules with those of the EPICS-env checkout |

`run_all.bash` prints one line per script with its exit status and the
`SUMMARY ok=<n> fail=<m>` line of the script. Names given as arguments run
alone. The scripts modify the tree and the checkout, so run the suite on a
candidate installation and not on a tree in use:
`verify_multiple_versions.bash` builds and installs a second version of
linStat and asyn and replaces their source trees for a while;
`verify_make_rules.bash` uninstalls and rebuilds linStat, reverts and applies
the Base patches again, and truncates the installed `libasyn.so` for a while;
`verify_install_metadata.bash` repeats the installation;
`verify_resolved_paths.bash` changes the default link of linStat;
`verify_relocated_tree.bash` renames the installed tree and the checkout for
the duration of one IOC start; `verify_elf_inspection.bash` edits
`configure/CONFIG_MODS_IOCSH` and the measComp configuration of the checkout
and rebuilds StreamDevice, pmac, and measComp. Each restores what it changed
when it ends; after an interrupted run, check those places. `<log_dir>` must
be an absolute path without white space, outside the checkout and outside the
install location: the relocated-tree script renames both while it runs, the
install-metadata script compares the file lists of both before and after its
queries, and the tc32sim fixture refuses a path with white space. The rebuild
part of `verify_elf_inspection.bash` needs an install location without white
space, because the make rules pass that path without quotes. The scripts
name the architecture `linux-x86_64` and need an x86_64 host. They source
`<installed_tree>/setEpicsEnv.bash` themselves.

`run_all.bash` can run again on the same installation: each script restores
what it changed, and the counts below hold on every run. Earlier selected
script logs, scratch directories, and files displaced for a test move into
`<log_dir>/trash`. Six scripts copy the tree under `<log_dir>/copies`. One
whole run, with every script, lowered the free space of the volume of the log
directory by about 7.7 GB on Debian 13 and 9.9 GB on Rocky Linux 8.10 (the tree
copies, the run directory of the opcua fixture, the outside builds of
`verify_dev_loader.bash`, the logs and the trash), so the volume needs that
space free; the runner moves the copies into trash when the run ends,
whatever the results. Each move uses a unique UTC-stamped directory with `entry`
(the preserved artifact) and `source-path` (its original absolute path).
Trash remains for manual cleanup, consumes disk space, and is never pruned
by the suite. A failed move stops the script before it reuses the active
path. A module cycle of a release names
three scripts, `verify_install_metadata`, `verify_dependency_graph`, and
`verify_minimal_example`, and the fixture that loads the module; the other
scripts check the loader itself and run once per release, on the final tree.

## Scripts in their order

| Script | Checks |
| --- | --- |
| `verify_install_metadata.bash` | Read-only make queries, the metadata of every module against the effective pins, repeated installation |
| `verify_directives.bash` | The six directive forms for `m`, `mod`, and `module` |
| `verify_dependency_graph.bash` | Dependency order, entry mapping, library-only and data-only modules, every module in one IOC |
| `verify_minimal_example.bash` | The minimal example, its PVs and library maps |
| `verify_relocated_tree.bash` | A copied tree under a path with a space, with the original tree and checkout unavailable |
| `verify_fixture_tc32sim.bash` | The tc32sim fixture: startup, data path, monitoring, autosave, caPutLog |
| `verify_fixture_ioc_demo.bash` | The EPICS-IOC-Demo fixture |
| `verify_fixture_opcua.bash` | The opcua-IOC-demo fixture: the opcua-server-sim server built from source, the IOC of the simulator, the two libraries, values, server identity, timestamps, IOC restart, server stop and start |
| `verify_fixture_seq_program.bash` | The seq-program fixture: the sequencer program `delayDo` of the std module runs in an IOC, and its state record follows the program through idle, disable, and idle |
| `verify_snmp3.bash` | The snmp3 module: an IOC reads a value from the fixture agent of the module on the loopback address through the installed worker program, shows an alarm when the agent stops, and leaves no worker behind |
| `verify_multiple_versions.bash` | A second linStat and a second asyn through the shipped rules, exact and default selection, stale build identities |
| `verify_resolved_paths.bash` | A default link changed after resolution does not change the running startup |
| `verify_failure_diagnostics.bash` | The 35 refusal cases below |
| `verify_build_ids.bash` | The build-id comparison before a start, in a copy of the tree: the record, each injected fault, the exit statuses, the loader option and the vendor libraries |
| `verify_dev_loader.bash` | The development loader `dev_iocsh.bash` with builds outside the tree that the script makes under `<log_dir>` from the module sources of the checkout and from `devloaderDemo`: six starts, a load that fails inside the IOC, the show mode, the kept startup, the refusals, a library of another build in a copy of the tree, and the usage errors |
| `verify_elf_inspection.bash` | ELF classes, environment candidates, injected faults, a damaged DBD, truncated libraries, generator rejections |
| `verify_docs_and_tools.bash` | Syntax and ShellCheck of the tools and the documented examples |
| `verify_shell_lifecycle.bash` | Environment switching, reset, signals, terminal input, native errors |
| `verify_readme_update_command.bash` | The update command of the tc32sim README |
| `observe_truncated_library.bash` | Three cuts of a library; observation only |
| `verify_make_rules.bash` | The link rule on an uninstalled module, a truncated dependency library, the patch round trip |

`verify_resolved_paths.bash`, `verify_failure_diagnostics.bash`, and
`verify_elf_inspection.bash` use the second versions linStat 1.1.1 and asyn
66bafcd that `verify_multiple_versions.bash` installs, so that script runs
before them; a run of one of the three on a new tree names it first.
`common.bash` holds the shared functions; every script sources it.
`devloaderDemo` is the source of a support module with one device support
for the `ai` record, which `verify_dev_loader.bash` builds outside the tree as
a module that the tree does not hold.

## Expected results

The following counts are expected for the current suite with ShellCheck
installed. Historical run logs retain the counts of the suite revision used.

| Script | Passing checks, Debian 13 | Passing checks, Rocky Linux 8.10 |
| --- | --- | --- |
| `verify_install_metadata.bash` | 13 | 13 |
| `verify_directives.bash` | 15 | 15 |
| `verify_dependency_graph.bash` | 18 | 18 |
| `verify_relocated_tree.bash` | 7 | 7 |
| `verify_fixture_tc32sim.bash` | 24 | 24 |
| `verify_fixture_ioc_demo.bash` | 10 | 10 |
| `verify_fixture_opcua.bash` | 31 | 31 |
| `verify_fixture_seq_program.bash` | 7 | 7 |
| `verify_snmp3.bash` | 9 | 9 |
| `verify_multiple_versions.bash` | 25 | 25 |
| `verify_resolved_paths.bash` | 11 | 11 |
| `verify_failure_diagnostics.bash` | 37 | 37 |
| `verify_build_ids.bash` | 44 | 44 |
| `verify_dev_loader.bash` | 151 | 151 |
| `verify_elf_inspection.bash` | 31 | 31 |
| `verify_docs_and_tools.bash` | 6 | 6 |
| `verify_shell_lifecycle.bash` | 45 | 45 |
| `verify_make_rules.bash` | 40 | 40 |
| `verify_minimal_example.bash` | 3 | 3 |

`verify_docs_and_tools.bash` has six checks; a host without ShellCheck gives
one check fewer. Two scripts count no checks and are
judged by their output, which each log holds:

| Script | Expected output |
| --- | --- |
| `verify_readme_update_command.bash` | The line `32` before `ioc tc exit status 0` |
| `observe_truncated_library.bash` | Three lines `cut at <n>: softIocPVX status <s>`, in the order of a cut inside the last loadable segment, a cut behind it, and a cut near the end of the file; Debian 13 with glibc 2.41 gives 135, 0, 0 and Rocky Linux 8.10 with glibc 2.28 gives 0, 0, 0 |

The checks and the counts apply to the pins of the tree they were recorded
on, Base 7.0.11 with the versions of `configure/RELEASE`; a pin change adjusts
the scripts.

The log of `verify_minimal_example.bash` also holds the line
`records listed: 322` for the pins of release 1.5.0 (317 at the pins of
2026-10-05, when the suite was added). It is the same on every machine,
because the verifier counts the lines of the file that the `dbl` command of
the IOC writes. Under `suspicious lines` it holds `none` on a machine with
hwmon devices; on a machine without `/sys/class/hwmon` that section lists six
linStat error lines, which are not records.

## Refusal cases

`verify_failure_diagnostics.bash` runs each case in the show mode and in a
real start, and checks a nonzero status, the message, and that no IOC
launched. Syntax and graph cases use the candidate tree; file and metadata
cases edit a copy of the tree. The cases are the descriptions of the checks in
the log, in this order:

| # | Case | The message begins |
| --- | --- | --- |
| 1 | directive without a name | `<file>:<line>: Malformed module directive` |
| 2 | three arguments | `<file>:<line>: Malformed module directive` |
| 3 | quotes on one argument only | `<file>:<line>: Malformed module directive`, with the rule of quotes on both or neither |
| 4 | parenthesized without quotes | `<file>:<line>: Malformed module directive` |
| 5 | invalid character in the name | `<file>:<line>: Malformed module directive` |
| 6 | two startup files | `Specify at most one IOC startup file` |
| 7 | unknown option | `Unknown option: -x` |
| 8 | unreadable startup file | `Cannot read startup file: <path>` |
| 9 | unknown module | `Module <name> has no installed default link: <path> (<file>:<line>)` |
| 10 | version that is not installed | `Module <name> <version> is not installed under <modules> (<file>:<line>)` |
| 11 | direct version conflict | `Module version conflict: <name>` |
| 12 | transitive version conflict | `Requested: <version> at <module> <version> (<file>:<line>)` |
| 13 | transitive conflict, other order | `Requested: <version> at <file>:<line>` |
| 14 | missing metadata | `Module <name> <version> has no loader metadata: <path>. Install it with` |
| 15 | missing library file | `iocsh_elf.bash: Cannot read object: <path>`, then `ELF inspection could not run` |
| 16 | missing DBD file | `DBD of <name> <version> is missing` |
| 17 | one-file edit: added dependency | `Metadata of <name> <version> was changed after its generation` |
| 18 | one-file edit: macro | `Metadata of <name> <version> was changed after its generation` |
| 19 | one-file edit: cycle in a dependency | `Metadata of <name> <version> was changed after its generation` |
| 20 | missing digest | `Module <name> <version> has no metadata digest: <path>. Regenerate the metadata with make install` |
| 21 | format mismatch | `Unsupported metadata format in <path>: 2 (this wrapper reads format 1)` |
| 22 | architecture mismatch | `Module <name> <version> is built for <arch>, not <arch>` |
| 23 | Base version mismatch | `Module <name> <version> is built against Base <version>, not the selected Base <version>` |
| 24 | metadata names another module | `Metadata <path> names module <name>, not <name>` |
| 25 | metadata records another version | `Metadata <path> records version <version>, not <version>` |
| 26 | line without a separator | `Malformed metadata line in <path>` |
| 27 | unknown key | `Unknown metadata key in <path>: <key>` |
| 28 | entry outside the module | `Metadata <path> has an entry outside the module's` |
| 29 | repeated entry | `Metadata <path> repeats the entry` |
| 30 | missing macro | `Metadata <path> has no valid macro name` |
| 31 | malformed dependency | `Malformed dependency in <path>` |
| 32 | dependency cycle | `Dependency cycle at <name> (<chain>)` |
| 33 | recorded dependency that is not installed | `Module <name> <version> is not installed under <modules> (<chain>)` |
| 34 | pvxs version that is not installed | `Module pvxs <version> is not installed` |
| 35 | pvxs version other than the native one | `Module pvxs <version> is requested at <file>:<line>, but the native softIocPVX already provides pvxs <version>` |

`verify_elf_inspection.bash` provokes the refusals of the ELF inspection and of
the metadata generator. Each is a check of that script, named by its
description:

| Refusal | Check description |
| --- | --- |
| A dependency that the ELF files need but the metadata does not record | `an ELF dependency that the metadata does not record is explained` |
| A dependency version edited in the metadata | `an edited dependency version is refused by the metadata digest` |
| An environment candidate of another installed version | `an environment candidate in another version directory is refused before launch` |
| A needed library without a file | `a NEEDED entry without a file is refused` |
| A failed DBD load | `a failed DBD load stops before the application DB and iocInit` |
| A truncated library, in both modes | `a library cut inside its loadable segments is refused before launch in both modes` and `the undefined mode reports the truncated object` |
| Default-rule files absent without a declaration | `default-rule files absent without a declaration fail the installation` |
| An expanded application DBD | `an expanded application DBD is rejected` |
| A DBD entry that no library exports | `a DBD entry that no library exports is rejected` |
| A library with undefined symbols | `the build fails with the undefined-symbol count` |
| The wrapper on a refused module | `the wrapper refuses the rejected module` |
