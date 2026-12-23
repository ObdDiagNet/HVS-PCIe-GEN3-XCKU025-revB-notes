// -----------------------------------------------------------------------------
// od_pin
//   One open-drain pin: it is either pulled low by the FPGA or released (high
//   impedance). It is never driven high, so it cannot fight anything on the
//   board. The level is read back through a 2-FF synchronizer.
//   pad       : the package pin (inout)
//   drive_low : 1 = pull the pin low, 0 = release it
//   level     : the pin's level, synchronized to clk
// -----------------------------------------------------------------------------
module od_pin (
    input  logic clk,
    inout  wire  pad,
    input  logic drive_low,
    output logic level
);
    (* ASYNC_REG = "TRUE" *) logic [1:0] sync = 2'b11;

    // Vivado maps this to an IOBUF with I tied to 0.
    assign pad = drive_low ? 1'b0 : 1'bz;

    always_ff @(posedge clk) begin : sample
        sync <= {sync[0], pad};
    end : sample

    assign level = sync[1];
endmodule : od_pin
