# Run an IOC with modules outside the installed tree

Try a module that you built yourself in an Experimental Physics and Industrial
Control System (EPICS) input/output controller (IOC), without installing it
into the tree. The development loader `dev_iocsh.bash` takes each such module
from a directory outside the installed tree, loads the other modules from the
tree, and starts the IOC through the loader `iocsh.bash`. The module can
replace an installed module of the same name or be one that the tree does not
hold.
[Installed module loader](../../src/concepts/installed-module-loader.md#development-loader-for-outside-modules)
explains what `dev_iocsh.bash` writes and checks, and
[Run an IOC from installed modules](run-ioc-from-installed-modules.md)
describes the start with installed modules only. Do not use
`dev_iocsh.bash` for a production IOC.

## Prerequisites

- An installed tree built with `make install` and `make symlinks`; see
  [Build and install the environment](../../src/procedures/build-and-install.md).
- The setup script of that tree sourced in the shell, which puts
  `dev_iocsh.bash` on `PATH`; see
  [Set up a shell with the environment](../../src/procedures/set-up-shell.md). Without it, call
  `<installed_tree>/base/bin/<arch>/dev_iocsh.bash` by its full path with the
  option `-e <installed_tree>`.
- `readelf` on `PATH`, which the binutils package provides.
- The module built against the EPICS base and the modules of that tree, and
  installed into a directory of its own outside the tree, `<module_directory>`,
  which holds `lib/<arch>` and `dbd`.
- For a module that the tree does not hold: the EPICS-env checkout that built
  the tree, `<repo>`, and the module source as a Git checkout,
  `<module_source>`.

## Steps

1. Write the startup file. It names the modules that the IOC needs, one
   directive per line, as for `iocsh.bash`:

   ```
   module StreamDevice
   iocInit()
   ```

   A directive names a module by its name only, wherever the module comes
   from. This file names StreamDevice, which depends on `asyn`.

2. To see what the start would load, print the startup that `dev_iocsh.bash`
   writes. This command takes `asyn` from a directory outside the tree:

   ```bash
   dev_iocsh.bash -n -o asyn=<module_directory> <startup_file>
   ```

   `<module_directory>` is an absolute path. Repeat `-o <name>=<directory>`
   for each module from outside the tree. The first part of the output is the
   written startup:

   ```
   # dev_iocsh.bash: startup written for iocsh.bash
   on error break
   module seq 2.2.10
   module sscan ce9660c
   module calc 3.8.0
   # dev_iocsh.bash: asyn from outside the tree: <module_directory>
   dlload("<module_directory>/lib/linux-x86_64/libasyn.so")
   epicsEnvSet("ASYN", "<module_directory>")
   # dev_iocsh.bash: StreamDevice 2.8.26 is installed and depends on an outside module or library
   dlload("<installed_tree>/modules/StreamDevice-2.8.26/lib/linux-x86_64/libstream.so")
   epicsEnvSet("STREAM", "<installed_tree>/modules/StreamDevice-2.8.26")
   registerAllRecordDeviceDrivers(pdbbase)
   # dev_iocsh.bash: module StreamDevice
   iocInit()
   ```

   The listing leaves out the `dbLoadDatabase` lines. A comment line names
   each module from outside the tree and each installed module that
   `dev_iocsh.bash` loads itself because it depends on one. The modules that
   stay `module` lines are loaded and checked by `iocsh.bash`. The second
   part of the output, after the line
   `# dev_iocsh.bash: what iocsh.bash generates from it`, is the show mode of
   `iocsh.bash` for the written startup.

3. Start the IOC:

   ```bash
   dev_iocsh.bash -o asyn=<module_directory> <startup_file>
   ```

   The IOC reports its startup and the IOC shell prompt appears. Type `exit`
   to leave. The options `-e <installed_tree>`, `-S`, `-v`, and `-l` have the
   meaning that they have for `iocsh.bash`.

4. Optional: To start a module that the tree does not hold, write its loader
   metadata first. The module source must be a Git checkout at the commit
   that was built:

   ```bash
   common=(--module <name> --install <module_directory> --version dev --tag HEAD)
   common+=(--base-version <base_version> --base <installed_tree>/base)
   bash <repo>/tools/iocsh_metadata.bash record "${common[@]}" --source <module_source>
   targets=(--modules <installed_tree>/modules --pvxs <installed_tree>/modules/pvxs --macro <macro_name>)
   bash <repo>/tools/iocsh_metadata.bash generate "${common[@]}" "${targets[@]}"
   ```

   `<name>` is the module name of the directive, `<base_version>` is the EPICS
   base version of the tree, such as `7.0.11`, and `<macro_name>` is the
   upper-case environment variable that gets the module directory, such as
   `DEVLOADERDEMO`. The commands write `cfg/build-record` and `cfg/iocsh.conf`
   in `<module_directory>`. Without `--libs` and `--dbds`, `generate` expects
   `lib<name>.so` and `<name>.dbd`. A module that replaces an installed one
   needs no metadata of its own: `dev_iocsh.bash` takes the entry names of the
   installed module.

5. Optional: To load a vendor library of another build in place of the one
   with the same soname, name its file:

   ```bash
   dev_iocsh.bash -V <vendor_library_file> <startup_file>
   ```

   `<vendor_library_file>` is an absolute path. `dev_iocsh.bash` loads the
   file first and loads each installed module whose library needs it itself.

6. Optional: To keep the written startup, name a file for it with
   `-k <file>`. Without `-k`, `dev_iocsh.bash` writes the startup under
   `TMPDIR`, or `/tmp`, and removes it when it ends.

When `dev_iocsh.bash` refuses the start, it prints the reason and ends with
exit status 78 before an IOC starts.
[Installed module loader](../../src/concepts/installed-module-loader.md#development-loader-for-outside-modules)
lists the cases.

## Verification

1. The IOC shell prompt appears, and the commands of the startup file after
   the directives run without an error.
2. The library from outside the tree is in the memory map of the IOC process.
   From another shell, print the process ID of the running `softIocPVX`:

   ```bash
   pgrep -x softIocPVX
   ```

   The command prints one process ID for each running `softIocPVX`. With the
   process ID of your IOC as `<ioc_pid>`, list the libraries from the
   directory outside the tree:

   ```bash
   grep -F <module_directory> /proc/<ioc_pid>/maps
   ```

   The command prints the lines of the library, which end like this:

   ```
   <module_directory>/lib/linux-x86_64/libasyn.so
   ```

   The same command with `<installed_tree>/modules/asyn-` prints nothing when
   the module replaces the installed `asyn`.
