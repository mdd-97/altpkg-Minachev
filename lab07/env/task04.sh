#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/..";export LC_ALL=C
out=$PWD/logs/task04;mkdir -p "$out"
nm -D sources/random-demo > "$out/symbols-exe"
nm -D sources/fixed-rand.so > "$out/symbols-override"
ldd sources/random-demo > "$out/ldd-normal"
LD_PRELOAD=$PWD/sources/fixed-rand.so ldd sources/random-demo > "$out/ldd-preload"
for i in 1 2 3;do
 sources/random-demo test > "$out/normal-$i"
 LD_PRELOAD=$PWD/sources/fixed-rand.so sources/random-demo test > "$out/fixed-$i"
done
printf 'test 42\ntest 42\ntest 42\ntest 42\n' > check/random-fixed.expected
for i in 1 2 3;do cmp check/random-fixed.expected "$out/fixed-$i";done
! cmp -s "$out/normal-1" "$out/normal-2"
LD_DEBUG=bindings LD_PRELOAD=$PWD/sources/fixed-rand.so sources/random-demo test > "$out/bind.stdout" 2> "$out/bind.trace"
{ grep rand "$out/symbols-exe" "$out/symbols-override"; cat "$out/ldd-preload";cat "$out/normal-1" "$out/normal-2" "$out/fixed-1";grep 'symbol.*rand' "$out/bind.trace";echo TASK04_PASS;} > "$out/summary"
