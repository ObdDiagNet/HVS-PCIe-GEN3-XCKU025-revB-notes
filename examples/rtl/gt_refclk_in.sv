// Language: SystemVerilog 2012

`resetall
`timescale 1ns / 1ps
`default_nettype none

/*
 * Transceiver reference clock into the fabric
 *
 * Brings one MGTREFCLK input pair into general logic:
 * IBUFDS_GTE3 -> ODIV2 (undivided) -> BUFG_GT.  No transceiver channel is
 * needed.  If nothing drives the pins, `clk` stays still.
 */
module gt_refclk_in (
    input  wire logic refclk_p,
    input  wire logic refclk_n,
    output logic      clk
);

    logic odiv2;

    IBUFDS_GTE3 #(
        .REFCLK_EN_TX_PATH  (1'b0),
        .REFCLK_HROW_CK_SEL (2'b00),   // ODIV2 = O, no divide
        .REFCLK_ICNTL_RX    (2'b00)
    ) u_ibuf (
        .I     (refclk_p),
        .IB    (refclk_n),
        .CEB   (1'b0),
        .O     (),
        .ODIV2 (odiv2)
    );

    BUFG_GT u_bufg (
        .I       (odiv2),
        .CE      (1'b1),
        .CEMASK  (1'b0),
        .CLR     (1'b0),
        .CLRMASK (1'b0),
        .DIV     (3'b000),
        .O       (clk)
    );

endmodule : gt_refclk_in

`resetall
