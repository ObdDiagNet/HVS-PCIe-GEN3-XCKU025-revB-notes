# HVS PCIe Gen3 REV.B board overview

The board is a PCIe card from HyVISION system, silkscreen "PCIe Gen3 REV.B".
It carries a Kintex UltraScale FPGA, four DDR4 chips, one QSFP28 optical cage
on the bracket and a fan-cooled heatsink.

## Main components

| Item | Details | Source |
|---|---|---|
| FPGA | Xilinx Kintex UltraScale **XCKU025-FFVA1156** | Recognized via JTAG (IDCODE `0x13824093`). Speed grade not read from the marking; the builds in this repository use Vivado part `xcku025-ffva1156-1-c` |
| DDR4 | Samsung **K4A4G165WE-BCRC** × 4 (4 Gbit, 256M × 16, DDR4-2400) = 64-bit, 2 GB | Chip marking |
| Clocks | 100 MHz LVDS oscillator (AH18/AH17); 156.25 MHz transceiver clock (MGTREFCLK0_226); second 100 MHz oscillator (MGTREFCLK1_224) | All three measured |
| Optical | One QSFP28 cage on the bracket | Mapped: I2C SCL AE10 / SDA AD10, ModPrsL AF9, IntL AF8, ResetL AE8; ModSelL not on the FPGA (probably tied low) ([pinout.md](pinout.md#control-pins-measured)). Lane 1 = GT X0Y8, 10GBASE-R link verified ([pinout.md](pinout.md#lanes-lane-1-measured)); lanes 2–4 not mapped. The KU025 GTH can't run 25G lanes, so 4 × 10G (40GbE or 4 × 10GbE breakout) is the realistic use |
| Host interface | PCIe edge connector, x4 | Verified, Gen3 x4 |
| Config flash | Macronix **MX25L12835F** (128 Mbit / 16 MB SPI), JEDEC ID `0xc22018` | Chip marking and JEDEC ID. Written with Vivado and with openFPGALoader; the FPGA boots from it x4 at 50 MHz ([jtag.md](jtag.md)) |
| Headers | J4 (2 × 4), J5 (2 × 10, 2.00 mm pitch): 1.8 V I/O on bank 66 ([pinout.md](pinout.md#headers-j4-and-j5)); J2 (3-pin) and J7 (5-pin), 1.25 mm pitch | J4 / J5 / J2 mapped (J5-14, 15, 17, 18 open); J7 not mapped yet |
| DIP switch | SW1, 2 positions | Mapped: SW1-1 = AH11, SW1-2 = AD11 ([pinout.md](pinout.md#dip-switch-sw1)) |
| Header J2 | 3-pin, 1.25 mm pitch: 3.3 V, signal, GND | Mapped: J2-2 = AE13, pull-up on the board ([pinout.md](pinout.md#header-j2)) |
| Jumper J3 | 2-pin, one pin on GND | Mapped: AG10, fitted = 0 ([pinout.md](pinout.md#jumper-j3)) |
| Other | 3.5 mm phone jack (3-pin), jumpers at the bracket, fan connector | Not mapped yet |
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

## I/O banks

| Bank | Type | Use |
|---|---|---|
| 44, 46 | **HP (max 1.8 V)** | DDR4 data |
| 45 | **HP (max 1.8 V)** | DDR4 address/command and clock, 100 MHz board clock |
| 64 | HR (max 3.3 V) | LEDs, cage LEDs, probably QSFP28 control |
| 65 | HR | PCIe PERST# |
| 66 | HP | Nothing found |
| 224, 225, 226 | GTH | Second 100 MHz clock, PCIe, 156.25 MHz clock |

The DCI reference resistor (VRP) is fitted on banks 44, 45 and 46 only. Banks
64 and 65 are probably at 3.3 V (the LEDs work with `LVCMOS33`), but that hasn't
been measured. Details are in [pinout.md](pinout.md).

## JTAG

See [jtag.md](jtag.md). A Digilent-compatible FT232H cable works with Vivado.

## LEDs

**On-board LEDs** LED1–LED10 and LED13 (LED11 and LED12 are the cage LEDs below). LED3–LED10 are user LEDs in bank 64, lit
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

LED1, LED2 and LED13 aren't connected to an FPGA user pins. LED2 and LED13 are always on.

**Optical-cage LEDs** (two green/red pairs, LED11 and LED12, at the bracket next to the QSFP28 cage). Lit when
the pin is high, each confirmed alone.

| LED | FPGA pin | Bank |
|---|---|---|
| LED11 green | AJ8 | 64 |
| LED11 red | AH8 | 64 |
| LED12 green | AG9 | 64 |
| LED12 red | AH9 | 64 |
