#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab07;mkdir -p "$base/tools" "$base/rpms"
cd "$base/rpms"
url=https://ftp.altlinux.org/pub/distributions/ALTLinux/p11/branch/x86_64/RPMS.classic
for p in ltrace-0.7.91.0.198.git82c6640-alt7.x86_64.rpm glibc-devel-static-2.38.0.223.f053ff-alt1.p11.1.x86_64.rpm moreutils-0.69-alt1.x86_64.rpm;do
 [[ -s $p ]] || curl --fail --location --max-time 180 "$url/$p" -o "$p"
 rpm -qp "$p"
 rpm2cpio "$p" | (cd "$base/tools" && cpio -idmu --quiet)
done
sha256sum *.rpm
export PATH="$base/tools/usr/bin:$base/tools/bin:$PATH"
ltrace --version
ldd "$(command -v ltrace)"
errno EIO ENOSPC EACCES
cd "$base/repo/lab07"
strace -o logs/task03/syscalls sources/levels hello
ltrace -o logs/task03/library sources/levels hello
make -C sources levels-static LDFLAGS="-L$base/tools/usr/lib64" > logs/task03/build-static 2>&1
file sources/levels-static > logs/task03/static-file
ltrace -o logs/task03/static-library sources/levels-static hello 2> logs/task03/static-stderr || echo "ltrace_exit=$?" >> logs/task03/static-stderr
cat logs/task03/library logs/task03/static-file logs/task03/static-library logs/task03/static-stderr
