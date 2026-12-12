# HVS PCIe Gen3 REV.B board overview

The board is a PCIe card from HyVISION system, silkscreen "PCIe Gen3 REV.B".
It carries a Kintex UltraScale FPGA, four DDR4 chips, two 10G optical cages
on the bracket and a fan-cooled heatsink.

## Main components

| Item | Details | Source |
|---|---|---|
| FPGA | Xilinx Kintex UltraScale **XCKU025-FFVA1156** | Recognized via JTAG (IDCODE `0x13824093`). Speed grade not read from the marking; the builds in this repository use `-1-c` |
| DDR4 | Samsung **K4A4G165WE-BCRC** × 4 (4 Gbit, 256M × 16, DDR4-2400) = 64-bit, 2 GB | Chip marking |
| Clocks | 100 MHz LVDS oscillator (AH18/AH17); 156.25 MHz transceiver clock (MGTREFCLK0_226); second 100 MHz oscillator (MGTREFCLK1_224) | All three measured |
| Optical | Two 10G optical cages on the bracket | Lanes not tested yet |
| Host interface | PCIe edge connector, x4 | Verified, Gen3 x4 |
| Config flash | Macronix **MX25L12835F** (128 Mbit / 16 MB SPI), JEDEC ID `0xc22018` | Chip marking and JEDEC ID. Written with openFPGALoader ([jtag.md](jtag.md)) |
| Headers | J5 (2 × 10), J4 (2 × 4), a 5-pin and a 3-pin single-row header | Not mapped yet |
| DIP switch | SW1, 2 positions | Mapped: SW1-1 = AH11, SW1-2 = AD11 ([pinout.md](pinout.md#dip-switch-sw1)) |
| Other | Two jumpers at the bracket, fan connector | Not mapped yet |
| Cooling | Heatsink and fan on the FPGA |

## FPGA resources (XCKU025)

| Resource | Count |
|---|---|
| System logic cells | 318,150 (145,440 LUTs, 290,880 flip-flops) |
| Block RAM | 360 × 36 Kb = 12.7 Mb |
| DSP48E2 | 1,152 |
| User I/O (FFVA1156) | 312 (HP 208 + HR 104) |
| GTH transceivers | 12 (quads 224, 225, 226), up to 16.3 Gb/s depending on speed grade |
| Other | SYSMON, PCIe Gen3 hard block (1) |

Expected JTAG IDCODE: `0x13824093` (XCKU025, revision 1). IR length 6.

## I/O banks

| Bank | Type | Use |
|---|---|---|
| 44, 46 | **HP (max 1.8 V)** | DDR4 data |
| 45 | **HP (max 1.8 V)** | DDR4 address/command and clock, 100 MHz board clock |
| 64 | HR (max 3.3 V) | LEDs, cage LEDs, probably cage control |
| 65 | HR | PCIe PERST# |
| 66 | HP | Nothing found |
| 224, 225, 226 | GTH | Second 100 MHz clock, PCIe, 156.25 MHz clock |

The DCI reference resistor (VRP) is fitted on banks 44, 45 and 46 only. Banks
64 and 65 are probably at 3.3 V (the LEDs work with `LVCMOS33`), but that hasn't
been measured. Details are in [pinout.md](pinout.md).

## Power

The card is powered from the PCIe slot. It also starts on the bench with the
same supply (all bench tests used it), but some things only work in a PC:

- the PCIe slot reference clock (AB6/AB5) comes from the slot;
- the second 100 MHz oscillator (AD6/AD5) reads as noise on the bench and runs
  at 100.33 MHz in a PC.

## JTAG

See [jtag.md](jtag.md). A Digilent-compatible FT232H cable works with Vivado.

## LEDs

**On-board LEDs** LED1–LED10. LED3–LED10 are user LEDs in bank 64, lit
when the pin is high. Each one was confirmed by blinking it alone.

| LED | FPGA pin | Bank |
|---|---|---|
| LED3 | AK11 | 64 |
| LED4 | AG11 | 64 |
| LED5 | AE11 | 64 |
| LED6 | AJ11 | 64 |
| LED7 | AF10 | 64 |
| LED8 | AJ10 | 64 |
| LED9 | AL8 | 64 |
| LED10 | AK8 | 64 |

LED1 is always on and isn't connected to a user pin (power or DONE). LED2 hasn't
been identified.

**Optical-cage LEDs** (one green/red pair per cage, at the bracket). Lit when
the pin is high, each confirmed alone.

| LED | FPGA pin | Bank |
|---|---|---|
| Cage 1 green | AJ8 | 64 |
| Cage 1 red | AH8 | 64 |
| Cage 2 green | AG9 | 64 |
| Cage 2 red | AH9 | 64 |

## Factory design

The configuration flash holds a PCIe design that loads at power-up:

| Item | Value |
|---|---|
| PCI ID | `10ee:1215`, class `070001` |
| Link | Gen3 (8 GT/s) x4 |
| BAR0 | 128 MB, reads `0xdec0de1c` (decode error: nothing mapped) |
| BAR1 | 64 KB, Xilinx XDMA register block (identifiers `0x1fc0xxxx`–`0x1fc6xxxx`) |
| Engine | XDMA, AXI memory-mapped, 2 H2C + 2 C2H channels |

Programming over JTAG replaces it only until the next power cycle.

On this board the flash has since been rewritten with the DDR4 test design
(see [jtag.md](jtag.md#adding-xcku025-support-to-openfpgaloader)), so the
factory design no longer loads at power-up.
