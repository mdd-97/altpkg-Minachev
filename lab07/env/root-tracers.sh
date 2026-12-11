#!/bin/bash
# Только чтение перечня ftrace; запускать под root в rdsu-alt.
set -euo pipefail
[[ $(id -u) = 0 && $(hostname -s) = rdsu-alt ]]
out=/home/user/rdsu-lab07/repo/lab07/logs/03-root-tracers.log
exec > >(tee "$out") 2>&1
mounted=
cleanup(){
 if [[ -n $mounted ]];then umount "$mounted";fi
 chown user:user "$out"
}
trap cleanup EXIT
hostname;date -Is
if [[ -r /sys/kernel/tracing/available_tracers ]];then
 cat /sys/kernel/tracing/available_tracers
elif [[ -r /sys/kernel/debug/tracing/available_tracers ]];then
 cat /sys/kernel/debug/tracing/available_tracers
else
 mount -t tracefs tracefs /sys/kernel/tracing
 mounted=/sys/kernel/tracing
 cat /sys/kernel/tracing/available_tracers
fi
sysctl kernel.yama.ptrace_scope
echo ROOT_TRACERS_PASS
