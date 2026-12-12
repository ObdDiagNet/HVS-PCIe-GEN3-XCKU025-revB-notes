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
## for the optical cages. GT pins take no IOSTANDARD.               [measured]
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
## Optical-cage LEDs, bank 64, active high                          [verified]
## ---------------------------------------------------------------------------
#set_property -dict {PACKAGE_PIN AJ8 IOSTANDARD LVCMOS33} [get_ports {cage_led[0]}] ;# cage 1 green
#set_property -dict {PACKAGE_PIN AH8 IOSTANDARD LVCMOS33} [get_ports {cage_led[1]}] ;# cage 1 red
#set_property -dict {PACKAGE_PIN AG9 IOSTANDARD LVCMOS33} [get_ports {cage_led[2]}] ;# cage 2 green
#set_property -dict {PACKAGE_PIN AH9 IOSTANDARD LVCMOS33} [get_ports {cage_led[3]}] ;# cage 2 red
#set_false_path -to [get_ports {cage_led[*]}]

## ---------------------------------------------------------------------------
## Optical cages, GTH quad 226                                      [probable]
## ---------------------------------------------------------------------------
## The 156.25 MHz clock is on quad 226, so the cage lanes very probably are
## too. Which channel goes to which cage isn't known yet.
##   channel        RX P/N    TX P/N
##   MGTH*0_226     Y2/Y1     AA4/AA3
##   MGTH*1_226     V2/V1     W4/W3
##   MGTH*2_226     T2/T1     U4/U3
##   MGTH*3_226     P2/P1     R4/R3
## Bank 64 pins with a pull resistor on the board, probably cage control
## (TX_DISABLE, LOS, MOD_ABS, RS0/RS1, I2C), functions unknown:
##   pulled low:  AD11 AH11 AK12
##   pulled high: AD10 AE10 AE13 AE8 AF8 AF9 AG10 AH12 AH13
## AG12 toggles by itself (a live signal).

## ---------------------------------------------------------------------------
## DDR4, 4 x K4A4G165WE (64-bit)                                 [in progress]
## ---------------------------------------------------------------------------
## Bank 45 = address/command, banks 44 / 46 = data. The full pinout is not
## confirmed yet: see docs/ddr4.md.
