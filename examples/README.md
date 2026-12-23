# Bring-up example

(Also here: [qsfp_ctl/](qsfp_ctl/), the QSFP control-pin tester.)

One bitstream that checks the clocks and LEDs of the HVS PCIe Gen3 REV.B.

```sh
vivado -mode batch -source build.tcl     # -> build/bringup.bit
vivado -mode batch -source program.tcl   # load it over JTAG (SRAM only)
```

| LED | Shows |
|---|---|
| LED3–LED10 | Running light from the 100 MHz oscillator (AH18/AH17) |
| LED11 green | 1 Hz blink from the 100 MHz oscillator |
| LED11 red | 1 Hz blink from the 156.25 MHz transceiver clock (V6/V5) |
| LED12 green | 1 Hz blink from the second 100 MHz oscillator (AD6/AD5); in a PC only |
| LED12 red | 1 Hz blink from the PCIe slot clock (AB6/AB5); in a PC only |

A cage LED that stays dark or steady means its clock isn't running. On the
bench, LED12 green and red are expected to stay dark or flicker.

`program.tcl` uses `connect_hw_server`; if the hardware manager GUI is
already connected to the cable, close it first or program from the GUI.
