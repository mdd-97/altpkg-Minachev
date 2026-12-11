#!/bin/bash
set -euo pipefail
export LC_ALL=C
python3 "$(dirname "$0")/test-sequence.py"
