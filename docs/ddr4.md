# DDR4

**Status: working.** The Xilinx DDR4 IP example design passes calibration
at DDR4-1600, and its traffic generator runs with no data errors. Every
address/command pin was identified on the board; the pins are in
[constraints/hvs_pcie_gen3_xcku025_revb.xdc](../constraints/hvs_pcie_gen3_xcku025_revb.xdc).

## Parts

| Item | Value |
|---|---|
| Chips | Samsung **K4A4G165WE-BCRC** × 4 (marking "SEC907 K4A4G16 5AE BCRC") |
| Organisation | 4 Gbit, 256M × 16, DDR4-2400 (CL17) |
| Bus | 64-bit, single rank, 2 GB |
| FPGA banks | 45 address/command, 44 data bytes 0–3, 46 data bytes 4–7 (all HP) |
| Supplies (measured) | VDD 1.19 V, VPP 2.6 V, VTT 0.6 V, VREFCA 0.6 V (resistor divider) |

## Address/command, bank 45

| Signal | Pin | Signal | Pin |
|---|---|---|---|
| A0 | AL14 | A14 / WE_n | AJ15 |
| A1 | AM14 | A15 / CAS_n | AJ14 |
| A2 | AL19 | A16 / RAS_n | AG19 |
| A3 | AM19 | BA0 | AH19 |
| A4 | AK15 | BA1 | AG15 |
| A5 | AL15 | BG0 | AG14 |
| A6 | AJ18 | ACT_n | AF14 |
| A7 | AK18 | CS_n | AD19 |
| A8 | AK17 | CKE | AE18 |
| A9 | AK16 | ODT | AF15 |
| A10 | AH16 | **RESET_n** | **AD18** |
| A11 | AJ16 | CK_t / CK_c | AL18 / AL17 |
| A12 | AG17 | | |
| A13 | AG16 | | |

- **RESET_n is AD18, inside the address/command bank.** It isn't one of the
  bank 64 pins that are pulled low on the board (AK12, and AD11 / AH11,
  which turned out to be DIP switch SW1).
- There is no PAR (CA parity) pin, and ALERT_n isn't on a user pin.
- Only BG0 is used (x16 parts have one bank group bit).
- The board doesn't follow Vivado's default DDR4 pin pattern: about a third of
  the signals sit elsewhere.

## Data, banks 44 and 46

Byte n = DQ[8n+7:8n], DQS[n], DM[n]. Bytes 0–3 are byte groups T0–T3 of
bank 44, bytes 4–7 groups T0–T3 of bank 46. In each group DM_n/DBI_n is on
N0, DQS_t/DQS_c on N6/N7 and the DQ bits on N2–N5 and N8–N11. Chip c carries
bytes 2c and 2c+1. The order of the DQ bits inside a byte isn't known and
doesn't need to be: calibration deskews each bit.

## Using it in the DDR4 IP

| Setting | Value |
|---|---|
| Memory type / part | Components, MT40A256M16GE-083E (a 4 Gb x16 stand-in for the Samsung chip) |
| Data width | 64, no ECC |
| Data mask | DM_NO_DBI |
| Memory clock | 1250 ps (800 MHz, DDR4-1600), CL 11, CWL 11 |
| Input (system) clock | 10000 ps, the 100 MHz LVDS clock on AH18/AH17 (no DIFF_TERM: bank 45 is 1.2 V) |
| User clock | 200 MHz (`c0_ddr4_ui_clk`, 4:1), 512-bit user interface |

Calibration result at DDR4-1600: all stages PASS; the complex-pattern stages
(15–27) are skipped by the IP at this speed.

**DDR4-2133 (938 ps)** was also built. Its status was only read while
calibration was still running (stage 19, complex write, showed `WAIT`), so
it isn't known yet whether it passes. That build also only just met timing
(0.015 ns setup slack).

Read the calibration status in the hardware manager **after** LED3 lights or
a few seconds after programming. Read it too early and the current stage
shows `WAIT` and `CALIBRATION_FAIL.STATUS` reads TRUE even though calibration
is still running:

```tcl
set m [lindex [get_hw_migs] 0]
refresh_hw_mig $m
report_property $m
```

In the test design `init_calib_complete` drives LED3 and
`data_compare_error` drives LED4.

## How the pinout was found

1. A pull-up/pull-down input scan found the 25 VTT-terminated pins of bank 45
   and the toggling clock pair AL18/AL17.
2. Several DDR4 IP builds with guessed pinouts (Vivado's default pattern plus
   guesses) all stopped at calibration stage 1: the memory never answered.
3. A small test design drove the 25 pins directly from JTAG at a 12.5 MHz
   memory clock (DLL off) and watched the DQ pins:
   - **Write leveling:** a search over pin combinations found the one MR1
     command that puts all four chips into write leveling (CKE, ACT_n, BA0,
     A7 and RESET_n high). This split the pins into groups.
   - **Termination:** turning on RTT_PARK / RTT_NOM through each candidate
     pin found ODT and some MR1/MR5 bits.
   - **MPR reads and writes:** reading the mode registers' test pattern
     (MPR), writing known values into it and reading them back placed the
     read/write command pins (RAS, CAS, WE, CS_n), the bank pins and A0–A7.
     Parallel MPR read format (MR3 A11) and the MR read-back page (MPR page
     2) placed A11, A9 and A10.
   - **Idle-pattern tests:** dropping one pin at a time from the idle
     (deselect) pattern identified CKE, CS_n and RESET_n.
4. The DDR4 IP built with the measured pinout calibrates.

**A trap worth knowing:** until RESET_n was identified, every test command
pulled AD18 low for one clock, an 80 ns reset pulse. Three of the four chips
then stopped answering reads and bursts looked 4 beats long, which pointed
at the wrong cause for a while.

The test design and scripts are not in this repository.
