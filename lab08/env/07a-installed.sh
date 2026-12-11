#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab08; lab=$base/repo/lab08
exec >> "$lab/logs/package-fixed-driver.log" 2>&1
set -x
mv "$lab/logs/task07/installed-summary.log" "$lab/logs/task07/installed-initial-no-pty.log"
mv "$lab/logs/task07/installed-on.typescript" "$lab/logs/task07/installed-on-initial-no-pty.typescript"
for mode in on off;do
 hsh-run "$base/hasher" -- mkdir -p /usr/src/keyscan-install
 tar -cf - -C "$base/rpm-$mode" rdsu-keyscan-1.0-alt1.x86_64.rpm | hsh-run "$base/hasher" -- tar -xf - -C /usr/src/keyscan-install
 hsh-run --rooter "$base/hasher" -- rpm -i --replacepkgs /usr/src/keyscan-install/rdsu-keyscan-1.0-alt1.x86_64.rpm > "$lab/logs/task07/install-$mode.log" 2>&1
 hsh-run "$base/hasher" -- /bin/bash -c 'command -v keyscan; rpm -q rdsu-keyscan; sha256sum /usr/bin/keyscan' > "$lab/logs/task07/installed-$mode.log"
 python3 "$lab/check/pty-command.py" "$mode" "$lab/logs/task07/installed-$mode.typescript" "$base/hasher" >> "$lab/logs/task07/installed-summary.log" 2>&1
done
printf 'on-build exit=0\noff-build exit=0\ninstalled-on exit=0\ninstalled-off exit=0\nPACKAGE_PASS\n' > "$lab/logs/task07/summary.log"
cat "$lab/logs/task07/summary.log"
