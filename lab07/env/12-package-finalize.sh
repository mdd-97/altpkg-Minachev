#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab07;lab=$base/repo/lab07;pkg=$base/package
# Run only after the required dependency experiment has restored main successfully.
grep -q '^PACKAGE_NEGATIVE_PASS$' "$lab/logs/package-negative-summary.log"
cd "$pkg";[[ $(git branch --show-current) = main ]]
sha256sum sources/sequence.c check/* > "$lab/logs/package-tested-content-before.log"
cp "$lab/specs/Makefile.package" sources/Makefile
cp "$lab/specs/PACKAGE_README.md" README.md
unrelated=(sources/calls.c sources/fixed-rand.c sources/keep-unlink.c sources/levels.c sources/move.c sources/random-demo.c)
{ git status --short;printf '%s\n' "${unrelated[@]}" sources/Makefile README.md;git rm -n -- "${unrelated[@]}";git add --dry-run -- sources/Makefile README.md; } > "$lab/logs/package-final-stage-before.log"
git rm -- "${unrelated[@]}"
git add -- sources/Makefile README.md
git diff --cached --name-status > "$lab/logs/package-final-stage-after.log"
git commit -m 'Keep standalone package focused on sequence and its four tests'
sha256sum sources/sequence.c check/* > "$lab/logs/package-tested-content-after.log"
cmp "$lab/logs/package-tested-content-before.log" "$lab/logs/package-tested-content-after.log"
nohup python3 "$lab/env/apt-transport.py" > "$lab/logs/apt-transport-final.log" 2>&1 < /dev/null &
transport=$!
trap 'kill "$transport" 2>/dev/null || :; wait "$transport" 2>/dev/null || :' EXIT
sleep 1;kill -0 "$transport"
gear-hsh --apt-config="$base/apt/apt-proxy.conf" --lazy --workdir="$base/hasher-no-strace" > "$lab/logs/package-final.log" 2>&1
git status --short
printf 'FINAL_PACKAGE_PASS\n' | tee "$lab/logs/package-final-summary.log"
