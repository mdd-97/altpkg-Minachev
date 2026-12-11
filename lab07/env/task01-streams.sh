#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/..";export LC_ALL=C
{
 set -x
 strace /bin/true > logs/task01/only-stdout
 rc=$?;printf 'stdout_redirected_exit=%s\n' "$rc"
 wc -l logs/task01/only-stdout
 strace /bin/true 2> logs/task01/only-stderr
 rc=$?;printf 'stderr_redirected_exit=%s\n' "$rc"
 wc -l logs/task01/only-stderr
 cat logs/task01/only-stderr
} > logs/task01/streams-separate.log 2>&1
