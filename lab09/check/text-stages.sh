#!/bin/bash
set -euo pipefail
export LC_ALL=C TZ=UTC
unset LANGUAGE
root=$1
group=$2
tmp=$3
mkdir -p "$tmp"
cd "$tmp"
fixtures=$root/check/fixtures

lookup() {
    env -u LC_ALL -u LANGUAGE LANG=C.UTF-8 LC_MESSAGES="$1" "./$2"
}
same_three() {
    for lang in C.UTF-8 ru_RU.UTF-8 de_DE.UTF-8; do
        lookup "$lang" "$1" > "$1.$lang.txt"
        diff -u "$fixtures/initial-en" "$1.$lang.txt"
        printf '%s %s: diff exit=0\n' "$1" "$lang"
    done
    cat "$1.C.UTF-8.txt"
}

compile_i18n() {
    cc -Wall -Wextra "-DDOMAIN=\"rdsu-locale\"" "-DLOCALEDIR=\"$2\"" "$1" -o "$3"
}

case $group in
locale)
    locale
    locale -a | grep -Ex 'C[.]utf8|ru_RU[.]utf8|de_DE[.]utf8'
    rpm -qf /usr/lib/locale/ru_RU
    printf 'z\nB\na\nA\nb\n' > sort.in
    for cat in C ru_RU.UTF-8; do
        printf '\nLC_COLLATE=%s\n' "$cat"
        env -u LC_ALL LANG=C LC_COLLATE="$cat" sort sort.in | tee "sort.$cat"
        printf 'LC_TIME=%s\n' "$cat"
        env -u LC_ALL LANG=C LC_TIME="$cat" date --date='2026-12-15 12:00:00 UTC' '+%A %d %B %Y' | tee "date.$cat"
        printf 'LC_NUMERIC=%s\n' "$cat"
        env -u LC_ALL LANG=C LC_NUMERIC="$cat" /usr/bin/printf '%.2f\n' 1.5 | tee "number.$cat"
    done
    for file in sort date number; do
        if cmp -s "$file.C" "$file.ru_RU.UTF-8"; then exit 1; fi
    done
    cc -Wall -Wextra "$fixtures/plain.c" -o plain
    same_three plain
    ;;
trace)
    for variant in first second; do
        compile_i18n "$fixtures/initial.c" "$PWD/$variant" "demo-$variant"
        same_three "demo-$variant"
        env -u LC_ALL -u LANGUAGE LANG=C.UTF-8 LC_MESSAGES=ru_RU.UTF-8 \
            strace -e trace=openat -y -o "$variant.trace" "./demo-$variant" >/dev/null
        grep 'LC_MESSAGES/rdsu-locale.mo' "$variant.trace" | tee "$variant.paths"
        test -s "$variant.paths"
        if grep -v 'ENOENT' "$variant.paths"; then exit 1; fi
        if grep -vF "$PWD/$variant/" "$variant.paths"; then exit 1; fi
    done
    diff -u <(sed "s|/$group/first/|/$group/second/|" first.paths) second.paths
    ;;
catalog)
    cp "$fixtures/initial.c" .
    xgettext --from-code=UTF-8 --keyword=_ --add-comments=TRANSLATORS -o messages.pot initial.c
    msginit --no-translator --locale=ru_RU.UTF-8 --input=messages.pot --output-file=untranslated.po
    cat messages.pot
    if grep -E '^"(Language: ru|Plural-Forms:)' messages.pot; then exit 1; fi
    grep '^"Language: ru' untranslated.po
    grep '^"Plural-Forms:' untranslated.po
    count=$(grep -c '^msgid "[^"]' messages.pot)
    source_count=$(grep -c '_("' initial.c)
    printf 'POT messages=%d wrappers=%d\n' "$count" "$source_count"
    test "$count" = 4 && test "$source_count" = "$count"
    grep -q '^#\. TRANSLATORS:' messages.pot
    grep -q '^#: initial.c:' messages.pot
    python3 - <<'PY'
from pathlib import Path
p=Path('untranslated.po')
s=p.read_text()
pairs={
    "Message catalog demo": "Пример каталога сообщений",
    "Inspect the local files.": "Проверьте локальные файлы.",
    "Use the help menu.": "Откройте меню справки.",
    r"Found %u files\n": r"Найдено файлов: %u\n",
}
for msgid, translated in pairs.items():
    old = f'msgid "{msgid}"\nmsgstr ""'
    assert old in s, old
    s=s.replace(old, f'msgid "{msgid}"\nmsgstr "{translated}"', 1)
s=s.replace('charset=ASCII','charset=UTF-8')
Path('initial.po').write_text(s)
PY
    mkdir -p locale/ru/LC_MESSAGES
    msgfmt --check --statistics initial.po -o locale/ru/LC_MESSAGES/rdsu-locale.mo
    compile_i18n initial.c "$PWD/locale" demo
    for lang in C.UTF-8 ru_RU.UTF-8; do
        lookup "$lang" demo | tee "demo.$lang.txt"
    done
    diff -u "$fixtures/initial-en" demo.C.UTF-8.txt
    diff -u "$fixtures/initial-ru" demo.ru_RU.UTF-8.txt
    ;;
update)
    cp "$tmp/../catalog/initial.po" .
    cp "$fixtures/changed.c" .
    make -f "$fixtures/chain.mk" | tee chain-1.log
    msgattrib --only-fuzzy catalog.po | tee fuzzy.po
    grep -A2 '^#, fuzzy' fuzzy.po | grep -F 'msgid "Inspect the local files now."'
    msgattrib --untranslated catalog.po | tee untranslated.po
    grep -A1 'msgid "Output is ready."' untranslated.po | grep -Fx 'msgstr ""'
    grep '^#~ msg' catalog.po
    grep -Fx '#~ msgid "Use the help menu."' catalog.po
    compile_i18n changed.c "$PWD/locale" demo
    lookup ru_RU.UTF-8 demo | tee fuzzy.txt
    grep -Fx 'Inspect the local files now.' fuzzy.txt
    python3 - <<'PY'
from pathlib import Path
p=Path('catalog.po')
s=p.read_text()
old='#, fuzzy\nmsgid "Inspect the local files now."\nmsgstr "Проверьте локальные файлы."'
new='msgid "Inspect the local files now."\nmsgstr "Проверьте локальные файлы сейчас."'
assert old in s
p.write_text(s.replace(old,new,1))
PY
    msgfmt --check --statistics catalog.po -o locale/ru/LC_MESSAGES/rdsu-locale.mo
    lookup ru_RU.UTF-8 demo | tee fixed.txt
    grep -Fx 'Проверьте локальные файлы сейчас.' fixed.txt
    diff -u fuzzy.txt fixed.txt > fuzzy-vs-fixed.diff || [[ $? = 1 ]]
    cat fuzzy-vs-fixed.diff
    cp catalog.po fixed.po
    touch changed.c
    make -f "$fixtures/chain.mk" | tee chain-2.log
    for step in xgettext msgmerge msgfmt; do grep -q "^$step " chain-2.log; done
    ;;
*) exit 2;;
esac
