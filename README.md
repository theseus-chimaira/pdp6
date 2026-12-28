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

The alternative implementations are retained but are not part of the
maintained build and installation described above.

## References

- [PDP-6 maintenance manual, volume 1](http://bitsavers.trailing-edge.com/pdf/dec/pdp6/F-67_166instrManVol1_Sep65.pdf)
- [PDP-6 maintenance manual, volume 2](http://bitsavers.trailing-edge.com/pdf/dec/pdp6/F-67_166instrManVol2_Sep65.pdf)
- [Historical PDP-6 installations](pdp6_installations.txt)

![Front panel](art/screenshot.png)
