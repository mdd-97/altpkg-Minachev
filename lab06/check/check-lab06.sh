#!/bin/bash
set -uo pipefail
: "${LAB06_LOG_DIR:=}" "${LAB06_HASHER_DRIVER:=}"
export LC_ALL=C
data=$(cd -- "$(dirname -- "$0")" && pwd)
source_dir=$data/../sources
out=$(mktemp -d)
trap 'rm -rf -- "$out"' EXIT
if [[ -n $LAB06_LOG_DIR ]]; then
    mkdir -p -- "$LAB06_LOG_DIR" || exit 2
    log_dir=$(cd -- "$LAB06_LOG_DIR" && pwd) || exit 2
else
    log_dir=$out
fi
pass=0 fail=0 skip=0
run() {
    local id=$1
    shift
    local log=$log_dir/$id.log rc=0
    "$@" > "$log" 2>&1 || rc=$?
    printf 'exit=%s\n' "$rc" >> "$log"
    if (( rc == 0 )); then
        printf 'PASS %s\n' "$id"
        pass=$((pass+1))
    else
        printf 'FAIL %s (rc=%s)\n' "$id" "$rc"
        cat "$log"
        fail=$((fail+1))
    fi
}
for group in glob expressions dialects locale echo backrefs sed argv; do
    run "$group" bash "$data/check-text.sh" "$data" "$group"
done
cp -R -- "$source_dir" "$out/sources" || exit 2
build=$out/sources
run build make -C "$build" clean all
for group in filter groups errors replace replace-errors; do
    run "$group" bash "$data/check-programs.sh" "$build" "$data" "$group"
done
run memory bash "$data/check-memory.sh" "$build" "$log_dir"
run make-check make -C "$build" CHECKDIR="$data" check
run clean bash -ec 'make -C "$1" clean; test ! -e "$1/rxgrep"; test ! -e "$1/rxsub"; test ! -e "$1/rxgrep-leak"; ! compgen -G "$1/*.o"' _ "$build"
if [[ -n $LAB06_HASHER_DRIVER ]]; then
    run hasher bash "$LAB06_HASHER_DRIVER"
else
    printf 'SKIP hasher (no isolated environment supplied)\n'
    skip=$((skip+1))
fi
printf 'PASS=%d FAIL=%d SKIP=%d\n' "$pass" "$fail" "$skip"
(( fail == 0 ))
