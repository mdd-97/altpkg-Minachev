#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab07;lab=$base/repo/lab07;pkg=$base/package
mkdir -p "$base/apt";cat > "$base/apt/sources.list" <<'EOF'
rpm [p11] https://ftp.altlinux.org/pub/distributions/ALTLinux p11/branch/x86_64 classic
rpm [p11] https://ftp.altlinux.org/pub/distributions/ALTLinux p11/branch/noarch classic
EOF
cat > "$base/apt/apt.conf" <<EOF
Dir::Etc::SourceList "$base/apt/sources.list";
Acquire::https::Timeout "30";
Acquire::Retries "2";
EOF
cd "$pkg"
[[ $(git branch --show-current) = main ]]
runbuild(){
 local name=$1 dir=$2 rc=0
 gear-hsh --apt-config="$base/apt/apt.conf" --lazy --workdir="$dir" > "$lab/logs/$name.log" 2>&1 || rc=$?
 printf '%s exit=%s\n' "$name" "$rc" | tee -a "$lab/logs/package-negative-summary.log"
 return "$rc"
}
runbuild package-restored-https "$base/hasher"
echo 'package-restored exit=0 (HTTPS retry)' >> "$lab/logs/package-negative-summary.log"
git switch -c experiment-no-strace
sed -i 's/BuildRequires: gcc make python3 strace/BuildRequires: gcc make python3/' rdsu-trace.spec
{ git status --short;printf 'candidate=rdsu-trace.spec\n';git add --dry-run -- rdsu-trace.spec; } > "$lab/logs/package-no-strace-stage-before.log"
git add -- rdsu-trace.spec
git diff --cached --name-status > "$lab/logs/package-no-strace-stage-after.log"
git commit -m 'Experiment: remove strace build dependency'
rc=0
runbuild package-no-strace "$base/hasher-no-strace" || rc=$?
if [[ $rc = 0 ]];then echo UNEXPECTED_SUCCESS;git switch main;exit 1;fi
# Missing executable must be the cause; an unrelated network failure is insufficient.
grep -E 'strace.*No such file|No such file.*strace' "$lab/logs/package-no-strace.log"
git switch main
runbuild package-dependency-restored "$base/hasher-no-strace"
echo PACKAGE_NEGATIVE_PASS | tee -a "$lab/logs/package-negative-summary.log"
