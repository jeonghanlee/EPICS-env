# Install EPICS on macOS

Install Experimental Physics and Industrial Control System (EPICS) Base, the
32 Darwin modules, and the open62541 library used by the OPC UA module.

## Prerequisites

- An Apple Silicon Mac with Xcode Command Line Tools, Homebrew on your
  shell's `PATH`, and access to the pinned Git repositories.
- A fresh EPICS-env checkout. Run the commands from its top directory.
- A writable installation directory. The default is `$HOME/epics`.

For a different destination, set it before preparing the sources.

```bash
echo "INSTALL_LOCATION=<install_location>" > configure/CONFIG_SITE.local
```

Replace `<install_location>` with an absolute writable directory path.

1. Install the missing Homebrew and Python packages and prepare the pinned sources.

   ```bash
   bash scripts/install-macos.bash prepare
   ```

   Run this step once per fresh checkout. It clones Base and the modules
   and applies their patches.

   The installer selects Homebrew Python 3.11 and installs NumPy 1.26.4
   in its user site with `python3 -m pip`. The installation step also ensures
   this dependency is present. Each account running `pyDevSup` needs NumPy
   for the selected Python version.

   For manual configuration queries, complete the
   [Bash and GNU tool preparation](set-up-shell.md#prerequisites) first.
   [Choose the install location and release](choose-install-location.md)
   lists the query commands.

2. Build and install the distribution.

   ```bash
   bash scripts/install-macos.bash install
   ```

   The installer places open62541 in the tree's `vendor` directory,
   installs Base and the modules, checks shared-library paths, and prints
   the installed tree's path. If the build fails after preparation, correct
   the reported error and repeat this step.

## Verification

Start the installed input/output controller (IOC) and acquire a simulated
detector frame over loopback Channel Access.

```bash
bash scripts/install-macos.bash verify
```

Check for `0 findings`, a frame counter that increases, and
`PSC connected to the loopback peer`. The command exits with status 0
when the checks pass. To operate an IOC through the installed
`iocsh.bash`, follow [Run your first IOC with the loader](../tutorial/first-loader-ioc.md).
