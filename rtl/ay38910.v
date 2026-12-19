// ============================================================================
//  ay38910.v -- AY3-8910 / AY3-8912 programmable sound generator (Verilog port)
// ----------------------------------------------------------------------------
//  Port of the proven VHDL core `ref/tang20k-speccy/src/ssg/ay8910.vhd`
//  (AY3-8910, V0.1 15.10.2011) used by the tang20k-speccy project.  The
//  register map, divider chain, noise LFSR and envelope phase logic are kept
//  verbatim -- only the bus interface is simplified to one-clk strobes.
//
//  Timing (AY clock = 1.75125 MHz, i.e. ZX 128's 7.005 MHz ULA tick / 4):
//    tone      : counter clocked every 8 AY clocks  -> f = fAY/(16*TP)
//    noise     : counter clocked every 16 AY clocks -> f = fAY/(16*NP)
//    envelope  : counter clocked every 8 AY clocks, counts up to 2*EP
//                -> step = 16*EP clocks, 8 clocks when EP=0
//  `ena` must be a one-clk pulse at fAY; the module divides it itself, like the
//  VHDL original (ClockDiv(2:0) for tone and envelope, ClockDiv==0 for noise).
//
//  Not implemented: the two 8-bit I/O ports (R14/R15) behave as plain registers
//  with no pins; the read-back path (DO) returns the selected register, which is
//  what a ZX 128 read of $FFFD sees (BC2 is high only for A14=1).
// ============================================================================
`default_nettype none

module ay38910 (
    input  wire       clk,        // video_clk 25.2 MHz
    input  wire       rst_n,      // synchronous, active low
    input  wire       ena,        // one-clk pulse at the AY clock (1.75125 MHz)
    input  wire       addr_wr,    // one-clk strobe: din[3:0] -> register index
    input  wire       data_wr,    // one-clk strobe: din -> selected register
    input  wire [7:0] din,
    output reg  [7:0] dout,       // read-back: current value of register `addr`
    output reg  [7:0] out_a,      // 0..255, unsigned (log volume table)
    output reg  [7:0] out_b,
    output reg  [7:0] out_c
);

    // -------------------------------------------------------------- registers
    reg [3:0]  addr     = 4'd0;
    reg [11:0] period_a = 12'd0;
    reg [11:0] period_b = 12'd0;
    reg [11:0] period_c = 12'd0;
    reg [4:0]  period_n = 5'd0;
    reg [7:0]  enable   = 8'h00;     // R7: 1 = disable tone/noise per channel
    reg [4:0]  volume_a = 5'd0;      // R8: bit4 = use envelope
    reg [4:0]  volume_b = 5'd0;
    reg [4:0]  volume_c = 5'd0;
    reg [15:0] period_e = 16'd0;
    reg [3:0]  shape    = 4'd0;

    wire cont   = shape[3];
    wire attack = shape[2];
    wire alt    = shape[1];
    wire hold   = shape[0];

    reg        reset_req = 1'b0;
    reg        reset_ack = 1'b0;
    reg [3:0]  volume_e  = 4'd0;

    // ------------------------------------------------------- read-back path
    // Mirrors the VHDL core's DO mux: whatever register `addr` points at.  R14
    // and R15 are the chip's I/O ports, which this core does not implement, so
    // they read as 0.
    always @(*) begin
        case (addr)
            4'd0:  dout = period_a[7:0];
            4'd1:  dout = {4'h0, period_a[11:8]};
            4'd2:  dout = period_b[7:0];
            4'd3:  dout = {4'h0, period_b[11:8]};
            4'd4:  dout = period_c[7:0];
            4'd5:  dout = {4'h0, period_c[11:8]};
            4'd6:  dout = {3'h0, period_n};
            4'd7:  dout = enable;
            4'd8:  dout = {3'h0, volume_a};
            4'd9:  dout = {3'h0, volume_b};
            4'd10: dout = {3'h0, volume_c};
            4'd11: dout = period_e[7:0];
            4'd12: dout = period_e[15:8];
            4'd13: dout = {4'h0, shape};
            default: dout = 8'h00;
        endcase
    end

    // ------------------------------------------------------- write interface
    // Not gated by `ena`: a register write must land even if it arrives between
    // two AY clocks (the Z80 is much slower than the AY).
    always @(posedge clk) begin
        if (!rst_n) begin
            addr      <= 4'd0;
            period_a  <= 12'd0;
            period_b  <= 12'd0;
            period_c  <= 12'd0;
            period_n  <= 5'd0;
            enable    <= 8'h00;
            volume_a  <= 5'd0;
            volume_b  <= 5'd0;
            volume_c  <= 5'd0;
            period_e  <= 16'd0;
            shape     <= 4'd0;
            reset_req <= 1'b0;
        end else if (addr_wr) begin
            addr <= din[3:0];
        end else if (data_wr) begin
            case (addr)
                4'd0:  period_a[7:0]   <= din;
                4'd1:  period_a[11:8]  <= din[3:0];
                4'd2:  period_b[7:0]   <= din;
                4'd3:  period_b[11:8]  <= din[3:0];
                4'd4:  period_c[7:0]   <= din;
                4'd5:  period_c[11:8]  <= din[3:0];
                4'd6:  period_n        <= din[4:0];
                4'd7:  enable          <= din;
                4'd8:  volume_a        <= din[4:0];
                4'd9:  volume_b        <= din[4:0];
                4'd10: volume_c        <= din[4:0];
                4'd11: period_e[7:0]   <= din;
                4'd12: period_e[15:8]  <= din;
                4'd13: begin
                           shape     <= din[3:0];
                           reset_req <= ~reset_ack;   // restart the envelope
                       end
                default: ;                              // R14/R15: I/O ports
            endcase
        end
    end

    // -------------------------------------------------------- divider chain
    reg [3:0] clock_div = 4'd0;

    always @(posedge clk) begin
        if (!rst_n)     clock_div <= 4'd0;
        else if (ena)   clock_div <= clock_div - 4'd1;
    end

    // Tone and envelope counters run every 8 AY clocks, the noise counter every
    // 16: the real chip divides the master clock by 16 for the noise LFSR (MAME
    // clocks it from the /8 prescaler and then halves it again), and the
    // envelope counter runs at the tone rate with a 2*EP reload, which makes an
    // envelope step 16*EP clocks -- 8 when EP=0, i.e. half of EP=1, as the
    // datasheet/ MAME note for the envelope period 0.
    wire tone_tick  = ena & (clock_div[2:0] == 3'd0);   // every 8 AY clocks
    wire noise_tick = ena & (clock_div == 4'd0);        // every 16 AY clocks
    wire env_tick   = tone_tick;

    // --------------------------------------------------------- tone channels
    reg [11:0] cnt_a = 12'd0;
    reg [11:0] cnt_b = 12'd0;
    reg [11:0] cnt_c = 12'd0;
    reg        freq_a = 1'b0;
    reg        freq_b = 1'b0;
    reg        freq_c = 1'b0;

    // Counter reloads from the period register when it reaches 0; the output
    // toggles on that same tick, so a half-period is `period` tone ticks.
    wire [11:0] cnt_a_nx = (cnt_a != 12'd0) ? (cnt_a - 12'd1) :
                           (period_a != 12'd0) ? (period_a - 12'd1) : 12'd0;
    wire [11:0] cnt_b_nx = (cnt_b != 12'd0) ? (cnt_b - 12'd1) :
                           (period_b != 12'd0) ? (period_b - 12'd1) : 12'd0;
    wire [11:0] cnt_c_nx = (cnt_c != 12'd0) ? (cnt_c - 12'd1) :
                           (period_c != 12'd0) ? (period_c - 12'd1) : 12'd0;

    always @(posedge clk) begin
        if (!rst_n) begin
            cnt_a <= 12'd0; cnt_b <= 12'd0; cnt_c <= 12'd0;
            freq_a <= 1'b0; freq_b <= 1'b0; freq_c <= 1'b0;
        end else if (tone_tick) begin
            cnt_a <= cnt_a_nx;
            cnt_b <= cnt_b_nx;
            cnt_c <= cnt_c_nx;
            if (cnt_a_nx == 12'd0) freq_a <= ~freq_a;
            if (cnt_b_nx == 12'd0) freq_b <= ~freq_b;
            if (cnt_c_nx == 12'd0) freq_c <= ~freq_c;
        end
    end

    // -------------------------------------------------------- noise generator
    // 17-bit LFSR, feedback = bit0 ^ bit3 (x^17 + x^4 + 1), shifts right.
    // NOTE: the ported VHDL core taps bit2 (x^17+x^3+1); that polynomial has
    // period 114681, while the real AY is maximal-length (131071) with bit3 --
    // MAME/most emulators use bit3.  Corrected here, see doc/DECISIONS.md.
    reg [16:0] noise_sr = 17'h0_0001;
    reg [4:0]  cnt_n    = 5'd0;
    reg        freq_n   = 1'b0;

    wire [4:0]  cnt_n_nx   = (cnt_n != 5'd0) ? (cnt_n - 5'd1) :
                             (period_n != 5'd0) ? (period_n - 5'd1) : 5'd0;
    wire [16:0] noise_nx   = {noise_sr[0] ^ noise_sr[3], noise_sr[16:1]};

    always @(posedge clk) begin
        if (!rst_n) begin
            noise_sr <= 17'h0_0001;
            cnt_n    <= 5'd0;
            freq_n   <= 1'b1;          // matches noise_sr[0], so no 1-tick glitch
        end else if (noise_tick) begin
            cnt_n <= cnt_n_nx;
            if (cnt_n_nx == 5'd0) noise_sr <= noise_nx;
            freq_n <= (cnt_n_nx == 5'd0) ? noise_nx[0] : noise_sr[0];
        end
    end

    // ----------------------------------------------------- envelope generator
    reg [16:0] env_cnt  = 17'd0;
    reg [4:0]  env_wave = 5'h1F;      // bit4 = phase flag, [3:0] = amplitude

    // The chip counts up to 2*EP on the 8-clk grid and steps the envelope when
    // the counter wraps, i.e. every 16*EP clocks.  EP=0 makes the modulus 0, so
    // the counter wraps on every tick (8 clocks): MAME multiplies the period by
    // 2 and steps on `count >= period`, which makes period 0 exactly half of
    // period 1 for the envelope only -- tone and noise treat 0 like 1.
    wire [16:0] env_period = {period_e, 1'b0};             // 2*EP
    // `>=`, not `==`: R11/R12 may be written in the middle of a step, and if
    // the new period is below the current count the equality would never hit
    // again until the 17-bit counter wraps (~0.17 s of frozen amplitude).
    wire [16:0] env_cnt_up = (env_period == 17'd0 ||
                              (env_cnt + 17'd1 >= env_period)) ? 17'd0
                                                              : (env_cnt + 17'd1);

    wire env_restart = (reset_req != reset_ack);
    wire [16:0] env_cnt_nx = env_restart ? 17'd0 : env_cnt_up;

    wire env_step    = !env_restart && (env_cnt_nx == 17'd0) &&
                       (env_wave[4] || (!hold && cont));

    wire [4:0] env_wave_nx = env_restart ? 5'h1F :
                             env_step    ? (env_wave - 5'd1) : env_wave;

    // Amplitude: inverted in the second half of an alternate cycle, forced to 0
    // once a non-continuing envelope has finished its ramp.
    wire        env_low  = !env_wave_nx[4] && !cont;
    wire        env_drop = env_wave_nx[4] || !(alt ^ hold);

    always @(posedge clk) begin
        if (!rst_n) begin
            env_cnt   <= 17'd0;
            env_wave  <= 5'h1F;
            volume_e  <= 4'd0;
            reset_ack <= 1'b0;
        end else if (env_tick) begin
            env_cnt   <= env_cnt_nx;
            env_wave  <= env_wave_nx;
            volume_e  <= env_low ? 4'd0 :
                         {env_wave_nx[3] ^ attack ^ ~env_drop,
                          env_wave_nx[2] ^ attack ^ ~env_drop,
                          env_wave_nx[1] ^ attack ^ ~env_drop,
                          env_wave_nx[0] ^ attack ^ ~env_drop};
            reset_ack <= reset_req;
        end
    end

    // ------------------------------------------------------ volume table (log)
    function [7:0] vol_table;
        input [3:0] v;
        begin
            case (v)
                4'hF: vol_table = 8'd255;
                4'hE: vol_table = 8'd180;
                4'hD: vol_table = 8'd127;
                4'hC: vol_table = 8'd90;
                4'hB: vol_table = 8'd63;
                4'hA: vol_table = 8'd45;
                4'h9: vol_table = 8'd31;
                4'h8: vol_table = 8'd22;
                4'h7: vol_table = 8'd15;
                4'h6: vol_table = 8'd11;
                4'h5: vol_table = 8'd7;
                4'h4: vol_table = 8'd5;
                4'h3: vol_table = 8'd3;
                4'h2: vol_table = 8'd2;
                4'h1: vol_table = 8'd1;
                default: vol_table = 8'd0;
            endcase
        end
    endfunction

    // ---------------------------------------------------------------- mixer
    // R7 bit=1 disables the source; a channel sounds only if both of its
    // enabled sources are high, exactly as in the original.
    wire gate_a = (enable[0] | freq_a) & (enable[3] | freq_n);
    wire gate_b = (enable[1] | freq_b) & (enable[4] | freq_n);
    wire gate_c = (enable[2] | freq_c) & (enable[5] | freq_n);

    always @(posedge clk) begin
        if (!rst_n) begin
            out_a <= 8'd0;
            out_b <= 8'd0;
            out_c <= 8'd0;
        end else if (ena) begin
            out_a <= !gate_a ? 8'd0 :
                     !volume_a[4] ? vol_table(volume_a[3:0]) : vol_table(volume_e);
            out_b <= !gate_b ? 8'd0 :
                     !volume_b[4] ? vol_table(volume_b[3:0]) : vol_table(volume_e);
            out_c <= !gate_c ? 8'd0 :
                     !volume_c[4] ? vol_table(volume_c[3:0]) : vol_table(volume_e);
        end
    end

endmodule

`default_nettype wire
