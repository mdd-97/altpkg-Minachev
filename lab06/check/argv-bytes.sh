printf 'single:  '; printf '%s' '\\\\' | od -An -tx1
printf 'double:  '; printf '%s' "\\\\" | od -An -tx1
printf 'unquoted: '; printf '%s' \\\\ | od -An -tx1
printf 'ANSI-C:  '; printf '%s' $'\\' | od -An -tx1
