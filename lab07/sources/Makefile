CC = gcc
CFLAGS = -Wall -Wextra -g -O0 -fno-builtin
PROGRAMS = move random-demo levels sequence calls
all: $(PROGRAMS) fixed-rand.so keep-unlink.so
%: %.c
	$(CC) $(CFLAGS) $< -o $@
%.so: %.c
	$(CC) $(CFLAGS) -shared -fPIC $< -o $@ -ldl
levels-static: levels.c
	$(CC) $(CFLAGS) $(LDFLAGS) -static $< -o $@
test-move: all
	bash ../check/test-move.sh
test: all
	bash ../check/test-sequence.sh
clean:
	rm -f $(PROGRAMS) levels-static *.so
.PHONY: all test test-move clean
