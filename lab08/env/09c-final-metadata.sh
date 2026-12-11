#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab08
verify=$(mktemp -d "$base/verify-final-metadata.XXXXXXXX")
printf '%s\n' "$verify" > "$base/latest-final-verification.txt"
exec > "$verify/driver.log" 2>&1
set -x
git clone --branch dev https://github.com/mdd-97/altpkg-Minachev.git "$verify/main"
cd "$verify/main"
[[ $(git cat-file -t refs/tags/lab08) = tag ]]
[[ $(git rev-parse HEAD) = $(git rev-parse 'refs/tags/lab08^{}') ]]
git diff --exit-code be254d367c60f06b8acf1c2a56da8288c6573a19 HEAD -- lab08/keyscan lab08/rhasher lab08/check lab08/specs > "$verify/core.diff"
git diff --exit-code lab07 HEAD -- lab01 lab02 lab03 lab04 lab05 lab06 lab07 > "$verify/old-labs.diff"
test -f lab08/README.md
test -f lab08/check/check-lab08.sh
git status --short > "$verify/final-status.log"
test ! -s "$verify/final-status.log"
{
 git log -1 --format='MAIN_FINAL %H'
 printf 'MAIN_TAG_OBJECT '; git rev-parse refs/tags/lab08
 printf 'MAIN_TAG_TYPE '; git cat-file -t refs/tags/lab08
 printf 'PACKAGE_FINAL 62d40e30071c4a4181f0f40e1ef25c1ffe5707cb\n'
 printf 'CORE_DIFF_PASS (same source/config/test code as functional acceptance be254d3)\nOLD_LABS_UNCHANGED\nFINAL_METADATA_PASS\n'
} > "$verify/summary.log"
git show-ref --tags > "$verify/tags.log"
cat "$verify/summary.log"
