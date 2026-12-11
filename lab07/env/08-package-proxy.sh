#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab07;lab=$base/repo/lab07
nohup python3 "$lab/env/apt-transport.py" > "$lab/logs/apt-transport.log" 2>&1 < /dev/null &
transport=$!
echo "$transport" > "$base/apt-transport.pid"
trap 'kill "$transport" 2>/dev/null || :; wait "$transport" 2>/dev/null || :' EXIT
sleep 1
kill -0 "$transport"
sed 's@https://ftp.altlinux.org@http://127.0.0.1:18077@' "$base/apt/sources.list" > "$base/apt/sources-proxy.list"
cat > "$base/apt/apt-proxy.conf" <<EOF
Dir::Etc::SourceList "$base/apt/sources-proxy.list";
Acquire::http::Timeout "240";
Acquire::Retries "1";
EOF
mkdir -p "$base/hasher-no-strace"
cd "$base/package"
gear-hsh --apt-config="$base/apt/apt-proxy.conf" --lazy --workdir="$base/hasher" > "$lab/logs/package-restored-proxy.log" 2>&1
printf 'package-restored exit=0 (curl transport retry)\n' >> "$lab/logs/package-negative-summary.log"
git switch -c experiment-no-strace
sed -i 's/BuildRequires: gcc make python3 strace/BuildRequires: gcc make python3/' rdsu-trace.spec
{ git status --short;printf 'candidate=rdsu-trace.spec\n';git add --dry-run -- rdsu-trace.spec; } > "$lab/logs/package-no-strace-stage-before.log"
git add -- rdsu-trace.spec
git diff --cached --name-status > "$lab/logs/package-no-strace-stage-after.log"
git commit -m 'Experiment: remove strace build dependency'
rc=0
gear-hsh --apt-config="$base/apt/apt-proxy.conf" --lazy --workdir="$base/hasher-no-strace" > "$lab/logs/package-no-strace.log" 2>&1 || rc=$?
printf 'package-no-strace exit=%s\n' "$rc" >> "$lab/logs/package-negative-summary.log"
[[ $rc != 0 ]]
grep -E "FileNotFoundError:.*'strace'" "$lab/logs/package-no-strace.log"
git switch main
gear-hsh --apt-config="$base/apt/apt-proxy.conf" --lazy --workdir="$base/hasher-no-strace" > "$lab/logs/package-dependency-restored.log" 2>&1
printf 'package-dependency-restored exit=0\nPACKAGE_NEGATIVE_PASS\n' >> "$lab/logs/package-negative-summary.log"
cat "$lab/logs/package-negative-summary.log"
