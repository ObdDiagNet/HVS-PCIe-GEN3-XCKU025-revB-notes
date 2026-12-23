// -----------------------------------------------------------------------------
// tick_gen
//   One-cycle pulse every DIV clock cycles.
//   clk  : any clock
//   tick : high for one clk cycle every DIV cycles
// -----------------------------------------------------------------------------
module tick_gen #(
    parameter int unsigned DIV = 500
) (
    input  logic clk,
    output logic tick
);
    logic [$clog2(DIV)-1:0] cnt = '0;

    always_ff @(posedge clk) begin : divide
        if (cnt == DIV - 1) begin
            cnt  <= '0;
            tick <= 1'b1;
        end else begin
            cnt  <= cnt + 1'b1;
            tick <= 1'b0;
        end
    end : divide
endmodule : tick_gen
