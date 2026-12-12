# JTAG Connection

## JTAG connector on the board

The board has two 6-pin JTAG connectors, **J11** and **J13**, with the same
pinout. J11 is not populated. J13 pin order, counting from the DIP switch side:

Molex 1.25 mm 51021-0600

| Position (from DIP switch side) | Signal |
|---|---|
| 1 | TMS |
| 2 | TDI |
| 3 | TDO |
| 4 | TCK |
| 5 | GND |
| 6 | VREF |

- VREF is a voltage the programmer uses as the reference for signal levels. Do not drive voltage into it from outside.
- **Do not connect a 3.3 V programmer directly.** You need level shifting.

## Programmers

| Programmer | 1.8V | Notes |
|---|---|---|
| AMD/Xilinx Platform Cable USB II, or Vivado-compatible clones | yes | Works with the Vivado hardware manager. Used for the tested designs |
| [Digilent JTAG-HS2 / HS3](https://digilent.com/shop/jtag-hs3-programming-cable/) | yes (1.8–5V) | Works with both Vivado and openFPGALoader |
| FT232H / FT2232H module | **no** (3.3V) | Needs a level shifter that supports 1.8V. With openFPGALoader |

**Note:** do not use openFPGALoader from Ubuntu repository, it is outdated, download and build it from https://github.com/trabucayre/openFPGALoader/

<img src="images/programmer.png" alt="Xilinx-compatible USB JTAG programmer clone" width="300" height="250">

**Note:** You can use a simple programmer based on ft232h and level shifter, see https://github.com/applesorce/HVS-PCIe-DP01-notes/blob/main/docs/jtag.md
<br>

## Software

Use openFPGALoader or Vivado hardware manager.

Check detection:

```sh
openFPGALoader -c ft232 --detect
```

If everything is connected correctly, it reports idcode `0x3647093`, manufacturer xilinx, family kintex7, model xc7k70t, irlength 6.

Program SRAM:

```sh
openFPGALoader -c ft232 -m design.bit
```

Program flash (the spiOverJtag bridge is selected automatically; 8 MB, N25Q64):
```sh
openFPGALoader -c ft232 --fpga-part xc7k70tfbg676 -f --verify design.bit
