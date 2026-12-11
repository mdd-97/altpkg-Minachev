#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt && $(uname -m) = x86_64 ]]
base=$HOME/rdsu-lab08
verify=$(mktemp -d "$base/verify-main-candidate.XXXXXXXX")
printf '%s\n' "$verify" > "$base/latest-main-candidate-verification.txt"
exec > "$verify/driver.log" 2>&1
set -x
git clone --branch dev https://github.com/mdd-97/altpkg-Minachev.git "$verify/main"
[[ $(git -C "$verify/main" rev-parse HEAD) = be254d367c60f06b8acf1c2a56da8288c6573a19 ]]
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
git -C "$verify/main" status --short > "$verify/final-status.log"
test ! -s "$verify/final-status.log"
git -C "$verify/main" tag -l > "$verify/tags.log"
grep '^lab07$' "$verify/tags.log"
git -C "$verify/main" log -1 --format='MAIN_CANDIDATE %H' >> "$verify/summary.log"
echo 'Separate package publication and final lab08 tags pending' >> "$verify/summary.log"
echo MAIN_CANDIDATE_ACCEPTANCE_PASS >> "$verify/summary.log"
cat "$verify/summary.log"
