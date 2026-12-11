#!/bin/bash
set -euo pipefail
cd "$HOME/rdsu-lab07/repo/lab07"
export LC_ALL=C
for task in 01 02 04 03; do
 bash "env/task$task.sh" > "logs/task$task-driver.log" 2>&1 || { tail -12 "logs/task$task-driver.log";exit 1; }
done
make -C sources test-move test > logs/04-suites.log 2>&1
mkdir -p logs/task06
strace -o logs/task06/once --inject=getpid:retval=123:when=2 sources/calls > logs/task06/once.stdout
strace -o logs/task06/onwards --inject=getpid:retval=123:when=2+ sources/calls > logs/task06/onwards.stdout
cp check/move.expected logs/task06/move.backup
printf 'damaged\n' >> check/move.expected
set +e
make -C sources test-move > logs/task06/bad-reference.log 2>&1
rc=$?
set -e
mv logs/task06/move.backup check/move.expected
printf 'damaged_exit=%s\n' "$rc" > logs/task06/negative-summary
[[ $rc != 0 ]]
make -C sources test-move > logs/task06/restored.log 2>&1
printf 'restored_exit=0\n' >> logs/task06/negative-summary
cat logs/task01/summary logs/task02/summary logs/task04/summary logs/04-suites.log logs/task06/negative-summary
