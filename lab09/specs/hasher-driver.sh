#!/bin/bash
set -euo pipefail
: "$LAB09_HASHER_BASE"
here=$(cd -- "$(dirname -- "$0")" && pwd)
exec bash "$here/check-installed.sh" "$LAB09_HASHER_BASE" "$here/.."
