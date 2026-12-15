XX=/u/aap/de0-nano-soc/gcc-linaro-6.5.0-2018.12-x86_64_arm-linux-gnueabihf/bin/arm-linux-gnueabihf-
CFLAGS=-DTEST
LDFLAGS=-lpthread

SRC=fe.c cmd.c ../emu/util.c netmem.c pdp6common.c threading.c
H=fe.h ../emu/util.h ../tools/pdp6common.h threading.h

all: fe6_panel fe6_emu fe6_fake fe6 feka
clean:
	rm fe6_panel fe6_emu fe6_fake fe6

fe6: $(SRC) 6/real6.c $(H) 6/regs.h
	$(XX)gcc -I6 $(CFLAGS) $(LDFLAGS) -o $@ $(filter %.c,$^)

fe6_fake: $(SRC) fake.c $(H) 6/regs.h
	$(CC) -I6 $(CFLAGS) $(LDFLAGS) -o $@ $(filter %.c,$^)

fe6_panel: $(SRC) panel.c $(H) 6/regs.h
	$(CC) -I6 $(CFLAGS) $(LDFLAGS) -o $@ $(filter %.c,$^)

fe6_emu: $(SRC) 6/emu6.c $(H) 6/regs.h
	$(CC) -I6 $(CFLAGS) $(LDFLAGS) -o $@ $(filter %.c,$^)


fe6_fastemu: $(SRC) fastemu.c ../femu/fpdp6.c $(H) 6/regs.h
	$(CC) -I6 $(CFLAGS) $(LDFLAGS) -o $@ $(filter %.c,$^)

feka: $(SRC) ka/real.c $(H) ka/regs.h
	$(XX)gcc -Ika $(CFLAGS) $(LDFLAGS) -o $@ $(filter %.c,$^)
