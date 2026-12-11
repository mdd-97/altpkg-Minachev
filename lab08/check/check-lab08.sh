#!/bin/bash
set -u
export LC_ALL=C
lab=$(cd -- "$(dirname -- "$0")/.." && pwd)
work=$(mktemp -d "${TMPDIR:-/tmp}/lab08-check.XXXXXXXX")
cleanup() { if [[ -n ${RDSU_CHECK_LOGDIR:-} ]];then mkdir -p "$RDSU_CHECK_LOGDIR"; cp -a "$work/"*.log "$RDSU_CHECK_LOGDIR/" 2>/dev/null || :; fi; rm -rf -- "$work"; }
trap cleanup EXIT
pass=0 fail=0 skip=0
run() {
 local name=$1; shift
 (set -e; "$@") > "$work/$name.log" 2>&1
 local rc=$?
 if [[ $rc = 0 ]]; then
  printf 'PASS %s\n' "$name"; pass=$((pass+1))
 else
  printf 'FAIL %s\n' "$name"; tail -12 "$work/$name.log"; fail=$((fail+1))
 fi
}
profile() {
 python3 - "$lab" <<'PY'
import pathlib,sys,re
p=pathlib.Path(sys.argv[1])
for project,lib,func in [('keyscan','ncurses','initscr'),('rhasher','rhash','rhash_library_init')]:
 s=(p/project/'configure.ac').read_text()
 assert re.search(r'AC_CHECK_LIB\(\['+lib+r'\],\s*\['+func+r'\],\s*\[\],\s*\[AC_MSG_ERROR',s),project+' required library check missing'
print('mandatory library checks PASS')
PY
}
prepare() {
 cp -a "$lab/keyscan" "$work/keyscan"
 cp -a "$lab/rhasher" "$work/rhasher"
 (cd "$work/keyscan"; autoreconf -fisv)
 (cd "$work/rhasher"; autoreconf -fisv)
 mkdir "$work/autoscan"; cp "$lab/keyscan/keyscan.c" "$work/autoscan/"
 cd "$work/autoscan"; autoscan
 grep 'AC_PROG_CC' configure.scan; grep 'unistd.h' configure.scan
 printf '%s\n' 'AC_PREREQ([2.69])' 'AC_INIT([keyscan], [1.0], [https://github.com/mdd-97/altpkg-Minachev/issues])' 'AC_CONFIG_SRCDIR([keyscan.c])' 'AC_PROG_CC' 'AC_OUTPUT' > configure.ac
 autoconf; wc -l configure.ac configure
 test "$(wc -l <configure)" -ge "$((100 * $(wc -l <configure.ac)))"
 ./configure
}
syntax() { bash -n "$lab/check/check-lab08.sh" "$lab/keyscan/test-notty.sh"; python3 -c 'import ast,sys; [ast.parse(open(p).read()) for p in sys.argv[1:]]' "$lab/check/pty-keyscan.py" "$lab/rhasher/test-hashes.py"; }
manual() {
 gcc -Wall -Wextra -Werror -DENABLE_KEYPAD=1 -DWINDOW_MARGIN=2 "$lab/keyscan/keyscan.c" -lncurses -o "$work/manual-on"
 gcc -Wall -Wextra -Werror -DWINDOW_MARGIN=5 "$lab/keyscan/keyscan.c" -lncurses -o "$work/manual-off"
 python3 "$lab/check/pty-keyscan.py" "$work/manual-on" yes 2 "$work/manual-on.typescript"
 python3 "$lab/check/pty-keyscan.py" "$work/manual-off" no 5 "$work/manual-off.typescript"
}
key_build() {
 local mode=$1 margin=$2
 mkdir "$work/key-$mode"; cd "$work/key-$mode"
 "$work/keyscan/configure" "--$mode-keypad" "--with-margin=$margin"
 make V=1; make check
 if [[ $mode = enable ]];then flag=yes; grep '^#define ENABLE_KEYPAD 1' config.h
 else flag=no; grep '^/\* #undef ENABLE_KEYPAD \*/' config.h; fi
 grep "^#define WINDOW_MARGIN $margin$" config.h
 python3 "$lab/check/pty-keyscan.py" ./keyscan "$flag" "$margin" "$work/key-$mode.typescript"
}
negative_test() {
 cp -a "$work/keyscan" "$work/no-tests-src"
 sed -i '/^TESTS =/d' "$work/no-tests-src/Makefile.am"
 (cd "$work/no-tests-src"; autoreconf -fisv)
 mkdir "$work/no-tests-build"; cd "$work/no-tests-build"
 ../no-tests-src/configure; make
 make check > "$work/no-tests-check.log" 2>&1
 test ! -e test-suite.log
 ! grep -Eq 'PASS:|FAIL:' "$work/no-tests-check.log"
 cd "$work/key-enable"
 cp "$work/keyscan/notty.expected" "$work/expected.saved"
 printf 'damaged message\n' > "$work/keyscan/notty.expected"
 local rc=0; make check || rc=$?
 cp "$work/expected.saved" "$work/keyscan/notty.expected"
 test "$rc" != 0
 make check
}
outtree() {
 (cd "$work/keyscan"; find . -type f | sort) > "$work/source.before"
 mkdir "$work/key-extra"; cd "$work/key-extra"
 "$work/keyscan/configure"; make; make check
 (cd "$work/keyscan"; find . -type f | sort) > "$work/source.after"
 diff -u "$work/source.before" "$work/source.after"
 cd "$work"; rm -rf key-extra; mkdir key-extra2; cd key-extra2
 "$work/keyscan/configure"; make; make check
}
rhash_build() {
 local mode=$1
 export CPPFLAGS="${CPPFLAGS:-} $(PKG_CONFIG_PATH="$lab/rhasher:${PKG_CONFIG_PATH:-}" pkg-config --cflags librhash readline)"
 mkdir "$work/rhash-$mode"; cd "$work/rhash-$mode"
 "$work/rhasher/configure" "--$mode-readline"
 make V=1; make check
 ldd ./rhasher > deps
 if [[ $mode = without ]];then ! grep libreadline deps; else grep libreadline deps; fi
}
metadata() {
 export PKG_CONFIG_PATH="$lab/rhasher${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
 pkg-config --cflags --libs librhash readline
 pkg-config --libs librhash | grep -- -lrhash
 pkg-config --libs readline | grep -- -lreadline
 "$work/keyscan/configure" --help | grep -- --disable-keypad
 "$work/keyscan/configure" --help | grep -- --with-margin
}
isolated() {
 local base=${RDSU_LAB08_BASE:-$HOME/rdsu-lab08} target="/usr/src/lab08-acceptance-$$"
 local h=$base/hasher h2=$base/hasher-rhash
 for dir in "$h" "$h2";do
  hsh-run "$dir" -- mkdir -p "$target"
  tar -cf - -C "$work" keyscan rhasher | hsh-run "$dir" -- tar -xf - -C "$target"
 done
 local rc=0
 hsh-run "$h2" -- /bin/bash -c "mkdir '$target/km'; cd '$target/km'; ../keyscan/configure" > "$work/isolated-ncurses.log" 2>&1 || rc=$?
 test "$rc" != 0; grep 'required ncurses library not found' "$work/isolated-ncurses.log"
 rc=0
 hsh-run "$h" -- /bin/bash -c "mkdir '$target/rm'; cd '$target/rm'; ../rhasher/configure" > "$work/isolated-rhash.log" 2>&1 || rc=$?
 test "$rc" != 0; grep 'required librhash not found' "$work/isolated-rhash.log"
 hsh-run "$h" -- /bin/bash -c "mkdir '$target/kp'; cd '$target/kp'; ../keyscan/configure && make && make check"
 hsh-run "$h2" -- /bin/bash -c "mkdir '$target/rp'; cd '$target/rp'; ../rhasher/configure && make && make check && grep '^/\* #undef HAVE_READLINE \*/' config.h"
 for dir in "$h" "$h2";do hsh-run "$dir" -- rm -rf -- "$target";done
}
package() {
 local logs=$lab/logs/task07
 grep -q 'autoreconf -fisv' "$logs/build-on.log"
 grep -q -- '--enable-keypad' "$logs/build-on.log"
 grep -q -- '--disable-keypad' "$logs/build-off.log"
 grep -Eq '# FAIL:[[:space:]]+0' "$logs/build-on.log"
 grep -Eq '# FAIL:[[:space:]]+0' "$logs/build-off.log"
 cmp "$logs/spec-before.sha256" "$logs/spec-after.sha256"
 grep -aq 'KEY_F(1)' "$logs/installed-on.typescript"
 ! grep -aq 'KEY_F(1)' "$logs/installed-off.typescript"
 printf 'RECORDED package builds and installed PTY sessions verified\n'
}
run 01-syntax syntax
run 02-required-library-profile profile
run 03-generate prepare
run 04-manual-pty manual
run 05-config-enabled key_build enable 2
run 06-config-disabled key_build disable 5
run 07-test-negative-restored negative_test
run 08-outtree-recreated outtree
run 09-rhasher-readline rhash_build with
run 10-rhasher-getline rhash_build without
run 11-pkg-config-help metadata
base=${RDSU_LAB08_BASE:-$HOME/rdsu-lab08}
if command -v hsh-run >/dev/null && [[ -d $base/hasher/chroot && -d $base/hasher-rhash/chroot ]];then
 run 12-isolated-live isolated
else
 echo 'SKIP 12-isolated-live (two prepared Hasher environments unavailable)'; skip=$((skip+1))
fi
echo '# 13: RECORDED RPM build and installed PTY logs (no Gear rebuild)'
run 13-package-recorded package
printf 'PASS=%d FAIL=%d SKIP=%d\n' "$pass" "$fail" "$skip"
test "$fail" = 0
