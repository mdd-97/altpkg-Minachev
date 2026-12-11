#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab07
pkg=$base/package
lab=$base/repo/lab07
mkdir -p "$pkg"/{sources,check,.gear}
cp "$lab"/sources/*.c "$lab/sources/Makefile" "$pkg/sources/"
cp "$lab"/check/sequence-*.expected "$lab"/check/test-sequence.* "$pkg/check/"
cp "$lab/specs/rdsu-trace.spec" "$pkg/"
cp "$lab/specs/rules" "$pkg/.gear/"
printf '*.docx\n*.rpm\n*.so\nsources/move\nsources/levels\nsources/random-demo\nsources/sequence\nsources/calls\n' > "$pkg/.gitignore"
cd "$pkg"
if [[ ! -d .git ]];then git -c init.defaultBranch=main init;fi
git config user.name 'Damir Minachev'
git config user.email 'mdd97@yandex.ru'
{ git status --short; find sources check .gear -type f | sort; git add --dry-run -- .gitignore rdsu-trace.spec sources/*.c sources/Makefile check .gear/rules; } > "$lab/logs/package-stage-before.log"
git add -- .gitignore rdsu-trace.spec sources/*.c sources/Makefile check .gear/rules
git diff --cached --name-status > "$lab/logs/package-stage-after.log"
git commit -m 'Add file sequence program and four strace build checks'
git log -1 --oneline
mkdir -p "$base/hasher"
cd "$pkg"
gear-hsh --lazy --workdir="$base/hasher" > "$lab/logs/package-build-initial.log" 2>&1
