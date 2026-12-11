#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab08; lab=$base/repo/lab08; pkg=$base/package
oldpid=$(pgrep -f '^bash /home/user/rdsu-lab08/repo/lab08/env/06-package.sh$' || :)
if [[ -n $oldpid ]];then
 for ((i=0;i<600;i++)); do kill -0 "$oldpid" 2>/dev/null || break; sleep 2;done
 ! kill -0 "$oldpid" 2>/dev/null
fi
mv "$lab/logs/task07" "$lab/logs/task07-initial-bad-macro"
mkdir "$lab/logs/task07"
exec > "$lab/logs/package-fixed-driver.log" 2>&1
set -x
cp "$lab/specs/rdsu-keyscan.spec" "$pkg/"
cp "$lab/specs/PACKAGE_README.md" "$pkg/README.md"
cd "$pkg"
paths=(rdsu-keyscan.spec README.md)
{ git status --short; printf 'CANDIDATE %s\n' "${paths[@]}"; git add --dry-run -- "${paths[@]}"; } > "$lab/logs/task07/stage-before.log"
git add -- "${paths[@]}"
git diff --cached --name-status > "$lab/logs/task07/stage-after.log"
git commit -m 'Bound keypad macro arguments and document package build'
sha256sum rdsu-keyscan.spec > "$lab/logs/task07/spec-before.sha256"
for mode in on off;do
 args=()
 [[ $mode = on ]] || args+=(--rpmbuild-args='--disable keypad')
 gear-hsh --apt-config="$base/apt/apt.conf" --lazy --workdir="$base/hasher" "${args[@]}" > "$lab/logs/task07/build-$mode.log" 2>&1
 ! grep -q 'invalid option\|Unknown option' "$lab/logs/task07/build-$mode.log"
 if [[ $mode = on ]];then grep -q -- '--enable-keypad' "$lab/logs/task07/build-$mode.log";else grep -q -- '--disable-keypad' "$lab/logs/task07/build-$mode.log";fi
 grep -Eq '# FAIL:[[:space:]]+0' "$lab/logs/task07/build-$mode.log"
 cp "$base/hasher/repo/x86_64/RPMS.hasher/"rdsu-keyscan-1.0-alt1.x86_64.rpm "$base/rpm-$mode/"
done
sha256sum rdsu-keyscan.spec > "$lab/logs/task07/spec-after.sha256"
diff -u "$lab/logs/task07/spec-before.sha256" "$lab/logs/task07/spec-after.sha256"
for mode in on off;do
 hsh-run "$base/hasher" -- mkdir -p /usr/src/keyscan-install
 tar -cf - -C "$base/rpm-$mode" rdsu-keyscan-1.0-alt1.x86_64.rpm | hsh-run "$base/hasher" -- tar -xf - -C /usr/src/keyscan-install
 hsh-run --rooter "$base/hasher" -- rpm -i --replacepkgs /usr/src/keyscan-install/rdsu-keyscan-1.0-alt1.x86_64.rpm > "$lab/logs/task07/install-$mode.log" 2>&1
 hsh-run "$base/hasher" -- /bin/bash -c 'command -v keyscan; rpm -q rdsu-keyscan; sha256sum /usr/bin/keyscan' > "$lab/logs/task07/installed-$mode.log"
 python3 "$lab/check/pty-command.py" "$mode" "$lab/logs/task07/installed-$mode.typescript" "$base/hasher" >> "$lab/logs/task07/installed-summary.log" 2>&1
done
printf 'on-build exit=0\noff-build exit=0\ninstalled-on exit=0\ninstalled-off exit=0\nPACKAGE_PASS\n' > "$lab/logs/task07/summary.log"
cat "$lab/logs/task07/summary.log"
