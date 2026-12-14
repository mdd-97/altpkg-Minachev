#!/bin/bash
set -euo pipefail
export LC_ALL=C
[[ $(hostname -s) = rdsu-alt && $(uname -m) = x86_64 ]]
. /etc/os-release
[[ $ALT_BRANCH_ID = p11 ]]
base=$(realpath -- "$1")
main_url=$2
package_url=$3
main_commit=$4
package_commit=$5
run=$(mktemp -d "$base/accept.XXXXXXXX")
printf '%s\n' "$run"
mkdir "$run/logs"
exec > "$run/logs/driver.log" 2>&1
trap 'rc=$?; printf "exit=%s\n" "$rc"' EXIT
set -x
git clone --branch dev "$main_url" "$run/main"
git clone --branch main "$package_url" "$run/package"
test "$(git -C "$run/main" rev-parse HEAD)" = "$main_commit"
test "$(git -C "$run/package" rev-parse HEAD)" = "$package_commit"
test "$(git -C "$run/main" cat-file -t refs/tags/lab06)" = tag
test "$(git -C "$run/main" rev-parse 'lab06^{}')" = "$main_commit"
git -C "$run/main" tag -l lab06
lab=$run/main/lab06
for path in README.md sources/Makefile specs/rules specs/rdsu-regex.spec check/corpus.txt check/check-lab06.sh; do
    test -f "$lab/$path"
done
diff -r "$lab/sources" "$run/package/sources"
diff -r "$lab/check" "$run/package/check"
cmp "$lab/specs/rules" "$run/package/.gear/rules"
cmp "$lab/specs/rdsu-regex.spec" "$run/package/rdsu-regex.spec"
make -C "$run/package/sources" check > "$run/logs/package.log" 2>&1
printf 'package make check exit=0\n' > "$run/logs/summary.log"
cd "$lab"
bash -n check/check-lab06.sh
positive() {
    LAB06_LOG_DIR="$run/logs/$1" bash check/check-lab06.sh > "$run/logs/$1-summary.log" 2>&1
    grep -qx 'PASS=17 FAIL=0 SKIP=1' "$run/logs/$1-summary.log"
    printf '%s exit=0\n' "$1" | tee -a "$run/logs/summary.log"
}
positive positive-1
positive positive-2
cmp "$run/logs/positive-1-summary.log" "$run/logs/positive-2-summary.log"
original="$run/original.tsv"
cp check/expressions.tsv "$original"
sed -i '/^literal[[:space:]]/s/[[:space:]]b[[:space:]]/\tNO_SUCH_TEXT\t/' check/expressions.tsv
git diff -- check/expressions.tsv > "$run/logs/mutation.diff"
rc=0
LAB06_LOG_DIR="$run/logs/negative" bash check/check-lab06.sh > "$run/logs/negative-summary.log" 2>&1 || rc=$?
cp "$original" check/expressions.tsv
test "$rc" = 1
grep -q '^FAIL expressions ' "$run/logs/negative-summary.log"
grep -qx 'PASS=16 FAIL=1 SKIP=1' "$run/logs/negative-summary.log"
printf 'negative expressions exit=%s\n' "$rc" >> "$run/logs/summary.log"
positive restored
cmp "$run/logs/positive-1-summary.log" "$run/logs/restored-summary.log"
test -z "$(git status --porcelain)"
printf 'main %s lab06 annotated\npackage %s\n' "$main_commit" "$package_commit" >> "$run/logs/summary.log"
cat "$run/logs/summary.log"
