# DDR4

**Status: in progress.** Banks, the clock pair and most of the
address/command pins are known. The full pinout isn't confirmed yet: the
Xilinx DDR4 example design hasn't passed calibration.

## Parts

| Item | Value |
|---|---|
| Chips | Samsung **K4A4G165WE-BCRC** × 4 (marking "SEC907 K4A4G16 5AE BCRC") |
| Organisation | 4 Gbit, 256M × 16, DDR4-2400 (CL17) |
| Bus | 64-bit, single rank, 2 GB |
| FPGA banks | 45 address/command, 44 data bytes 0–3, 46 data bytes 4–7 (all HP) |

## What is known

**Address/command, bank 45.** A pull-up/pull-down input scan finds 25 pins
that read low with both pulls (VTT-terminated lines), plus the clock pair.
For a single-rank x16 interface the Xilinx DDR4 IP needs exactly 27 such
pins (17 address, 2 bank address, 1 bank group, ACT_n, CS_n, CKE, ODT,
RESET_n, CK_t/CK_c):

```
AD18 AD19 AE18 AF14 AF15 AG14 AG15 AG16 AG17 AG19 AH16 AH19 AJ14
AJ15 AJ16 AJ18 AK15 AK16 AK17 AK18 AL14 AL15 AL19 AM14 AM19
CK_t/CK_c: AL18 / AL17
```

The board follows Vivado's default DDR4 pin pattern moved to bank 45: 21 of
these signals sit exactly where the pattern puts them.

| Signal | Pin | Signal | Pin |
|---|---|---|---|
| adr0 | AL14 | adr12 | AJ16 |
| adr1 | AM14 | adr13 | AG17 |
| adr2 | AL19 | adr14 | AG16 |
| adr3 | AM19 | adr15 | AJ15 |
| adr4 | AK15 | adr16 | AJ14 |
| adr5 | AL15 | ba0 | AG19 |
| adr6 | AK17 | ba1 | AH19 |
| adr7 | AK16 | bg0 | AG15 |
| adr11 | AH16 | cs_n | AG14 |
| act_n | AD18 | ck_t / ck_c | AL18 / AL17 |

The default pattern would put adr9/adr10 on AH18/AH17, which the 100 MHz
clock uses, and odt/adr8/cke/reset_n on pins the board leaves unterminated.
These six signals moved to AJ18, AK18, AD19, AE18, AF14 and AF15. Watching
them with boundary scan while the factory design runs gives:

| Pin | Level | Most likely |
|---|---|---|
| AE18 | 0 | odt |
| AJ18 | 0 | adr9 |
| AK18 | 1 | adr10 |
| AD19, AF14, AF15 | 1 | reset_n, cke, adr8 (order not known) |

**Data, banks 44 and 46.** Each bank holds four byte groups. The UltraScale
DDR4 rules fix DM_n/DBI_n on pin N0 and DQS_t/DQS_c on N6/N7 of each byte
group. The order of the DQ bits inside a byte doesn't matter for calibration.

**DCI.** The VRP reference resistor is fitted on banks 44, 45 and 46.

## Test history

| Test | Result |
|---|---|
| Guess 1: default pattern + odt AD19, adr8 AF15, cke AF14, reset_n AE18 | Calibration stops at stage 1 (DQS gate): "all samples were 0", the memory doesn't answer reads. FPGA-side start-up (MicroBlaze, BISC) passes |

The test design is the Xilinx DDR4 IP (v2.2) example with its traffic
generator, part MT40A256M16GE-083E as a stand-in for the Samsung chip,
64-bit, `DM_NO_DBI`, memory clock 938 ps (1066 MHz), system clock 100 MHz
from AH18/AH17 (LVDS, no termination). `init_calib_complete` drives LED3 and
`data_compare_error` LED4. Read the calibration status in the hardware
manager with:

```tcl
report_property [lindex [get_hw_migs] 0]
```
