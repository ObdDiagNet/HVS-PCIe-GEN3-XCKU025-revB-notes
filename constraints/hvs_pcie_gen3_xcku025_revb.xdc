## Master XDC for the HVS (HyVISION SYSTEM) PCIe Gen3 REV.B
## Part: xcku025-ffva1156 (speed grade not read; examples use -1-c)
##
## Every pin is commented out. Uncomment the lines you need and rename the
## ports to match your top level.
##
## Status tags:  [verified]  used in a design tested on the board
##               [measured]  signal measured on the pin, not used in a design yet
##               [probable]  inferred, not tested
##
## No schematic was available; everything here was found by measurement.
## Sources: docs/pinout.md in this repository.

## ---------------------------------------------------------------------------
## Bitstream
## ---------------------------------------------------------------------------
#set_property BITSTREAM.GENERAL.COMPRESS true [current_design]
## Boot from the MX25L12835F flash x4 at 50 MHz. Needed for PCIe designs:
## an x1 image at the default rate loads too slowly for the BIOS. [verified]
#set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4    [current_design]
#set_property BITSTREAM.CONFIG.CONFIGRATE 50     [current_design]
#set_property BITSTREAM.CONFIG.SPI_FALL_EDGE YES [current_design]

## ---------------------------------------------------------------------------
## Clocks
## ---------------------------------------------------------------------------
## 100 MHz LVDS oscillator, bank 45 (HP). Bank 45 also carries the DDR4
## address/command pins (VCCO 1.2 V), so don't add DIFF_TERM / DIFF_TERM_ADV
## when DDR4 is in the design.                                      [verified]
#set_property -dict {PACKAGE_PIN AH18 IOSTANDARD LVDS} [get_ports clk_100mhz_p]
#set_property -dict {PACKAGE_PIN AH17 IOSTANDARD LVDS} [get_ports clk_100mhz_n]
#create_clock -period 10.000 -name clk_100mhz [get_ports clk_100mhz_p]

## 156.25 MHz transceiver reference clock, MGTREFCLK0_226. Very probably
## for the QSFP28 cage. GT pins take no IOSTANDARD.               [measured]
#set_property PACKAGE_PIN V6 [get_ports gt_refclk_156_p]
#set_property PACKAGE_PIN V5 [get_ports gt_refclk_156_n]
#create_clock -period 6.400 -name gt_refclk_156 [get_ports gt_refclk_156_p]

## Second 100 MHz oscillator, MGTREFCLK1_224. Runs only with the card in a
## PC (noise on the bench).                                         [measured]
#set_property PACKAGE_PIN AD6 [get_ports gt_refclk_100_p]
#set_property PACKAGE_PIN AD5 [get_ports gt_refclk_100_n]
#create_clock -period 10.000 -name gt_refclk_100 [get_ports gt_refclk_100_p]

## PCIe slot reference clock and PERST#: see constraints/pcie.xdc.

## ---------------------------------------------------------------------------
## On-board LEDs LED3..LED10, bank 64, active high                  [verified]
## ---------------------------------------------------------------------------
#set_property -dict {PACKAGE_PIN AK11 IOSTANDARD LVCMOS33} [get_ports {led[0]}] ;# LED3
#set_property -dict {PACKAGE_PIN AG11 IOSTANDARD LVCMOS33} [get_ports {led[1]}] ;# LED4
#set_property -dict {PACKAGE_PIN AE11 IOSTANDARD LVCMOS33} [get_ports {led[2]}] ;# LED5
#set_property -dict {PACKAGE_PIN AJ11 IOSTANDARD LVCMOS33} [get_ports {led[3]}] ;# LED6
#set_property -dict {PACKAGE_PIN AF10 IOSTANDARD LVCMOS33} [get_ports {led[4]}] ;# LED7
#set_property -dict {PACKAGE_PIN AJ10 IOSTANDARD LVCMOS33} [get_ports {led[5]}] ;# LED8
#set_property -dict {PACKAGE_PIN AL8  IOSTANDARD LVCMOS33} [get_ports {led[6]}] ;# LED9
#set_property -dict {PACKAGE_PIN AK8  IOSTANDARD LVCMOS33} [get_ports {led[7]}] ;# LED10
#set_false_path -to [get_ports {led[*]}]

