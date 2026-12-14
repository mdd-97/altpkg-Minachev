CPPFLAGS += -D_POSIX_C_SOURCE=200809L
CFLAGS ?= -O2 -g
CFLAGS += -std=c11 -Wall -Wextra -Wpedantic
PREFIX ?= /usr
bindir ?= $(PREFIX)/bin
CHECKDIR ?= ../check

.PHONY: all check clean install
all: rxgrep rxsub

rxgrep: rxgrep.o regex-util.o
rxsub: rxsub.o regex-util.o
rxgrep.o rxsub.o regex-util.o: regex-util.h

rxgrep-leak: rxgrep.c regex-util.c regex-util.h
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) -DLAB06_LEAK_EXPERIMENT -o $@ rxgrep.c regex-util.c $(LDLIBS)

check: all
	bash "$(CHECKDIR)/check-programs.sh" "$(CURDIR)" "$(CHECKDIR)"

install: all
	install -d "$(DESTDIR)$(bindir)"
	install -m 755 rxgrep rxsub "$(DESTDIR)$(bindir)/"

clean:
	$(RM) rxgrep rxsub rxgrep-leak *.o
