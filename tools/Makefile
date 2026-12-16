DEBUGFLAGS ?= -g

all: as6 ld6 ptdump dtr2dta dta2dtr

as6: as6.c pdp6common.c pdp6common.h ../emu/args.h
	$(CC) $(DEBUGFLAGS) as6.c pdp6common.c -o as6
ld6: ld6.c pdp6common.c pdp6common.h ../emu/args.h
	$(CC) $(DEBUGFLAGS) ld6.c pdp6common.c -o ld6
ptdump: ptdump.c pdp6common.c pdp6common.h
	$(CC) $(DEBUGFLAGS) ptdump.c pdp6common.c -o ptdump

dtr2dta: dtr2dta.c
	$(CC) -o $@ $<

dta2dtr: dtr2dta.c
	$(CC) -o $@ $<
