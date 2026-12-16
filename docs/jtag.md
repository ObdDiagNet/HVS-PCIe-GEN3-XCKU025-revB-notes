# JTAG Connection

## JTAG connector on the board

The board has 6-pin JTAG connector, **J1**. J1 pin order, counting from the DIP switch side:

Molex 1.25 mm 51021-0600

| Position (from DIP switch side) | Signal |
|---|---|
| 1 | TMS |
| 2 | TDI |
| 3 | TDO |
| 4 | TCK |
| 5 | GND |
| 6 | VREF |

## Programmers

| Programmer | Notes |
|---|---|
| AMD/Xilinx Platform Cable USB II, or Vivado-compatible clones | Works with the Vivado hardware manager. Used for the tested designs |
| [Digilent JTAG-HS2 / HS3](https://digilent.com/shop/jtag-hs3-programming-cable/) | Works with both Vivado and openFPGALoader |
| FT232H / FT2232H module | Works with openFPGALoader |

**Note:** do not use openFPGALoader from Ubuntu repository, it is outdated, download and build it from https://github.com/trabucayre/openFPGALoader/

<img src="images/programmer.png" alt="Xilinx-compatible USB JTAG programmer clone" width="300" height="250">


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

## Programming the flash with Vivado

Vivado's hardware manager programs the flash without extra setup. Its part
for this chip is **`mx25l12872f-spi-x1_x2_x4`**: the alias
`mx25l12833f-mx25l12835f-mx25l12845g-spi-x1_x2_x4` covers the MX25L12835F.
There is no `mx25l12835f-spi-*` part (the `mx25l12835f-qspi-*` parts are
for Zynq).

1. Make an `.mcs` file from the bitstream (Tcl console):

   ```tcl
   write_cfgmem -force -format mcs -size 16 -interface SPIx4 \
       -loadbit {up 0x00000000 design.bit} -file design.mcs
   ```

   Use `-interface SPIx1` for a bitstream built without
   `SPI_BUSWIDTH 4` (see below).

2. Hardware Manager → Open Target → right-click `xcku025_0` → **Add
   Configuration Memory Device** → `mx25l12833f-mx25l12835f-mx25l12845g-spi-x1_x2_x4`
   → program `design.mcs` with Erase, Program and Verify. Or in Tcl:

   ```tcl
   open_hw_manager
   connect_hw_server
   open_hw_target
   set dev [lindex [get_hw_devices xcku025*] 0]
   current_hw_device $dev
   create_hw_cfgmem -hw_device $dev [lindex [get_cfgmem_parts {mx25l12872f-spi-x1_x2_x4}] 0]
   set mem [get_property PROGRAM.HW_CFGMEM $dev]
   set_property PROGRAM.FILES         [list design.mcs] $mem
   set_property PROGRAM.ADDRESS_RANGE {use_file}       $mem
   set_property PROGRAM.ERASE         1 $mem
   set_property PROGRAM.BLANK_CHECK   0 $mem
   set_property PROGRAM.CFG_PROGRAM   1 $mem
   set_property PROGRAM.VERIFY        1 $mem
   create_hw_bitstream -hw_device $dev [get_property PROGRAM.HW_CFGMEM_BITFILE $dev]
   program_hw_devices $dev
   program_hw_cfgmem -hw_cfgmem $mem
   ```

   Vivado first loads a small bridge design into the FPGA, then erases,
   writes and verifies the flash. It takes a few minutes.

3. Power-cycle the card (in a PC: shut down fully, then power on). A warm
   reboot doesn't reload the FPGA from flash.

**Tested** (2026-12-16, Vivado 2026.1): a 10GBASE-R + XDMA design, 6 MB
compressed, written this way with part `mx25l12872f-spi-x1_x2_x4`; the FPGA boots from flash after a cold boot
and the card enumerates as Gen3 x4.

### Bitstream settings for booting from flash

The FPGA boots from flash with the default settings, but slowly: one data
line at the default configuration clock. For a PCIe design that is too
slow. The BIOS scans PCIe soon after power-up and doesn't see the card.
All four flash data lines are connected, so load x4 at 50 MHz (about 0.25 s
for a 6 MB compressed bitstream):

```tcl
set_property BITSTREAM.GENERAL.COMPRESS true      [current_design]
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4      [current_design]
set_property BITSTREAM.CONFIG.CONFIGRATE 50       [current_design]
set_property BITSTREAM.CONFIG.SPI_FALL_EDGE YES   [current_design]
```

Make the `.mcs` with `-interface SPIx4` for such a bitstream. Tested: an x1
image at the default rate booted too late for the BIOS; the same design x4
at 50 MHz enumerates on a cold boot.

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

Then `-f` work with `--fpga-part xcku025-ffva1156` (part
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