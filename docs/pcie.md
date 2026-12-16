# PCIe

## Pins

The card edge is x4. All four lanes are on **GTH quad 225**, used by the
built-in PCIe Gen3 block. RX/TX are from the card's point of view.

| Lane | RX P/N | TX P/N | GT site |
|---|---|---|---|
| 0 | AB2/AB1 | AC4/AC3 | GTHE3_CHANNEL_X0Y7 (quad 225 ch 3) |
| 1 | AD2/AD1 | AE4/AE3 | GTHE3_CHANNEL_X0Y6 (quad 225 ch 2) |
| 2 | AF2/AF1 | AG4/AG3 | GTHE3_CHANNEL_X0Y5 (quad 225 ch 1) |
| 3 | AH2/AH1 | AH6/AH5 | GTHE3_CHANNEL_X0Y4 (quad 225 ch 0) |

| Signal | Pin |
|---|---|
| REFCLK P / N | AB6 / AB5 = `MGTREFCLK0P/N_225`, 100 MHz from the slot |
| PERST# | K22 = `IO_T3U_N12_PERSTN0_65`, LVCMOS18, pull-up |
| Hard block | `PCIE_3_1_X0Y0` (the only one) |

This is the lane order the Xilinx UltraScale PCIe IP picks by itself for x4
on this part, so the lane pins don't need constraints.

## Verified

| Design | Result |
|---|---|
| Factory design (flash) | `10ee:1215`, Gen3 x4 |
| Own build: Xilinx `pcie3_ultrascale` example, programmed over JTAG | `10ee:9034`, `LnkSta: Speed 8GT/s, Width x4` |
| Own build: XDMA (Gen3 x4, 256-bit at 125 MHz) with a 10GBASE-R design, loaded from flash (SPI x4, 50 MHz) | `10ee:9034`, Gen3 x4, enumerates on a cold boot |

A design in flash must load fast enough for the BIOS, which scans PCIe
shortly after power-up (PCIe allows about 100 ms). A 6 MB compressed
bitstream loaded x1 at the default configuration rate takes seconds, and
the card was missing after a cold boot. Loaded x4 at 50 MHz it takes about
0.25 s and the card enumerates. See
[jtag.md](jtag.md#bitstream-settings-for-booting-from-flash).
A warm reboot doesn't reload the FPGA, so a new flash image runs only after
a full power cycle.

IP settings used for the own build (Vivado 2026.1):

| Parameter | Value |
|---|---|
| IP | `pcie3_ultrascale` (UltraScale FPGAs Gen3 Integrated Block for PCI Express) |
| Lane width | X4 |
| Link speed | 8.0 GT/s |
| AXI-Stream width | 128-bit |
| Device ID | `9034` |
| Reference clock | 100 MHz |
| Dedicated PERST# routing | off (PERST# constrained to K22 in the XDC) |

## XDC

[../constraints/pcie.xdc](../constraints/pcie.xdc) has the constraints for a
top level with the port names of the Xilinx PCIe example design
(`sys_rst_n`, `sys_clk_p/n`). Feed `sys_clk_p/n` into an `IBUFDS_GTE3`: its
`O` goes to the IP's `sys_clk_gt` and its `ODIV2` (through a `BUFG_GT`) to
`sys_clk`.

## Host notes (Linux)

- A design loaded over JTAG after the PC has booted isn't seen until the bus
  is rescanned. Re-training the link through the root port works without a
  reboot (example: root port `00:01.0`, card `01:00.0`):

  ```sh
  echo 1 | sudo tee /sys/bus/pci/devices/0000:01:00.0/remove
  sudo setpci -s 00:01.0 CAP_EXP+10.w=0020:0020   # LnkCtl: retrain link
  echo 1 | sudo tee /sys/bus/pci/rescan
  lspci -d 10ee: -vv | grep -E "^0|LnkSta:"
  ```