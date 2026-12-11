#!/bin/bash
set -euo pipefail
[[ $(hostname -s) = rdsu-alt ]]
base=$HOME/rdsu-lab07;lab=$base/repo/lab07
cd "$base/package"
[[ $(git branch --show-current) = main ]]
cp "$lab/specs/PACKAGE_README.md" README.md
{ git status --short;printf 'candidate=README.md\n';git add --dry-run -- README.md; } > "$lab/logs/package-readme-stage-before.log"
git add -- README.md
git diff --cached --name-status > "$lab/logs/package-readme-stage-after.log"
git commit -m 'Document build tests and laboratory scope'