## ---------------------------------------------------------------------------
## DIP switch SW1, bank 64                                          [measured]
## ---------------------------------------------------------------------------
## OFF reads 0 (pull-down on the board), ON reads 1. Inputs only.
#set_property -dict {PACKAGE_PIN AH11 IOSTANDARD LVCMOS33} [get_ports {sw1[0]}] ;# SW1-1
#set_property -dict {PACKAGE_PIN AD11 IOSTANDARD LVCMOS33} [get_ports {sw1[1]}] ;# SW1-2
#set_false_path -from [get_ports {sw1[*]}]

## ---------------------------------------------------------------------------
## Header J2 (3-pin, 1.25 mm pitch), bank 64                        [measured]
## ---------------------------------------------------------------------------
## J2-1 = 3.3 V, J2-2 = signal (pull-up on the board, reads 1 when open), J2-3 = GND.
#set_property -dict {PACKAGE_PIN AE13 IOSTANDARD LVCMOS33} [get_ports {j2}] ;# J2-2

## ---------------------------------------------------------------------------
## Jumper J3, bank 64                                               [measured]
## ---------------------------------------------------------------------------
## 2-pin jumper to GND, pull-up on the board: open = 1, fitted = 0. Input only.
#set_property -dict {PACKAGE_PIN AG10 IOSTANDARD LVCMOS33} [get_ports {j3}]
#set_false_path -from [get_ports {j3}]

## ---------------------------------------------------------------------------
## Header J4 (2 x 4), bank 66, 1.8 V                                [measured]
## ---------------------------------------------------------------------------
## Even pins are GND. Two differential pairs: J4-1/3 and J4-5/7.
## Single-ended:
#set_property -dict {PACKAGE_PIN J13 IOSTANDARD LVCMOS18} [get_ports {j4[1]}] ;# J4-1
#set_property -dict {PACKAGE_PIN H13 IOSTANDARD LVCMOS18} [get_ports {j4[3]}] ;# J4-3
#set_property -dict {PACKAGE_PIN L12 IOSTANDARD LVCMOS18} [get_ports {j4[5]}] ;# J4-5
#set_property -dict {PACKAGE_PIN K12 IOSTANDARD LVCMOS18} [get_ports {j4[7]}] ;# J4-7
## or as LVDS pairs:
#set_property -dict {PACKAGE_PIN J13 IOSTANDARD LVDS} [get_ports {j4_p[0]}]   ;# J4-1 (N = H13, J4-3)
#set_property -dict {PACKAGE_PIN L12 IOSTANDARD LVDS} [get_ports {j4_p[1]}]   ;# J4-5 (N = K12, J4-7)

## ---------------------------------------------------------------------------
## Header J5 (2 x 10, 2.00 mm pitch), bank 66, 1.8 V                [measured]
## ---------------------------------------------------------------------------
## J5-13 = 1.8 V, J5-16 = 3.3 V, J5-19/20 = GND, J5-14/15/17/18 unknown.
## Differential pairs (P/N): B9/A9, B10/A10, D9/C9, E10/D10, F8/E8.
## A8 is bank 66's VRP pin; the board doesn't use DCI there, so it is a free
## user pin.
#set_property -dict {PACKAGE_PIN C8  IOSTANDARD LVCMOS18} [get_ports {j5[1]}]  ;# J5-1
#set_property -dict {PACKAGE_PIN A8  IOSTANDARD LVCMOS18} [get_ports {j5[2]}]  ;# J5-2
#set_property -dict {PACKAGE_PIN B9  IOSTANDARD LVCMOS18} [get_ports {j5[3]}]  ;# J5-3
#set_property -dict {PACKAGE_PIN C9  IOSTANDARD LVCMOS18} [get_ports {j5[4]}]  ;# J5-4
#set_property -dict {PACKAGE_PIN A9  IOSTANDARD LVCMOS18} [get_ports {j5[5]}]  ;# J5-5
#set_property -dict {PACKAGE_PIN B10 IOSTANDARD LVCMOS18} [get_ports {j5[6]}]  ;# J5-6
#set_property -dict {PACKAGE_PIN A10 IOSTANDARD LVCMOS18} [get_ports {j5[7]}]  ;# J5-7
#set_property -dict {PACKAGE_PIN D9  IOSTANDARD LVCMOS18} [get_ports {j5[8]}]  ;# J5-8
#set_property -dict {PACKAGE_PIN D10 IOSTANDARD LVCMOS18} [get_ports {j5[9]}]  ;# J5-9
#set_property -dict {PACKAGE_PIN E10 IOSTANDARD LVCMOS18} [get_ports {j5[10]}] ;# J5-10
#set_property -dict {PACKAGE_PIN E8  IOSTANDARD LVCMOS18} [get_ports {j5[11]}] ;# J5-11
#set_property -dict {PACKAGE_PIN F8  IOSTANDARD LVCMOS18} [get_ports {j5[12]}] ;# J5-12

