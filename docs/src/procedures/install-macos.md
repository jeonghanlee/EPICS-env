# Install EPICS on macOS

Install Experimental Physics and Industrial Control System (EPICS) Base,
32 Darwin modules from the 38 pinned modules, and the open62541 library
used by the OPC Unified Architecture module, `opcua`.

Darwin excludes `linStat`, `MCoreUtils`, `rgamv2`, `measComp`, `ADVimba`, and `snmp3`
from the pinned module set. The `pmac` module excludes its Power PMAC
Secure Shell driver, `powerPmacAsynPort`. The installation includes `pscdrv`
and `ADGenICam`.

## Prerequisites

- An Apple Silicon Mac with Xcode Command Line Tools, Homebrew on your
  shell's `PATH`, and access to the pinned Git repositories.
- A fresh EPICS-env checkout. Run the commands from its top directory.
- A writable installation directory. The default is `$HOME/epics`.

Check that the developer tools and Homebrew are available:

```bash
xcode-select -p
brew --prefix
```

The first command prints the active developer directory. The second prints
the Homebrew prefix, such as `/opt/homebrew`.

The installer selects Homebrew Bash, GNU tools, Python 3.11, and Net-SNMP
for its commands. It installs missing Homebrew dependencies during
`prepare`. The installed tree links Homebrew libraries outside the tree.
Keep those libraries available after moving the installation.

1. Optional: to choose a destination other than `$HOME/epics`, set it in
   `configure/CONFIG_SITE.local` before preparing the sources:

   ```bash
   echo "INSTALL_LOCATION=<install_location>" > configure/CONFIG_SITE.local
   ```

   Replace `<install_location>` with an absolute writable directory path.
   [Choose the install location and release](choose-install-location.md)
   describes release overrides and the installation path.

2. Install the missing Homebrew and Python packages and prepare the pinned sources:

   ```bash
   bash scripts/install-macos.bash prepare
   ```

   This action clones Base and the modules and applies their patches.
   Run it once per fresh checkout. The action refuses a checkout that
   already contains `epics-base-src`; continue with `install` after a
   successful preparation.

   The output identifies the selected Net-SNMP command and its version:

   ```
   Net-SNMP: <brew_prefix>/opt/net-snmp/bin/net-snmp-config (<version>)
   ```

   `<brew_prefix>` is the prefix printed above, and `<version>` is the
   installed Homebrew Net-SNMP version.

   The installer selects Homebrew Python 3.11 and installs NumPy 1.26.4
   in its user site with `python3 -m pip`. The installation step also ensures
   this dependency is present. Each account running `pyDevSup` needs NumPy
   for the selected Python version.

3. Build and install the distribution:

   ```bash
   bash scripts/install-macos.bash install
   ```

   The installer places open62541 in the tree's `vendor` directory,
   installs Base and the modules, checks shared-library paths, and prints
   the installed tree's path. If the build fails after preparation, correct
   the reported error and repeat this step.

4. Record the installed tree's path for shell setup and input/output
   controller (IOC) operation:

   ```bash
   "$(brew --prefix make)/libexec/gnubin/make" -s print-INSTALL_LOCATION_EPICS
   ```

   The result matches the installer's `Installed tree:` line. Its format is
   `<install_location>/<release>/macOS-<macos_version>/<base_version>`.
   `INSTALL_LOCATION` selects the parent of these version directories.

   For manual Make commands, fixture builds, or IOC operation, complete the
   [Bash and GNU tool preparation](set-up-shell.md#prerequisites) in each
   terminal. The installer's tool selection applies to its own process.

## Verification

Start the installed IOC and acquire a simulated detector frame over
loopback Channel Access.

```bash
bash scripts/install-macos.bash verify
```

Check for `0 findings`, a frame counter that increases, and
`PSC connected to the loopback peer`. The command exits with status 0
when the checks pass. The test uses a simulated detector and a local
`pscdrv` peer; it requires no attached device.

To check an installation at a custom or moved location, supply its actual
tree path:

```bash
bash scripts/install-macos.bash verify "<installed_tree>"
```

Replace `<installed_tree>` with the directory containing `setEpicsEnv.bash`,
`base`, and `modules`. Use this path after moving the installation or when
checking a tree built for another macOS version.

To operate an IOC through the installed `iocsh.bash`, follow
[Set up a shell with the environment](set-up-shell.md) and
[Run your first IOC with the loader](../tutorial/first-loader-ioc.md).
