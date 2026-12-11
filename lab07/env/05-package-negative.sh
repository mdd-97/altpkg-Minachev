#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab07;lab=$base/repo/lab07;pkg=$base/package
cd "$pkg"
stage(){
 local path=$1 name=$2
 { git status --short;printf 'candidate=%s\n' "$path";git add --dry-run -- "$path"; } > "$lab/logs/$name-stage-before.log"
 git add -- "$path"
 git diff --cached --name-status > "$lab/logs/$name-stage-after.log"
}
runbuild(){
 local name=$1 dir=$2 rc=0
 gear-hsh --lazy --workdir="$dir" > "$lab/logs/$name.log" 2>&1 || rc=$?
 printf '%s exit=%s\n' "$name" "$rc" | tee -a "$lab/logs/package-negative-summary.log"
 return "$rc"
}
: > "$lab/logs/package-negative-summary.log"
git switch -c experiment-bad-reference
printf 'damaged\n' >> check/sequence-normal.expected
stage check/sequence-normal.expected package-bad-ref
git commit -m 'Experiment: intentionally corrupt normal test reference'
if runbuild package-bad-reference "$base/hasher";then echo 'UNEXPECTED_SUCCESS';exit 1;fi
grep -E 'FAIL normal|Error|Bad exit' "$lab/logs/package-bad-reference.log" | tail -6
git switch main
runbuild package-restored "$base/hasher"
git switch -c experiment-no-strace
sed -i 's/BuildRequires: gcc make python3 strace/BuildRequires: gcc make python3/' rdsu-trace.spec
stage rdsu-trace.spec package-no-strace
git commit -m 'Experiment: remove strace build dependency'
if runbuild package-no-strace "$base/hasher-no-strace";then echo 'UNEXPECTED_SUCCESS';exit 1;fi
grep -E 'strace|No such file|Error|Bad exit' "$lab/logs/package-no-strace.log" | tail -9
git switch main
runbuild package-dependency-restored "$base/hasher-no-strace"
git status --short
echo PACKAGE_NEGATIVE_PASS | tee -a "$lab/logs/package-negative-summary.log"
