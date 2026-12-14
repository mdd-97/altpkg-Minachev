#!/bin/bash
set -euo pipefail
export LC_ALL=C
[[ $(hostname -s) = rdsu-alt && $(uname -m) = x86_64 ]]
. /etc/os-release
[[ $ALT_BRANCH_ID = p11 ]]
base=$(realpath -- "$1")
lab=$(realpath -- "$2")
package=$base/package
logs=$base/logs/package
mkdir -p "$logs" "$package/.gear"
exec > "$logs/driver.log" 2>&1
trap 'rc=$?; printf "exit=%s\n" "$rc"' EXIT
set -x
cp -R "$lab/sources" "$lab/check" "$package/"
cp "$lab/specs/rules" "$package/.gear/"
cp "$lab/specs/rdsu-regex.spec" "$package/"
printf '*.docx\n' > "$package/.gitignore"
cd "$package"
git -c init.defaultBranch=main init
git config user.name 'Damir Minachev'
git config user.email 'mdd97@yandex.ru'
paths=(sources check .gear/rules .gitignore rdsu-regex.spec)
git status --short
printf 'CANDIDATE %s\n' "${paths[@]}"
git add --dry-run -- "${paths[@]}"
git add -- "${paths[@]}"
git diff --cached --name-status | tee "$logs/index.log"
if grep -Eqi '\.docx$|\.zip$' "$logs/index.log"; then exit 2; fi
GIT_EDITOR=true gear-commit
git log -1 --format='%H %s' | tee "$logs/commit.log"
mkdir -p "$base/hasher-build"
apt_args=()
if [[ $# = 3 ]]; then apt_args+=(--apt-config="$3"); fi
gear-hsh "${apt_args[@]}" --workdir="$base/hasher-build" > "$logs/build.log" 2>&1
printf 'gear-hsh exit=0\n'
