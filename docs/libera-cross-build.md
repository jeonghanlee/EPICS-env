# Libera cross-build reference

The Libera scripts build EPICS base and nine modules for the `linux-arm`
target. This reference describes their inputs, outputs, and verification
requirements outside the EPICS-env book.

## Scope

This document covers [build_base_libera.bash](../scripts/build_base_libera.bash),
[build_modules_libera.bash](../scripts/build_modules_libera.bash), the
`conf.modules.libera` target, and the run paths of the products.

**Out of scope:** native installation procedures, changes to the compiler or
sysroot, and execution of ARM products on a Libera board.

Verification status and the deferral decision belong to the
[canonical work record](milestone-441e2e0.md#m17---libera-cross-build-and-run-paths).
The [archived Libera configuration](archive/Libera_EPICS_configuration.md)
is a historical document, not a verified procedure for the current pins.

## Compiler and base inputs

The cross-build uses these architectures. The supplied
[cross site file](../configure/os/CONFIG_SITE.linux-x86_64.linux-arm) defines
the compiler and library settings:

| Setting | Value |
| --- | --- |
| Host architecture | `linux-x86_64` |
| Target architecture | `linux-arm` |
| `GNU_TARGET` | `arm-xilinx-linux-gnueabi` |
| `GNU_DIR` | `/opt/libera/Xilinx/ise/EDK/gnu/arm/lin` |
| `STATIC_BUILD` | `NO` |
| `SHARED_LIBRARIES` | `YES` |
| C++ standard | `-std=c++11`, in `ARCH_DEP_CXXFLAGS`; GCC 4.7.2 defaults to C++98 |

The actual compiler and its target sysroot must be available before either
build. The module script requires an installed base with both host and ARM
products. Native base products alone do not meet that requirement.

The base script derives the repository root from its location under
`scripts/`. Its optional first argument selects an installation prefix; the
default is `/srv/liberablmOpt`, and it appends `/epics` to that prefix.

The base script overwrites `configure/CONFIG_SITE.local` with installation,
cross-architecture, and NTP settings. It initializes base, copies the supplied
cross site file into base's `configure/os`, adds the local configuration
include, and configures base before asking for build confirmation.

After confirmation, it applies base patches, builds and installs base, and
copies the upstream startup directory into the installed base. An isolated
checkout and destination are required for verification of these operations.

## Module build and outputs

The module script derives the repository root from its location under
`scripts/` and obtains the environment destination from the real make
configuration. After confirmation, it runs `init.modules`, applies the autosave and sscan
commit patches with `patch.autosave.commit.apply` and
`patch.sscan.commit.apply`, and runs `conf.modules` and `conf.modules.libera`.

It builds, installs, and links the modules in this order:

| Order | Build identifier | Installed link |
| --- | --- | --- |
| 1 | `iocStats` | `modules/iocStats` |
| 2 | `recsync` | `modules/recsync` |
| 3 | `retools` | `modules/retools` |
| 4 | `caPutLog` | `modules/caPutLog` |
| 5 | `autosave` | `modules/autosave` |
| 6 | `sequencer` | `modules/seq` |
| 7 | `sscan` | `modules/sscan` |
| 8 | `calc` | `modules/calc` |
| 9 | `asyn` | `modules/asyn` |

Sequencer uses `build.sequencer`, `install.sequencer`, and
`symlink.sequencer`. Its installed link name is `seq`.

After the nine modules, the script runs `install.commoniocsh`, which installs
the iocsh fragments under `modules/commonIocsh/iocsh`.

## Run paths and relocation

Base and the modules link with `LINKER_USE_RPATH=ORIGIN`, so each ARM
library and program locates the libraries of the tree relative to itself.
The tree needs no library path profile, and the scripts write none.

An IOC lives outside the tree. It links with `LINKER_USE_RPATH=ORIGIN` and
sets `LINKER_ORIGIN_ROOT` to a directory that holds both the IOC and the
tree. Copy the IOC and the tree to the board in the same relative positions.
The Libera vendor libraries and omniORB stay outside these run paths. The
board finds the vendor libraries through `/opt/libera/lib` in
`LD_LIBRARY_PATH`, and the omniORB libraries in `/usr/lib`, where the vendor
root filesystem holds them.

## Cross-base verification requirements

Verification requires an isolated checkout, HOME, installation root, real
compiler and sysroot, and the pinned source repositories. It must record the
candidate diff and hashes, tool versions, configuration, statuses, and outputs.

The isolated `configure/CONFIG_SITE.local` must select the disposable
installation root, `CROSS_COMPILER_TARGET_ARCHS=linux-arm`, and
`CROSS_COMPILER_HOST_ARCHS=linux-x86_64`.

Base preparation must use the shipped `init.base` and `patch.base.pr.apply` targets.
It must copy the supplied cross site file unchanged into
`epics-base-src/configure/os/CONFIG_SITE.linux-x86_64.linux-arm` and run
`conf.base`.

The effective base configuration must read `CONFIG_SITE.local` and select the
expected target architecture, `GNU_TARGET`, and `GNU_DIR`. The actual
`build.base` and `install.base` targets must produce installed host and ARM
products whose ELF architectures are inspected before the module script runs.

## Module verification requirements

The real module script must run through configuration, the patch targets,
all nine build/install/symlink sequences, and `install.commoniocsh`. A real
PTY must wait for its prompt before sending confirmation. Every nested make
status and the final script status must be recorded.

Verification must check the `modules/seq` destination, inspect installed
host and ARM ELF products, and require that every ARM run path inside the
tree is relative to `$ORIGIN`. An IOC built against the tree must resolve
its Base and module libraries after the IOC and the tree are copied to
another directory with the same relative positions.

Documentation must agree with the actual prompts, module order, make
targets, and links.

Target queries, dry runs, native builds, and static source inspection do not
verify the cross-build. Host verification
must not execute ARM binaries or claim target-board runtime coverage.
