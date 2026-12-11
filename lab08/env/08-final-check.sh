#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab08; lab=$base/repo/lab08
for ((i=0;i<900;i++));do
 pgrep -f '^bash /home/user/rdsu-lab08/repo/lab08/env/07-package-fix.sh$' >/dev/null || break
 sleep 2
done
grep -q '^PACKAGE_PASS$' "$lab/logs/task07/summary.log"
export CPPFLAGS="-I$base/tools/usr/include"
export LDFLAGS="-L$base/tools/usr/lib64 -Wl,-rpath,$base/tools/usr/lib64"
export PKG_CONFIG_PATH="$lab/rhasher:$base/tools/usr/lib64/pkgconfig"
export RDSU_CHECK_LOGDIR="$lab/logs/check-final-details"
rc=0
bash "$lab/check/check-lab08.sh" > "$lab/logs/check-final.log" 2>&1 || rc=$?
printf 'check-final exit=%s\n' "$rc" > "$lab/logs/check-final-summary.log"
cat "$lab/logs/check-final.log" "$lab/logs/check-final-summary.log"
exit "$rc"
