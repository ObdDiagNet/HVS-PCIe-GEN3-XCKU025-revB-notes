# PCIe constraints for the HVS (HyVISION SYSTEM) PCIe Gen3 REV.B,
# part xcku025-ffva1156
#
# Verified with the Xilinx pcie3_ultrascale example design (x4, 8.0 GT/s):
# the card enumerates and trains at Gen3 x4.
#
# Add it to a design whose top level has these ports (names as in the
# Xilinx UltraScale PCIe example design):
#
#   input  wire       sys_rst_n,             // PERST#
#   input  wire       sys_clk_p, sys_clk_n,  // 100 MHz PCIe reference clock
#   input  wire [3:0] pci_exp_rxp, pci_exp_rxn,
#   output wire [3:0] pci_exp_txp, pci_exp_txn
#
# Lane pins need no constraints: with the IP set to X4 it places lanes 0-3
# on quad 225 by itself (shown here for reference). RX/TX are from the
# card's side.
#
#   Lane | RX P/N  | TX P/N  | GT site
#   -----+---------+---------+---------------------------------
#     0  | AB2/AB1 | AC4/AC3 | GTHE3_CHANNEL_X0Y7 (quad 225 ch 3)
#     1  | AD2/AD1 | AE4/AE3 | GTHE3_CHANNEL_X0Y6 (quad 225 ch 2)
#     2  | AF2/AF1 | AG4/AG3 | GTHE3_CHANNEL_X0Y5 (quad 225 ch 1)
#     3  | AH2/AH1 | AH6/AH5 | GTHE3_CHANNEL_X0Y4 (quad 225 ch 0)
#
# The hard block is PCIE_3_1_X0Y0 (the only one).

# PERST# from the slot: IO_T3U_N12_PERSTN0_65 (bank 65)
set_property -dict {PACKAGE_PIN K22 IOSTANDARD LVCMOS18 PULLUP true} [get_ports sys_rst_n]
set_false_path -from [get_ports sys_rst_n]

# 100 MHz slot reference clock: MGTREFCLK0_225 (spread spectrum).
# Instantiate an IBUFDS_GTE3 on sys_clk_p/n: O -> IP sys_clk_gt,
# ODIV2 -> BUFG_GT -> IP sys_clk.
set_property PACKAGE_PIN AB6 [get_ports sys_clk_p]
set_property PACKAGE_PIN AB5 [get_ports sys_clk_n]
create_clock -period 10.000 -name sys_clk [get_ports sys_clk_p]
