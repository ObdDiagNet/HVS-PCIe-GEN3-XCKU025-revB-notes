# Constraints for examples/ (bring-up design)
# HVS PCIe Gen3 REV.B, xcku025-ffva1156

set_property BITSTREAM.GENERAL.COMPRESS true [current_design]

# 100 MHz LVDS oscillator, bank 45 (HP; VCCO 1.2 V because of the DDR4)
set_property -dict {PACKAGE_PIN AH18 IOSTANDARD LVDS} [get_ports clk_100mhz_p]
set_property -dict {PACKAGE_PIN AH17 IOSTANDARD LVDS} [get_ports clk_100mhz_n]
create_clock -period 10.000 -name clk_100mhz [get_ports clk_100mhz_p]

# Transceiver reference clocks (GT pins take no IOSTANDARD)
set_property PACKAGE_PIN V6  [get_ports gt_refclk_156_p]
set_property PACKAGE_PIN V5  [get_ports gt_refclk_156_n]
create_clock -period 6.400 -name gt_refclk_156 [get_ports gt_refclk_156_p]
set_property PACKAGE_PIN AD6 [get_ports gt_refclk_100_p]
set_property PACKAGE_PIN AD5 [get_ports gt_refclk_100_n]
create_clock -period 10.000 -name gt_refclk_100 [get_ports gt_refclk_100_p]
set_property PACKAGE_PIN AB6 [get_ports pcie_refclk_p]
set_property PACKAGE_PIN AB5 [get_ports pcie_refclk_n]
create_clock -period 10.000 -name pcie_refclk [get_ports pcie_refclk_p]

# The four clocks are unrelated; no logic crosses between them.
set_clock_groups -asynchronous -group clk_100mhz -group gt_refclk_156 \
                 -group gt_refclk_100 -group pcie_refclk

# LEDs LED3..LED10, bank 64, active high
set_property -dict {PACKAGE_PIN AK11 IOSTANDARD LVCMOS33} [get_ports {led[0]}]
set_property -dict {PACKAGE_PIN AG11 IOSTANDARD LVCMOS33} [get_ports {led[1]}]
set_property -dict {PACKAGE_PIN AE11 IOSTANDARD LVCMOS33} [get_ports {led[2]}]
set_property -dict {PACKAGE_PIN AJ11 IOSTANDARD LVCMOS33} [get_ports {led[3]}]
set_property -dict {PACKAGE_PIN AF10 IOSTANDARD LVCMOS33} [get_ports {led[4]}]
set_property -dict {PACKAGE_PIN AJ10 IOSTANDARD LVCMOS33} [get_ports {led[5]}]
set_property -dict {PACKAGE_PIN AL8  IOSTANDARD LVCMOS33} [get_ports {led[6]}]
set_property -dict {PACKAGE_PIN AK8  IOSTANDARD LVCMOS33} [get_ports {led[7]}]

# Optical-cage LEDs, bank 64, active high
set_property -dict {PACKAGE_PIN AJ8 IOSTANDARD LVCMOS33} [get_ports {cage_led[0]}]
set_property -dict {PACKAGE_PIN AH8 IOSTANDARD LVCMOS33} [get_ports {cage_led[1]}]
set_property -dict {PACKAGE_PIN AG9 IOSTANDARD LVCMOS33} [get_ports {cage_led[2]}]
set_property -dict {PACKAGE_PIN AH9 IOSTANDARD LVCMOS33} [get_ports {cage_led[3]}]

# Slow outputs: no timing requirement
set_false_path -to [get_ports {led[*] cage_led[*]}]
