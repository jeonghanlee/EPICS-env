# Set up a shell with the environment

Source `setEpicsEnv.bash` from the top of an installed tree to point the
current Bash shell at that tree's Experimental Physics and Industrial Control
System (EPICS) base, modules, and tools.
Use this shell to start an input/output controller (IOC) from installed modules.

## Prerequisites

- An installed tree built with `make install` and `make symlinks`; see
  [Build and install the environment](build-and-install.md). The script puts
  the `pvxs` and `pmac` tools on `PATH` through the unversioned module links
  that `make symlinks` creates.
- `perl` on `PATH` for automatic architecture detection, or a fallback
  architecture supplied as described in step 3.
- On Linux, for step 5 only: `readelf` on `PATH`, which the binutils package
  provides. The loader inspects the libraries it is about to load and stops
  before the IOC starts when `readelf` is missing.

On macOS, first complete the `prepare` step of
[Install EPICS on macOS](install-macos.md) to install the Homebrew dependencies.
In every terminal, select those tools and start Homebrew Bash before step 1.

```bash
brew_root=$(brew --prefix)
for tool in coreutils findutils gawk gnu-sed make gpatch; do PATH="$brew_root/opt/$tool/libexec/gnubin:$PATH"; done
PATH="$brew_root/opt/net-snmp/bin:$PATH"
export PATH="$brew_root/opt/bash/bin:$brew_root/opt/python@3.11/libexec/bin:$brew_root/opt/openssl@3/bin:$PATH"
export PKG_CONFIG_PATH="$brew_root/opt/libxml2/lib/pkgconfig:$brew_root/opt/openssl@3/lib/pkgconfig"
exec "$brew_root/opt/bash/bin/bash"
```

The `exec` command starts Bash in the current terminal. Confirm the current
shell, GNU tools, and Net-SNMP before continuing.

```bash
printf '%s\n' "$BASH_VERSION"
readlink -e .
make --version
command -v net-snmp-config
net-snmp-config --version
```

Expect Bash 5 or later, the current directory's absolute path, and GNU Make
4 or later. The `net-snmp-config` command resolves under
`$brew_root/opt/net-snmp/bin` and prints the Homebrew version. Use this
preparation for manual Make commands and fixture builds as well as IOC starts.

1. Source the script of the installed tree:

   ```bash
   source "<installed_tree>/setEpicsEnv.bash"
   ```

   `<installed_tree>` is the path that `make print-INSTALL_LOCATION_EPICS`
   prints in the EPICS-env clone that built the tree.

   The script prints a summary of the values it set, followed by the full
   `PATH` and `LD_LIBRARY_PATH` and the line `Enjoy Everlasting EPICS!`. The
   summary starts with these lines:

   ```

   Set the EPICS Environment as follows:
   THIS Source NAME    : setEpicsEnv.bash
   THIS Source PATH    : <installed_tree>
   EPICS_BASE          : <installed_tree>/base
   EPICS_HOST_ARCH     : <arch>
   EPICS_MODULES       : <installed_tree>/modules
   ```

   `<arch>` is `darwin-aarch64` on Apple Silicon and `linux-x86_64` on
   x86-64 Linux. The script derives every path from its own location, so it
   needs no edit when the tree moves. To select another installed version, source that
   tree's setup script. No location or release argument is required.
   It exports these variables:

   | Variable | Value |
   | --- | --- |
   | `EPICS_PATH` | The directory that holds the script |
   | `EPICS_BASE` | `$EPICS_PATH/base` |
   | `EPICS_MODULES` | `$EPICS_PATH/modules` |
   | `EPICS_HOST_ARCH` | The detected architecture, or the supplied fallback |
   | `PATH` | Prepends `modules/pmac/bin/<arch>`, `modules/pvxs/bin/<arch>`, and `base/bin/<arch>` |
   | `LD_LIBRARY_PATH` | Prepends `base/lib/<arch>` |

   `<arch>` is the value of `EPICS_HOST_ARCH`. When `EPICS_BASE` is set before
   you source the script, the script first prints `EPICS_BASE is defined as`
   with that value. It then removes the entries of that tree from `PATH` and
   `LD_LIBRARY_PATH` and adds the entries of the sourced tree. Sourcing a
   second tree therefore replaces the known base, pvxs, and pmac paths of
   the first. Removal compares complete colon-delimited entries. Unrelated
   entries retain their bytes and order, including duplicates and empty
   entries. Repeating setup adds each managed directory once.

   Setup preserves independent settings such as `EPICS_CA_ADDR_LIST` and
   `EPICS_CA_AUTO_ADDR_LIST`. It also works with Bash nounset enabled by
   `set -u`, and preserves the caller's directory, shell options, and
   positional arguments.

2. Optional: to set the same variables without the printed summary, pass
   `disable`:

   ```bash
   source "<installed_tree>/setEpicsEnv.bash" disable
   ```

   In the shell of step 1, `EPICS_BASE` is set, so the script prints the tree
   that it replaces, followed by two empty lines:

   ```

   EPICS_BASE is defined as <installed_tree>/base


   ```

   In a shell where `EPICS_BASE` is not set, the script prints one empty line.

