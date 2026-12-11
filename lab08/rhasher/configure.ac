AC_PREREQ([2.69])
AC_INIT([rdsu-rhasher-Minachev], [1.0], [https://github.com/mdd-97/altpkg-Minachev/issues])
AC_CONFIG_SRCDIR([rhasher.c])
AM_INIT_AUTOMAKE([foreign])
AC_CONFIG_HEADERS([config.h])
AC_PROG_CC
AC_CHECK_LIB([rhash], [rhash_library_init], [], [AC_MSG_ERROR([required librhash not found])])
AC_CHECK_HEADER([rhash.h], [], [AC_MSG_ERROR([required rhash.h not found])])
AC_ARG_WITH([readline], [AS_HELP_STRING([--without-readline], [use getline even when readline is installed])], [], [with_readline=auto])
AS_CASE([$with_readline], [yes|no|auto], [], [AC_MSG_ERROR([readline must be yes, no or auto])])
AS_IF([test "x$with_readline" != xno], [
 AC_CHECK_LIB([readline], [readline], [
  AC_CHECK_HEADER([readline/readline.h], [
   AC_DEFINE([HAVE_READLINE], [1], [Use readline for terminal input])
   LIBS="-lreadline $LIBS"
  ], [AS_IF([test "x$with_readline" = xyes], [AC_MSG_ERROR([required readline header not found])])])
 ], [AS_IF([test "x$with_readline" = xyes], [AC_MSG_ERROR([requested readline not found])])])
])
AC_CONFIG_FILES([Makefile])
AC_OUTPUT
