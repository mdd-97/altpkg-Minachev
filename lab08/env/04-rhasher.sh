#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab08; lab=$base/repo/lab08
mkdir -p "$lab/logs/task06" "$base/work/rhash-on" "$base/work/rhash-off"
exec > "$lab/logs/rhasher-driver.log" 2>&1
set -x
export CPPFLAGS="-I$base/tools/usr/include"
export LDFLAGS="-L$base/tools/usr/lib64 -Wl,-rpath,$base/tools/usr/lib64"
cd "$lab/rhasher"
autoreconf -fisv > "$lab/logs/task06/autoreconf.log" 2>&1
export PKG_CONFIG_PATH="$PWD:$base/tools/usr/lib64/pkgconfig"
export CPPFLAGS="$CPPFLAGS $(pkg-config --cflags librhash readline)"
{ rpm -qpl "$base/rpms/librhash-devel-1.3.5-alt3.x86_64.rpm"; echo 'librhash.pc supplied by project, not by RPM'; pkg-config --modversion librhash readline; pkg-config --cflags librhash readline; pkg-config --libs librhash readline; } > "$lab/logs/task06/pkg-config.log"
cd "$base/work/rhash-on"
"$lab/rhasher/configure" --with-readline > "$lab/logs/task06/configure-on.log" 2>&1
make clean > /dev/null
make V=1 > "$lab/logs/task06/build-on.log" 2>&1
make check > "$lab/logs/task06/check-on.log" 2>&1
ldd ./rhasher > "$lab/logs/task06/ldd-on.log"
grep 'libreadline' "$lab/logs/task06/ldd-on.log"
cp config.h "$lab/logs/task06/config-on.h.txt"
cd "$base/work/rhash-off"
"$lab/rhasher/configure" --without-readline > "$lab/logs/task06/configure-off.log" 2>&1
make clean > /dev/null
make V=1 > "$lab/logs/task06/build-off.log" 2>&1
make check > "$lab/logs/task06/check-off.log" 2>&1
ldd ./rhasher > "$lab/logs/task06/ldd-off.log"
! grep 'libreadline' "$lab/logs/task06/ldd-off.log"
cp config.h "$lab/logs/task06/config-off.h.txt"
echo RHASHER_LIVE_PASS