## ---------------------------------------------------------------------------
## Optical-cage LEDs LED11 / LED12 (next to the QSFP28 cage), bank 64, active high  [verified]
## ---------------------------------------------------------------------------
#set_property -dict {PACKAGE_PIN AJ8 IOSTANDARD LVCMOS33} [get_ports {cage_led[0]}] ;# LED11 green
#set_property -dict {PACKAGE_PIN AH8 IOSTANDARD LVCMOS33} [get_ports {cage_led[1]}] ;# LED11 red
#set_property -dict {PACKAGE_PIN AG9 IOSTANDARD LVCMOS33} [get_ports {cage_led[2]}] ;# LED12 green
#set_property -dict {PACKAGE_PIN AH9 IOSTANDARD LVCMOS33} [get_ports {cage_led[3]}] ;# LED12 red
#set_false_path -to [get_ports {cage_led[*]}]

## ---------------------------------------------------------------------------
## QSFP28 cage, GTH quad 226                         [lane 1 verified]
## ---------------------------------------------------------------------------
## QSFP lane 1 = GTHE3_CHANNEL_X0Y8 (10GBASE-R link to a 10G NIC, RX polarity
## normal; TX normal works). Lanes 2-4 are X0Y9..X0Y11, order unknown.
## Refclk 156.25 MHz on MGTREFCLK0_226 (V6/V5). GT pins follow the GT LOC.
#set_property LOC GTHE3_CHANNEL_X0Y8 [get_cells -hier -filter {REF_NAME == GTHE3_CHANNEL}]
##   channel        RX P/N    TX P/N
##   MGTH*0_226     Y2/Y1     AA4/AA3   QSFP lane 1
##   MGTH*1_226     V2/V1     W4/W3
##   MGTH*2_226     T2/T1     U4/U3
##   MGTH*3_226     P2/P1     R4/R3
## QSFP I2C, bank 64, open-drain, pull-ups on the board         [measured]
## Read of 0x50 confirmed through a QSA adapter (byte 0 = 0x03).
#set_property -dict {PACKAGE_PIN AE10 IOSTANDARD LVCMOS33} [get_ports qsfp_scl]
#set_property -dict {PACKAGE_PIN AD10 IOSTANDARD LVCMOS33} [get_ports qsfp_sda]
## ModPrsL: 1 = cage empty, 0 = module plugged in (pull-up scan)  [measured]
#set_property -dict {PACKAGE_PIN AF9  IOSTANDARD LVCMOS33} [get_ports qsfp_modprsl]
## IntL: low = module interrupt (went low at insertion with an SR4)  [very likely]
#set_property -dict {PACKAGE_PIN AF8  IOSTANDARD LVCMOS33} [get_ports qsfp_intl]
## ResetL: pull low >= 10 us to reset the module (pull-up on board) [measured]
#set_property -dict {PACKAGE_PIN AE8  IOSTANDARD LVCMOS33} [get_ports qsfp_resetl]
## LPMode: AH13 or AK12 (AK12 has a board pull-down)                [unknown]
## ModSelL: not an FPGA pin (module always selected; AK12 driven high changed nothing)
## Other pulled-up bank 64 pins, unknown: AH12 AH13   (AE13 is J2-2, AG10 is J3)
## AG12 toggles by itself (a live signal).

