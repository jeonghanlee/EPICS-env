#!/usr/bin/env bash
set -eo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "${here}/../common.bash"
iocsh_test_require
iocsh_test_env
exec perl "${here}/verify.pl" "$1"
