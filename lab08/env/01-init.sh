#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt && $(uname -m) = x86_64 ]]
grep -q 'ALT_BRANCH_ID="p11"' /etc/os-release
base=$HOME/rdsu-lab08
mkdir -p "$base" "$base/apt" "$base/logs" "$base/hasher"
[[ -d $base/repo ]] || git clone -b dev https://github.com/mdd-97/altpkg-Minachev.git "$base/repo"
mkdir -p "$base/repo/lab08/"{keyscan,rhasher,check,specs,logs,env}
{ date -Is; hostname; cat /etc/os-release; uname -a; nproc; free -h; df -h /; rpm -q autoconf automake libtool gcc make libncurses-devel pkg-config hasher gear; } > "$base/repo/lab08/logs/00-platform.log"
cat > "$base/apt/sources.list" <<'EOF'
rpm [p11] https://ftp.altlinux.org/pub/distributions/ALTLinux p11/branch/x86_64 classic
rpm [p11] https://ftp.altlinux.org/pub/distributions/ALTLinux p11/branch/noarch classic
EOF
sed 's@https://ftp.altlinux.org@http://127.0.0.1:18077@' "$base/apt/sources.list" > "$base/apt/sources-proxy.list"
cat > "$base/apt/apt.conf" <<EOF
Dir::Etc::SourceList "$base/apt/sources-proxy.list";
Acquire::http::Timeout "240";
Acquire::Retries "1";
EOF
nohup python3 "$base/repo/lab08/env/apt-transport.py" > "$base/logs/transport.log" 2>&1 < /dev/null &
echo $! > "$base/transport.pid"
hsh --apt-config="$base/apt/apt.conf" --initroot-only --workdir="$base/hasher" > "$base/logs/hsh-init.log" 2>&1
hsh-install "$base/hasher" gcc make autoconf automake libtool pkg-config python3 > "$base/logs/hsh-tools.log" 2>&1
printf 'INIT_PASS\n'
