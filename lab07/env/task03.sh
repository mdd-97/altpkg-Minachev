#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/..";export LC_ALL=C
out=$PWD/logs/task03;mkdir -p "$out"
strace -o "$out/syscalls" sources/levels hello
if command -v ltrace >/dev/null;then
 ltrace -o "$out/library" sources/levels hello
 make -C sources levels-static > "$out/build-static" 2>&1
 file sources/levels-static > "$out/static-file"
 ltrace -o "$out/static-library" sources/levels-static hello 2> "$out/static-stderr" || echo "ltrace_exit=$?" >> "$out/static-stderr"
fi
