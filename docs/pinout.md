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
| 156.25 MHz P / N | V6 / V5 (`MGTREFCLK0P/N_226`) | 226 | — | Measured 156.25 MHz |
| PCIe refclk P / N | AB6 / AB5 (`MGTREFCLK0P/N_225`) | 225 | — | 100 MHz from the slot, spread spectrum |
| 2nd 100 MHz P / N | AD6 / AD5 (`MGTREFCLK1P/N_224`) | 224 | — | Measured 100 MHz in a PC; noise on the bench |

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

**Optical-cage LEDs** LED11 and LED12 (next to the QSFP28 cage), bank 64, lit when the pin is high.

| LED | FPGA pin | Pin function |
|---|---|---|
| LED11 green | AJ8 | `IO_L23N_T3U_N9_64` |
| LED11 red | AH8 | `IO_L18N_T2U_N11_AD2N_64` |
| LED12 green | AG9 | `IO_L14N_T2L_N3_GC_64` |
| LED12 red | AH9 | `IO_L18P_T2U_N10_AD2P_64` |

See [board.md](board.md#leds) for LED1, LED2 and LED13 (not connected to the FPGA).

## DIP switch SW1

Bank 64, LVCMOS33. Each pin has a pull-down on the board: OFF reads 0, ON
reads 1. Measured with the passive pin scan (every user pin an input with the
internal pull-up), reading all pins before and after flipping each switch.

| Switch | FPGA pin | Pin function | OFF | ON |
|---|---|---|---|---|
| SW1-1 | AH11 | `IO_L12N_T1U_N11_GC_64` | 0 | 1 |
| SW1-2 | AD11 | `IO_L10P_T1U_N6_QBC_AD4P_64` | 0 | 1 |

## Header J2

3-pin, 1.25 mm pitch (a wire-to-board connector, not a 2.54 mm pin header).
One signal on bank 64 (LVCMOS33) between 3.3 V and GND. The signal pin has a
pull-up on the board, so it reads 1 when nothing is connected. Found with the
pull-up scan by holding each pin to GND through 1 kΩ (`hdr_pin`); the supply
and GND pins were checked with a multimeter.

| J2 pin | Function | FPGA pin | Pin function |
|---|---|---|---|
| 1 | 3.3 V | — | — |
| 2 | Signal, pull-up on the board | AE13 | `IO_L7P_T1L_N0_QBC_AD13P_64` |
| 3 | GND | — | — |

## Jumper J3

2-pin jumper, one pin on GND. The other pin goes to **AG10** (bank 64,
LVCMOS33), which has a pull-up on the board. Found by touching the J3 signal
pin to GND through 1 kΩ with the passive pin scan loaded.

| Jumper | FPGA pin | Pin function | Open | Fitted |
|---|---|---|---|---|
| J3 | AG10 | `IO_L13N_T2L_N1_GC_QBC_64` | 1 | 0 |

A user option input: what it selects is up to the design. Use it as an input
only (the jumper shorts the pin to GND).

## Headers J4 and J5

All signal pins go to bank 66, which runs at **1.8 V** (J5-13 carries 1.8 V,
very probably the bank's VCCO). Use `LVCMOS18` for single-ended signals, or
`LVDS` for the differential pairs. Don't connect 3.3 V logic directly.

Found with the passive pin scan: every user pin an input with the internal
pull-up, and each header pin touched to GND through 1 kΩ in turn; the pin
that went low is the one connected. Supply and GND pins were measured with a
multimeter. Pin 1 is the square pad.

### J4 (2 × 4)

<img src="images/header-j4.svg" alt="J4 pinout" width="560">

| J4 pin | FPGA pin | Pin function | J4 pin | |
|---|---|---|---|---|
| 1 | J13 | `IO_L18P_T2U_N10_AD2P_66` | 2 | GND |
| 3 | H13 | `IO_L18N_T2U_N11_AD2N_66` | 4 | GND |
| 5 | L12 | `IO_L17P_T2U_N8_AD10P_66` | 6 | GND |
| 7 | K12 | `IO_L17N_T2U_N9_AD10N_66` | 8 | GND |

- Two differential pairs: J13 / H13 (J4-1 / 3) and L12 / K12 (J4-5 / 7), each
  signal next to a GND pin. The layout suits two LVDS links (e.g. clock or
  trigger in/out), or four single-ended 1.8 V signals.
- None of them is a global-clock (`GC`) pin: a clock brought in here works,
  but reaches the clock network through regular routing.

### J5 (2 × 10, 2.00 mm pitch)

The pitch is 2.00 mm, not the common 2.54 mm: standard 0.1" jumper wires
and IDC cables don't fit. Use 2.00 mm housings or cables.

<img src="images/header-j5.svg" alt="J5 pinout" width="560">

| J5 pin | FPGA pin | Pin function | J5 pin | FPGA pin | Pin function |
|---|---|---|---|---|---|
| 1 | C8 | `IO_L3N_T0L_N5_AD15N_66` | 2 | A8 | `IO_T0U_N12_VRP_66` |
| 3 | B9 | `IO_L2P_T0L_N2_66` | 4 | C9 | `IO_L5N_T0U_N9_AD14N_66` |
| 5 | A9 | `IO_L2N_T0L_N3_66` | 6 | B10 | `IO_L4P_T0U_N6_DBC_AD7P_66` |
| 7 | A10 | `IO_L4N_T0U_N7_DBC_AD7N_66` | 8 | D9 | `IO_L5P_T0U_N8_AD14P_66` |
| 9 | D10 | `IO_L6N_T0U_N11_AD6N_66` | 10 | E10 | `IO_L6P_T0U_N10_AD6P_66` |
| 11 | E8 | `IO_L1N_T0L_N1_DBC_66` | 12 | F8 | `IO_L1P_T0L_N0_DBC_66` |
| 13 | 1.8 V | | 14 | ? | |
| 15 | ? | | 16 | 3.3 V | |
| 17 | ? | | 18 | ? | |
| 19 | GND | | 20 | GND | |

- Differential pairs (P / N): B9 / A9 (J5-3 / 5), B10 / A10 (J5-6 / 7),
  D9 / C9 (J5-8 / 4), E10 / D10 (J5-10 / 9), F8 / E8 (J5-12 / 11).
  C8 (J5-1, L3N) and A8 (J5-2) are single-ended here.
- A8 is the bank's VRP pin. It reads like a normal floating I/O, so the board
  doesn't use DCI and it is free as a user pin.
- All 12 signals are in byte group T0 of bank 66. `DBC` pins (B10/A10, E8/F8)
  can take a strobe/clock for that byte group.
- J5-14, 15, 17 and 18 don't reach an FPGA user pin and aren't GND or a
  supply as far as measured so far. Not identified.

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

## QSFP28 cage

### Control pins (measured)

Bank 64, LVCMOS33, pull-ups on the board:

| Signal | FPGA pin | Pin function | Notes |
|---|---|---|---|
| SCL | AE10 | `IO_L16N_T2U_N7_QBC_AD3N_64` | I2C clock, open-drain |
| SDA | AD10 | `IO_L16P_T2U_N6_QBC_AD3P_64` | I2C data, open-drain |
| ModPrsL | AF9 | `IO_L14P_T2L_N2_GC_64` | Module present: 1 = cage empty, 0 = module plugged in. Input only |
| IntL | AF8 | `IO_L15N_T2L_N5_AD11N_64` | Interrupt from the module, active low. Input only. Very likely, see below |
| ResetL | AE8 | `IO_L15P_T2L_N4_AD11P_64` | Module reset, active low. Pull low ≥ 10 µs to reset; release to run |
| LPMode | AH13 or AK12 | `IO_L8P_T1L_N2_AD5P_64` / `IO_L5P_T0U_N8_AD14P_64` | Not confirmed. AK12's board pull-down would mean high-power mode by default |
| ModSelL | not on the FPGA | | Probably tied low on the board: the module always answers I2C. Not AK12 (see below) |

ModPrsL was found with the pull-up scan: the only pin that changed when the
adapter was plugged in (1 → 0).

IntL: with a QSFP+ 40GBASE-SR4 module, AF8 went 1 → 0 together with AF9 at
insertion. A module drives only two signals toward the host (ModPrsL and
IntL), and it holds IntL low after power-up until its interrupt flags are
read, so AF8 is IntL. Clearing the flags over I2C could not confirm it:
with no fiber attached, the SR4 (Cisco/Lumentum JQPR04SRAB2NFSCS) sets its
RX/TX LOS flags (byte 3 = `0xFF`) and RX power alarms (bytes 9–10 = `0x55`)
again right after every read, so IntL stays asserted. Byte 2 bit 1 reads 1
the whole time, which this module uses for "interrupt pending". A test with
light on the fiber (or with the flags masked) would settle it.

ResetL = AE8: each candidate was pulled low for 200 ms and released while
the module's registers were read over I2C. Only AE8 made the module
re-initialize: it stopped answering for about 0.5 s after release, reported
Data_Not_Ready (byte 2 bit 0), and set its initialization-complete flag
(byte 6 bit 0). AH12 and AH13 showed none of this (module answered again
within 40 ms, no flags). The module answered I2C during the first moments of
the reset pulse, which is why the earlier "does the module go silent" test
missed it.

ModSelL: a module only answers I2C while ModSelL is low. It answers with
every candidate released, and still answered 5/5 reads with AK12 driven
high (the pin read back 1), so AK12 is not ModSelL. AE8, AH12 and AH13 have
board pull-ups, so none of them can be it either. ModSelL is most likely
tied to GND on the board, as usual for a single-cage card.

LPMode cannot be read back from a power class 1 module like the SR4. It is
AH13 or AK12; AK12 (board pull-down = high-power mode unless the FPGA drives
it) fits the usual design best.

LPMode test with the SR4: pulling AH13 low and driving AK12 high changed
nothing. TX bias (4.4–5.2 mA), TX power (about 0.65 mW per lane),
temperature and Vcc stayed exactly the same, with the lasers on in every
state. A power class 1 module (≤ 1.5 W) is allowed to ignore LPMode, so this
does not decide between the two. It needs a power class 3 or higher module
(for example a 40G LR4 or any 100G QSFP28), whose lasers must stay off while
LPMode is high, or a QSFP breakout board in the cage (LPMode = connector
pin 31).

The tester used for these measurements is in
[examples/qsfp_ctl](../examples/qsfp_ctl/).

I2C was found by trying every SCL/SDA pair among the pulled bank 64 pins with an
I2C master in the FPGA (pins only pulled low or released). With a QSA
(QSFP-to-SFP) adapter and an SFP+ module in the cage, only AE10/AD10 completed
a read of address 0x50: byte 0 = `0x03` (SFP). The adapter answered with no
ModSelL pin held low. The SR4 module gives byte 0 = `0x0D` (QSFP+) on the
same pins.

AH12 gave false "address ACK only" results when used as SDA: it rises slowly
after being released (weak pull-up or high capacitance). Its function is
unknown; it is not ResetL or ModSelL.

### Lanes (lane 1 measured)

QSFP lane 1 is GT channel **X0Y8** (`MGTH*0_226`). A 10GBASE-R link to a
10G NIC works on it: 156.25 MHz reference clock on `MGTREFCLK0_226` (V6/V5),
QPLL0, 10.3125 Gb/s.

| QSFP lane | GT channel | RX P / N | TX P / N | RX polarity | TX polarity |
|---|---|---|---|---|---|
| 1 | X0Y8 (`MGTH*0_226`) | Y2 / Y1 | AA4 / AA3 | Normal | Normal works (see below) |
| 2–4 | X0Y9–X0Y11, order unknown | | | | |

How it was found: a QSA adapter with an SFP+ direct-attach cable to a 10G NIC
(QSA = QSFP lane 1 only). One bitstream per quad 226 channel, each running
the Xilinx 10GBASE-R PCS/PMA core with XGMII idles. Only X0Y8 reached block
lock, and only with RX polarity normal. The NIC showed link up at 10000 Mb/s.
The NIC linked with TX polarity normal and inverted, so it corrects polarity
itself; whether the board swaps the TX pair is not known. Normal works.

QPLL0 locked and the core came out of reset on all four channels, so the
reference clock reaches the whole quad. Lanes 2–4 need a QSFP+ to 4 × SFP+
breakout cable or a QSFP loopback plug to map.

### Still unknown

- Confirm IntL (AF8 returns to 1 once no flag is pending; needs light on
  the fiber or masked flags).
- LPMode: AH13 or AK12. AH12 is still unexplained.
- The order of lanes 2–4 (needs a QSFP+ to 4 × SFP+ breakout cable).

- Quad 226 channels (PCIe uses quad 225):

  | Channel | RX P / N | TX P / N |
  |---|---|---|
  | `MGTH*0_226` | Y2 / Y1 | AA4 / AA3 |
  | `MGTH*1_226` | V2 / V1 | W4 / W3 |
  | `MGTH*2_226` | T2 / T1 | U4 / U3 |
  | `MGTH*3_226` | P2 / P1 | R4 / R3 |

- Bank 64 pins with a pull resistor on the board that are not yet explained:

  | Reads | Pins |
  |---|---|
  | Low (pull-down) | AK12, LPMode candidate (AD11 and AH11 are [SW1](#dip-switch-sw1)) |
  | High (pull-up) | AH12, AH13 (AD10/AE10/AF8/AF9/AE8 are [QSFP control](#control-pins-measured), AG10 is [J3](#jumper-j3), AE13 is [J2-2](#header-j2)) |

- AG12 (bank 64) toggles by itself: a live input signal of unknown origin.

## Not mapped yet

| Item | Notes |
|---|---|
| J7 connector | 5 pins, 1.25 mm pitch |
| 3.5mm phone 3-pin connector | |