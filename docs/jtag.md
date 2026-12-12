# JTAG connection

## JTAG connector on the board

*To be documented: connector position, pin order and VREF voltage.*

## Programmers

| Programmer | Notes |
|---|---|
| FT232H module set up as a Digilent cable (EEPROM reports "Digilent USB Device") | Works with the Vivado hardware manager (Digilent driver) and with OpenOCD. Used for everything in these notes |
| AMD/Xilinx Platform Cable USB II, or Vivado-compatible clones | Should work with the Vivado hardware manager; not tested |
| Digilent JTAG-HS2 / HS3 | Should work with Vivado; not tested |

**Note:** if your FT232H cable is already seen by Vivado as a Digilent
cable, don't run `program_ftdi -write` on it. It rewrites the EEPROM and
the Digilent identity is lost.

## Vivado

Expected device: `xcku025_0`, IDCODE `0x13824093`, IR length 6.

```tcl
open_hw_manager
connect_hw_server
open_hw_target
set dev [lindex [get_hw_devices xcku025*] 0]
current_hw_device $dev
set_property PROGRAM.FILE design.bit $dev
program_hw_devices $dev
```

If the hardware manager is already connected, `connect_hw_server` fails with
`Labtoolstcl 44-586`. Skip it and `open_hw_target` in that case.

## OpenOCD

OpenOCD 0.12's `interface/ftdi/digilent-hs2.cfg` matches the USB description
"Digilent Adept USB Device" and doesn't find an FT232H that reports
"Digilent USB Device". This configuration works:

```tcl
# ft232h-hs2.cfg
adapter driver ftdi
ftdi vid_pid 0x0403 0x6014
ftdi channel 0
ftdi layout_init 0x00e8 0x60eb
reset_config none
transport select jtag
adapter speed 1000
jtag newtap ku025 tap -irlen 6 -expected-id 0x13824093
```

```sh
openocd -f ft232h-hs2.cfg -c "init; scan_chain; shutdown"
```

## Boundary scan

- The boundary-scan register is 1743 bits long; the cell map comes from
  Vivado's BSDL file `xcku025_ffva1156.bsd`. SAMPLE is IR `000001`.
- **SAMPLE disturbs the running factory design:** afterwards its PCIe BARs
  read `0xFFFFFFFF` until the next cold boot. A plain `init` / `scan_chain`
  doesn't.
- A boundary-scan viewer (TopJTAG Probe) was used to watch the DDR4 pins
  while the factory design runs; see [ddr4.md](ddr4.md).
