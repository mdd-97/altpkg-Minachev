#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
lab=$HOME/rdsu-lab08/repo/lab08
work=$HOME/rdsu-lab08/work
mkdir -p "$work" "$lab/logs/task01" "$lab/logs/task02" "$lab/logs/task03" "$lab/logs/task04" "$lab/logs/task05"
exec > "$lab/logs/keyscan-driver.log" 2>&1
set -x
cp -a "$lab/keyscan" "$work/manual"
cd "$work/manual"
gcc -Wall -Wextra -Werror -DENABLE_KEYPAD=1 -DWINDOW_MARGIN=2 keyscan.c -lncurses -o keyscan-on
gcc -Wall -Wextra -Werror -DWINDOW_MARGIN=5 keyscan.c -lncurses -o keyscan-off
python3 "$lab/check/pty-keyscan.py" ./keyscan-on yes 2 "$lab/logs/task01/manual-on.typescript"
python3 "$lab/check/pty-keyscan.py" ./keyscan-off no 5 "$lab/logs/task01/manual-off.typescript"
rc=0; ./keyscan-on </dev/null > "$lab/logs/task01/notty.stdout" 2> "$lab/logs/task01/notty.stderr" || rc=$?
echo "notty exit=$rc"; test "$rc" = 2
mkdir "$work/scan"; cp keyscan.c "$work/scan/"; cd "$work/scan"
autoscan > "$lab/logs/task01/autoscan.log" 2>&1
cp configure.scan "$lab/logs/task01/autoscan-profile.txt"
cat > configure.ac <<'EOF'
AC_PREREQ([2.69])
AC_INIT([rdsu-keyscan-Minachev], [1.0], [https://github.com/mdd-97/altpkg-Minachev/issues])
AC_CONFIG_SRCDIR([keyscan.c])
AC_PROG_CC
AC_OUTPUT
EOF
autoconf
wc -l configure.ac configure | tee "$lab/logs/task01/line-counts"
test "$(wc -l <configure)" -ge "$((100 * $(wc -l <configure.ac)))"
./configure > "$lab/logs/task01/configure.log" 2>&1
cp configure.ac "$lab/logs/task01/minimal-profile.txt"
# Before TESTS exists, make check must not execute a test.
cp -a "$lab/keyscan" "$work/no-tests"
cd "$work/no-tests"; sed -i '/^TESTS =/d' Makefile.am
autoreconf -fisv > "$lab/logs/task04/autoreconf-no-tests.log" 2>&1
./configure > "$lab/logs/task04/configure-no-tests.log" 2>&1
make > "$lab/logs/task04/build-no-tests.log" 2>&1
make check > "$lab/logs/task04/check-before-tests.log" 2>&1
test ! -e test-suite.log
cd "$lab/keyscan"
autoreconf -fisv > "$lab/logs/task04/autoreconf.log" 2>&1
./configure --help > "$lab/logs/task03/configure-help.log"
cp config.h.in "$lab/logs/task03/config.h.in.txt"
./configure --enable-keypad --with-margin=2 > "$lab/logs/task03/configure-on.log" 2>&1
cp config.h "$lab/logs/task03/config-on.h.txt"
make V=1 > "$lab/logs/task05/in-tree-build.log" 2>&1
python3 "$lab/check/pty-keyscan.py" ./keyscan yes 2 "$lab/logs/task03/config-on.typescript"
make check > "$lab/logs/task04/check-good.log" 2>&1
cp test-suite.log "$lab/logs/task04/suite-good.log"
cp notty.expected "$work/notty.expected.saved"
printf 'wrong expected message\n' > notty.expected
rc=0; make check > "$lab/logs/task04/check-bad.log" 2>&1 || rc=$?
echo "bad-test exit=$rc" | tee "$lab/logs/task04/negative-summary"
test "$rc" != 0; grep 'FAIL: test-notty.sh' "$lab/logs/task04/check-bad.log"
cp test-suite.log "$lab/logs/task04/suite-bad.log"
cp "$work/notty.expected.saved" notty.expected
make check > "$lab/logs/task04/check-restored.log" 2>&1
echo 'restored-test exit=0' >> "$lab/logs/task04/negative-summary"
make distclean > "$lab/logs/task05/distclean.log" 2>&1
find . -type f | LC_ALL=C sort > "$lab/logs/task05/source-before.list"
mkdir "$work/build-off"; cd "$work/build-off"
"$lab/keyscan/configure" --disable-keypad --with-margin=5 > "$lab/logs/task03/configure-off.log" 2>&1
cp config.h "$lab/logs/task03/config-off.h.txt"
rc=0; diff -u "$lab/logs/task03/config-on.h.txt" "$lab/logs/task03/config-off.h.txt" > "$lab/logs/task03/config.diff" || rc=$?
test "$rc" = 1
make V=1 > "$lab/logs/task05/out-tree-build.log" 2>&1
make check > "$lab/logs/task05/out-tree-check.log" 2>&1
python3 "$lab/check/pty-keyscan.py" ./keyscan no 5 "$lab/logs/task03/config-off.typescript"
cd "$lab/keyscan"
find . -type f | LC_ALL=C sort > "$lab/logs/task05/source-after.list"
diff -u "$lab/logs/task05/source-before.list" "$lab/logs/task05/source-after.list" > "$lab/logs/task05/source.diff"
cd "$work"; rm -rf -- build-off
mkdir build-again; cd build-again
"$lab/keyscan/configure" --enable-keypad --with-margin=2 > "$lab/logs/task05/reconfigure.log" 2>&1
make > "$lab/logs/task05/rebuild.log" 2>&1
make check > "$lab/logs/task05/recheck.log" 2>&1
echo KEYSCAN_TASKS_1_5_PASS
