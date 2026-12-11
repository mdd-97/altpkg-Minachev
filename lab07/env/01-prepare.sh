#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt && $(uname -m) = x86_64 ]]
grep -q 'ALT_BRANCH_ID="p11"' /etc/os-release
base=$HOME/rdsu-lab07
mkdir -p "$base"
[[ ! -e $base/repo ]] && git clone --branch dev https://github.com/mdd-97/altpkg-Minachev.git "$base/repo"
cd "$base/repo"
git status --short
git log -1 --oneline
git show-ref --tags
mkdir -p lab07/{sources,specs,logs,check,env}
{ date -Is; hostname; cat /etc/os-release; uname -a; getconf _NPROCESSORS_ONLN; free -h; df -h /; strace -V; gcc --version; rpm -q hasher gear; cat /proc/sys/kernel/yama/ptrace_scope; } > lab07/logs/00-platform.log
