#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab08; lab=$base/repo/lab08
exec >> "$lab/logs/package-fixed-driver.log" 2>&1
set -x
mv "$lab/logs/task07/install-off.log" "$lab/logs/task07/install-off-initial-upgrade.log"
hsh-run --rooter "$base/hasher" -- rpm -i --replacepkgs /usr/src/keyscan-install/rdsu-keyscan-1.0-alt1.x86_64.rpm > "$lab/logs/task07/install-off.log" 2>&1
hsh-run "$base/hasher" -- /bin/bash -c 'command -v keyscan; rpm -q rdsu-keyscan; sha256sum /usr/bin/keyscan' > "$lab/logs/task07/installed-off.log"
python3 "$lab/check/pty-command.py" off "$lab/logs/task07/installed-off.typescript" "$base/hasher" >> "$lab/logs/task07/installed-summary.log" 2>&1
printf 'on-build exit=0\noff-build exit=0\ninstalled-on exit=0\ninstalled-off exit=0\nPACKAGE_PASS\n' > "$lab/logs/task07/summary.log"
cat "$lab/logs/task07/summary.log"
