#!/bin/bash
set -euo pipefail
export LC_ALL=C TZ=UTC
unset LANGUAGE
root=$1
group=$2
tmp=$3
fixtures=$root/check/fixtures

case $group in
plural)
    mkdir -p "$tmp"
    cd "$tmp"
    xgettext --from-code=UTF-8 --keyword=_ --keyword=ngettext:1,2 \
        --add-comments=TRANSLATORS -o final.pot "$root/src/main.c"
    msgmerge "$tmp/../update/fixed.po" final.pot -o merged.po
    grep -A4 '^msgid_plural' merged.po
    mkdir -p "$tmp/locale/ru/LC_MESSAGES"
    msgfmt --check --statistics "$root/po/ru.po" -o "$tmp/locale/ru/LC_MESSAGES/rdsu-locale.mo"
    grep '"Plural-Forms: nplurals=3;' "$root/po/ru.po"
    test "$(grep -c '^msgstr\[' "$root/po/ru.po")" = 3
    printf '#define PACKAGE "rdsu-locale"\n' > config.h
    cc -Wall -Wextra -I. "-DLOCALEDIR=\"$tmp/locale\"" "$root/src/main.c" -o final
    for lang in C.UTF-8 ru_RU.UTF-8 de_DE.UTF-8; do
        expected=$fixtures/final-en
        if [[ $lang = ru_RU.UTF-8 ]]; then expected=$fixtures/final-ru; fi
        printf '\nLC_MESSAGES=%s\n' "$lang"
        env -u LC_ALL -u LANGUAGE LANG=C.UTF-8 LC_MESSAGES="$lang" ./final | tee "final.$lang"
        diff -u "$expected" "final.$lang"
    done
    ;;
autotools)
    mkdir -p "$tmp/source"
    cp "$root/configure.ac" "$root/Makefile.am" "$tmp/source/"
    mkdir -p "$tmp/source/src" "$tmp/source/po"
    cp "$root/src/main.c" "$root/src/Makefile.am" "$tmp/source/src/"
    cp "$root/po/"{Makevars,POTFILES.in,LINGUAS,ru.po} "$tmp/source/po/"
    cd "$tmp/source"
    autoreconf -fisv > "$tmp/autoreconf.log" 2>&1 || { cat "$tmp/autoreconf.log"; exit 1; }
    printf '%s\n' ru > "$tmp/languages"
    diff -u "$tmp/languages" po/LINGUAS
    diff -u "$tmp/languages" <(printf '%s\n' po/*.po | sed -e 's@po/@@' -e 's/\.po$//')
    grep -q '^ALL_LINGUAS="ru"$' configure.ac
    for mode in enable disable; do
        mkdir "$tmp/$mode"
        cd "$tmp/$mode"
        "$tmp/source/configure" --prefix=/usr "--$mode-details" --localedir="$tmp/locale" > configure.log 2>&1
        grep -E '^#define PACKAGE |^(#define ENABLE_DETAILS|/\* #undef ENABLE_DETAILS)' config.h
        make V=1 > build.log 2>&1 || { cat build.log; exit 1; }
        grep -m1 'DLOCALEDIR' build.log
        if [[ $mode = enable ]]; then
            grep -E 'msgfmt|ru[.]gmo' build.log
            gmo=$(find "$tmp" -name ru.gmo -type f -print -quit)
            test -s "$gmo"
            install -D "$gmo" "$tmp/locale/ru/LC_MESSAGES/rdsu-locale.mo"
        fi
        env -u LC_ALL -u LANGUAGE LANG=C.UTF-8 LC_MESSAGES=ru_RU.UTF-8 \
            src/rdsu-locale | tee actual
        if [[ $mode = enable ]]; then
            sed '3a Подробный режим включён.' "$fixtures/final-ru" > expected
            grep -qx '#define ENABLE_DETAILS 1' config.h
        else
            cp "$fixtures/final-ru" expected
            grep -qx '/\* #undef ENABLE_DETAILS \*/' config.h
        fi
        diff -u expected actual
    done
    diff -u "$tmp/disable/config.h" "$tmp/enable/config.h" > "$tmp/config.diff" || [[ $? = 1 ]]
    cat "$tmp/config.diff"
    ;;
*) exit 2;;
esac
