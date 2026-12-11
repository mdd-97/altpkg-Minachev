#!/bin/bash
# Запустить под root в консоли rdsu-alt. Пароль в сценарии не хранится.
set -euo pipefail
[[ $(id -u) = 0 && $(hostname -s) = rdsu-alt && $(uname -m) = x86_64 ]]
grep -q 'ALT_BRANCH_ID="p11"' /etc/os-release
out=/home/user/rdsu-lab07/repo/lab07/logs
mkdir -p "$out"
exec > >(tee "$out/03-root-prepare.log") 2>&1
set -x
apt-get update
apt-get install -y ltrace glibc-devel-static moreutils
rpm -q ltrace glibc-devel-static moreutils
# Только чтение доступных трассировщиков, режим трассировки не включаем.
if [[ -r /sys/kernel/tracing/available_tracers ]]; then
 cat /sys/kernel/tracing/available_tracers
elif [[ -r /sys/kernel/debug/tracing/available_tracers ]]; then
 cat /sys/kernel/debug/tracing/available_tracers
else
 mount -t debugfs debugfs /sys/kernel/debug
 cat /sys/kernel/debug/tracing/available_tracers
 umount /sys/kernel/debug
fi
sysctl kernel.yama.ptrace_scope
chown user:user "$out/03-root-prepare.log"
echo ROOT_PREPARE_PASS
