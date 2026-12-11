#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export LC_ALL=C.UTF-8
out=$PWD/logs/task01;mkdir -p "$out"
strace /bin/true > "$out/true.stdout" 2> "$out/true.stderr"
strace /bin/ls sources > "$out/ls.stdout" 2> "$out/ls.stderr"
strace -c /bin/ls sources > /dev/null 2> "$out/stats"
strace -o "$out/full" /bin/ls sources >/dev/null
strace -o "$out/file" -e trace=file /bin/ls sources >/dev/null
strace -o "$out/openat" -e trace=openat /bin/ls sources >/dev/null
strace -o "$out/path" -e trace=openat -P /etc/ld.so.cache -P /usr/lib/locale/locale-archive /bin/ls sources >/dev/null
strace -o "$out/success" -e trace=openat -P /etc/ld.so.cache -P /usr/lib/locale/locale-archive -z /bin/ls sources >/dev/null
# A missing path gives a strictly smaller success-only set in a controlled workload.
strace -o "$out/two-paths" -e trace=openat -P /etc/ld.so.cache -P /nonexistent-lab07 /bin/sh -c 'cat /nonexistent-lab07; cat /etc/ld.so.cache >/dev/null' >/dev/null 2>&1 || :
strace -o "$out/two-paths-success" -e trace=openat -P /etc/ld.so.cache -P /nonexistent-lab07 -z /bin/sh -c 'cat /nonexistent-lab07; cat /etc/ld.so.cache >/dev/null' >/dev/null 2>&1 || :
strace -o "$out/fd-numeric" -s 8 /bin/ls sources >/dev/null
strace -o "$out/fd-path" -ys 256 /bin/ls sources >/dev/null
# Minimal environment is safe for publication and contains no account secrets.
env -i PATH=/usr/bin:/bin LC_ALL=C LAB07_MARKER=visible-environment strace -vo "$out/environment" /bin/true
{
 echo 'true stderr/stdout lines:'; wc -l "$out/true.stderr" "$out/true.stdout"
 echo 'ls stderr/stdout lines:'; wc -l "$out/ls.stderr" "$out/ls.stdout"
 echo 'filter lines (including exit marker):'
 for x in full file openat path success;do printf '%s ' "$x";wc -l < "$out/$x";done
 echo 'controlled path/error filter:'; wc -l "$out/two-paths" "$out/two-paths-success"
 echo 'top 3 syscalls by calls:'
 awk 'NF>=5 && $1 ~ /^[0-9]/ && $NF!="total" {print $4,$NF}' "$out/stats" | sort -nr | head -3
 echo TASK01_PASS
} > "$out/summary"
