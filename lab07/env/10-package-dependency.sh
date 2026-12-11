#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab07;lab=$base/repo/lab07;pkg=$base/package
mkdir -p "$base/hasher-no-strace"
cp "$lab/logs/package-no-strace.log" "$lab/logs/package-no-strace-missing-workdir.log"
nohup python3 "$lab/env/apt-transport.py" > "$lab/logs/apt-transport-dependency.log" 2>&1 < /dev/null &
transport=$!
trap 'kill "$transport" 2>/dev/null || :; wait "$transport" 2>/dev/null || :' EXIT
sleep 1;kill -0 "$transport"
cd "$pkg";git switch experiment-no-strace
rc=0
gear-hsh --apt-config="$base/apt/apt-proxy.conf" --lazy --workdir="$base/hasher-no-strace" > "$lab/logs/package-no-strace-retry.log" 2>&1 || rc=$?
printf 'package-no-strace-retry exit=%s\n' "$rc" >> "$lab/logs/package-negative-summary.log"
[[ $rc != 0 ]]
grep -E "FileNotFoundError:.*'strace'" "$lab/logs/package-no-strace-retry.log"
git switch main
gear-hsh --apt-config="$base/apt/apt-proxy.conf" --lazy --workdir="$base/hasher-no-strace" > "$lab/logs/package-dependency-restored.log" 2>&1
printf 'package-dependency-restored exit=0\nPACKAGE_NEGATIVE_PASS\n' >> "$lab/logs/package-negative-summary.log"
cat "$lab/logs/package-negative-summary.log"
