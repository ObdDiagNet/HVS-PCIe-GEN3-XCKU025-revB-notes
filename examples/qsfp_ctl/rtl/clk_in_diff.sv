// -----------------------------------------------------------------------------
// clk_in_diff
//   Brings the board's 100 MHz differential oscillator into the fabric.
//   clk_p / clk_n : AH18 (IO_L13P_T2L_N0_GC_QBC_45) / AH17 (IO_L13N ..._45)
//   clk           : buffered global clock (IBUFDS -> BUFG)
// -----------------------------------------------------------------------------
module clk_in_diff (
    input  logic clk_p,
    input  logic clk_n,
    output logic clk
);
    logic clk_ibuf;

    IBUFDS u_ibufds (
        .I  (clk_p),
        .IB (clk_n),
        .O  (clk_ibuf)
    );

    BUFG u_bufg (
        .I (clk_ibuf),
        .O (clk)
    );
endmodule : clk_in_diff
