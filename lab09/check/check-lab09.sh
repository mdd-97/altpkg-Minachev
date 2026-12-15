#!/bin/bash
set -uo pipefail
export LC_ALL=C
unset LANGUAGE
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
logs="$scratch/logs"
if [[ -n ${LAB09_LOG_DIR:-} ]]; then logs=$LAB09_LOG_DIR; fi
mkdir -p "$logs" || exit 2
pass=0 fail=0 skip=0
run() {
    local test=$1 rc=0
    shift
    "$@" > "$logs/$test.log" 2>&1 || rc=$?
    printf 'exit=%s\n' "$rc" >> "$logs/$test.log"
    if (( rc == 0 )); then
        printf 'PASS %s\n' "$test"
        pass=$((pass+1))
    else
        printf 'FAIL %s (rc=%s)\n' "$test" "$rc"
        tail -40 "$logs/$test.log"
        fail=$((fail+1))
    fi
}
for group in locale trace catalog update; do
    run "$group" bash "$root/check/text-stages.sh" "$root" "$group" "$scratch/$group"
done
for group in plural autotools; do
    run "$group" bash "$root/check/project-stages.sh" "$root" "$group" "$scratch/$group"
done
if [[ -n ${LAB09_HASHER_DRIVER:-} ]]; then
    run hasher bash "$LAB09_HASHER_DRIVER"
else
    printf 'SKIP hasher (no isolated environment supplied)\n'
    skip=$((skip+1))
fi
printf 'PASS=%d FAIL=%d SKIP=%d\n' "$pass" "$fail" "$skip"
(( fail == 0 ))
