# Module set and dependencies

The module set is the list of Experimental Physics and Industrial Control
System (EPICS) modules that EPICS-env clones, configures, builds, and
installs beside EPICS base. The configuration files define it: `configure/RELEASE`
names each module and its pin, `configure/CONFIG_MODS` sets where each module
comes from, `configure/CONFIG_MODS_TYPES` declares each configuration type, and
`configure/CONFIG_MODS_DEPS` records its build dependencies and optional
configuration settings, and `configure/CONFIG_MODS_IOCSH` names the files
that the `iocsh.bash` loader loads for it.
[Module pins and dependencies](../../src/reference/module-pins.md) lists the values
for every module, and
[Add or bump a module](../procedures/add-or-bump-module.md) changes them.

## Module declaration by RELEASE triples

Each module has a module key, an upper-case name such as `ASYN` or `SNCSEQ`.
`configure/RELEASE` defines three variables per key:

| Variable | Meaning | Example for `ASYN` |
| --- | --- | --- |
| `SRC_NAME_<MODULE_KEY>` | Repository name; also the source directory name without `-src` | `asyn` |
| `SRC_TAG_<MODULE_KEY>` | Tag or commit to check out | `tags/R4-46` |
| `SRC_VER_<MODULE_KEY>` | Version in the install directory name | `4.46.0` |

