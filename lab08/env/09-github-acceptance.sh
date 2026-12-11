#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt && $(uname -m) = x86_64 ]]
base=$HOME/rdsu-lab08
verify=$(mktemp -d "$base/verify-github.XXXXXXXX")
printf '%s\n' "$verify" > "$base/latest-github-verification.txt"
exec > "$verify/driver.log" 2>&1
set -x
git clone --branch dev https://github.com/mdd-97/altpkg-Minachev.git "$verify/main"
git clone --branch main https://github.com/mdd-97/rdsu-keyscan-Minachev.git "$verify/package"
lab=$verify/main/lab08
export CPPFLAGS="-I$base/tools/usr/include"
export LDFLAGS="-L$base/tools/usr/lib64 -Wl,-rpath,$base/tools/usr/lib64"
export PKG_CONFIG_PATH="$lab/rhasher:$base/tools/usr/lib64/pkgconfig"
runcheck(){
 local name=$1 expected=$2 rc=0
 RDSU_CHECK_LOGDIR="$verify/$name-details" bash "$lab/check/check-lab08.sh" > "$verify/$name.log" 2>&1 || rc=$?
 printf '%s exit=%s\n' "$name" "$rc" >> "$verify/summary.log"
 if [[ $expected = success ]];then test "$rc" = 0;else test "$rc" != 0;fi
}
runcheck main-positive success
cp "$lab/keyscan/configure.ac" "$verify/profile.saved"
sed -i '/^AC_CHECK_LIB(\[ncurses\]/d' "$lab/keyscan/configure.ac"
runcheck main-negative failure
grep '^FAIL 02-required-library-profile' "$verify/main-negative.log"
cp "$verify/profile.saved" "$lab/keyscan/configure.ac"
runcheck main-restored success
for p in keyscan rhasher; do (cd "$lab/$p" && autoreconf -fisv) > "$verify/ignore-$p.log" 2>&1; done
git -C "$verify/main" ls-files --others --exclude-standard lab08/keyscan lab08/rhasher > "$verify/unignored-main.list"
test ! -s "$verify/unignored-main.list"
git -C "$verify/main" ls-files lab08/keyscan lab08/rhasher | grep -E '/(configure|Makefile.in|config.h.in|config.h|aclocal.m4|compile|depcomp|test-driver)$' > "$verify/tracked-generated.list" || :
test ! -s "$verify/tracked-generated.list"
git -C "$verify/main" tag -l lab08 > "$verify/main-tag.log"
grep '^lab08$' "$verify/main-tag.log"
cd "$verify/package"
autoreconf -fisv > "$verify/package-generate.log" 2>&1
mkdir build; cd build
../configure > "$verify/package-configure.log" 2>&1
make V=1 > "$verify/package-build.log" 2>&1
make check > "$verify/package-check.log" 2>&1
echo 'package-positive exit=0' >> "$verify/summary.log"
python3 "$lab/check/pty-keyscan.py" ./keyscan yes 2 "$verify/package-on.typescript" >> "$verify/summary.log"
cd ..
git ls-files --others --exclude-standard > "$verify/unignored-package.list"
test ! -s "$verify/unignored-package.list"
git tag -l lab08 > "$verify/package-tag.log"; grep '^lab08$' "$verify/package-tag.log"
for f in keyscan.c configure.ac Makefile.am test-notty.sh notty.expected;do cmp "$lab/keyscan/$f" "$verify/package/$f";done
cmp "$lab/specs/rdsu-keyscan.spec" "$verify/package/rdsu-keyscan.spec"
{ git -C "$verify/main" log -1 --format='MAIN %H'; git -C "$verify/package" log -1 --format='PACKAGE %H'; git -C "$verify/main" cat-file -t refs/tags/lab08; git -C "$verify/package" cat-file -t refs/tags/lab08; } >> "$verify/summary.log"
echo GITHUB_ACCEPTANCE_PASS >> "$verify/summary.log"
cat "$verify/summary.log"
