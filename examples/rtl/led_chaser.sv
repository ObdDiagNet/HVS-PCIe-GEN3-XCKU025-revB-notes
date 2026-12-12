// Language: SystemVerilog 2012

`resetall
`timescale 1ns / 1ps
`default_nettype none

/*
 * Running light ("chaser") for N LEDs
 *
 * Exactly one bit of `leds` is 1; it moves one position up every STEP
 * clock cycles and wraps around.  No reset: it starts at bit 0 at
 * configuration.
 */
module led_chaser #(
    parameter int N    = 8,
    parameter int STEP = 12_500_000   // cycles per step
) (
    input  wire logic         clk,
    output logic      [N-1:0] leds
);

    logic [$clog2(STEP)-1:0] count = '0;

    initial leds = N'(1);

    always_ff @(posedge clk) begin : step
        if (count == STEP - 1) begin
            count <= '0;
            leds  <= {leds[N-2:0], leds[N-1]};   // rotate the single 1 left
        end else begin
            count <= count + 1'b1;
        end
    end : step

endmodule : led_chaser

`resetall
