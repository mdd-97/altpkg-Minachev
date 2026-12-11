#!/bin/sh
rc=0
./keyscan </dev/null >notty.stdout 2>notty.actual || rc=$?
test "$rc" = 2 && test ! -s notty.stdout && diff -u "$srcdir/notty.expected" notty.actual
