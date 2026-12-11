#!/bin/bash
set -u
base=$(cd "$(dirname "$0")/.." && pwd)
export LC_ALL=C
if [[ -x $HOME/rdsu-lab07/tools/usr/bin/ltrace ]];then
 export PATH="$HOME/rdsu-lab07/tools/usr/bin:$PATH"
 export LAB07_STATIC_LIB="$HOME/rdsu-lab07/tools/usr/lib64"
fi
pass=0 fail=0 skip=0
check(){
 local name=$1;shift
 if "$@";then printf 'PASS %s\n' "$name";pass=$((pass+1));else printf 'FAIL %s\n' "$name";fail=$((fail+1));fi
}
check '00 build (LIVE)' make -s -C "$base/sources" all
check '01 syscall tracing (LIVE)' python3 "$base/check/check-live.py" streams
check '02 filters and fd paths (LIVE)' python3 "$base/check/check-live.py" filters
check '03 children/PID/execve (LIVE)' python3 "$base/check/check-live.py" children
check '04 debug/stripped stack (LIVE)' python3 "$base/check/check-live.py" stack
if command -v ltrace >/dev/null && { rpm -q glibc-devel-static >/dev/null 2>&1 || [[ -f ${LAB07_STATIC_LIB:-/nonexistent}/libc.a ]]; };then
 check '05 library/static levels (LIVE)' python3 "$base/check/check-live.py" levels
else echo 'SKIP 05 library/static: ltrace or static glibc unavailable';skip=$((skip+1));fi
check '06 preload rand (LIVE)' python3 "$base/check/check-live.py" preload
check '07 move/file states/injection/unlink (LIVE)' bash "$base/check/test-move.sh"
check '08 sequence/signals/four tests (LIVE)' bash "$base/check/test-sequence.sh"
check '09 inject once/onwards (LIVE)' python3 "$base/check/check-live.py" modes
check '10 Yama strace/GDB denial (LIVE)' python3 "$base/check/check-live.py" yama
# Privileged/kernel and isolated build evidence is separate and explicitly RECORDED.
if [[ -s $base/logs/03-root-tracers.log ]];then
 check '11 ftrace resources (ADMIN, RECORDED)' grep -q ROOT_TRACERS_PASS "$base/logs/03-root-tracers.log"
elif [[ -s $base/logs/03-root-prepare.log ]];then
 check '11 ftrace resources (ADMIN, RECORDED)' grep -q ROOT_PREPARE_PASS "$base/logs/03-root-prepare.log"
else echo 'SKIP 11 ADMIN: root evidence absent';skip=$((skip+1));fi
if [[ -s $base/logs/package-negative-summary.log ]];then
 check '12 Hasher negative/restored (ISOLATED, RECORDED)' python3 "$base/check/check-live.py" package
else echo 'SKIP 12 ISOLATED: Hasher evidence absent';skip=$((skip+1));fi
printf 'PASS=%s FAIL=%s SKIP=%s\n' "$pass" "$fail" "$skip"
[[ $fail = 0 ]]
