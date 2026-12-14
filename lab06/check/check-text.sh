#!/bin/bash
set -euo pipefail
export LC_ALL=C
data=$1
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

expect() {
    local expected=$1
    shift
    printf '%s\n' "$expected" > "$tmp/expected"
    printf 'command:'; printf ' %q' "$@"; printf '\n'
    "$@" | tee "$tmp/actual"
    diff -u "$tmp/expected" "$tmp/actual"
}

case $2 in
glob)
    mkdir "$tmp/names"
    cd "$tmp/names"
    touch a1.txt a2.txt a3.txt ab.log b2.txt note.txt zz.log a1
    expect $'a1.txt\na2.txt\na3.txt\nb2.txt\nnote.txt' printf '%s\n' *.txt
    expect $'a1.txt\na2.txt\na3.txt' printf '%s\n' a?.txt
    expect $'a1.txt\na3.txt' printf '%s\n' a[13].txt
    expect $'a1.txt\na2.txt' printf '%s\n' a[1-2].txt
    expect a3.txt printf '%s\n' a[^12].txt
    classify() {
        for name; do
            case $name in a[1-2].txt) printf '%s: yes\n' "$name";;
                *) printf '%s: no\n' "$name";;
            esac
        done
    }
    expect $'a1.txt: yes\na2.txt: yes\na3.txt: no\nb2.txt: no' classify a1.txt a2.txt a3.txt b2.txt
    expect 'missing*' printf '%s\n' missing*
    expect 'a1' printf '%s\n' a[12]
    expect $'a1\na2\na12' grep -E 'a[12]' "$data/corpus.txt"
    expect $'a1\na12' grep -E a[12] "$data/corpus.txt"
    set -f
    expect 'a[12]' printf '%s\n' a[12]
    expect $'a1\na2\na12' grep -E a[12] "$data/corpus.txt"
    set +f
    expect $'a1\na12' grep -E a[12] "$data/corpus.txt"
    expect $'a1\na1.txt\na2.txt\na3.txt\nab.log' printf '%s\n' a*
    grep -E 'a*' "$data/corpus.txt" > "$tmp/actual"
    diff -u "$data/corpus.txt" "$tmp/actual"
    printf 'ERE a* matches all %s lines\n' "$(wc -l < "$tmp/actual")"
    ;;
expressions)
    printf 'kind\tERE\texpected\tactual\n'
    while IFS=$'\t' read -r name expression count; do
        actual=$(grep -Ec -- "$expression" "$data/corpus.txt") || [[ $? = 1 ]]
        printf '%s\t%s\t%s\t%s\n' "$name" "$expression" "$count" "$actual"
        [[ $actual = "$count" ]]
    done < "$data/expressions.tsv"
    expect $'beta\nzip' grep -E '^(zip|beta)$' "$data/corpus.txt"
    expect $'123\n0\n42' grep -E '^[0-9]+$' "$data/corpus.txt"
    expect $'alpha\na1\na2\na12\nbeta\nzip\n_temp\naaa\nzzababa' grep -E '^[A-Za-z_][A-Za-z_0-9]*$' "$data/corpus.txt"
    printf 'zababa\n' > "$tmp/position"
    expect $'1:1:aba\n1:4:ba' grep -nboE 'ab|aba|ba' "$tmp/position"
    printf '%s\n' 'Rejected: ab at byte 1 (shorter); ba at byte 2 (later).'
    ;;
dialects)
    expect $'a1\na2\na12' grep '^\(a[0-9]\{1,2\}\)$' "$data/corpus.txt"
    expect $'a1\na2\na12' grep -E '^(a[0-9]{1,2})$' "$data/corpus.txt"
    rc=0
    grep '^a+$' "$data/corpus.txt" > "$tmp/actual" || rc=$?
    [[ $rc = 1 && ! -s $tmp/actual ]]
    printf 'BRE ^a+$: rc=%s (no matches)\n' "$rc"
    expect aaa grep -E '^a+$' "$data/corpus.txt"
    expect aaa grep '^a\+$' "$data/corpus.txt"
    printf 'aaa\na+\n' > "$tmp/plus"
    expect 'a+' grep -E '^a\+$' "$tmp/plus"
    expect 'a+' grep '^a+$' "$tmp/plus"
    ;;
locale)
    national=ru_RU.UTF-8
    for class in alpha digit alnum; do
        printf 'class=%s\n' "$class"
        case $class in
            alpha) ascii=A; utf=$'A\nЁ\nя';;
            digit) ascii=9; utf=9;;
            alnum) ascii=$'A\n9'; utf=$'A\nЁ\nя\n9';;
        esac
        expect "$ascii" grep -E "^[[:$class:]]$" "$data/locale.in"
        expect "$utf" env LC_ALL="$national" grep -E "^[[:$class:]]$" "$data/locale.in"
    done
    expect A grep -E '^[A-Z]$' "$data/locale.in"
    expect A env LC_ALL="$national" grep -E '^[A-Z]$' "$data/locale.in"
    ;;
echo)
    env -u BASH_ENV bash --noprofile --norc "$data/shell-echo.sh" | tee "$tmp/bash"
    zsh -f "$data/shell-echo.sh" | tee "$tmp/zsh"
    diff -u "$data/echo-bash.expected" "$tmp/bash"
    diff -u "$data/echo-zsh.expected" "$tmp/zsh"
    ! cmp -s "$tmp/bash" "$tmp/zsh"
    ;;
backrefs)
    expect $'cat cat\nhi hi' grep '^\([a-z][a-z]*\) \1$' "$data/backrefs.in"
    expect $'cat dog\nhi hi0\naaaaaaaaaa' grep -v '^\([a-z][a-z]*\) \1$' "$data/backrefs.in"
    expect 'hi hi0' grep '^\([a-z][a-z]*\) \10$' "$data/backrefs.in"
    expect 'hi hi0' grep '^\([a-z][a-z]*\) \1[0]$' "$data/backrefs.in"
    printf 'abcdefghij\n' > "$tmp/ten"
    expect 'ia0' sed -E 's/(a)(b)(c)(d)(e)(f)(g)(h)(i)(j)/\9\10/' "$tmp/ten"
    ;;
sed)
    printf 'ab ab\n' > "$tmp/sed"
    expect 'X ab' sed 's/ab/X/' "$tmp/sed"
    expect 'X X' sed 's/ab/X/g' "$tmp/sed"
    expect '<ab>|a|b <ab>|a|b' sed -E 's/((a)(b))/<\1>|\2|\3/g' "$tmp/sed"
    expect 'xy xy' sed 'y/ab/xy/' "$tmp/sed"
    ;;
argv)
    bash --noprofile --norc "$data/argv-bytes.sh" | tee "$tmp/actual"
    diff -u "$data/argv.expected" "$tmp/actual"
    ;;
*) exit 2;;
esac
