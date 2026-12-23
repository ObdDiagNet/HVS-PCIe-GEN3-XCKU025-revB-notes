# qsfp_ctl: QSFP control-pin tester on the KU025 board
# 100 MHz board clock, LVDS, bank 45
set_property -dict {PACKAGE_PIN AH18 IOSTANDARD LVDS DIFF_TERM_ADV TERM_100} [get_ports clk_100_p]
set_property -dict {PACKAGE_PIN AH17 IOSTANDARD LVDS DIFF_TERM_ADV TERM_100} [get_ports clk_100_n]
create_clock -period 10.000 -name clk_100 [get_ports clk_100_p]

# QSFP pins already found, bank 64 (3.3 V). All have board pull-ups.
# SCL/SDA are open-drain in the RTL; IntL and ModPrsL are inputs only.
set_property -dict {PACKAGE_PIN AE10 IOSTANDARD LVCMOS33 DRIVE 8 SLEW SLOW PULLTYPE PULLUP} [get_ports scl]
set_property -dict {PACKAGE_PIN AD10 IOSTANDARD LVCMOS33 DRIVE 8 SLEW SLOW PULLTYPE PULLUP} [get_ports sda]
set_property -dict {PACKAGE_PIN AF8  IOSTANDARD LVCMOS33} [get_ports intl]
set_property -dict {PACKAGE_PIN AF9  IOSTANDARD LVCMOS33} [get_ports modprsl]

# Candidates. cand[0..2] open-drain (board pull-ups).
# cand[3] = AK12 has a board pull-down and is the only pin that can be driven
# high; DRIVE 4 keeps the current small in case something else drives it.
set_property -dict {PACKAGE_PIN AE8  IOSTANDARD LVCMOS33 DRIVE 8 SLEW SLOW PULLTYPE PULLUP} [get_ports {cand[0]}]
set_property -dict {PACKAGE_PIN AH12 IOSTANDARD LVCMOS33 DRIVE 8 SLEW SLOW PULLTYPE PULLUP} [get_ports {cand[1]}]
set_property -dict {PACKAGE_PIN AH13 IOSTANDARD LVCMOS33 DRIVE 8 SLEW SLOW PULLTYPE PULLUP} [get_ports {cand[2]}]
set_property -dict {PACKAGE_PIN AK12 IOSTANDARD LVCMOS33 DRIVE 4 SLEW SLOW} [get_ports {cand[3]}]

set_false_path -to   [get_ports {scl sda cand*}]
set_false_path -from [get_ports {scl sda intl modprsl cand*}]

# LEDs, bank 64, lit when high
set_property -dict {PACKAGE_PIN AK11 IOSTANDARD LVCMOS33} [get_ports {led[0]}] ;# LED3
set_property -dict {PACKAGE_PIN AG11 IOSTANDARD LVCMOS33} [get_ports {led[1]}] ;# LED4
set_property -dict {PACKAGE_PIN AE11 IOSTANDARD LVCMOS33} [get_ports {led[2]}] ;# LED5
set_property -dict {PACKAGE_PIN AJ11 IOSTANDARD LVCMOS33} [get_ports {led[3]}] ;# LED6
set_property -dict {PACKAGE_PIN AF10 IOSTANDARD LVCMOS33} [get_ports {led[4]}] ;# LED7
set_property -dict {PACKAGE_PIN AJ10 IOSTANDARD LVCMOS33} [get_ports {led[5]}] ;# LED8
set_property -dict {PACKAGE_PIN AL8  IOSTANDARD LVCMOS33} [get_ports {led[6]}] ;# LED9
set_property -dict {PACKAGE_PIN AK8  IOSTANDARD LVCMOS33} [get_ports {led[7]}] ;# LED10
set_false_path -to [get_ports led*]

set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
