#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab08; lab=$base/repo/lab08; h=$base/hasher
mkdir -p "$lab/logs/task02" "$lab/logs/task06-isolated"
exec > "$lab/logs/isolated-driver.log" 2>&1
set -x
hsh-run "$h" -- mkdir -p /usr/src/lab08
tar -cf - -C "$lab" keyscan rhasher | hsh-run "$h" -- tar -xf - -C /usr/src/lab08
hsh-run "$h" -- rpm -qa | sort > "$lab/logs/task02/packages-missing.list"
rc=0
hsh-run "$h" -- /bin/bash -c 'mkdir -p /usr/src/key-missing; cd /usr/src/key-missing; /usr/src/lab08/keyscan/configure' > "$lab/logs/task02/configure-missing.log" 2>&1 || rc=$?
echo "ncurses-missing exit=$rc" | tee "$lab/logs/isolated-summary.log"
test "$rc" != 0; grep 'required ncurses library not found' "$lab/logs/task02/configure-missing.log"
hsh-run "$h" -- cat /usr/src/key-missing/config.log > "$lab/logs/task02/config-missing.log"
rc=0
hsh-run "$h" -- /bin/bash -c 'mkdir -p /usr/src/rhash-missing; cd /usr/src/rhash-missing; /usr/src/lab08/rhasher/configure' > "$lab/logs/task06-isolated/configure-required-missing.log" 2>&1 || rc=$?
echo "rhash-missing exit=$rc" | tee -a "$lab/logs/isolated-summary.log"
test "$rc" != 0; grep 'required librhash not found' "$lab/logs/task06-isolated/configure-required-missing.log"
hsh-install "$h" libncurses-devel > "$lab/logs/task02/install-devel.log" 2>&1
hsh-run "$h" -- /bin/bash -c 'mkdir -p /usr/src/key-present; cd /usr/src/key-present; /usr/src/lab08/keyscan/configure && make V=1 && make check' > "$lab/logs/task02/present-build.log" 2>&1
hsh-run "$h" -- cat /usr/src/key-present/config.log > "$lab/logs/task02/config-present.log"
echo 'ncurses-present configure/build/check exit=0' >> "$lab/logs/isolated-summary.log"
h2=$base/hasher-rhash
mkdir -p "$h2"
hsh --apt-config="$base/apt/apt.conf" --cache-dir="$h/cache" --initroot-only --workdir="$h2" > "$lab/logs/task06-isolated/init.log" 2>&1
hsh-install "$h2" gcc make python3 librhash-devel > "$lab/logs/task06-isolated/install.log" 2>&1
hsh-run "$h2" -- mkdir -p /usr/src/lab08
tar -cf - -C "$lab" rhasher | hsh-run "$h2" -- tar -xf - -C /usr/src/lab08
hsh-run "$h2" -- rpm -qa | sort > "$lab/logs/task06-isolated/packages-optional-missing.list"
! grep '^libreadline-devel-' "$lab/logs/task06-isolated/packages-optional-missing.list"
hsh-run "$h2" -- /bin/bash -c 'mkdir -p /usr/src/rhash-optional; cd /usr/src/rhash-optional; /usr/src/lab08/rhasher/configure && make V=1 && make check && ldd rhasher' > "$lab/logs/task06-isolated/optional-missing-build.log" 2>&1
hsh-run "$h2" -- cat /usr/src/rhash-optional/config.h > "$lab/logs/task06-isolated/config-optional.h.txt"
grep '^/\* #undef HAVE_READLINE \*/' "$lab/logs/task06-isolated/config-optional.h.txt"
echo 'rhash-present readline-missing configure/build/check exit=0' >> "$lab/logs/isolated-summary.log"
echo ISOLATED_PASS >> "$lab/logs/isolated-summary.log"
cat "$lab/logs/isolated-summary.log"
df -h /
