// Language: SystemVerilog 2012

`resetall
`timescale 1ns / 1ps
`default_nettype none

/*
 * Bring-up design for the HVS PCIe Gen3 REV.B (XCKU025-FFVA1156)
 *
 * One bitstream that shows the board's clocks and LEDs are working:
 *
 *   LED3..LED10      a running light from the 100 MHz oscillator
 *                    (AH18/AH17), one step every 125 ms.
 *   cage 1 green     blinks at 1 Hz from the 100 MHz oscillator.
 *   cage 1 red       blinks at 1 Hz from the 156.25 MHz transceiver
 *                    reference clock (V6/V5).  Dark or steady: that clock
 *                    isn't running.
 *   cage 2 green     blinks at 1 Hz from the second 100 MHz oscillator
 *                    (AD6/AD5).  It only runs with the card in a PC.
 *   cage 2 red       blinks at 1 Hz from the PCIe slot clock (AB6/AB5),
 *                    only present in a PC.
 *
 * All LEDs are active high.  Each blinker runs in its own clock domain and
 * drives its LED directly, so there are no clock-domain crossings.
 */
module bringup_top (
    input  wire logic       clk_100mhz_p,      // AH18, LVDS
    input  wire logic       clk_100mhz_n,      // AH17
    input  wire logic       gt_refclk_156_p,   // V6,  MGTREFCLK0_226
    input  wire logic       gt_refclk_156_n,   // V5
    input  wire logic       gt_refclk_100_p,   // AD6, MGTREFCLK1_224
    input  wire logic       gt_refclk_100_n,   // AD5
    input  wire logic       pcie_refclk_p,     // AB6, MGTREFCLK0_225
    input  wire logic       pcie_refclk_n,     // AB5

    output logic      [7:0] led,               // LED3..LED10
    output logic      [3:0] cage_led           // cage 1 green/red, cage 2 green/red
);

    // -----------------------------------------------------------------
    // Clocks
    // -----------------------------------------------------------------
    logic clk100_ibuf, clk100;
    logic clk156, clk100b, clk_pcie;

    IBUFDS u_clk100_ibuf (
        .I  (clk_100mhz_p),
        .IB (clk_100mhz_n),
        .O  (clk100_ibuf)
    );

    BUFG u_clk100_bufg (
        .I (clk100_ibuf),
        .O (clk100)
    );

    gt_refclk_in u_ref156  (.refclk_p(gt_refclk_156_p), .refclk_n(gt_refclk_156_n), .clk(clk156));
    gt_refclk_in u_ref100b (.refclk_p(gt_refclk_100_p), .refclk_n(gt_refclk_100_n), .clk(clk100b));
    gt_refclk_in u_refpcie (.refclk_p(pcie_refclk_p),   .refclk_n(pcie_refclk_n),   .clk(clk_pcie));

    // -----------------------------------------------------------------
    // LEDs
    // -----------------------------------------------------------------
    led_chaser #(.N(8), .STEP(12_500_000)) u_chaser (
        .clk  (clk100),
        .leds (led)
    );

    blinker #(.HALF_PERIOD(50_000_000)) u_blink100  (.clk(clk100),   .out(cage_led[0]));
    blinker #(.HALF_PERIOD(78_125_000)) u_blink156  (.clk(clk156),   .out(cage_led[1]));
    blinker #(.HALF_PERIOD(50_000_000)) u_blink100b (.clk(clk100b),  .out(cage_led[2]));
    blinker #(.HALF_PERIOD(50_000_000)) u_blinkpcie (.clk(clk_pcie), .out(cage_led[3]));

endmodule : bringup_top

`resetall