3. Optional: supply a fallback architecture when Perl or the base discovery
   scripts are unavailable:

   ```bash
   source "<installed_tree>/setEpicsEnv.bash" <fallback_arch> disable
   ```

   Replace `<fallback_arch>` with the installed architecture:
   `darwin-aarch64` on Apple Silicon or `linux-x86_64` on x86-64 Linux.
   The interface is `[<fallback_arch>] [disable]`. Automatic detection takes
   priority over the fallback. `disable` controls only the summary.
   Invalid argument forms return status 2. If the script cannot determine
   its tree or architecture, it returns status 1 with a diagnostic and
   preserves the existing managed environment. A discovery command that
   fails returns status 1 before the script replaces that environment.

4. Optional: remove the environment from the shell by sourcing the installed
   reset script:

   ```bash
   source "<installed_tree>/resetEpicsEnv.bash"
   ```

   The output names the tree it removes:

   ```

   EPICS_BASE is defined as <installed_tree>/base

   Reset ...
   ```

   The script removes the `base`, `pvxs`, and `pmac` entries from `PATH`, the
   `base` entry from `LD_LIBRARY_PATH`, and unsets `EPICS_PATH`, `EPICS_BASE`,
   `EPICS_HOST_ARCH`, and `EPICS_MODULES`. It also removes the known legacy
   extension executable entry and unsets `EPICS_EXTENSIONS`. Missing path
   components prevent removal of the corresponding entry; variable unsetting
   also runs when base is absent. Repeated reset succeeds.

   Reset preserves independent CA settings and other unmanaged EPICS
   variables. `install.base` installs both setup and reset with mode 0644.
   To continue with step 5 after a reset, source the environment as in step 1.

5. Optional: run an IOC startup file through the loader, which the setup
   script put on `PATH` with the other files of `base/bin/<arch>`:

   ```bash
   iocsh.bash "<startup_file>"
   ```

   On macOS, start the software-only `busy` example from its directory:

   ```bash
   cd "<repo>/examples/iocsh/busy"
   iocsh.bash st.cmd
   ```

   `<repo>` is the top directory of an EPICS-env checkout. The startup
   reads `busy.db` from the working directory. Wait for
   `iocRun: All initialization complete`, then type `exit` at the IOC
   prompt to return to Bash.
   [Run your first IOC with the loader](../tutorial/first-loader-ioc.md)
   shows how to read and change its `LOADER:Run` process variable.

   On Linux, the host and process statistics example uses `linStat`:

   ```bash
   iocsh.bash "<repo>/examples/iocsh/st.cmd"
   ```

   The loader first prints how the files reach the IOC, the IOC then reports
   its startup, and the IOC shell prompt appears:

   ```
   iocsh.bash: <repo>/examples/iocsh/st.cmd runs as /dev/fd/4; generated startup runs as /dev/fd/3
   ...
   iocRun: All initialization complete
   ...
   7.0.11 >
   ```

   Type `exit` at the prompt to leave the IOC. The startup file names the
   installed modules it needs with directives such as `module linStat`, and no
   IOC executable is compiled. To see the commands that the loader generates
   without starting an IOC:

   ```bash
   iocsh.bash -n "<startup_file>"
   ```

   For the Linux statistics example the output is as follows;
   the number of dependency edges depends on the libraries of the host:

   ```
   # iocsh.bash: generated startup for <repo>/examples/iocsh/st.cmd (runs as /dev/fd/3)
   # iocsh.bash: static ELF inspection of 74 dependency edges; resolved files as class, owner, file
   on error break
   # linStat df0f547
   dlload("<installed_tree>/modules/linStat-df0f547/lib/linux-x86_64/liblinStat.so")
   dbLoadDatabase("<installed_tree>/modules/linStat-df0f547/dbd/linStat.dbd", "<installed_tree>/modules/linStat-df0f547/dbd:<installed_tree>/base/dbd:<installed_tree>/modules/pvxs-1.5.4/dbd", "")
   epicsEnvSet("LINSTAT", "<installed_tree>/modules/linStat-df0f547")
   registerAllRecordDeviceDrivers(pdbbase)
   iocshLoad("/dev/fd/4")
   # iocsh.bash: <repo>/examples/iocsh/st.cmd runs as /dev/fd/4 with 26 lines, directives replaced by comments
   ```

   Between the second and third line the output also lists each resolved
   library as a line that starts with `# elf:`; the line of a module library
   ends with its build-id, followed by `not recorded` for a module that was
   built with the tools of release 1.5.0.
   [Run an IOC from installed modules](https://github.com/jeonghanlee/EPICS-env/blob/master/docs/maintainer/procedures/run-ioc-from-installed-modules.md)
   covers the directive forms, the choice of a version, the messages of a
   refused start, and the example fixtures.

## Verification

- Check that the shell finds the EPICS tools in the installed tree:

  ```bash
  command -v softIoc caget pvget pvxget iocsh.bash
  ```

  Each tool resolves inside `<installed_tree>`:

  ```
  <installed_tree>/base/bin/<arch>/softIoc
  <installed_tree>/base/bin/<arch>/caget
  <installed_tree>/base/bin/<arch>/pvget
  <installed_tree>/modules/pvxs/bin/<arch>/pvxget
  <installed_tree>/base/bin/<arch>/iocsh.bash
  ```

  `<arch>` is the `EPICS_HOST_ARCH` value shown during setup.
