#!/bin/bash
set -euo pipefail
export LC_ALL=C
base=$1
src=$base/repo/lab09
pkg=$base/package
logs=$base/logs/package
mkdir -p "$pkg/.gear" "$logs" "$base/hasher"
exec > "$logs/driver.log" 2>&1
trap 'rc=$?; echo "exit=$rc"' EXIT
set -x
cp "$src/"{.gitignore,configure.ac,Makefile.am} "$pkg/"
mkdir -p "$pkg/src" "$pkg/po"
cp "$src/src/"{main.c,Makefile.am} "$pkg/src/"
cp "$src/po/"{Makevars,POTFILES.in,LINGUAS,ru.po} "$pkg/po/"
cp "$src/specs/rules" "$pkg/.gear/"
cp "$src/specs/rdsu-locale.spec" "$pkg/"
cd "$pkg"
git -c init.defaultBranch=main init
git config user.name 'Damir Minachev'
git config user.email 'mdd97@yandex.ru'
paths=(.gitignore .gear/rules configure.ac Makefile.am src/main.c src/Makefile.am po/Makevars po/POTFILES.in po/LINGUAS po/ru.po rdsu-locale.spec)
{
  git status --short --untracked-files=all
  printf 'CANDIDATE %s\n' "${paths[@]}"
  git add --dry-run -- "${paths[@]}"
} > "$logs/stage-before.log"
git add -- "${paths[@]}"
git diff --cached --name-status > "$logs/stage-after.log"
if grep -Ei '\.(docx|pdf|zip|mo|gmo|pot)$' "$logs/stage-after.log"; then exit 2; fi
GIT_EDITOR=true gear-commit
git log -1 --format='%H %s' > "$logs/commit.log"
sha256sum rdsu-locale.spec > "$logs/spec-before.sha256"
for mode in on off; do
    mkdir "$base/rpm-$mode"
    args=()
    if [[ $mode = off ]]; then args=(--rpmbuild-args='--disable details'); fi
    gear-hsh --apt-config="$base/apt/apt.conf" --lazy --workdir="$base/hasher" "${args[@]}" > "$logs/build-$mode.log" 2>&1
    printf '%s exit=0\n' "$mode" | tee -a "$logs/build-status.log"
    target=$base/hasher/repo/x86_64/RPMS.hasher/rdsu-locale-1.0-alt1.x86_64.rpm
    cp "$target" "$base/rpm-$mode/"
    rpm -qpl "$target" > "$logs/rpm-$mode.files"
done
sha256sum rdsu-locale.spec > "$logs/spec-after.sha256"
diff -u "$logs/spec-before.sha256" "$logs/spec-after.sha256"
