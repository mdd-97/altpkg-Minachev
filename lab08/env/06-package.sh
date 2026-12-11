#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab08; lab=$base/repo/lab08; pkg=$base/package
mkdir -p "$pkg/.gear" "$lab/logs/task07" "$base/rpm-on" "$base/rpm-off"
exec > "$lab/logs/package-driver.log" 2>&1
set -x
cp "$lab/keyscan/"{keyscan.c,configure.ac,Makefile.am,test-notty.sh,notty.expected} "$pkg/"
cp "$lab/specs/rdsu-keyscan.spec" "$pkg/"
cp "$lab/specs/rules" "$pkg/.gear/"
cp "$lab/.gitignore" "$pkg/.gitignore"
printf '\n/keyscan\n' >> "$pkg/.gitignore"
cd "$pkg"
git -c init.defaultBranch=main init
git config user.name 'Damir Minachev'
git config user.email 'mdd97@yandex.ru'
paths=(.gitignore .gear/rules keyscan.c configure.ac Makefile.am test-notty.sh notty.expected rdsu-keyscan.spec)
{ git status --short; printf 'CANDIDATE %s\n' "${paths[@]}"; git add --dry-run -- "${paths[@]}"; } > "$lab/logs/task07/stage-before.log"
git add -- "${paths[@]}"
git diff --cached --name-status > "$lab/logs/task07/stage-after.log"
git commit -m 'Add configurable keyscan with Autotools and RPM check'
sha256sum rdsu-keyscan.spec > "$lab/logs/task07/spec-before.sha256"
gear-hsh --apt-config="$base/apt/apt.conf" --lazy --workdir="$base/hasher" > "$lab/logs/task07/build-on.log" 2>&1
cp "$base/hasher/repo/x86_64/RPMS.hasher/"rdsu-keyscan-1.0-alt1.x86_64.rpm "$base/rpm-on/"
gear-hsh --apt-config="$base/apt/apt.conf" --lazy --workdir="$base/hasher" --rpmbuild-args='--disable keypad' > "$lab/logs/task07/build-off.log" 2>&1
cp "$base/hasher/repo/x86_64/RPMS.hasher/"rdsu-keyscan-1.0-alt1.x86_64.rpm "$base/rpm-off/"
sha256sum rdsu-keyscan.spec > "$lab/logs/task07/spec-after.sha256"
diff -u "$lab/logs/task07/spec-before.sha256" "$lab/logs/task07/spec-after.sha256"
for mode in on off; do
 hsh-install "$base/hasher" "$base/rpm-$mode/rdsu-keyscan-1.0-alt1.x86_64.rpm" > "$lab/logs/task07/install-$mode.log" 2>&1
 # The command under script(1) enters Hasher and executes the installed binary.
 hsh-run "$base/hasher" -- /bin/bash -c 'command -v keyscan; rpm -q rdsu-keyscan' > "$lab/logs/task07/installed-$mode.log"
 python3 "$lab/check/pty-command.py" "$mode" "$lab/logs/task07/installed-$mode.typescript" "$base/hasher"
done
echo PACKAGE_PASS
