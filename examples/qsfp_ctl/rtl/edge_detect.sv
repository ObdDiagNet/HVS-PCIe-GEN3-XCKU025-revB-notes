// -----------------------------------------------------------------------------
// edge_detect
//   One-cycle pulse on the rising edge of a level that is already in the clk
//   domain (here a VIO output).
//   d    : level
//   rise : high for one clk cycle after d goes 0 -> 1
// -----------------------------------------------------------------------------
module edge_detect (
    input  logic clk,
    input  logic d,
    output logic rise
);
    logic d_q = 1'b0;

    always_ff @(posedge clk) begin : delay
        d_q <= d;
    end : delay

    assign rise = d & ~d_q;
endmodule : edge_detect
