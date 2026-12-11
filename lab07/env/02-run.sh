#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt && $(uname -m) = x86_64 ]]
cd "$HOME/rdsu-lab07/repo/lab07"
export LC_ALL=C
make -C sources all calls > logs/02-build.log 2>&1
python3 check/test-move.py --show > logs/move-initial.log 2>&1
python3 check/test-sequence.py --show > logs/sequence-initial.log 2>&1
cat logs/move-initial.log logs/sequence-initial.log
