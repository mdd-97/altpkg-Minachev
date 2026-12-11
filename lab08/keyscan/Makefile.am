bin_PROGRAMS = keyscan
keyscan_SOURCES = keyscan.c
AM_CFLAGS = -Wall -Wextra -Werror -g
TESTS = test-notty.sh
EXTRA_DIST = test-notty.sh notty.expected
.PHONY: gitclean
gitclean:
	git clean -df -- .
