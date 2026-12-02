CC ?= cc
CFLAGS ?= -O2 -pipe -Wall -Wextra -Wpedantic
PREFIX ?= /usr
BINDIR ?= $(PREFIX)/bin

.PHONY: all install clean
all: os-anything-info

os-anything-info: src/os-anything-info.c
	$(CC) $(CFLAGS) -std=c11 -o $@ $<

install: os-anything-info
	install -D -m 0755 os-anything-info $(DESTDIR)$(BINDIR)/os-anything-info

clean:
	rm -f os-anything-info
