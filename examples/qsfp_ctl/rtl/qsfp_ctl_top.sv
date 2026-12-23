// -----------------------------------------------------------------------------
// qsfp_ctl_top
//   QSFP control-pin tester for the KU025 board (v2 of qsfp_finder).
//   Uses the pins already found and tests the remaining candidates by reading
//   module registers over I2C while they are pulled low or driven high.
//
//   Pins (bank 64, 3.3 V, see constr/qsfp_ctl.xdc):
//     scl  AE10, sda AD10    I2C, open-drain (pull low or release)
//     intl AF8, modprsl AF9  inputs only
//     cand[0] AE8            open-drain   (LPMode candidate)
//     cand[1] AH12           open-drain   (ResetL candidate)
//     cand[2] AH13           open-drain   (LPMode candidate)
//     cand[3] AK12           pull low, release, or drive high (ModSelL
//                            candidate; board pull-down). The only pin that
//                            can be driven high, and only when ak12_high is set.
//
//   VIO (100 MHz board clock):
//     probe_in0  [7:0]   levels {cand[3:0], modprsl, intl, sda, scl}
//     probe_in1  [15:0]  status: [7:0] reads finished (wraps), [8] busy,
//                        [9] bus_err, [10] addr_ack, [11] data_valid
//     probe_in2  [7:0]   data byte of the last read
//     probe_out0 [0]     start a read (rising edge)
//     probe_out1 [6:0]   I2C device address (7 bit; 0x50 for the module)
//     probe_out2 [7:0]   register offset
//     probe_out3 [3:0]   cand_low: pull these candidates low
//     probe_out4 [0]     ak12_high: drive AK12 high (ignored while cand_low[3])
//   LEDs: LED10 heartbeat, LED3 read busy, LED4 last read valid,
//         LED5 IntL low, LED6 ModPrsL low (module present).
// -----------------------------------------------------------------------------
module qsfp_ctl_top (
    input  logic       clk_100_p,
    input  logic       clk_100_n,
    inout  wire        scl,
    inout  wire        sda,
    input  logic       intl,
    input  logic       modprsl,
    inout  wire  [3:0] cand,
    output logic [7:0] led
);
    logic        clk;
    logic        tick_i2c;
    logic        scl_low, sda_low, scl_lvl, sda_lvl;
    logic        intl_lvl, modprsl_lvl;
    logic [3:0]  cand_lvl, cand_low;
    logic        ak12_high;
    logic        rd_start_vio, rd_start;
    logic [6:0]  dev_addr;
    logic [7:0]  reg_offset;
    logic        rd_busy, rd_done, rd_bus_err, rd_addr_ack, rd_valid;
    logic [7:0]  rd_data;
    logic [25:0] hb = '0;

    clk_in_diff u_clk (.clk_p(clk_100_p), .clk_n(clk_100_n), .clk(clk));

    tick_gen #(.DIV(500)) u_tick_i2c (.clk(clk), .tick(tick_i2c));   // 200 kHz -> 50 kHz SCL

    // ---- pins ---------------------------------------------------------------
    od_pin u_scl (.clk(clk), .pad(scl), .drive_low(scl_low), .level(scl_lvl));
    od_pin u_sda (.clk(clk), .pad(sda), .drive_low(sda_low), .level(sda_lvl));

    sync_in u_intl    (.clk(clk), .d(intl),    .q(intl_lvl));
    sync_in u_modprsl (.clk(clk), .d(modprsl), .q(modprsl_lvl));

    generate
        for (genvar i = 0; i < 3; i++) begin : g_od
            od_pin u_pin (.clk(clk), .pad(cand[i]), .drive_low(cand_low[i]), .level(cand_lvl[i]));
        end : g_od
    endgenerate

    tri_pin u_ak12 (
        .clk        (clk),
        .pad        (cand[3]),
        .drive_low  (cand_low[3]),
        .drive_high (ak12_high),
        .level      (cand_lvl[3])
    );

    // ---- I2C register read --------------------------------------------------
    edge_detect u_start (.clk(clk), .d(rd_start_vio), .rise(rd_start));

    i2c_reg_read u_rd (
        .clk        (clk),
        .tick       (tick_i2c),
        .start      (rd_start),
        .dev_addr   (dev_addr),
        .reg_offset (reg_offset),
        .scl_in     (scl_lvl),
        .sda_in     (sda_lvl),
        .scl_low    (scl_low),
        .sda_low    (sda_low),
        .busy       (rd_busy),
        .done       (rd_done),
        .bus_err    (rd_bus_err),
        .addr_ack   (rd_addr_ack),
        .data_valid (rd_valid),
        .data       (rd_data)
    );

    // Count finished reads so the Tcl side can tell a new result from an old one
    logic [7:0] rd_count = '0;
    always_ff @(posedge clk) begin : count_reads
        if (rd_done) rd_count <= rd_count + 1'b1;
    end : count_reads

    // ---- LEDs ---------------------------------------------------------------
    always_ff @(posedge clk) begin : heartbeat
        hb <= hb + 1'b1;
    end : heartbeat

    assign led = {hb[25], 3'b0, ~modprsl_lvl, ~intl_lvl, rd_valid, rd_busy};

    // ---- VIO ----------------------------------------------------------------
    // Named nets so the probes are easy to find in the .ltx
    logic [7:0]  qc_levels;
    logic [15:0] qc_status;
    assign qc_levels = {cand_lvl, modprsl_lvl, intl_lvl, sda_lvl, scl_lvl};
    assign qc_status = {4'b0, rd_valid, rd_addr_ack, rd_bus_err, rd_busy, rd_count};

    vio_0 u_vio (
        .clk        (clk),
        .probe_in0  (qc_levels),
        .probe_in1  (qc_status),
        .probe_in2  (rd_data),
        .probe_out0 (rd_start_vio),
        .probe_out1 (dev_addr),
        .probe_out2 (reg_offset),
        .probe_out3 (cand_low),
        .probe_out4 (ak12_high)
    );
endmodule : qsfp_ctl_top
