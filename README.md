# HyVision PCIe Gen3 REV.B (XCKU025) board notes

(Kintex UltraScale **XCKU025-FFVA1156**, board revision **B**, PCIe x4 Gen3,
64-bit DDR4, QSFP28 optical cage).
The silkscreen reads "HVS HyVISION SYSTEM" and "PCIe Gen3 REV.B".

Vivado part: **`xcku025-ffva1156-1-c`**.

There is no schematic and no vendor pin file for this card. Every pin in these
notes was found by measurement on real hardware: JTAG scans of all user I/O,
frequency meters on the transceiver clock inputs, and the card's own factory
design running in a Linux PC.

<img src="docs/images/card-PCIe-gen3.png" width="512">

## Verified functionality

| Item | Status |
|---|---|
| JTAG detection and SRAM programming (IDCODE `0x13824093`) | ✅ |
| 100 MHz differential board clock (AH18/AH17) | ✅ |
| On-board LEDs LED3–LED10 (active high) | ✅ |
| Optical-cage LEDs LED11 and LED12, green + red each (active high) | ✅ |
| 156.25 MHz transceiver reference clock, MGTREFCLK0_226 (V6/V5) | ✅ measured |
| Second 100 MHz oscillator, MGTREFCLK1_224 (AD6/AD5) | ✅ measured |
| PCIe x4 Gen3, own build (8 GT/s x4) | ✅ |
| PCIe PERST# (K22) | ✅ |
| DDR4 (4 × K4A4G165WE): banks and clock pins | ✅ |
| DDR4: full pinout, DDR4 IP calibrates at DDR4-1600 | ✅ ([docs/ddr4.md](docs/ddr4.md)) |
| DIP switch SW1 (AH11 / AD11) | ✅ measured ([docs/pinout.md](docs/pinout.md#dip-switch-sw1)) |
| QSFP28 cage: I2C SCL AE10 / SDA AD10, ModPrsL AF9, IntL AF8, ResetL AE8 | ✅ measured ([docs/pinout.md](docs/pinout.md#control-pins-measured)) |
| QSFP28 lane 1 = GT X0Y8 (`MGTH*0_226`): 10GBASE-R link to a 10G NIC | ✅ ([docs/pinout.md](docs/pinout.md#lanes-lane-1-measured)) |
| QSFP28 cage: LPMode (AH13 or AK12), ModSelL (not on the FPGA, probably tied low), lanes 2–4 | ❓ partly tested |
| Headers J4 (2 × 4) and J5 (2 × 10, 2.00 mm pitch): 16 I/O on bank 66, 1.8 V | ✅ measured ([docs/pinout.md](docs/pinout.md#headers-j4-and-j5)) |
| Header J2 (3-pin, 1.25 mm pitch: 1 = 3.3 V, 2 = AE13, 3 = GND) | ✅ measured ([docs/pinout.md](docs/pinout.md#header-j2)) |
| Jumper J3 (AG10, fitted = 0) | ✅ measured ([docs/pinout.md](docs/pinout.md#jumper-j3)) |
| SPI configuration flash, MX25L12835F (16 MB) | ✅ written and verified with Vivado and openFPGALoader ([docs/jtag.md](docs/jtag.md)) |
| Boot from flash, SPI x4 at 50 MHz: a PCIe design enumerates on a cold boot | ✅ ([docs/jtag.md](docs/jtag.md#bitstream-settings-for-booting-from-flash)) |

## Directory layout

| Path | Contents |
|---|---|
| [docs/board.md](docs/board.md) | Board overview: parts, FPGA resources, I/O banks, power, LEDs, factory design |
| [docs/pinout.md](docs/pinout.md) | Pinout: clocks, LEDs, PCIe, DDR4, QSFP28 cage, unmapped items |
| [docs/pcie.md](docs/pcie.md) | PCIe lanes, reference clock, PERST#, IP settings, Linux re-enumeration |
| [docs/ddr4.md](docs/ddr4.md) | DDR4: pinout, DDR4 IP settings, how the pinout was found |
| [docs/jtag.md](docs/jtag.md) | JTAG cable, Vivado and OpenOCD setup, boundary-scan notes |
| [constraints/](constraints/) | Master XDC for the board (everything commented out) and a PCIe XDC |
| [examples/](examples/) | Bring-up bitstream: LED running light and blinking cage LEDs from the 100 MHz clock |

## Key points to know first

- **The main clock is the 100 MHz LVDS oscillator on AH18/AH17** (bank 45, an
  HP bank shared with the DDR4 address/command pins, so its VCCO is 1.2 V).
  Use `IOSTANDARD LVDS` without internal termination when DDR4 is in the
  design; Vivado refuses `DIFF_TERM` in a 1.2 V bank.
- **PCIe needs no lane constraints.** Set the Xilinx PCIe IP to x4: it places
  the lanes on quad 225 by itself. Only the reference clock (AB6/AB5) and
  PERST# (K22) need pins ([docs/pcie.md](docs/pcie.md)).
- **The second 100 MHz oscillator (AD6/AD5) only runs with the card in a
  PC.** On the bench it reads as noise. The PCIe slot clock (AB6/AB5) is
  likewise only present in a PC.
- **A PCIe design in flash needs a fast configuration.** Set `SPI_BUSWIDTH 4`
  and `CONFIGRATE 50` in the XDC: an x1 image at the default rate takes
  seconds to load, and the BIOS doesn't see the card after a cold boot
  ([docs/jtag.md](docs/jtag.md#bitstream-settings-for-booting-from-flash)).
- **The LEDs are in HR bank 64** and light when the pin is high. The bank's
  VCCO hasn't been measured; `LVCMOS33` works.
- **LED1, LED2 and LED13 are not connected to an FPGA user pin.**
- **Banks 44, 45 and 46 are HP banks (max 1.8 V)** carrying the DDR4. Don't
  connect 3.3 V signals to them.

## GPIO and bank voltages (summary)

Bank types come from the Vivado package data for XCKU025-FFVA1156. Bank
voltages haven't been measured on the board.

| Bank | Type | Voltage | What's on it |
|---|---|---|---|
| 44 | HP | 1.2 V (DDR4) | DDR4 data, bytes 0–3 |
| 45 | HP | 1.2 V (DDR4) | DDR4 address/command and clock, 100 MHz board clock |
| 46 | HP | 1.2 V (DDR4) | DDR4 data, bytes 4–7 |
| 64 | HR | unknown (LVCMOS33 works) | LEDs, cage LEDs, probably QSFP28 control signals |
| 65 | HR | unknown | PCIe PERST# (K22) |
| 66 | HP | unknown | nothing found |
| 224 | GTH | — | second 100 MHz oscillator (MGTREFCLK1_224) |
| 225 | GTH | — | PCIe lanes 0–3, PCIe slot clock (MGTREFCLK0_225) |
| 226 | GTH | — | 156.25 MHz clock (MGTREFCLK0_226), QSFP28 cage (lane 1 = X0Y8) |

| Use | Pin | Status |
|---|---|---|
| Clock, 100 MHz | AH18 / AH17 (LVDS) | Verified |
| LEDs LED3–LED10 | AK11, AG11, AE11, AJ11, AF10, AJ10, AL8, AK8 (active high) | Verified |
| Cage LEDs LED11 / LED12 | AJ8, AH8 (LED11) / AG9, AH9 (LED12) (active high) | Verified |
| PCIe PERST# | K22 (LVCMOS18) | Verified |
| PCIe refclk | AB6 / AB5 | Verified |

## License

[BSD-2-Clause](LICENSE)
