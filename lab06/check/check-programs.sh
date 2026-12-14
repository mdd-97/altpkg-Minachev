#!/bin/bash
set -euo pipefail
export LC_ALL=C
bin=$1 data=$2 mode=all
if [[ $# = 3 ]]; then mode=$3; fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

filter() {
    local expression=$1 input=$2 expected_rc=0 actual_rc=0
    grep -E -- "$expression" "$input" > "$tmp/expected" || expected_rc=$?
    "$bin/rxgrep" "$expression" < "$input" > "$tmp/actual" || actual_rc=$?
    printf 'filter %s: grep=%d rxgrep=%d\n' "$expression" "$expected_rc" "$actual_rc"
    [[ $expected_rc -le 1 && $actual_rc = "$expected_rc" ]]
    diff -u "$tmp/expected" "$tmp/actual"
}

negative() {
    local expected_message=$1 rc=0
    shift
    "$@" </dev/null > "$tmp/actual" 2> "$tmp/error" || rc=$?
    printf '%s: rc=%s, stderr=' "$*" "$rc"
    cat "$tmp/error"
    [[ $rc = 2 && ! -s $tmp/actual ]]
    grep -Fq "$expected_message" "$tmp/error"
}

case $mode in
    filter|all)
        for expression in '^a' '^[0-9]+$' '^(alpha|beta)$' '^.{3}$' 'end$' '^no_such_line$'; do
            filter "$expression" "$data/corpus.txt"
        done
        awk 'BEGIN { for (i=0;i<65536;i++) printf "z"; printf "XYZ" }' > "$tmp/long"
        filter 'XYZ$' "$tmp/long"
        ;;
esac
case $mode in
    groups|all)
        "$bin/rxgrep" --groups '^([a-z]+)([0-9]+)?(-*)$' < "$data/groups.in" > "$tmp/actual"
        diff -u "$data/groups.expected" "$tmp/actual"
        awk -F '\t' '
            NR % 4 == 1 { line=$0; next }
            $1 != (NR-1)%4 || ($2 == -1 ? ($3 != -1 || $4 != "") :
                ($2 < 0 || $3 < $2 || $3 > length(line) ||
                 substr(line,$2+1,$3-$2) != $4)) { exit 1 }
            END { if (NR != 8) exit 1 }
        ' "$tmp/actual"
        cat "$tmp/actual"
        ;;
esac
case $mode in
    errors|all)
        negative 'Usage:' "$bin/rxgrep"
        negative 'Unmatched (' "$bin/rxgrep" '('
        ;;
esac
case $mode in
    replace|all)
        count=0
        while IFS='|' read -r name expression replacement input; do
            printf '%s\n' "$input" | sed -E "s/$expression/$replacement/" > "$tmp/expected"
            "$bin/rxsub" "$expression" "$replacement" "$input" > "$tmp/actual"
            diff -u "$tmp/expected" "$tmp/actual"
            printf '%s: ' "$name"
            cat "$tmp/actual"
            count=$((count+1))
        done < "$data/replacements.txt"
        [[ $count -ge 10 ]]
        ;;
esac
case $mode in
    replace-errors|all)
        negative 'No capture group 2' "$bin/rxsub" '(a)' '\2' a
        negative 'Unmatched (' "$bin/rxsub" '(' x a
        negative 'Usage:' "$bin/rxsub"
        for expression in 's/(a)/\2/' 's/(/x/'; do
            rc=0
            sed -E "$expression" < "$data/groups.in" > "$tmp/actual" 2> "$tmp/error" || rc=$?
            printf 'sed -E %s: rc=%d, stderr=' "$expression" "$rc"
            cat "$tmp/error"
            [[ $rc -gt 0 && $rc -lt 128 && -s $tmp/error ]]
        done
        ;;
esac
