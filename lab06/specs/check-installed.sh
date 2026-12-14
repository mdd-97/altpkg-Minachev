#!/bin/bash
set -euo pipefail
export LC_ALL=C
repo=$(realpath -- "$1")
install_root=$(realpath -- "$2")
data=$(realpath -- "$3")
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

main=$repo/rdsu-regex-1.0-alt1.x86_64.rpm
debug=$repo/rdsu-regex-debuginfo-1.0-alt1.x86_64.rpm
printf 'RPM metadata\n'
rpm -qp --qf '%{NAME} %{VERSION}-%{RELEASE} %{ARCH}\n' "$main" "$debug"
printf '/usr/bin/rxgrep\n/usr/bin/rxsub\n' > "$tmp/files"
rpm -qpl "$main" | tee "$tmp/list"
diff -u "$tmp/files" "$tmp/list"
if [[ "${LAB06_ALREADY_INSTALLED:-0}" == 1 ]]; then
    hsh-run --rooter "$install_root" -- rpm -q rdsu-regex
else
    rc=0
    hsh-run --rooter "$install_root" -- rpm -q rdsu-regex || rc=$?
    printf 'Before installation: rpm -q exit=%s\n' "$rc"
    [[ $rc = 1 ]]

    hsh-run --rooter "$install_root" -- tee /tmp/rdsu-regex.rpm < "$main" > /dev/null
    hsh-run --rooter "$install_root" -- rpm -i /tmp/rdsu-regex.rpm
    printf 'rpm -i exit=0\n'
fi
hsh-run "$install_root" -- /bin/bash -c 'command -v rxgrep; command -v rxsub'
for binary in rxgrep rxsub; do
    hsh-run "$install_root" -- test -x "/usr/bin/$binary"
done
printf '123\n0\n42\n' > "$tmp/filter.expected"
hsh-run "$install_root" -- rxgrep '^[0-9]+$' < "$data/corpus.txt" | tee "$tmp/filter"
diff -u "$tmp/filter.expected" "$tmp/filter"
hsh-run "$install_root" -- rxgrep --groups '^([a-z]+)([0-9]+)?(-*)$' < "$data/groups.in" | tee "$tmp/groups"
diff -u "$data/groups.expected" "$tmp/groups"
printf '42-id stop\n' > "$tmp/sub.expected"
hsh-run "$install_root" -- rxsub '([a-z]+)([0-9]+)' '\2-\1' 'id42 stop' | tee "$tmp/sub"
diff -u "$tmp/sub.expected" "$tmp/sub"
printf 'Installed filter, capture groups and substitution: diff exit=0\n'