The set holds every key whose `SRC_NAME_<MODULE_KEY>` variable a file
defines; `SRC_NAME_BASE` names EPICS base and stays outside the set. A
`SRC_NAME_<MODULE_KEY>` value from the environment or the make command line
does not add a module. A `RELEASE.local` file can override a triple;
[Configuration variables and override files](../../src/reference/configuration-variables.md#override-files-and-read-order)
gives the read order.

From the triple, make derives three names for each module:

- The source tree `<name>-src` at the repository top, such as `asyn-src`.
  `recsync` builds from `recsync-src/client`. `reccaster`, which holds the same client in its own repository, builds from
  `reccaster-src`.
- The install directory `modules/<name>-<version>` in the installed tree,
  such as `modules/asyn-4.46.0`.
- The target suffix `<name>`, as in `build.asyn` and `install.asyn`.

The modules `recsync` and `reccaster` install the same names, `libreccaster.so`, `reccaster.dbd` and
`db/reccaster.db`, in different install directories. Load only one of the two in an IOC.

## Generated module variables in MODULESGEN.mk

`configure/CONFIG_MODS` derives module variables from the effective pins.
Actions include `configure/MODULESGEN.mk`, a generated file Git ignores.
Query-only invocations derive the same variables in memory without reading
or writing that cache. For each module key, the derivation supplies three variables:

| Variable | Value |
| --- | --- |
| `SRC_GITURL_<MODULE_KEY>` | The value of `SRC_BASE_<MODULE_KEY>` when the module block sets it, otherwise the value of `SRC_URL_EPICSMODULES`, expanded when make writes the file, followed by `/<name>`, such as `https://github.com/epics-modules/asyn` |
| `INSTALL_LOCATION_<MODULE_KEY>` | `$(INSTALL_LOCATION_MODS)/<name>-<version>`; `$(INSTALL_LOCATION_MODS)/seq-<version>` for the sequencer |
| `SRC_PATH_<MODULE_KEY>` | `<name>-src` |

An action invocation generates the file when it is absent, or when
`configure/RELEASE` or `configure/CONFIG_SITE` carries a later modification
time. The file also records the effective module triples used to generate it.
Make regenerates it when those values change, including after creating,
editing, or removing `configure/RELEASE.local` or `../RELEASE.local`.
Make reads the regenerated file in the same run, so the install directories
follow the effective pins. An unchanged action invocation preserves the cache. Query-only invocations
use current settings even when the cache is absent or stale; they preserve
its bytes and modification time.

`make show.genmk` displays the existing cache, including stale values.
When the cache is absent, it prints the current generated configuration
without creating a file. It also displays other existing `configure/*.mk` files.

`make reconf.modules` explicitly removes the generated files under
`configure/` and regenerates `MODULESGEN.mk` from the current settings.

## Repository base of a module in RELEASE

The generated repository address of a module is the organization address
followed by `/<name>`. A module that lives in `https://github.com/epics-modules`
needs nothing more than its triple. A module hosted elsewhere sets
`SRC_BASE_<MODULE_KEY>` in its block of `configure/RELEASE` to the
organization variable it uses, and the generator takes that value in place of
`SRC_URL_EPICSMODULES`. The modules hosted elsewhere set it as follows:

| Organization variable | Modules |
| --- | --- |
| `SRC_URL_BASE` | pvxs |
| `SRC_URL_CHANNELFINDER` | recsync, reccaster |
| `SRC_URL_BRUNOSEIVAM` | retools |
| `SRC_URL_PSI` | StreamDevice |
| `SRC_URL_JEONGHANLEE` | snmp, snmp3, measComp, QPC, rgamv2 |
| `SRC_URL_AREADETECTOR` | ADCore, ADSimDetector, ADGenICam, ADVimba |
| `SRC_URL_MOTOR` | motorMotorSim |
| `SRC_URL_PMAC` | pmac |
| `SRC_URL_MD` | pscdrv, linStat |
| `SRC_URL_BERKELEYLAB` | feed-core |

`SRC_BASE_<MODULE_KEY>` is one of the inputs that make compares with the saved
`MODULESGEN.mk`, so a changed base regenerates the file. A module outside
`epics-modules` therefore needs its triple and one `SRC_BASE_<MODULE_KEY>`
line in `configure/RELEASE`.

## Build order from declared dependencies

`configure/CONFIG_MODS_DEPS` defines one `<module>_DEPS` variable per module.
Its value is `null.base`, an empty target that stands for EPICS base,
followed by one `build.<module>` entry for each module that must build
first:

```makefile
asyn_DEPS:=null.base build.sequencer build.sscan build.calc
```

Make turns each `<module>_DEPS` value into the prerequisites of
`build.<module>`, which gives the dependency order of
[the build stage](../../src/concepts/build-pipeline.md#module-builds-in-dependency-order).
The `Depends on` column of
[Module repositories and pins](../../src/reference/module-pins.md#module-repositories-and-pins)
shows the same graph.

`<module>_DEPS` is also the declared dependency list that `check.module-deps`
compares with the references it finds in each module's source tree.
[Build and install verification gates](verification-gates.md#static-module-dependency-audit)
describes that comparison.

## Configuration types auto and custom

`configure/CONFIG_MODS_TYPES` declares each module's `<module>_CONF_TYPE`, with the
value `auto` or `custom`. The type decides where its `conf.<module>` target
comes from.

An `auto` module gets a generated `conf.<module>` target. That target writes
one line to the module's `configure/CONFIG_SITE.local`: `INSTALL_LOCATION`
set to the module's install directory. Three optional variables extend it:

| Variable | Effect | Module that sets it |
| --- | --- | --- |
| `<module>_CONF_RELEASE_LINES` | Writes the value to `configure/RELEASE.local` | `iocStats` |
| `<module>_CONF_SITE_LINES` | Appends the value to `configure/CONFIG_SITE.local` | `retools` |
| `<module>_CONF_PLATFORM` | Runs the target only when `uname -s` prints this value | `MCoreUtils` |

The `auto` modules are `MCoreUtils`, `autosave`, `caPutLog`, `ether_ip`,
`iocStats`, `pcas`, `pscdrv`, `reccaster`, `retools`, `snmp`, and `snmp3`. A `custom` module has a
hand-written `conf.<module>` target in `configure/RULES_MODS_CONFIG`, which
can write any site setting the module needs.

Make checks the declarations each time it reads the makefiles, before it runs
any target:

- Every module in the set must declare `<module>_CONF_TYPE`, and the value
  must be `auto` or `custom`.
- Every `auto` module must have a source path, and exactly one install
  directory name in the module set must start with `<module>-`.

A failed check stops every make command, including
`distclean.modulesgen`, with a message such as
`Missing foo_CONF_TYPE declaration`. The message names the recovery for a
stale generated file: remove `configure/MODULESGEN.mk` with `rm` and run make
again.

## Dependency paths through RELEASE.local

A module learns where EPICS base and its dependencies are installed from
`RELEASE.local` files that the configuration writes.

`conf.release.modules` writes two files at the repository top, one directory
above every module source tree:

- `RELEASE.local` sets `EPICS_BASE` to the installed `base` directory and
  clears `SUPPORT`.
- `CONFIG_SITE.local` sets `CHECK_RELEASE = NO` and adds
  `-Wl,--enable-new-dtags` to `PROD_LDFLAGS`.

A module whose `configure/RELEASE` reads `$(TOP)/../RELEASE.local`, and whose
`configure/CONFIG_SITE` reads `$(TOP)/../CONFIG_SITE.local`, picks up both
files; `asyn` and `autosave` read them this way.

Most `custom` targets for modules with dependencies write the install
directory of each dependency into the module's own
`configure/RELEASE.local`. `conf.asyn`, for example,
writes `SNCSEQ`, `SSCAN`, and `CALC`, each set to the absolute path of a
versioned directory, such as
`/home/user/epics/<release>/debian-13/7.0.11/modules/seq-2.2.10`, where
`<release>` is the EPICS-env release number.
Two targets write other files:
`conf.motorMotorSim` writes the module's `configure/RELEASE` and
`configure/CONFIG_SITE`, and `conf.pmac` writes its `configure/CONFIG_SITE`
and `configure/RELEASE.local`.

The dependencies a `custom` target writes form a list separate from
`<module>_DEPS`. `check.module-deps` reads the written `RELEASE.local` as
evidence and reports where the two lists disagree.

These generated dependency paths name versioned directories, so a module
links against the dependency version the module set pins.

QPC inherits `ASYN=$(EPICS_BASE)/../modules/asyn` from its own
`configure/RELEASE`; `conf.QPC` writes only `CONFIG_SITE.local`.
Its active `digitelQpcApp` tree installs data and IOC fragments and declares
no library or executable. The installed `gamma-pctrl.iocsh` fragment uses
the consuming IOC's `ASYN` macro to locate `asynRecord.db` at startup.
That runtime macro is separate from QPC's inherited, unversioned build setting.

## Loader entries in CONFIG_MODS_IOCSH

The `iocsh.bash` loader loads a module from its installed metadata,
`cfg/iocsh.conf`, described in
[Loader metadata in each module](../../src/concepts/installed-tree.md#loader-metadata-in-each-module).
`tools/iocsh_metadata.bash` writes that file when the module is built or
installed. It takes every dependency that `<module>_DEPS` declares, each
with its pinned version, and writes them sorted by name. The loader loads
each of them, after that dependency's own dependencies, even when the
module's own library does not reference it.

The libraries and database definition (DBD) files follow one default rule:
`lib<name>.so` and `<name>.dbd`, where `<name>` is the installed module
name. A module whose installed names differ, or that has no library or no
DBD, declares the exception in `configure/CONFIG_MODS_IOCSH`:

| Variable | Value |
| --- | --- |
| `<module>_IOCSH_LIBS` | Ordered library names without the `lib` prefix and the `.so` suffix |
| `<module>_IOCSH_DBDS` | Ordered DBD file names |

`<module>` is the source module name, as in `<module>_DEPS`: the sequencer
declares `sequencer_IOCSH_LIBS`, although it installs as `seq`. These lines
declare two libraries and two DBD files for motor, and no DBD for the
sequencer:

```makefile
motor_IOCSH_LIBS:=motor softMotor
motor_IOCSH_DBDS:=motorSupport.dbd devSoftMotor.dbd
sequencer_IOCSH_LIBS:=seq pv
sequencer_IOCSH_DBDS:=
```

An empty value is a declaration: it marks a module without a library or
without a DBD. The current exceptions are:

| Module | Libraries | DBD files |
| --- | --- | --- |
| `StreamDevice` | `stream` | `stream.dbd` |
| `iocStats` | `devIocStats` | `devIocStats.dbd` |
| `asyn` | default | `asyn.dbd`, `drvAsynIPPort.dbd`, `drvAsynSerialPort.dbd` |
| `autosave` | default | `asSupport.dbd` |
| `calc`, `sscan`, `mca`, `std`, `modbus`, `busy`, `scaler`, `lua`, `measComp` | default | `<name>Support.dbd` |
| `feed-core` | `feed` | `feed.dbd` |
| `recsync` | `reccaster` | `reccaster.dbd` |
| `snmp` | `devSnmp` | `devSnmp.dbd` |
| `snmp3` | `snmp3Wire`, `snmp3` | default |
| `MCoreUtils` | `mcoreutils` | `mcoreutils.dbd` |
| `motor` | `motor`, `softMotor` | `motorSupport.dbd`, `devSoftMotor.dbd` |
| `motorMotorSim` | `motorSimSupport` | `motorSimSupport.dbd` |
| `pmac` | `pmacAsynIPPort`, `pmacAsynMotorPort`, `powerPmacAsynPort` | `pmacAsynIPPort.dbd`, `pmacAsynMotorPort.dbd`, `drvAsynPowerPMACPort.dbd` |
| `pscdrv` | `pscCore`, `pscUDPFast` | `pscCore.dbd`, `pscUDPFast.dbd` |
| `rgamv2` | default | `rgamv2Include.dbd` |
| `pvxs` | `pvxs`, `pvxsIoc` | none |
| `sequencer`, installed as `seq` | `seq`, `pv` | none |
| `pcas` | `cas`, `gdd` | none |
| `QPC`, `pyDevSup` | none | none |

`pvxs` is native to `softIocPVX`: the loader records its version and never
loads its libraries or DBD again. `asyn.dbd` alone registers no port
configuration command, so the asyn entry adds the DBD files of its IP and
serial port drivers. `caPutLog` and `reccaster` follow the default rule; `caPutJsonLog.dbd`
is the alternative to `caPutLog.dbd`, not a companion.

Metadata generation fails, and with it `build.<module>` or
`install.<module>`, in each of these cases:

- A file of the default rule or of a declared exception is absent.
- A selected DBD defines a menu or record type of EPICS base with a body.
  Such a file is the expanded DBD of an application, as `std.dbd` or
  `mca.dbd` are, and would register support outside the selected modules.
  An empty declaration such as `recordtype(ai) {}` and an include of a base
  file that holds menus only are allowed.
- A selected DBD names a record type, device support, driver, registrar,
  function, variable, or link that no library of the module, of its
  dependencies, of EPICS base, or of pvxs exports.
- A selected library leaves a function or data symbol undefined after its
  own needed libraries, EPICS base, and its dependency modules are
  considered. Such a library needs the missing library named on its link
  line in the module build.

After such a failure the module has no loader metadata. The build removes
the `cfg/iocsh.conf` of an earlier build before these checks, although the
EPICS build has already installed the new files. `iocsh.bash` refuses the
module and `symlink.<module>` does not publish it until a later build
succeeds. The failure message states this and names the `build.<module>`
target to run again. For an undefined symbol, name the missing library in
the `conf` rule of the module in `configure/RULES_MODS_CONFIG`, as a line
`<library>_LIBS_Linux += <name>` that the rule writes into the
`CONFIG_SITE.local` of the module. Then run three
targets in this order, shown for measComp:

```bash
make distclean.measComp
make conf.measComp
make build.measComp
```

`distclean.<module>` is needed because a changed site configuration alone
does not make the EPICS build link the library again; without it
`build.<module>` stops with the same message. The `conf` target of every
module is `conf.` followed by its source directory name; see
[Source configuration targets](../../src/reference/make-targets.md#source-configuration-targets). The message also prints the
command that lists every undefined symbol.

## Sequencer installed as seq

The sequencer module carries several names:

| Use | Name |
| --- | --- |
| Module key | `SNCSEQ` |
| Repository and source tree | `sequencer`, `sequencer-src` |
| Build and install targets | `build.sequencer`, `install.sequencer` |
| Configuration target | `conf.sequencer` |
| Install directory and unversioned link | `modules/seq-<version>`, `modules/seq` |

`configure/CONFIG_VARS` maps `sequencer` to `seq` for the install directory
and the link. The mapping ignores a `SRC_NAME_SNCSEQ` value from the
environment or the command line. The dependency audit treats `SNCSEQ`,
`seq`, and `pv` as references to `sequencer`.

## MCoreUtils on Linux only

`configure/RELEASE` defines the `MCOREUTILS` triple only when `uname -s`
prints `Linux`. On any other system, MCoreUtils is absent from the module
set, so make generates no clone, build, or install target for it. Its
`auto` configuration target also carries `Linux` as its platform.
