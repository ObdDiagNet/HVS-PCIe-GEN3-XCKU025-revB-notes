# QSFP control-pin tester (qsfp_ctl)

The bitstream and Tcl tests used to find the QSFP28 cage's ResetL and to rule
out AK12 as ModSelL (results in [docs/pinout.md](../../docs/pinout.md#control-pins-measured)).
Put a QSFP+ or QSFP28 module in the cage first.

```sh
vivado -mode batch -source scripts/build.tcl    # -> out/qsfp_ctl.bit + .ltx
```

Then in the Vivado Tcl console (hardware manager free):

```tcl
source scripts/qc.tcl
qc_program        ;# load the bitstream, print every QSFP pin level
qc_info           ;# identifier, vendor, part number, serial, power class
qc_intl_test      ;# read the latched flags: does IntL (AF8) release?
qc_reset_test     ;# pulse AH12 / AE8 / AH13 low: which one resets the module?
qc_modsel_test    ;# drive AK12 high: does the module stop answering?
qc_lpmode_test    ;# toggle AH13 / AK12, watch TX bias (needs power class >= 2)
qc_mon            ;# temperature, Vcc, TX bias and power per lane
qc_dump 0 32      ;# hex dump of module registers
```

| Pin | Use in this design |
|---|---|
| AE10 / AD10 | I2C SCL / SDA, open-drain, 50 kHz |
| AF8 / AF9 | IntL / ModPrsL, inputs only |
| AE8, AH12, AH13 | Pulled low or released, never driven high |
| AK12 | Pulled low, released, or driven high (DRIVE 4); released at start |

The I2C master only reads registers; it never writes module settings.
The VIO probes are `qc_levels`, `qc_status`, `rd_data` (inputs) and
`rd_start_vio`, `dev_addr`, `reg_offset`, `cand_low`, `ak12_high` (outputs).
Built with Vivado 2026.1 for xcku025-ffva1156-1-c.
