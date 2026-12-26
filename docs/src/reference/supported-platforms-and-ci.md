# Supported platforms and CI

EPICS-env builds the Experimental Physics and Industrial Control System (EPICS)
base and modules on six Linux operating systems (OS). Each OS has one
continuous integration (CI) workflow in `.github/workflows/` that builds and
checks the whole environment in a container. Two more workflows lint the Bash
sources and publish this book. These two run on a GitHub Actions
`ubuntu-latest` runner. Each Linux workflow runs on `ubuntu-latest` for `x86_64`
and, for some events, also on `ubuntu-24.04-arm` for `aarch64`, as
[Architectures in the Linux workflows](#architectures-in-the-linux-workflows)
describes.

The separate `macOS installed IOC` workflow (`macos-base.yml`) runs on
`macos-15`. It builds the pinned open62541 into the installation, installs
Base and the 32 Darwin modules, and runs the installed loader suite with its
simulators. It then moves the installation, checks its Mach-O dependencies,
connects pscdrv to a loopback peer, and acquires a simulated detector frame
over Channel Access. See the [native build procedure](../procedures/install-macos.md).

Darwin includes pscdrv, ADGenICam, and the pmac IP and motor drivers. linStat,
MCoreUtils, rgamv2, snmp3, and the Power PMAC SSH driver require Linux. The pinned
measComp and ADVimba driver Makefiles select Linux and Windows.

In ORIGIN mode, Linux and Darwin pass the install directories and dependencies
to `makeRPath.pl`. Darwin libraries use `@rpath` install names. Each Mach-O
image locates its dependencies within the tree relative to `@loader_path`.
The module build records each library's Mach-O UUID. The loader checks those
identifiers before starting `softIocPVX`.

## Supported operating systems and containers

The supported OS list is the set of OS workflows. `README.md` shows one status
badge for each Linux workflow, the macOS workflow, and Linter Run.
Badges show the default branch when it has workflow runs. Otherwise, they
show the latest run from any branch.

| OS | Workflow file | Workflow name | Container image |
| --- | --- | --- | --- |
| Debian 12 | `debian12.yml` | Debian 12 | `debian:bookworm-slim` |
| Debian 13 | `debian13.yml` | Debian 13 | `debian:trixie-slim` |
| Rocky Linux 8 | `rocky8.yml` | Rocky 8 | `rockylinux/rockylinux:8` |
| Rocky Linux 10 | `rocky10.yml` | Rocky 10 | `rockylinux/rockylinux:10` |
| Ubuntu 24.04 | `ubuntu24.yml` | Ubuntu 24.04 | `ubuntu:24.04` |
| Ubuntu 26.04 | `ubuntu26.yml` | Ubuntu 26.04 | `ubuntu:26.04` |
| macOS | `macos-base.yml` | macOS installed IOC | None; `macos-15` runner |

<a id="architectures-in-the-os-workflows"></a>

## Architectures in the Linux workflows

Each Linux workflow has one job with a matrix over the architecture. The event
that starts the workflow selects the matrix entries:

| Event | Architectures |
| --- | --- |
| Pull request to `master` | `x86_64` |
| Push to `master` | `x86_64` |
| Push of a tag | `x86_64` |
| Push to any other branch | `x86_64`, `aarch64` |
| Schedule, 06:00 UTC on the first day of each month | `x86_64`, `aarch64` |
| Manual run (`workflow_dispatch`) | `x86_64`, `aarch64` |

The `x86_64` entry runs on `ubuntu-latest` and the `aarch64` entry on
`ubuntu-24.04-arm`, each in the container of its OS. The `aarch64` entry adds
`MODS_DEFAULT_EXCLUDES_RULES=ADVimba` to `make github.check` and
`make install` in the Debian and Rocky 8 workflows, and to `make build`,
`make install`, and `make symlinks` in the Rocky 10 and Ubuntu workflows,
because ADVimba installs vendor libraries for `x86_64` only; its installed
tree has no ADVimba. The matrix sets `fail-fast: false`, so one entry runs to
its end when the other fails.

<a id="package-setup-in-the-os-workflows"></a>

## Package setup in the Linux workflows

Each of the six Linux workflows prepares its container in the `Install required packages`
step:

- It installs `git`, `make`, `sudo`, `bash`, `wget`, and `unzip` with `apt`
  or `dnf`. The Rocky 8 workflow runs `dnf update` first and also installs
  `tree`.
- It clones `pkg_automation` from `https://github.com/jeonghanlee` and runs
  `pkg_automation.bash -y` to install the build dependencies.
- The Rocky 8 workflow then installs `python3-numpy`, `python3-nose`, and
  `libusbx-devel`.
- The Ubuntu workflows set the time zone to `America/Los_Angeles` and export
  `LC_CTYPE` and `LC_ALL` as `C.UTF-8`.

<a id="vendor-library-build-in-the-os-workflows"></a>

## Vendor library build in the Linux workflows

Each Linux workflow builds the uldaq and open62541 libraries before EPICS-env.
The vendor directory is the `vendor` directory of the installed tree, the value
of `make print-INSTALL_LOCATION_EPICS` followed by `/vendor`. The workflow
first writes `configure/RELEASE.local` with `VENDOR_ULDAQ_PATH` set to that
directory and `OPEN62541_PATH` set to a path relative to the `opcua`
configuration. It then runs `tools/vendor-checkout.bash` for `uldaq-env` and
`open62541-env`, which clones each from `https://github.com/jeonghanlee` into
the directory above the checkout at the tag that `configure/RELEASE` pins
(`VENDOR_ULDAQ_TAG`, `VENDOR_OPEN62541_TAG`), and installs both into the
vendor directory.

| Workflows | Clone | Build targets in each vendor repository |
| --- | --- | --- |
| Debian 12, Debian 13, Ubuntu 24.04, Ubuntu 26.04 | The pinned tag, `--depth 1` | `github` |
| Rocky 8 | The pinned tag, `--depth 1` | `init`, `conf.rocky8`, `build`, and `install` |
| Rocky 10 | The pinned tag, `--depth 1` | `init`, `conf.rocky10`, `build`, and `install` |

Both vendor repositories provide `conf.rocky10` as an alias of the existing
`conf.rocky8` configuration recipe. Both names preserve the Red Hat linker
settings and installation prefix. Each Linux workflow prints the wrapper, the
pinned tag and the commit of each vendor checkout when the helper has cloned
it, which identifies the consumed source.

<a id="build-sequence-in-each-os-workflow"></a>

## Build sequence in each Linux workflow

The `EPICS installation` step runs these make targets in order.
`github.check` runs `init`, `patch`, `vars`, `conf`, `check.module-deps`,
`build`, and `symlinks`.

| Workflows | Make targets in order |
| --- | --- |
| Debian 12, Debian 13, Rocky 8 | `github.check`, `install` |
| Rocky 10 | `init`, `patch`, `conf`, `check.module-deps`, `build`, `install`, `symlinks` |
| Ubuntu 24.04, Ubuntu 26.04 | `init`, `patch`, `conf`, `vars`, `check.module-deps`, `build`, `install`, `symlinks` |

All six Linux workflows run the module dependency gate `check.module-deps`
after patching and configuration and before compilation. A failing audit
stops the build.

<a id="final-checks-in-each-os-workflow"></a>

## Final checks in each Linux workflow

The `EPICS Environment Check` step runs the same three targets in every Linux
workflow, after the install:

1. `make exist` prints the installed tree to depth 2.
2. `make check.env` fails the job when the installed `setEpicsEnv.bash` adds
   a `pvxs/bundle` path to `LD_LIBRARY_PATH`, or when it cannot be inspected.
3. `make check.deps` fails the job on any runpath finding in the installed
   executables and shared libraries.

[Tools and scripts reference](https://github.com/jeonghanlee/EPICS-env/blob/master/docs/maintainer/reference/tools-and-scripts.md#programs-in-the-tools-directory)
lists the exit status of each check.

## Workflow triggers and path filters

For branch pushes and pull requests, `paths-ignore` skips the workflow when
every changed file matches one of its patterns. A `paths` filter selects the
workflow when at least one changed file matches. Each build workflow uses
the same path list for both events.

The Linux build workflows and Linter Run also run on tag pushes. GitHub
Actions does not apply path filters to tag pushes. The macOS push trigger
selects branches only, so tags do not start it.

| Workflow | Push trigger | Pull request trigger | Schedule | Manual run |
| --- | --- | --- | --- | --- |
| Each Linux build workflow | Any branch or tag (branch pushes use the exclusions below) | Pull requests to `master` with the same exclusions | `0 6 1 * *` | Yes, through `workflow_dispatch` |
| macOS installed IOC (`macos-base.yml`) | Any branch when a changed file matches the macOS paths below | Any target branch with the same path filter | None | Yes, through `workflow_dispatch` |
| Linter Run (`linter.yml`) | Any branch or tag; `paths-ignore` on branch pushes: `docs/**` and `ChangeLog.md` | Pull requests to `master` | None | No |
| Deploy Docs (`docs.yml`) | `master` only; `paths`: `docs/src/**`, `docs/book.toml`, and `.github/workflows/docs.yml` | None | None | Yes, through `workflow_dispatch` |

The Linux workflows exclude Markdown files (`**.md`), `docs/**`,
`site-template/**`, `LICENSE`, the documentation and Linter workflow files,
and the five other Linux workflow files. They also exclude these macOS paths:

- `.github/workflows/macos-base.yml`
- `scripts/install-macos.bash`
- `tools/check-darwin-*`
- `tools/iocsh_macho.pl`
- `patch/darwin/**`
- `examples/iocsh/tests/darwin/**`

The macOS workflow selects its own workflow file, `Makefile`,
`configure/**`, `patch/**`, `scripts/**`, `tools/**`, `examples/iocsh/**`,
and `site-template/**`. It also selects these procedures:

- `docs/src/procedures/install-macos.md`
- `docs/src/procedures/set-up-shell.md`
- `docs/src/tutorial/first-loader-ioc.md`

For branch pushes and pull requests to `master`, a change confined to the
macOS paths skips the Linux builds. A shared build change, such as
`configure/RELEASE`, selects both platforms. A build workflow does not
exclude its own file, so changing that file selects its build.
The Bash Linter retains its separate triggers shown above.

## Linter Run workflow steps

The Linter Run workflow has one job, `Lint Code Base`:

1. It checks out the full history with `fetch-depth: 0` and without stored
   credentials.
2. It runs `super-linter/super-linter@v8.7.0` with `VALIDATE_BASH` set to
   `true`.

The workflow grants no permissions at the top level. The job receives
`contents: read`, `packages: read`, and `statuses: write`.

## Deploy Docs workflow steps

The Deploy Docs workflow builds this book with mdBook and publishes it to
GitHub Pages. It runs in the concurrency group `pages` and does not cancel a
run in progress. It holds `contents: read`, `pages: write`, and
`id-token: write`.

| Job | Container | Steps |
| --- | --- | --- |
| `build` | `jeonghanlee/mdbook` | Checks out the repository, prints `mdbook --version`, runs `mdbook build docs`, registers the checkout as a Git safe directory, fails when `git status` fails or reports a change under `docs/src` after the build, sets up Pages with `actions/configure-pages`, and uploads `docs/book` as the Pages artifact |
| `deploy` | None | Runs after `build` and deploys the artifact to the `github-pages` environment |
