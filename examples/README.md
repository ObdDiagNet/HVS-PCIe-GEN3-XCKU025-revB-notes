# Bring-up example

One bitstream that checks the clocks and LEDs of the HVS PCIe Gen3 REV.B.

```sh
vivado -mode batch -source build.tcl     # -> build/bringup.bit
vivado -mode batch -source program.tcl   # load it over JTAG (SRAM only)
```

| LED | Shows |
|---|---|
| LED3–LED10 | Running light from the 100 MHz oscillator (AH18/AH17) |
| Cage 1 green | 1 Hz blink from the 100 MHz oscillator |
| Cage 1 red | 1 Hz blink from the 156.25 MHz transceiver clock (V6/V5) |
| Cage 2 green | 1 Hz blink from the second 100 MHz oscillator (AD6/AD5); in a PC only |
| Cage 2 red | 1 Hz blink from the PCIe slot clock (AB6/AB5); in a PC only |

A cage LED that stays dark or steady means its clock isn't running. On the
bench, cage 2 green and red are expected to stay dark or flicker.

`program.tcl` uses `connect_hw_server`; if the hardware manager GUI is
already connected to the cable, close it first or program from the GUI.
