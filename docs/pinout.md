# HVS PCIe Gen3 REV.B pinout

FPGA package pin names (for example AK11), board reference designators (for
example LED3, connector J5) and header pin numbers are three separate
namespaces.

No schematic was available. How each item was found:

| Method | Used for |
|---|---|
| JTAG/VIO scan: every user I/O drives a bit pattern, each LED is then blinked alone | LEDs, cage LEDs |
| Frequency meter on all six transceiver reference clock inputs | Transceiver clocks |
| The factory design in a Linux PC (`lspci`), then an own PCIe build | PCIe |
| Pull-up/pull-down input scan (terminated lines read low with both pulls) and boundary-scan SAMPLE | DDR4 banks, DDR4 clock, bank 64 pulled pins |

## Clocks

| Signal | FPGA pin | Bank | IOSTANDARD | Status |
|---|---|---|---|---|
| clk100 P / N | AH18 / AH17 (`IO_L13P/N_T2L_N0/N1_GC_QBC_45`) | 45 (HP, 1.2 V) | LVDS | Verified, 100 MHz |
| 156.25 MHz P / N | V6 / V5 (`MGTREFCLK0P/N_226`) | 226 | — | Measured 156.2502 MHz |
| PCIe refclk P / N | AB6 / AB5 (`MGTREFCLK0P/N_225`) | 225 | — | 100 MHz from the slot, spread spectrum (measured 99.767 MHz average) |
| 2nd 100 MHz P / N | AD6 / AD5 (`MGTREFCLK1P/N_224`) | 224 | — | Measured 100.331 MHz in a PC; noise on the bench |

- No clock was seen on the other three reference clock inputs: AF6/AF5
  (`MGTREFCLK0_224`), Y6/Y5 (`MGTREFCLK1_225`), T6/T5 (`MGTREFCLK1_226`).
- AH18/AH17 is a global clock (GC) pair, so it can drive an MMCM directly.
- Bank 45 also holds the DDR4 address/command pins, so its VCCO is 1.2 V.
  Don't use `DIFF_TERM` / `DIFF_TERM_ADV` when the design contains DDR4.
  Without DDR4, `DIFF_TERM_ADV TERM_100` was also tried and works.
- Read a transceiver reference clock through `IBUFDS_GTE3` → `ODIV2` →
  `BUFG_GT` if you want to use it in fabric logic.

## LEDs

**On-board user LEDs**, bank 64, lit when the pin is high.

| LED | FPGA pin | Pin function |
|---|---|---|
| LED3 | AK11 | `IO_T0U_N12_64` |
| LED4 | AG11 | `IO_L12P_T1U_N10_GC_64` |
| LED5 | AE11 | `IO_L10N_T1U_N7_QBC_AD4N_64` |
| LED6 | AJ11 | `IO_T1U_N12_64` |
| LED7 | AF10 | `IO_L13P_T2L_N0_GC_QBC_64` |
| LED8 | AJ10 | `IO_T2U_N12_64` |
| LED9 | AL8 | `IO_L24N_T3U_N11_64` |
| LED10 | AK8 | `IO_L24P_T3U_N10_64` |

**Optical-cage LEDs**, bank 64, lit when the pin is high.

| LED | FPGA pin | Pin function |
|---|---|---|
| Cage 1 green | AJ8 | `IO_L23N_T3U_N9_64` |
| Cage 1 red | AH8 | `IO_L18N_T2U_N11_AD2N_64` |
| Cage 2 green | AG9 | `IO_L14N_T2L_N3_GC_64` |
| Cage 2 red | AH9 | `IO_L18P_T2U_N10_AD2P_64` |

See [board.md](board.md#leds) for LED1 and LED2.

## DIP switch SW1

Bank 64, LVCMOS33. Each pin has a pull-down on the board: OFF reads 0, ON
reads 1. Measured with the passive pin scan (every user pin an input with the
internal pull-up), reading all pins before and after flipping each switch.

| Switch | FPGA pin | Pin function | OFF | ON |
|---|---|---|---|---|
| SW1-1 | AH11 | `IO_L12N_T1U_N11_GC_64` | 0 | 1 |
| SW1-2 | AD11 | `IO_L10P_T1U_N6_QBC_AD4P_64` | 0 | 1 |

Only use these pins as inputs. Early DDR4 test builds drove them high as a
guess at the DDR4 reset; that is not needed (RESET_n is AD18).

## PCIe

The built-in PCIe block (`PCIE_3_1_X0Y0`) with lanes on GTH quad 225. Full table, IP
settings and XDC: [pcie.md](pcie.md).

| Signal | Pins |
|---|---|
| PERST# | K22 (`IO_T3U_N12_PERSTN0_65`, LVCMOS18) |
| REFCLK P / N | AB6 / AB5 |
| Lane 0 RX / TX | AB2/AB1 / AC4/AC3 |
| Lane 1 RX / TX | AD2/AD1 / AE4/AE3 |
| Lane 2 RX / TX | AF2/AF1 / AG4/AG3 |
| Lane 3 RX / TX | AH2/AH1 / AH6/AH5 |

## DDR4

Four x16 chips form a 64-bit bus. The full pinout is known and the Xilinx
DDR4 IP calibrates at DDR4-1600. Pin tables and IP settings: [ddr4.md](ddr4.md).

| Group | Bank | Status |
|---|---|---|
| Address/command (25 pins, RESET_n = AD18) | 45 | Verified (each signal identified, IP calibrates) |
| CK_t / CK_c | AL18 / AL17 (bank 45) | Verified |
| Data bytes 0–3 | 44 | Verified |
| Data bytes 4–7 | 46 | Verified |

## Optical cages

Not tested yet. What is known:

- The 156.25 MHz reference clock is on `MGTREFCLK0_226` (V6/V5), so the cage
  lanes are very probably on quad 226. PCIe uses quad 225.

  | Channel | RX P / N | TX P / N |
  |---|---|---|
  | `MGTH*0_226` | Y2 / Y1 | AA4 / AA3 |
  | `MGTH*1_226` | V2 / V1 | W4 / W3 |
  | `MGTH*2_226` | T2 / T1 | U4 / U3 |
  | `MGTH*3_226` | P2 / P1 | R4 / R3 |

- Bank 64 has 10 more pins with a pull resistor on the board, very probably the
  cage control signals (TX_DISABLE, LOS, MOD_ABS, RS0/RS1, I2C):

  | Reads | Pins |
  |---|---|
  | Low (pull-down) | AK12 (AD11 and AH11 are [SW1](#dip-switch-sw1)) |
  | High (pull-up) | AD10, AE10, AE13, AE8, AF8, AF9, AG10, AH12, AH13 |

- AG12 (bank 64) toggles by itself: a live input signal of unknown origin.

## Not mapped yet

| Item | Notes |
|---|---|
| Header J5 (2 × 10) | |
| Header J4 (2 × 4) | |
| 5-pin and 3-pin single-row headers | |
| Two jumpers at the bracket | |
| Configuration flash | Macronix MX25L12835F (16 MB). Not yet read or written |
