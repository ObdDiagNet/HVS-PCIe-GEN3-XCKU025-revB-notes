// -----------------------------------------------------------------------------
// tri_pin
//   One pin that can be pulled low, driven high, or released (high
//   impedance). Low wins if both are requested. Used only where driving high
//   is known to be safe (a module input such as ModSelL or LPMode).
//   pad        : the package pin (inout)
//   drive_low  : 1 = drive 0
//   drive_high : 1 = drive 1 (ignored while drive_low is set)
//   level      : the pin's level, synchronized to clk
// -----------------------------------------------------------------------------
module tri_pin (
    input  logic clk,
    inout  wire  pad,
    input  logic drive_low,
    input  logic drive_high,
    output logic level
);
    (* ASYNC_REG = "TRUE" *) logic [1:0] sync = 2'b00;

    assign pad = drive_low  ? 1'b0 :
                 drive_high ? 1'b1 : 1'bz;

    always_ff @(posedge clk) begin : sample
        sync <= {sync[0], pad};
    end : sample

    assign level = sync[1];
endmodule : tri_pin