## ---------------------------------------------------------------------------
## DDR4, 4 x K4A4G165WE (64-bit)                                    [verified]
## ---------------------------------------------------------------------------
## Bank 45 = address/command, banks 44 / 46 = data. Details: docs/ddr4.md.
## Port names are the DDR4 IP's defaults (c0_ddr4_*). The IP sets the I/O
## standards itself; only package pins are needed here.
## Memory: 4 x Samsung K4A4G165WE-BCRC (4 Gb x16, DDR4-2400); in the IP use a
## 4 Gb x16 component (e.g. MT40A256M16GE-083E), 64 bit, DM_NO_DBI, no ECC.
##
## Address/command: each pin identified on the board by driving the DRAMs
## directly (mode registers, MPR reads/writes, write leveling).  [verified]
## RESET_n is AD18 in bank 45 (not one of the bank 64 pulled-low pins).
## There is no PAR (CA parity) pin and no ALERT_n on a user pin.
#set_property PACKAGE_PIN AL14  [get_ports {c0_ddr4_adr[0]}]
#set_property PACKAGE_PIN AM14  [get_ports {c0_ddr4_adr[1]}]
#set_property PACKAGE_PIN AL19  [get_ports {c0_ddr4_adr[2]}]
#set_property PACKAGE_PIN AM19  [get_ports {c0_ddr4_adr[3]}]
#set_property PACKAGE_PIN AK15  [get_ports {c0_ddr4_adr[4]}]
#set_property PACKAGE_PIN AL15  [get_ports {c0_ddr4_adr[5]}]
#set_property PACKAGE_PIN AJ18  [get_ports {c0_ddr4_adr[6]}]
#set_property PACKAGE_PIN AK18  [get_ports {c0_ddr4_adr[7]}]
#set_property PACKAGE_PIN AK17  [get_ports {c0_ddr4_adr[8]}]
#set_property PACKAGE_PIN AK16  [get_ports {c0_ddr4_adr[9]}]
#set_property PACKAGE_PIN AH16  [get_ports {c0_ddr4_adr[10]}]
#set_property PACKAGE_PIN AJ16  [get_ports {c0_ddr4_adr[11]}]
#set_property PACKAGE_PIN AG17  [get_ports {c0_ddr4_adr[12]}]
#set_property PACKAGE_PIN AG16  [get_ports {c0_ddr4_adr[13]}]
#set_property PACKAGE_PIN AJ15  [get_ports {c0_ddr4_adr[14]}]   ;# WE_n
#set_property PACKAGE_PIN AJ14  [get_ports {c0_ddr4_adr[15]}]   ;# CAS_n
#set_property PACKAGE_PIN AG19  [get_ports {c0_ddr4_adr[16]}]   ;# RAS_n
#set_property PACKAGE_PIN AH19  [get_ports {c0_ddr4_ba[0]}]
#set_property PACKAGE_PIN AG15  [get_ports {c0_ddr4_ba[1]}]
#set_property PACKAGE_PIN AG14  [get_ports {c0_ddr4_bg[0]}]
#set_property PACKAGE_PIN AF14  [get_ports {c0_ddr4_act_n}]
#set_property PACKAGE_PIN AD19  [get_ports {c0_ddr4_cs_n[0]}]
#set_property PACKAGE_PIN AE18  [get_ports {c0_ddr4_cke[0]}]
#set_property PACKAGE_PIN AF15  [get_ports {c0_ddr4_odt[0]}]
#set_property PACKAGE_PIN AD18  [get_ports {c0_ddr4_reset_n}]
#set_property PACKAGE_PIN AL18  [get_ports {c0_ddr4_ck_t[0]}]
#set_property PACKAGE_PIN AL17  [get_ports {c0_ddr4_ck_c[0]}]
##
## Data: byte n = DQ[8n+7:8n], DQS[n], DM[n]. Bytes 0-3 bank 44, bytes 4-7
## bank 46, byte group T0..T3. DQS on N6/N7, DM on N0, DQ on N2-N5 / N8-N11.
## DDR4 IP at DDR4-1600 (1250 ps, 100 MHz input clock): calibration passes,
## traffic generator runs without data errors. Bit order inside a byte is
## not known (calibration deskews each bit).                   [verified]
#set_property PACKAGE_PIN AD21  [get_ports {c0_ddr4_dm_dbi_n[0]}]
#set_property PACKAGE_PIN AE25  [get_ports {c0_ddr4_dm_dbi_n[1]}]
#set_property PACKAGE_PIN AJ21  [get_ports {c0_ddr4_dm_dbi_n[2]}]
#set_property PACKAGE_PIN AM21  [get_ports {c0_ddr4_dm_dbi_n[3]}]
#set_property PACKAGE_PIN AH26  [get_ports {c0_ddr4_dm_dbi_n[4]}]
#set_property PACKAGE_PIN AN26  [get_ports {c0_ddr4_dm_dbi_n[5]}]
#set_property PACKAGE_PIN AJ29  [get_ports {c0_ddr4_dm_dbi_n[6]}]
#set_property PACKAGE_PIN AL32  [get_ports {c0_ddr4_dm_dbi_n[7]}]
#set_property PACKAGE_PIN AF20  [get_ports {c0_ddr4_dq[0]}]
#set_property PACKAGE_PIN AG20  [get_ports {c0_ddr4_dq[1]}]
#set_property PACKAGE_PIN AD20  [get_ports {c0_ddr4_dq[2]}]
#set_property PACKAGE_PIN AE20  [get_ports {c0_ddr4_dq[3]}]
#set_property PACKAGE_PIN AE22  [get_ports {c0_ddr4_dq[4]}]
#set_property PACKAGE_PIN AE23  [get_ports {c0_ddr4_dq[5]}]
#set_property PACKAGE_PIN AF22  [get_ports {c0_ddr4_dq[6]}]
#set_property PACKAGE_PIN AG22  [get_ports {c0_ddr4_dq[7]}]
#set_property PACKAGE_PIN AF23  [get_ports {c0_ddr4_dq[8]}]
#set_property PACKAGE_PIN AF24  [get_ports {c0_ddr4_dq[9]}]
#set_property PACKAGE_PIN AG24  [get_ports {c0_ddr4_dq[10]}]
#set_property PACKAGE_PIN AG25  [get_ports {c0_ddr4_dq[11]}]
#set_property PACKAGE_PIN AJ23  [get_ports {c0_ddr4_dq[12]}]
#set_property PACKAGE_PIN AJ24  [get_ports {c0_ddr4_dq[13]}]
#set_property PACKAGE_PIN AH22  [get_ports {c0_ddr4_dq[14]}]
#set_property PACKAGE_PIN AH23  [get_ports {c0_ddr4_dq[15]}]
#set_property PACKAGE_PIN AK22  [get_ports {c0_ddr4_dq[16]}]
#set_property PACKAGE_PIN AK23  [get_ports {c0_ddr4_dq[17]}]
#set_property PACKAGE_PIN AL20  [get_ports {c0_ddr4_dq[18]}]
#set_property PACKAGE_PIN AM20  [get_ports {c0_ddr4_dq[19]}]
#set_property PACKAGE_PIN AL22  [get_ports {c0_ddr4_dq[20]}]
#set_property PACKAGE_PIN AL23  [get_ports {c0_ddr4_dq[21]}]
#set_property PACKAGE_PIN AL24  [get_ports {c0_ddr4_dq[22]}]
#set_property PACKAGE_PIN AL25  [get_ports {c0_ddr4_dq[23]}]
#set_property PACKAGE_PIN AM22  [get_ports {c0_ddr4_dq[24]}]
#set_property PACKAGE_PIN AN22  [get_ports {c0_ddr4_dq[25]}]
#set_property PACKAGE_PIN AM24  [get_ports {c0_ddr4_dq[26]}]
#set_property PACKAGE_PIN AN24  [get_ports {c0_ddr4_dq[27]}]
#set_property PACKAGE_PIN AP24  [get_ports {c0_ddr4_dq[28]}]
#set_property PACKAGE_PIN AP25  [get_ports {c0_ddr4_dq[29]}]
#set_property PACKAGE_PIN AN23  [get_ports {c0_ddr4_dq[30]}]
#set_property PACKAGE_PIN AP23  [get_ports {c0_ddr4_dq[31]}]
#set_property PACKAGE_PIN AM26  [get_ports {c0_ddr4_dq[32]}]
#set_property PACKAGE_PIN AM27  [get_ports {c0_ddr4_dq[33]}]
#set_property PACKAGE_PIN AK26  [get_ports {c0_ddr4_dq[34]}]
#set_property PACKAGE_PIN AK27  [get_ports {c0_ddr4_dq[35]}]
#set_property PACKAGE_PIN AH27  [get_ports {c0_ddr4_dq[36]}]
#set_property PACKAGE_PIN AH28  [get_ports {c0_ddr4_dq[37]}]
#set_property PACKAGE_PIN AJ28  [get_ports {c0_ddr4_dq[38]}]
#set_property PACKAGE_PIN AK28  [get_ports {c0_ddr4_dq[39]}]
#set_property PACKAGE_PIN AP28  [get_ports {c0_ddr4_dq[40]}]
#set_property PACKAGE_PIN AP29  [get_ports {c0_ddr4_dq[41]}]
#set_property PACKAGE_PIN AN27  [get_ports {c0_ddr4_dq[42]}]
#set_property PACKAGE_PIN AN28  [get_ports {c0_ddr4_dq[43]}]
#set_property PACKAGE_PIN AL29  [get_ports {c0_ddr4_dq[44]}]
#set_property PACKAGE_PIN AM29  [get_ports {c0_ddr4_dq[45]}]
#set_property PACKAGE_PIN AL30  [get_ports {c0_ddr4_dq[46]}]
#set_property PACKAGE_PIN AM30  [get_ports {c0_ddr4_dq[47]}]
#set_property PACKAGE_PIN AK31  [get_ports {c0_ddr4_dq[48]}]
#set_property PACKAGE_PIN AK32  [get_ports {c0_ddr4_dq[49]}]
#set_property PACKAGE_PIN AJ30  [get_ports {c0_ddr4_dq[50]}]
#set_property PACKAGE_PIN AJ31  [get_ports {c0_ddr4_dq[51]}]
#set_property PACKAGE_PIN AH31  [get_ports {c0_ddr4_dq[52]}]
#set_property PACKAGE_PIN AH32  [get_ports {c0_ddr4_dq[53]}]
#set_property PACKAGE_PIN AH34  [get_ports {c0_ddr4_dq[54]}]
#set_property PACKAGE_PIN AJ34  [get_ports {c0_ddr4_dq[55]}]
#set_property PACKAGE_PIN AN33  [get_ports {c0_ddr4_dq[56]}]
#set_property PACKAGE_PIN AP33  [get_ports {c0_ddr4_dq[57]}]
#set_property PACKAGE_PIN AN31  [get_ports {c0_ddr4_dq[58]}]
#set_property PACKAGE_PIN AP31  [get_ports {c0_ddr4_dq[59]}]
#set_property PACKAGE_PIN AM32  [get_ports {c0_ddr4_dq[60]}]
#set_property PACKAGE_PIN AN32  [get_ports {c0_ddr4_dq[61]}]
#set_property PACKAGE_PIN AL34  [get_ports {c0_ddr4_dq[62]}]
#set_property PACKAGE_PIN AM34  [get_ports {c0_ddr4_dq[63]}]
#set_property PACKAGE_PIN AH21  [get_ports {c0_ddr4_dqs_c[0]}]
#set_property PACKAGE_PIN AJ25  [get_ports {c0_ddr4_dqs_c[1]}]
#set_property PACKAGE_PIN AK20  [get_ports {c0_ddr4_dqs_c[2]}]
#set_property PACKAGE_PIN AP21  [get_ports {c0_ddr4_dqs_c[3]}]
#set_property PACKAGE_PIN AL28  [get_ports {c0_ddr4_dqs_c[4]}]
#set_property PACKAGE_PIN AP30  [get_ports {c0_ddr4_dqs_c[5]}]
#set_property PACKAGE_PIN AJ33  [get_ports {c0_ddr4_dqs_c[6]}]
#set_property PACKAGE_PIN AP34  [get_ports {c0_ddr4_dqs_c[7]}]
#set_property PACKAGE_PIN AG21  [get_ports {c0_ddr4_dqs_t[0]}]
#set_property PACKAGE_PIN AH24  [get_ports {c0_ddr4_dqs_t[1]}]
#set_property PACKAGE_PIN AJ20  [get_ports {c0_ddr4_dqs_t[2]}]
#set_property PACKAGE_PIN AP20  [get_ports {c0_ddr4_dqs_t[3]}]
#set_property PACKAGE_PIN AL27  [get_ports {c0_ddr4_dqs_t[4]}]
#set_property PACKAGE_PIN AN29  [get_ports {c0_ddr4_dqs_t[5]}]
#set_property PACKAGE_PIN AH33  [get_ports {c0_ddr4_dqs_t[6]}]
#set_property PACKAGE_PIN AN34  [get_ports {c0_ddr4_dqs_t[7]}]
