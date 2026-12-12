# JTAG Connection

## JTAG connector on the board

The board has two 6-pin JTAG connectors, **J1** and **J7**, with the same
pinout. J7 is not populated. J1 pin order, counting from the DIP switch side:

Molex 1.25 mm 51021-0600

| Position (from DIP switch side) | Signal |
|---|---|
| 1 | TMS |
| 2 | TDI |
| 3 | TDO |
| 4 | TCK |
| 5 | GND |
| 6 | VREF |

- VREF is a voltage the programmer uses as the reference for signal levels. Do not drive voltage into it from outside.
- **Do not connect a 3.3 V programmer directly.** You need level shifting.

## Programmers

| Programmer | 1.8V | Notes |
|---|---|---|
| AMD/Xilinx Platform Cable USB II, or Vivado-compatible clones | yes | Works with the Vivado hardware manager. Used for the tested designs |
| [Digilent JTAG-HS2 / HS3](https://digilent.com/shop/jtag-hs3-programming-cable/) | yes (1.8–5V) | Works with both Vivado and openFPGALoader |
| FT232H / FT2232H module | **no** (3.3V) | Needs a level shifter that supports 1.8V. With openFPGALoader |

**Note:** do not use openFPGALoader from Ubuntu repository, it is outdated, download and build it from https://github.com/trabucayre/openFPGALoader/

<img src="images/programmer.png" alt="Xilinx-compatible USB JTAG programmer clone" width="300" height="250">

**Note:** You can use a simple programmer based on ft232h and level shifter, see https://github.com/applesorce/HVS-PCIe-DP01-notes/blob/main/docs/jtag.md
<br>

## Software

Use openFPGALoader or Vivado hardware manager.

**Note:** openFPGALoader doesn't support the XCKU025 out of the box. It
doesn't know the chip's IDCODE, and it has no SPI-over-JTAG bridge
bitstream for it, which it needs to program the flash. See
[Adding XCKU025 support to openFPGALoader](#adding-xcku025-support-to-openfpgaloader)
below. Vivado's hardware manager supports the chip and the flash as-is.

Check detection:

```sh
openFPGALoader -c ft232 --detect
```

If everything is connected correctly, it reports idcode `0x13824093`, manufacturer Xilinx, family Kintex UltraScale, model XCKU025, irlength 6.

Program SRAM:

```sh
openFPGALoader -c ft232 -m design.bit
```

Program flash, Macronix MX25L12835F 128-Mbit (16 MB) flash chip
```sh
openFPGALoader -c ft232 --fpga-part xcku025-ffva1156 -f --verify design.bit
```

**Back up the flash before writing it.** It holds the factory design, and
there is no other copy:

```sh
openFPGALoader -c ft232 --fpga-part xcku025-ffva1156 --dump-flash --file-size 16777216 backup.bin
```

## Adding XCKU025 support to openFPGALoader

Two separate things are missing, for detection/SRAM programming and for
flash programming. Work in a clone of the source:

```sh
git clone https://github.com/trabucayre/openFPGALoader.git
cd openFPGALoader
```

### 1. Detection and SRAM programming: add the IDCODE

In `src/part.hpp`, find the `/* Xilinx Ultrascale / Kintex */` block and add
this line just above the xcku035 entry
(`{0x13823093, {"xilinx", "kintexus", "xcku035", 6}},`):

```cpp
{0x13824093, {"xilinx", "kintexus", "xcku025", 6}},
```

Then build and install as described in openFPGALoader's README (cmake,
make, `sudo make install`). After that, `--detect` names the chip and
`-m design.bit` loads a bitstream into the FPGA.

### 2. Flash programming: build the spiOverJtag bridge

To write the flash, openFPGALoader first loads a small bridge bitstream
into the FPGA (`spiOverJtag_<part>.bit.gz`). There is none for the xcku025,
so build one. It needs **Vivado** and Python with **edalize**. Make these
changes in the `spiOverJtag/` folder; the xcku040 entries are a good model.

a. `spiOverJtag/build.py`, the `pkg_name` dictionary: add next to the
   xcku040 line

   ```python
   "xcku025-ffva1156" : "xcku025_ffva1156",
   ```

b. `spiOverJtag/build.py`, the `family == "Xilinx UltraScale"` branch: add a
   case. This board has one flash, so leave out the `secondaryflash`
   parameter the KU040 case uses:

   ```python
   elif part == "xcku025-ffva1156":
       tool_options = {"part": part + "-1-c"}
   ```

c. New file `spiOverJtag/constr_xcku025_ffva1156.xdc`:

   ```tcl
   set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
   set_property CONFIG_VOLTAGE 1.8 [current_design]
   set_property CFGBVS GND [current_design]
   # The QSPI flash is on the dedicated configuration pins, reached through
   # STARTUPE3 (instantiated by xilinx_spiOverJtag.v): no pin constraints.
   ```

d. `spiOverJtag/Makefile`: add `xcku025-ffva1156` to the `XILINX_PARTS`
   list, for example on the KU040 line:

   ```make
   	xcku025-ffva1156 xcku040-ffva1156 xcku060-ffva1156 \
   ```

e. Build, with Vivado's `settings64.sh` (Linux) or `settings64.bat`
   (Windows) sourced first. On Ubuntu, install edalize in a virtual
   environment, because a system-wide `pip install` is refused:

   ```sh
   python3 -m venv ~/venv-edalize
   source ~/venv-edalize/bin/activate
   pip install edalize
   cd spiOverJtag
   ./build.py xcku025-ffva1156 spi
   ```

   The output is `spiOverJtag_xcku025-ffva1156.bit.gz`.

f. Copy it to openFPGALoader's data folder (`/usr/local/share/openFPGALoader/`
   after a default `make install`). The bridge only has to be built once;
   copy the file to any other PC that runs openFPGALoader.

Then `--dump-flash` and `-f` work with `--fpga-part xcku025-ffva1156` (part
name with a hyphen, as in the bridge file name).

**Tested:** the flash was written with this bridge (DDR4 test design,
`ddr4_final1600.bit`, at 6 MHz JTAG). Erase, write and verify all completed.
Output, shortened:

```
Use: /usr/local/share/openFPGALoader/spiOverJtag_xcku025-ffva1156.bit.gz
Load SRAM: [==================================================] 100.00%
SOJ version: 2.000000
JEDEC ID: 0xc22018
Detected: Macronix MX25L12833 256 sectors size: 128Mb
start addr: 00000000, end_addr: 00f44000
Erasing / Writing / Verifying write ... Done
```

- openFPGALoader names the chip MX25L12833: it has the same JEDEC ID
  (`0xc22018`) as the MX25L12835F on the board, and is handled the same way.
- `Unknown key SW_HDR_SHA256` comes from a header field that newer Vivado
  versions write into the .bit file. It's harmless.
- An uncompressed XCKU025 bitstream takes about 15.3 MB of the 16 MB flash
  (`end_addr 0xf44000`).