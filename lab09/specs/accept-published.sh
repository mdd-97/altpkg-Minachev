#!/bin/bash
set -euo pipefail
export LC_ALL=C
unset LANGUAGE
[[ $(hostname -s) = rdsu-alt && $(uname -m) = x86_64 ]]
. /etc/os-release
[[ $ALT_BRANCH_ID = p11 ]]
base=$(realpath -- "$1")
main_url=$2
main_commit=$3
verify=$(mktemp -d "$base/accept.XXXXXXXX")
printf '%s\n' "$verify" | tee "$base/latest-accept.txt"
mkdir "$verify/logs"
exec > "$verify/logs/driver.log" 2>&1
trap 'rc=$?; echo "exit=$rc"' EXIT
set -x
git clone --branch dev "$main_url" "$verify/main"
cd "$verify/main"
test "$(git rev-parse HEAD)" = "$main_commit"
test "$(git cat-file -t refs/tags/lab09)" = tag
test "$(git rev-parse 'lab09^{}')" = "$main_commit"
git tag -l lab09
git ls-files lab09 > "$verify/logs/files.txt"
git ls-files --error-unmatch lab09/po/ru.po lab09/po/Makevars \
    lab09/po/POTFILES.in lab09/po/LINGUAS
if grep -E '\.(pot|mo|gmo)$|/(configure|config\.h|Makefile\.in|Makefile\.in\.in)$' "$verify/logs/files.txt"; then
    exit 2
fi
cd lab09
bash -n check/check-lab09.sh
positive() {
    LC_ALL="$2" LAB09_LOG_DIR="$verify/logs/$1" \
        bash check/check-lab09.sh > "$verify/logs/$1-summary.log" 2>&1
    grep -qx 'PASS=6 FAIL=0 SKIP=1' "$verify/logs/$1-summary.log"
    printf '%s LC_ALL=%s exit=0\n' "$1" "$2" >> "$verify/logs/summary.log"
}
positive positive-1 C
positive positive-2 de_DE.UTF-8
cmp "$verify/logs/positive-1-summary.log" "$verify/logs/positive-2-summary.log"
cp po/ru.po "$verify/original.po"
sed -i '/^msgid "Message catalog demo"$/i #, fuzzy' po/ru.po
git diff -- po/ru.po > "$verify/logs/mutation.diff"
rc=0
LAB09_LOG_DIR="$verify/logs/negative" bash check/check-lab09.sh > "$verify/logs/negative-summary.log" 2>&1 || rc=$?
cp "$verify/original.po" po/ru.po
test "$rc" = 1
grep -qx 'PASS=4 FAIL=2 SKIP=1' "$verify/logs/negative-summary.log"
grep -q '^FAIL plural' "$verify/logs/negative-summary.log"
grep -q '^FAIL autotools' "$verify/logs/negative-summary.log"
printf 'negative exit=%d\n' "$rc" >> "$verify/logs/summary.log"
positive restored ru_RU.UTF-8
test -z "$(git status --porcelain)"
printf 'main %s lab09 annotated\n' "$main_commit" >> "$verify/logs/summary.log"
if [[ $# = 5 ]]; then
    git clone --branch main "$4" "$verify/package"
    test "$(git -C "$verify/package" rev-parse HEAD)" = "$5"
    test "$(git -C "$verify/package" rev-parse 'lab09^{}')" = "$5"
    diff -r src "$verify/package/src"
    diff -r po "$verify/package/po"
    cmp specs/rdsu-locale.spec "$verify/package/rdsu-locale.spec"
    cmp specs/rules "$verify/package/.gear/rules"
    cd "$verify/package"
    autoreconf -fisv > "$verify/logs/package-autoreconf.log" 2>&1
    ./configure > "$verify/logs/package-configure.log" 2>&1
    make > "$verify/logs/package-make.log" 2>&1
    test -s po/ru.gmo
    msgfmt --check po/ru.po -o /dev/null
    printf 'package %s lab09 built and checked\n' "$5" >> "$verify/logs/summary.log"
fi
cat "$verify/logs/summary.log"
