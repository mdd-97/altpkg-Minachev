#!/bin/bash
set -euo pipefail
export LC_ALL=C
build=$1 log_dir=$2
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
make -C "$build" rxgrep-leak
awk 'BEGIN { for (i=0;i<1023;i++) s=s "x"; for (i=0;i<32768;i++) print s }' > "$tmp/input"
printf 'Input size: '; wc -c < "$tmp/input"
for mode in rxgrep rxgrep-leak; do
    /usr/bin/time -v -o "$log_dir/time-$mode.txt" "$build/$mode" '^x+$' < "$tmp/input" > /dev/null
done
read_rss() {
    awk '/Maximum resident set size/ { print $NF }' "$1"
}
normal=$(read_rss "$log_dir/time-rxgrep.txt")
leak=$(read_rss "$log_dir/time-rxgrep-leak.txt")
printf 'RSS normal=%s KiB, leak=%s KiB\n' "$normal" "$leak"
(( leak > normal + 16384 ))
