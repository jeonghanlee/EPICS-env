#!/usr/bin/env bash
# Build the native distribution from the configuration of this checkout.
set -euo pipefail

readonly numpy_requirement='numpy==1.26.4'

function usage {
    printf '%s\n' 'Usage: bash scripts/install-macos.bash prepare | install | verify [installed-tree]'
}

function prepare_open62541 {
    local wrapper=work/open62541-env
    local source_dir="${wrapper}/open62541-src"
    local tag head pinned

    bash tools/vendor-checkout.bash open62541-env "${wrapper}"
    if [[ ! -e ${source_dir} && ! -L ${source_dir} ]]; then
        make -C "${wrapper}" init
        return
    fi

    if [[ ! -e ${source_dir}/.git ]]; then
        printf 'Expected an open62541 Git checkout at %s\n' "${source_dir}" >&2
        return 1
    fi
    tag=$(make -s --no-print-directory -C "${wrapper}" print-SRC_TAG | sed -n 's/^SRC_TAG = //p')
    head=$(git -C "${source_dir}" rev-parse --verify HEAD)
    pinned=$(git -C "${source_dir}" rev-parse --verify "${tag:?Missing SRC_TAG in open62541-env}^{commit}")
    if [[ ${head} != "${pinned}" ]]; then
        printf '%s is at %s, expected %s (%s)\n' "${source_dir}" "${head}" "${tag}" "${pinned}" >&2
        return 1
    fi
    if ! git -C "${source_dir}" diff --quiet --ignore-submodules=untracked HEAD --; then
        printf 'Cannot reuse %s with tracked changes. Check git status before retrying.\n' "${source_dir}" >&2
        return 1
    fi
    # An interrupted first installation may still need pinned submodules.
    git -C "${source_dir}" submodule update --init --recursive --checkout
    printf 'Reusing %s at %s (%s)\n' "${source_dir}" "${tag}" "${head}"
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    prepare|install) [[ $# == 1 ]] || { usage >&2; exit 2; } ;;
    verify) [[ $# -le 2 ]] || { usage >&2; exit 2; } ;;
    *) usage >&2; exit 2 ;;
esac
[[ ${OSTYPE} == darwin* ]] || { printf 'This installer requires macOS.\n' >&2; exit 1; }

tree=${2:-}
if [[ -n ${tree} ]]; then
    tree=$(cd -- "${tree}" && pwd -P)
fi
cd -- "$(dirname "${BASH_SOURCE[0]}")/.."
brew_root=$(brew --prefix)
gnu_tools=(coreutils findutils gawk gnu-sed make gpatch)
if [[ $1 == prepare ]]; then
    if [[ -d epics-base-src ]]; then
        printf 'Prepare requires a fresh checkout. After preparing the sources, run install.\n' >&2
        exit 1
    fi
    packages=(bash "${gnu_tools[@]}" socat cmake pkgconf openssl@3 libxml2 python@3.11
              libevent net-snmp pcre re2c jpeg-turbo hdf5 readline)
    missing=()
    for formula in "${packages[@]}"; do
        [[ -d "${brew_root}/opt/${formula}" ]] || missing+=("${formula}")
    done
    if (( ${#missing[@]} )); then
        brew install "${missing[@]}"
    fi
fi

for formula in "${gnu_tools[@]}"; do
    PATH="${brew_root}/opt/${formula}/libexec/gnubin:${PATH}"
done
PATH="${brew_root}/opt/net-snmp/bin:${PATH}"
export PATH="${brew_root}/opt/bash/bin:${brew_root}/opt/python@3.11/libexec/bin:${brew_root}/opt/openssl@3/bin:${PATH}"
export PKG_CONFIG_PATH="${brew_root}/opt/libxml2/lib/pkgconfig:${brew_root}/opt/openssl@3/lib/pkgconfig${PKG_CONFIG_PATH:+:${PKG_CONFIG_PATH}}"

if [[ $1 != verify ]]; then
    net_snmp_config=$(command -v net-snmp-config)
    [[ -x ${net_snmp_config} ]] || { printf 'Cannot execute %s\n' "${net_snmp_config}" >&2; exit 1; }
    net_snmp_version=$("${net_snmp_config}" --version)
    printf 'Net-SNMP: %s (%s)\n' "${net_snmp_config}" "${net_snmp_version}"
    python3 -m pip install --user --disable-pip-version-check "${numpy_requirement}"
fi

case "$1" in
    prepare)
        make init
        make patch < /dev/null
        ;;
    install)
        tree=$(make -s print-INSTALL_LOCATION_EPICS)
        mkdir -p work
        prepare_open62541
        cmake -S work/open62541-env/open62541-src -B work/vendor-build \
            -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DCMAKE_INSTALL_PREFIX="${tree}/vendor" \
            -DCMAKE_INSTALL_LIBDIR=lib -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON \
            -DUA_ENABLE_ENCRYPTION=OPENSSL -DOPENSSL_ROOT_DIR="${brew_root}/opt/openssl@3"
        cmake --build work/vendor-build --parallel
        cmake --install work/vendor-build
        # Keep the pinned checkout clean and use its manifest and record format.
        patch --batch --fuzz=0 -o work/vendor-build/vendor-record.bash \
            work/open62541-env/scripts/vendor-record.bash < patch/darwin/open62541-vendor-record.patch
        EPICS_HOST_ARCH=$(perl epics-base-src/src/tools/EpicsHostArch.pl)
        export EPICS_HOST_ARCH
        IOCSH_MACHO_TOOL="${PWD}/tools/iocsh_macho.pl" make -C work/open62541-env -f Makefile -f - darwin-record <<'MAKE_RECORD'
darwin-record:
	bash ../vendor-build/vendor-record.bash write ../vendor-build "$(TOP)" "$(SRC_PATH)" "$(SRC_NAME)" "$(SRC_VERSION)" "$(SRC_TAG)" "patch/$(SRC_VERSION).p0.patch"
MAKE_RECORD
        make build
        make install
        make symlinks
        make check.deps
        printf 'Installed tree: %s\n' "${tree}"
        ;;
    verify)
        if [[ -z ${tree} ]]; then
            tree=$(make -s print-INSTALL_LOCATION_EPICS)
        fi
        perl tools/check-darwin-deps.pl "${tree}"
        perl tools/check-darwin-ioc.pl "${tree}"
        ;;
esac
