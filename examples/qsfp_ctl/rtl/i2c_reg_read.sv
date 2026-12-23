// -----------------------------------------------------------------------------
// i2c_reg_read
//   Bit-banged I2C master that reads one register byte:
//     START, {dev_addr,0}, reg_offset, repeated START, {dev_addr,1},
//     read 1 byte, NACK, STOP
//   It never writes data to the device, so it cannot change module settings.
//   dev_addr and reg_offset are latched when start is seen.
//
//   The two lines are open-drain requests (scl_low / sda_low = pull low); the
//   caller drives the pins and feeds the pin levels back.
//
//   Timing: tick runs at 4x the bit rate (200 kHz tick -> 50 kHz SCL, well
//   inside standard mode). Each bit has four phases:
//     0: SCL low, set SDA      1: release SCL
//     2: wait for SCL high (clock stretching, with timeout), sample SDA
//     3: pull SCL low
//
//   Results (valid when done pulses, held until the next start):
//     bus_err    : SCL or SDA was low before START, or SCL never went high
//     addr_ack   : the device acknowledged its address
//     data_valid : the whole read completed; data = the register byte
// -----------------------------------------------------------------------------
module i2c_reg_read #(
    parameter int unsigned STRETCH_MAX = 1000   // ticks to wait for SCL high (5 ms)
) (
    input  logic       clk,
    input  logic       tick,
    input  logic       start,
    input  logic [6:0] dev_addr,
    input  logic [7:0] reg_offset,
    input  logic       scl_in,
    input  logic       sda_in,
    output logic       scl_low,
    output logic       sda_low,
    output logic       busy,
    output logic       done,
    output logic       bus_err,
    output logic       addr_ack,
    output logic       data_valid,
    output logic [7:0] data
);
    typedef enum logic [2:0] {
        S_IDLE, S_CHECK, S_START, S_BYTE, S_RSTART, S_STOP, S_NEXT, S_DONE
    } state_t;

    // Transaction steps, run in order by S_NEXT
    typedef enum logic [2:0] {
        P_START, P_ADDR_W, P_OFFSET, P_RSTART, P_ADDR_R, P_READ, P_STOP, P_END
    } step_t;

    state_t      state = S_IDLE;
    step_t       step  = P_START;
    logic [1:0]  phase = '0;
    logic [3:0]  bit_idx = '0;       // 0..7 data bits, 8 = ACK bit
    logic [7:0]  op_byte = '0;
    logic [6:0]  dev_q   = 7'h50;    // latched dev_addr
    logic [7:0]  off_q   = '0;       // latched reg_offset
    logic        op_read = 1'b0;
    logic [7:0]  shift = '0;
    logic        ack_bit = 1'b1;
    logic [$clog2(STRETCH_MAX+1)-1:0] stretch = '0;

    assign busy = (state != S_IDLE);

    always_ff @(posedge clk) begin : fsm
        done <= 1'b0;

        case (state)
            // ---------------------------------------------------------------
            S_IDLE: begin
                scl_low <= 1'b0;
                sda_low <= 1'b0;
                if (start) begin
                    bus_err    <= 1'b0;
                    addr_ack   <= 1'b0;
                    data_valid <= 1'b0;
                    data       <= '0;
                    dev_q      <= dev_addr;
                    off_q      <= reg_offset;
                    phase      <= '0;
                    state      <= S_CHECK;
                end
            end

            // Both lines must idle high (pull-ups), else this pair is not I2C
            S_CHECK: if (tick) begin
                if (!scl_in || !sda_in) begin
                    bus_err <= 1'b1;
                    state   <= S_DONE;
                end else begin
                    step  <= P_START;
                    state <= S_NEXT;
                end
            end

            // START: SDA falls while SCL is high, then SCL low
            S_START: if (tick) begin
                phase <= phase + 1'b1;
                case (phase)
                    2'd0: sda_low <= 1'b1;
                    2'd2: scl_low <= 1'b1;
                    2'd3: begin step <= step_t'(step + 1); state <= S_NEXT; end
                    default: ;
                endcase
            end

            // Repeated START (entered with SCL low): release SDA, release SCL,
            // SDA falls while SCL is high, SCL low
            S_RSTART: if (tick) begin
                case (phase)
                    2'd0: begin sda_low <= 1'b0; phase <= 2'd1; end
                    2'd1: begin scl_low <= 1'b0; phase <= 2'd2; stretch <= '0; end
                    2'd2: begin
                        if (!scl_in) begin
                            stretch <= stretch + 1'b1;
                            if (stretch == STRETCH_MAX) begin bus_err <= 1'b1; state <= S_DONE; end
                        end else begin
                            sda_low <= 1'b1;
                            phase   <= 2'd3;
                        end
                    end
                    2'd3: begin
                        scl_low <= 1'b1;
                        phase   <= 2'd0;
                        step    <= step_t'(step + 1);
                        state   <= S_NEXT;
                    end
                endcase
            end

            // One byte plus its ACK bit (entered with SCL low)
            S_BYTE: if (tick) begin
                case (phase)
                    2'd0: begin
                        // write: drive the data bit (pull low for a 0);
                        // read data bits and every ACK bit: release SDA
                        // (a single-byte read ends with NACK = released)
                        if (bit_idx < 4'd8 && !op_read) sda_low <= ~op_byte[7 - bit_idx[2:0]];
                        else                            sda_low <= 1'b0;
                        phase <= 2'd1;
                    end
                    2'd1: begin scl_low <= 1'b0; phase <= 2'd2; stretch <= '0; end
                    2'd2: begin
                        if (!scl_in) begin
                            // slave holds SCL low (clock stretching)
                            stretch <= stretch + 1'b1;
                            if (stretch == STRETCH_MAX) begin bus_err <= 1'b1; state <= S_DONE; end
                        end else begin
                            if (bit_idx < 4'd8 && op_read) shift   <= {shift[6:0], sda_in};
                            if (bit_idx == 4'd8)           ack_bit <= sda_in;   // 0 = ACK
                            phase <= 2'd3;
                        end
                    end
                    2'd3: begin
                        scl_low <= 1'b1;
                        phase   <= 2'd0;
                        if (bit_idx == 4'd8) begin
                            if (!op_read && ack_bit) begin
                                // NACK on a written byte: no device, stop here
                                step <= P_STOP;
                            end else begin
                                if (step == P_ADDR_W) addr_ack <= 1'b1;
                                if (op_read) begin
                                    data       <= shift;
                                    data_valid <= 1'b1;
                                end
                                step <= step_t'(step + 1);
                            end
                            state <= S_NEXT;
                        end else begin
                            bit_idx <= bit_idx + 1'b1;
                        end
                    end
                endcase
            end

            // STOP (entered with SCL low): SDA low, release SCL, release SDA
            S_STOP: if (tick) begin
                case (phase)
                    2'd0: begin sda_low <= 1'b1; phase <= 2'd1; end
                    2'd1: begin scl_low <= 1'b0; phase <= 2'd2; stretch <= '0; end
                    2'd2: begin
                        if (!scl_in) begin
                            stretch <= stretch + 1'b1;
                            if (stretch == STRETCH_MAX) begin bus_err <= 1'b1; state <= S_DONE; end
                        end else begin
                            phase <= 2'd3;
                        end
                    end
                    2'd3: begin sda_low <= 1'b0; phase <= 2'd0; step <= P_END; state <= S_NEXT; end
                endcase
            end

            // Dispatch the next step of the transaction
            S_NEXT: begin
                phase   <= '0;
                bit_idx <= '0;
                ack_bit <= 1'b1;
                case (step)
                    P_START:  state <= S_START;
                    P_ADDR_W: begin op_byte <= {dev_q, 1'b0}; op_read <= 1'b0; state <= S_BYTE; end
                    P_OFFSET: begin op_byte <= off_q; op_read <= 1'b0; state <= S_BYTE; end
                    P_RSTART: state <= S_RSTART;
                    P_ADDR_R: begin op_byte <= {dev_q, 1'b1}; op_read <= 1'b0; state <= S_BYTE; end
                    P_READ:   begin op_byte <= 8'h00; op_read <= 1'b1; state <= S_BYTE; end
                    P_STOP:   state <= S_STOP;
                    default:  state <= S_DONE;
                endcase
            end

            // Release both lines and report
            S_DONE: begin
                scl_low <= 1'b0;
                sda_low <= 1'b0;
                done    <= 1'b1;
                state   <= S_IDLE;
            end

            default: state <= S_IDLE;
        endcase
    end : fsm
endmodule : i2c_reg_read
