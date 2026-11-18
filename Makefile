# fetch86 - system information fetch for ELKS
#
# Standalone build against an ELKS source tree using ia16-elf-gcc.
#   make                    build fetch86 (installed as fetch)
#   make ELKS=/path/to/elks use a different ELKS tree
#   make install            copy into the ELKS tree's target/ rootfs as /bin/fetch

ELKS ?= $(HOME)/elks

CC = ia16-elf-gcc

INCLUDES = -I$(ELKS)/include -I$(ELKS)/libc/include -I$(ELKS)/elks/include
CLBASE   = -mcmodel=small -melks-libc -mtune=i8086 -Os \
           -mno-segment-relocation-stuff -fno-inline \
           -fno-builtin-printf -fno-builtin-fprintf
CFLAGS   = $(CLBASE) -Wall -Wextra -Wno-unused-parameter $(INCLUDES)
LDFLAGS  = $(CLBASE) -maout-heap=2048 -maout-stack=1024

OBJS = fetch86.o cpu.o

all: fetch86

fetch86: $(OBJS)
	$(CC) $(LDFLAGS) -o $@ $(OBJS)

fetch86.o: logo.h

# turn logo.txt into C string literals, one per line
logo.h: logo.txt
	sed -e 's/[ \t]*$$//' -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/.*/    "&",/' logo.txt > $@

%.o: %.c
	$(CC) $(CFLAGS) -c -o $@ $<

%.o: %.S
	$(CC) $(CFLAGS) -c -o $@ $<

install: fetch86
	cp fetch86 $(ELKS)/target/bin/fetch

clean:
	rm -f fetch86 logo.h $(OBJS)

.PHONY: all install clean
