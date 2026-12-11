#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab08
mkdir -p "$base/rpms" "$base/tools"
mkdir -p "$base/keydb" "$base/gpg"
gpg --homedir "$base/gpg" --no-default-keyring --keyring /usr/lib/alt-gpgkeys/pubring.gpg --armor --export > "$base/alt-keys.gpg"
rpm --dbpath "$base/keydb" --initdb
rpm --dbpath "$base/keydb" --import "$base/alt-keys.gpg"
cd "$base/rpms"
for p in librhash-1.3.5-alt3.x86_64.rpm librhash-devel-1.3.5-alt3.x86_64.rpm libreadline-devel-8.2.10-alt1.x86_64.rpm libreadline8-8.2.10-alt1.x86_64.rpm; do
 [[ -s $p ]] || curl -fsSL --retry 2 --max-time 120 "https://ftp.altlinux.org/pub/distributions/ALTLinux/p11/branch/x86_64/RPMS.classic/$p" -o "$p"
 rpm --dbpath "$base/keydb" -K "$p"
 rpm2cpio "$p" | (cd "$base/tools" && cpio -idmu --quiet)
done
sha256sum *.rpm
find "$base/tools/usr" -type f -name '*.pc' -print
