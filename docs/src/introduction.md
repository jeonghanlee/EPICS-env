# EPICS Configuration Environment (EPICS-env)

EPICS-env builds one Experimental Physics and Industrial Control System (EPICS)
base and a pinned set of 38 EPICS modules from source, and installs them as one
tree per release, operating system (OS), and base version. The installed tree
links its libraries relative to its own location, carries a shell environment
script, holds a set of common iocsh fragments for input/output controllers
(IOCs), and holds the loader `iocsh.bash`, which runs an IOC from the
installed `softIocPVX` with the installed modules that its startup file names,
without compiling an IOC executable.

A make target drives every action: fetching the sources, applying carried
upstream patches, configuring, building, installing, linking, and checking the
result. The three verification gates are make targets as well:
`check.module-deps` checks the module dependencies before the build, and
`check.deps` and `check.env` check the library search paths and the
environment script after the install.

## Scope

This book covers the EPICS-env architecture, concepts, source build and
installation procedures, introductory examples, and core references.

**Out of scope:**

- Prebuilt binary distributions: install a prebuilt tree from
  [EPICS-env-distribution](https://github.com/jeonghanlee/EPICS-env-distribution).
- EPICS environment usage and hands-on training: follow
  [epics-trainings](https://github.com/jeonghanlee/epics-trainings).
- Repository maintenance, IOC operations, downstream patch carry, and
  verification suites: read the repository guides under
  [docs/maintainer](https://github.com/jeonghanlee/EPICS-env/tree/master/docs/maintainer)
  and the workflow procedures under
  [docs/procedures](https://github.com/jeonghanlee/EPICS-env/tree/master/docs/procedures).
- Cross-building EPICS base and modules for a Libera target: see
  `scripts/build_base_libera.bash`, `scripts/build_modules_libera.bash`, the
  `conf.modules.libera` target, and
  `configure/os/CONFIG_SITE.linux-x86_64.linux-arm`.

## Supported operating systems

The environment also builds on macOS with Apple Silicon; see
[Install EPICS on macOS](procedures/install-macos.md).
On Linux it builds on six OSs, each with one continuous integration
(CI) workflow: Debian 12, Debian 13, Rocky Linux 8, Rocky Linux 10, Ubuntu
24.04, and Ubuntu 26.04. Every workflow builds and installs the environment,
then runs `check.env` and `check.deps` on the installed tree. Every workflow
also runs `check.module-deps` after configuration and before the build.
Debian 12, Debian 13, and Rocky 8 run it through `github.check`; Rocky 10
and both Ubuntu workflows call it as a separate stage.
[Supported platforms and CI](reference/supported-platforms-and-ci.md) lists the
container image and the build sequence of each workflow.

## How to read this book

The pages follow the order in which you meet the system:

- The tutorial, [Build and use your first EPICS environment](tutorial/first-environment.md),
  takes you from a fresh clone to a running IOC.
- If the environment is already installed,
  [Run your first IOC with the loader](tutorial/first-loader-ioc.md) starts
  with a small database and PV read/write exercise, and
  [Run a TCMD simulation with the loader](procedures/run-tc32-simulator.md)
  adds a TCP device simulator and a PVA group.
- The concept pages explain how the build pipeline, the installed tree, the
  installed module loader, and the common iocsh fragments work.
- The procedure pages cover setting the install location, building and
  installing the environment, setting up a shell, and uninstalling.
- The reference pages list make targets, configuration variables, module pins,
  and supported platforms.
- The [glossary of EPICS-env terms](glossary.md) defines each term the pages
  use.
