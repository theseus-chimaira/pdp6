# PDP-6 Emulator (AAP)

This project emulates the DEC PDP-6. The original C emulator models
hardware pulses from the schematics: pulse functions schedule subsequent
pulses in chronological order, with external events and simulation state
processed between them. Timing is not fully hardware-accurate.

The original project also developed a Verilog implementation for FPGA use.

## Build and installation

From the repository root:

```sh
PDP10_PREFIX="$HOME/cross" ./build.sh
PDP10_PREFIX="$HOME/cross" ./build.sh --panel
```

The first command builds and installs the headless, serial and network
frontends and host tools. The second additionally builds the graphical
panel and installs its configuration and artwork. A C compiler, make,
pthreads and the math library are required; the panel also needs SDL2
and SDL2_image. The build supports CC, MAKE, JOBS and DEBUGFLAGS overrides.

The headless executable is installed as `pdp6-aap`, leaving the SIMH
`pdp6` executable unchanged. The graphical executable is installed as
`pdp6-aap-panel`. Existing `dta2dtr` installations are preserved.

## Emulator

The maintained pulse-level emulator is in `emu/`. It includes the Type
166 arithmetic processor, core and fast memory, console teleprinter,
paper tape reader and punch, data control, DECtape and Type 340 display.
The display and front panel are not complete hardware reproductions.

The Stanford Phil Petit calendar clock at I/O device 0730 uses host UTC
with the historical register encoding. The Type 760 reader accepts an
optional positive service divisor, for example `mkdev ptr ptr760 1`;
omitting it retains the historical default.

See [command documentation](emu/cmds.txt) and the configuration examples
in `emu/` for emulator setup.

## Source tree

| Directory | Contents |
| --- | --- |
| `emu/` | Maintained emulator, frontends, devices and configurations |
| `tools/` | Assembler, loader, tape conversion and other host utilities |
| `code/` | Bootstrap and PDP-6 assembly sources |
| `art/` | Front-panel artwork and resource generation |
| `fe6/` | Alternative hardware and emulator frontend |
| `newemu/` | Alternative emulator implementation |
| `panel/` | Standalone front panel |
| `misc/`, `test/` | Historical experiments and test material |

### Tracked file tree

Generated build artifacts are omitted.

```text
.
|-- art/
|   |-- elements.svg
|   |-- extra_panel.png
|   |-- extra_panel.svg
|   |-- ind_panel1.png
|   |-- ind_panel1.svg
|   |-- ind_panel2.png
|   |-- ind_panel2.svg
|   |-- io_panel.png
|   |-- io_panel.svg
|   |-- key_d.png
|   |-- key_n.png
|   |-- key_u.png
|   |-- lamp_off.png
|   |-- lamp_on.png
|   |-- makeres.sh
|   |-- op_panel.png
|   |-- op_panel.svg
|   |-- panelart.inc
|   |-- screenshot.png
|   |-- switch_d.png
|   `-- switch_u.png
|-- code/
|   |-- Makefile
|   |-- bootstrap.txt
|   |-- dtboot.s
|   |-- main.s
|   `-- tty.s
|-- emu/
|   |-- .gitignore
|   |-- @.spcwar
|   |-- Makefile
|   |-- apr.c
|   |-- args.h
|   |-- chargen.inc
|   |-- cmd.c
|   |-- cmds.txt
|   |-- dc.c
|   |-- dis340.c
|   |-- dt.c
|   |-- elements.inc
|   |-- emu.c
|   |-- init-full-4dt.ini
|   |-- init-full-8dt.ini
|   |-- init.ini
|   |-- joy.c
|   |-- main_headless.c
|   |-- main_net.c
|   |-- main_panel.c
|   |-- main_serial.c
|   |-- mem.c
|   |-- mem_0_rim
|   |-- mem_0_sysgen_macdmp
|   |-- mmregs.h
|   |-- netcons.c
|   |-- netmem.c
|   |-- pclk.c
|   |-- pdp6.h
|   |-- pt.c
|   |-- rtc.c
|   |-- run-full-4dt.sh
|   |-- run-full-8dt.sh
|   |-- test_dc.c
|   |-- test_dis340.c
|   |-- test_dt.c
|   |-- test_pclk.c
|   |-- threading.c
|   |-- threading.h
|   |-- tty.c
|   |-- util.c
|   `-- util.h
|-- fe6/
|   |-- 6/
|   |   |-- emu6.c
|   |   |-- flags.inc
|   |   |-- real6.c
|   |   `-- regs.h
|   |-- ka/
|   |   |-- real.c
|   |   `-- regs.h
|   |-- Makefile
|   |-- cmd.c
|   |-- fake.c
|   |-- fe.c
|   |-- fe.h
|   |-- netmem.c
|   |-- pdp6common.c
|   |-- threading.c
|   `-- threading.h
|-- misc/
|   |-- chtest.s
|   |-- fptest.s
|   |-- hwttest.s
|   |-- mdtest.s
|   |-- pdp6-modules
|   |-- rim2mem.c
|   |-- tab.awk
|   |-- test.s
|   |-- ttyclient.c
|   `-- ttytest.s
|-- newemu/
|   |-- Makefile
|   |-- audio.c
|   |-- common.c
|   |-- common.h
|   |-- dc.c
|   |-- dis340.c
|   |-- ge.c
|   |-- init.lua
|   |-- instgen.inc
|   |-- lua.c
|   |-- main.c
|   |-- netmem.c
|   |-- panel10.c
|   |-- panel6.c
|   |-- pdp6.c
|   |-- pdp6.h
|   |-- pt.c
|   |-- tty.c
|   `-- ut.c
|-- panel/
|   |-- Makefile
|   |-- coreread.c
|   |-- corewrite.c
|   |-- panel6.c
|   `-- panel6.h
|-- test/
|   |-- dtconv.c
|   `-- system.dt6
|-- tools/
|   |-- Makefile
|   |-- as6.c
|   |-- dtdump.c
|   |-- dtr2dta.c
|   |-- ld6.c
|   |-- mkpty.c
|   |-- mkpty33.c
|   |-- pdp6bin.h
|   |-- pdp6common.c
|   |-- pdp6common.h
|   |-- ptdump.c
|   |-- rel.c
|   |-- reltest.c
|   `-- scon33.c
|-- .gitignore
|-- LICENSE
|-- README.md
|-- build.sh
`-- pdp6_installations.txt
```

The alternative implementations are retained but are not part of the
maintained build and installation described above.

## References

- [PDP-6 maintenance manual, volume 1](http://bitsavers.trailing-edge.com/pdf/dec/pdp6/F-67_166instrManVol1_Sep65.pdf)
- [PDP-6 maintenance manual, volume 2](http://bitsavers.trailing-edge.com/pdf/dec/pdp6/F-67_166instrManVol2_Sep65.pdf)
- [Historical PDP-6 installations](pdp6_installations.txt)

![Front panel](art/screenshot.png)
