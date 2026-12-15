#!/bin/bash
set -euo pipefail
export LC_ALL=C
unset LANGUAGE
base=$(realpath -- "$1")
root=$(realpath -- "$2")
hasher=$base/hasher
if [[ -f $base/hasher-path ]]; then hasher=$(< "$base/hasher-path"); fi
logs=$base/logs/package
mo=/usr/share/locale/ru/LC_MESSAGES/rdsu-locale.mo
expect=$root/check/fixtures

grep -F -- '--enable-details' "$logs/build-on.log"
grep -F -- '--disable-details' "$logs/build-off.log"
diff -u "$logs/spec-before.sha256" "$logs/spec-after.sha256"
hsh-run "$hasher" -- rpm -q glibc-locales || hsh-install "$hasher" glibc-locales
hsh-run "$hasher" -- locale -a | grep -Ex 'C[.]utf8|ru_RU[.]utf8|de_DE[.]utf8'
for mode in on off; do
    rpm=$base/rpm-$mode/rdsu-locale-1.0-alt1.x86_64.rpm
    rpm -qpl "$rpm" | tee "$logs/install-$mode.files"
    grep -Fx /usr/bin/rdsu-locale "$logs/install-$mode.files"
    grep -Fx "$mo" "$logs/install-$mode.files"
    for marker in "msgmerge --update" "msgfmt -c" "$mo"; do
        grep -m1 -F -- "$marker" "$logs/build-$mode.log"
    done
    hsh-run --rooter "$hasher" -- tee /tmp/lab09-package.rpm < "$rpm" > /dev/null
    if hsh-run --rooter "$hasher" -- rpm -q --quiet rdsu-locale; then
        hsh-run --rooter "$hasher" -- rpm -e rdsu-locale
        printf 'previous variant removed inside Hasher\n'
    fi
    hsh-run --rooter "$hasher" -- rpm -i /tmp/lab09-package.rpm
    printf '%s rpm -i exit=0\n' "$mode"
    hsh-run "$hasher" -- rpm -qf --qf '%{NAME} %{VERSION}-%{RELEASE} %{ARCH}\n' "$mo" | tee "$logs/owner-$mode.txt"
    grep -qx 'rdsu-locale 1.0-alt1 x86_64' "$logs/owner-$mode.txt"
    for lang in C.UTF-8 ru_RU.UTF-8 de_DE.UTF-8; do
        file=final-en extra='Detailed mode is enabled.'
        if [[ $lang = ru_RU.UTF-8 ]]; then file=final-ru extra='Подробный режим включён.'; fi
        printf '%s LC_MESSAGES=%s\n' "$mode" "$lang"
        hsh-run "$hasher" -- env -u LC_ALL -u LANGUAGE LANG=C.UTF-8 LC_MESSAGES="$lang" \
            rdsu-locale | tee "$logs/$mode-$lang.txt"
        if [[ $mode = on ]]; then
            sed "3a $extra" "$expect/$file" | diff -u - "$logs/$mode-$lang.txt"
        else
            diff -u "$expect/$file" "$logs/$mode-$lang.txt"
        fi
        printf 'diff exit=0\n'
    done
done
! cmp -s "$logs/on-ru_RU.UTF-8.txt" "$logs/off-ru_RU.UTF-8.txt"
