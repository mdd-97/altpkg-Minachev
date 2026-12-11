#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/..";export LC_ALL=C
mkdir -p logs/task06-final
make -C sources all > logs/task06-final/build.log 2>&1
LAB07_TRACE_DIR=$PWD/logs/task06-final make -C sources test-move > logs/task06-final/suite.log 2>&1
cp check/move.expected logs/task06-final/expected.backup
printf 'damaged\n' >> check/move.expected
set +e
make -C sources test-move > logs/task06-final/bad-reference.log 2>&1
rc=$?
set -e
mv logs/task06-final/expected.backup check/move.expected
printf 'damaged_exit=%s\n' "$rc" > logs/task06-final/negative-summary
[[ $rc != 0 ]]
make -C sources test-move > logs/task06-final/restored.log 2>&1
printf 'restored_exit=0\n' >> logs/task06-final/negative-summary
python3 - <<'PY'
from pathlib import Path
import re
for i in range(1,4):
 p=Path(f'logs/task04/normal-{i}');s=p.read_text()
 vals=re.findall(r'^test (\d+)$',s,re.M)
 assert len(vals)==4 and all(0<=int(x)<=2147483647 for x in vals)
 normalized=re.sub(r'(?m)^test [0-9]+$', 'test RANDOM',s)
 Path(str(p)+'.normalized').write_text(normalized)
 assert normalized==Path('check/random-normal.expected').read_text()
 print(f'normal-{i}: normalized reference OK')
PY
cat logs/task06-final/suite.log logs/task06-final/negative-summary
