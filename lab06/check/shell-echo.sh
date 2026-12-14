printf '%s\n' 'single quotes / builtin'
echo '\\\\'
printf '%s\n' 'double quotes / builtin'
echo "\\\\"
printf '%s\n' 'single quotes / external'
/bin/echo '\\\\'
printf '%s\n' 'double quotes / external'
/bin/echo "\\\\"
