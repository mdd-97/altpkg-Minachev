AC_PREREQ([2.69])
AC_INIT([rdsu-locale], [1.0], [mdd97@yandex.ru])
AC_CONFIG_SRCDIR([src/main.c])
AC_CONFIG_HEADERS([config.h])
AM_INIT_AUTOMAKE([foreign])
AC_PROG_CC
AM_GNU_GETTEXT([external])
AM_GNU_GETTEXT_REQUIRE_VERSION([0.21])
ALL_LINGUAS="ru"
AC_ARG_ENABLE([details],
    [AS_HELP_STRING([--enable-details], [show an additional localized line])],
    [], [enable_details=no])
AS_CASE([$enable_details], [yes|no], [],
    [AC_MSG_ERROR([--enable-details accepts yes or no])])
AS_IF([test "x$enable_details" = xyes],
    [AC_DEFINE([ENABLE_DETAILS], [1], [Show detailed mode message])])
AC_CONFIG_FILES([Makefile src/Makefile po/Makefile.in])
AC_OUTPUT
