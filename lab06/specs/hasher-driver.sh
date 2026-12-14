#!/bin/bash
set -euo pipefail
: "$LAB06_RPM_REPO" "$LAB06_INSTALL_ROOT"
here=$(cd -- "$(dirname -- "$0")" && pwd)
export LAB06_ALREADY_INSTALLED=1
exec bash "$here/check-installed.sh" "$LAB06_RPM_REPO" "$LAB06_INSTALL_ROOT" "$here/../check"
