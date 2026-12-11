#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt && $(uname -m) = x86_64 ]]
base=$HOME/rdsu-lab08
verify=$(mktemp -d "$base/verify-package.XXXXXXXX")
printf '%s\n' "$verify" > "$base/latest-package-verification.txt"
exec > "$verify/driver.log" 2>&1
set -x
git clone --branch main https://github.com/mdd-97/rdsu-keyscan-Minachev.git "$verify/package"
[[ $(git -C "$verify/package" rev-parse HEAD) = 62d40e30071c4a4181f0f40e1ef25c1ffe5707cb ]]
git -C "$verify/package" cat-file -t refs/tags/lab08 | grep '^tag$'
git -C "$verify/package" tag -l lab08 > "$verify/tag.log"
source=$(cat "$base/latest-main-candidate-verification.txt")/main/lab08
for f in keyscan.c configure.ac Makefile.am test-notty.sh notty.expected;do cmp "$source/keyscan/$f" "$verify/package/$f";done
cmp "$source/specs/rdsu-keyscan.spec" "$verify/package/rdsu-keyscan.spec"
cd "$verify/package"
autoreconf -fisv > "$verify/generate.log" 2>&1
mkdir build; cd build
../configure --enable-keypad --with-margin=2 > "$verify/configure.log" 2>&1
make V=1 > "$verify/build.log" 2>&1
make check > "$verify/check-positive.log" 2>&1
echo 'package-positive exit=0' > "$verify/summary.log"
git -C "$verify/package" ls-files --others --exclude-standard > "$verify/unignored.list"
test ! -s "$verify/unignored.list"
git -C "$verify/package" status --short > "$verify/final-status.log"
test ! -s "$verify/final-status.log"
git -C "$verify/package" ls-files | grep -E '^(configure|Makefile.in|config.h.in|config.h|aclocal.m4|compile|depcomp|test-driver)$' > "$verify/tracked-generated.list" || :
test ! -s "$verify/tracked-generated.list"
git -C "$verify/package" log -1 --format='PACKAGE %H' >> "$verify/summary.log"
echo 'Core sources and spec equal to tested main candidate and RPM sources' >> "$verify/summary.log"
echo PACKAGE_GITHUB_ACCEPTANCE_PASS >> "$verify/summary.log"
cat "$verify/summary.log"
