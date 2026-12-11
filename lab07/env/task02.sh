#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/..";export LC_ALL=C
out=$PWD/logs/task02;mkdir -p "$out"
work='for i in 1 2 3 4; do /bin/ls sources >/dev/null; /bin/true; done'
strace -o "$out/no-follow" /bin/sh -c "$work"
strace -fo "$out/follow" /bin/sh -c "$work"
strace -fo "$out/exec" -e trace=execve /bin/sh -c "$work"
strace -f -o "$out/separate-options" -e trace=execve /bin/sh -c "$work"
strace -k -o "$out/stack-debug" -e trace=write sources/levels hello
cp sources/levels "$out/levels-stripped"
strip "$out/levels-stripped"
strace -k -o "$out/stack-stripped" -e trace=write "$out/levels-stripped" hello
readelf -S sources/levels > "$out/debug-sections"
readelf -S "$out/levels-stripped" > "$out/stripped-sections"
{
 wc -lc "$out/no-follow" "$out/follow"
 printf 'PID-prefixed/total: ';grep -Ec '^[0-9]+ ' "$out/follow";wc -l < "$out/follow"
 printf 'successful execve: ';grep -Ec 'execve\(.*= 0$' "$out/exec"
 grep 'SIGCHLD' "$out/follow"
 echo 'debug frames:';head -12 "$out/stack-debug"
 echo 'stripped frames:';head -12 "$out/stack-stripped"
 echo TASK02_CAPTURED
} > "$out/summary"
