// Language: SystemVerilog 2012

`resetall
`timescale 1ns / 1ps
`default_nettype none

/*
 * Square-wave blinker
 *
 * Toggles `out` every HALF_PERIOD clock cycles, i.e. out has a period of
 * 2 * HALF_PERIOD cycles.  No reset: the counter starts from its
 * initial value at configuration.
 */
module blinker #(
    parameter int HALF_PERIOD = 50_000_000    // cycles per half period
) (
    input  wire logic clk,
    output logic      out
);

    logic [$clog2(HALF_PERIOD)-1:0] count = '0;

    initial out = 1'b0;

    always_ff @(posedge clk) begin : toggle
        if (count == HALF_PERIOD - 1) begin
            count <= '0;
            out   <= ~out;
        end else begin
            count <= count + 1'b1;
        end
    end : toggle

endmodule : blinker

`resetall
