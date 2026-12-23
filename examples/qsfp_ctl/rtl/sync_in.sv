// -----------------------------------------------------------------------------
// sync_in
//   2-FF synchronizer for one asynchronous input pin.
//   d : the pin
//   q : d, synchronized to clk (2 cycles late)
// -----------------------------------------------------------------------------
module sync_in (
    input  logic clk,
    input  logic d,
    output logic q
);
    (* ASYNC_REG = "TRUE" *) logic [1:0] sync = 2'b11;

    always_ff @(posedge clk) begin : sample
        sync <= {sync[0], d};
    end : sample

    assign q = sync[1];
endmodule : sync_in
