`timescale 1ns / 1ps
`default_nettype none
//============================================================================
//  saa1099.v -- Philips SAA1099 six-voice stereo sound generator
// ----------------------------------------------------------------------------
//  Ported to Verilog-2001 from the MiSTer ZX-Spectrum core
//  (rtl/saa1099.sv, Copyright (C) 2016 Sorgelig, based on code by
//   Miguel Angel Rodriguez Jodar and on SAASound by Dave Hooper, GPL).
//  The port keeps the algorithm identical but removes SystemVerilog
//  constructs (unpacked array ports, assignment patterns, always_comb, .*),
//  so the same file is simulated by Icarus and synthesised by Gowin.
//
//  Register map (write-only, two ports: index then data):
//    $00-$05  amplitude, bits 3:0 left, bits 7:4 right
//    $08-$0D  tone value 0..255
//    $10-$12  octave pairs: bits 2:0 = channel 2k, bits 6:4 = channel 2k+1
//    $14      tone enable, one bit per channel
//    $15      noise enable, one bit per channel
//    $16      noise rate: bits 1:0 = NG0, bits 5:4 = NG1
//    $18-$19  envelope 0/1: bit7 enable, bit5 external clock, bit4 8 levels,
//             bits 3:1 shape, bit0 invert right
//    $1C      bit0 = sound enable, bit1 = reset all generators
//
//  Tone: a half period is (511 - tone) << (8 - octave) ticks of the 8 MHz
//  clock, i.e. f = 8e6 / ((511 - tone) * 2^(9 - octave)).
//  Noise: LFSR x^17 + x^3 + x + 1 started from all zeroes; rates 256/512/1024
//  ticks or the "tone 0 / tone 3" pulse.  Envelope: stepped 0..15, clocked by
//  an external write or by the half period of channel 1 / 4.
//  The outputs are unsigned 0..255, the same as the chip's current-sink mix.
//============================================================================

module saa1099 (
    input  wire        clk_sys,
    input  wire        ce,        // 8 MHz enable, one clk_sys pulse
    input  wire        rst_n,
    input  wire        cs_n,
    input  wire        a0,        // 0 = data port, 1 = address port
    input  wire        wr_n,
    input  wire [7:0]  din,
    output wire [7:0]  out_l,
    output wire [7:0]  out_r
);

    reg [7:0] amplit0, amplit1, amplit2, amplit3, amplit4, amplit5;
    reg [7:0] freq0, freq1, freq2, freq3, freq4, freq5;
    reg [7:0] oct10, oct32, oct54;
    reg [7:0] freqenable;
    reg [7:0] noiseenable;
    reg [7:0] noisegen;
    reg [7:0] envelope0, envelope1;
    reg [7:0] ctrl;

    reg [4:0] addr;
    wire      rst = ~rst_n | ctrl[1];
    reg       wr;
    reg       old_wr;

    always @(posedge clk_sys) begin
        old_wr <= wr_n;
        wr <= 1'b0;
        if (!rst_n) begin
            addr <= 5'd0;
            {amplit0, amplit1, amplit2, amplit3, amplit4, amplit5} <= 48'd0;
            {freq0, freq1, freq2, freq3, freq4, freq5} <= 48'd0;
            {oct10, oct32, oct54} <= 24'd0;
            {freqenable, noiseenable, noisegen} <= 24'd0;
            {envelope0, envelope1} <= 16'd0;
            ctrl <= 8'd0;
        end else begin
            if (!cs_n & old_wr & !wr_n) begin
                wr <= 1'b1;
                if (a0) addr <= din[4:0];
                else begin
                    case (addr)
                        5'h00: amplit0 <= din;
                        5'h01: amplit1 <= din;
                        5'h02: amplit2 <= din;
                        5'h03: amplit3 <= din;
                        5'h04: amplit4 <= din;
                        5'h05: amplit5 <= din;

                        5'h08: freq0 <= din;
                        5'h09: freq1 <= din;
                        5'h0A: freq2 <= din;
                        5'h0B: freq3 <= din;
                        5'h0C: freq4 <= din;
                        5'h0D: freq5 <= din;

                        5'h10: oct10 <= din;
                        5'h11: oct32 <= din;
                        5'h12: oct54 <= din;

                        5'h14: freqenable <= din;
                        5'h15: noiseenable <= din;
                        5'h16: noisegen <= din;

                        5'h18: envelope0 <= din;
                        5'h19: envelope1 <= din;

                        5'h1C: ctrl <= din;
                        default: ;
                    endcase
                end
            end
        end
    end

    wire [21:0] out0;
    saa1099_triplet top (
        .rst        (rst),
        .clk_sys    (clk_sys),
        .ce         (ce),
        .amp0       (amplit0),
        .amp1       (amplit1),
        .amp2       (amplit2),
        .env        (envelope0),
        .freq0      (freq0),
        .freq1      (freq1),
        .freq2      (freq2),
        .oct0       (oct10[2:0]),
        .oct1       (oct10[6:4]),
        .oct2       (oct32[2:0]),
        .freq_en    (freqenable[2:0]),
        .noise_en   (noiseenable[2:0]),
        .noise_freq (noisegen[1:0]),
        .wr_addr    (wr &  a0 & (din[4:0] == 5'h18)),
        .wr_data    (wr & !a0 & (addr    == 5'h18)),
        .out        (out0)
    );

    wire [21:0] out1;
    saa1099_triplet bottom (
        .rst        (rst),
        .clk_sys    (clk_sys),
        .ce         (ce),
        .amp0       (amplit3),
        .amp1       (amplit4),
        .amp2       (amplit5),
        .env        (envelope1),
        .freq0      (freq3),
        .freq1      (freq4),
        .freq2      (freq5),
        .oct0       (oct32[6:4]),
        .oct1       (oct54[2:0]),
        .oct2       (oct54[6:4]),
        .freq_en    (freqenable[5:3]),
        .noise_en   (noiseenable[5:3]),
        .noise_freq (noisegen[5:4]),
        .wr_addr    (wr &  a0 & (din[4:0] == 5'h19)),
        .wr_data    (wr & !a0 & (addr    == 5'h19)),
        .out        (out1)
    );

    saa1099_output_mixer outmix_l (
        .rst (~rst_n), .clk_sys (clk_sys), .ce (ce), .en (ctrl[0]),
        .in0 (out0[10:0]), .in1 (out1[10:0]), .out (out_l)
    );

    saa1099_output_mixer outmix_r (
        .rst (~rst_n), .clk_sys (clk_sys), .ce (ce), .en (ctrl[0]),
        .in0 (out0[21:11]), .in1 (out1[21:11]), .out (out_r)
    );

endmodule

// ----------------------------------------------------------------------------
//  Three channels sharing one noise generator and one envelope generator.
// ----------------------------------------------------------------------------
module saa1099_triplet (
    input  wire        rst,
    input  wire        clk_sys,
    input  wire        ce,

    input  wire [7:0]  amp0, amp1, amp2,
    input  wire [7:0]  env,

    input  wire [7:0]  freq0, freq1, freq2,
    input  wire [2:0]  oct0, oct1, oct2,
    input  wire [2:0]  freq_en,

    input  wire [2:0]  noise_en,
    input  wire [1:0]  noise_freq,

    input  wire        wr_addr,
    input  wire        wr_data,

    output wire [21:0] out
);

    wire       tone0, tone1, tone2, noise;
    wire       pulse_noise, pulse_envelope, pulse_spare;
    wire [17:0] out0, out1, out2;

    saa1099_tone freq_gen0 (
        .rst (rst), .clk_sys (clk_sys), .ce (ce),
        .octave (oct0), .freq (freq0), .out (tone0), .pulse (pulse_noise)
    );
    saa1099_tone freq_gen1 (
        .rst (rst), .clk_sys (clk_sys), .ce (ce),
        .octave (oct1), .freq (freq1), .out (tone1), .pulse (pulse_envelope)
    );
    saa1099_tone freq_gen2 (
        .rst (rst), .clk_sys (clk_sys), .ce (ce),
        .octave (oct2), .freq (freq2), .out (tone2), .pulse (pulse_spare)
    );

    saa1099_noise noise_gen (
        .rst (rst), .clk_sys (clk_sys), .ce (ce),
        .pulse_noise (pulse_noise), .noise_freq (noise_freq), .out (noise)
    );

    saa1099_amp u_amp0 (
        .rst (rst), .clk_sys (clk_sys), .envreg (8'h00),
        .mixmode ({noise_en[0], freq_en[0]}), .tone (tone0), .noise (noise),
        .wr_addr (wr_addr), .wr_data (wr_data),
        .pulse_envelope (pulse_envelope), .vol (amp0), .out (out0)
    );
    saa1099_amp u_amp1 (
        .rst (rst), .clk_sys (clk_sys), .envreg (8'h00),
        .mixmode ({noise_en[1], freq_en[1]}), .tone (tone1), .noise (noise),
        .wr_addr (wr_addr), .wr_data (wr_data),
        .pulse_envelope (pulse_envelope), .vol (amp1), .out (out1)
    );
    saa1099_amp u_amp2 (
        .rst (rst), .clk_sys (clk_sys), .envreg (env),
        .mixmode ({noise_en[2], freq_en[2]}), .tone (tone2), .noise (noise),
        .wr_addr (wr_addr), .wr_data (wr_data),
        .pulse_envelope (pulse_envelope), .vol (amp2), .out (out2)
    );

    assign out[10:0]  = out0[8:0]  + out1[8:0]  + out2[8:0];
    assign out[21:11] = out0[17:9] + out1[17:9] + out2[17:9];

endmodule

// ----------------------------------------------------------------------------
//  Square wave generator: half period ((511 - freq) << (8 - octave)) ticks.
// ----------------------------------------------------------------------------
module saa1099_tone (
    input  wire       rst,
    input  wire       clk_sys,
    input  wire       ce,
    input  wire [2:0] octave,
    input  wire [7:0] freq,
    output reg        out,
    output reg        pulse
);

    // 511 - freq is {1, ~freq}. A one-hot multiplier allows DSP mapping.
    // Count from the full period down to one, sampling changes only at reload.
    wire [8:0] scale = 9'd256 >> octave;
    wire [16:0] fcount = {1'b1, ~freq} * scale;
    reg  [16:0] count;

    always @(posedge clk_sys) begin
        pulse <= 1'b0;
        if (rst) begin
            count <= fcount;
            out   <= 1'b0;
        end else if (ce) begin
            if (count == 17'd1) begin
                count <= fcount;
                pulse <= 1'b1;
                out   <= ~out;
            end else begin
                count <= count - 17'd1;
            end
        end
    end

endmodule

// ----------------------------------------------------------------------------
//  Noise: 17-bit LFSR, one generator per channel triplet.
// ----------------------------------------------------------------------------
module saa1099_noise (
    input  wire       rst,
    input  wire       clk_sys,
    input  wire       ce,
    input  wire       pulse_noise,
    input  wire [1:0] noise_freq,
    output wire       out
);

    reg  [16:0] lfsr;
    wire [16:0] new_lfsr = {(lfsr[0] ^ lfsr[2] ^ ~(|lfsr)), lfsr[16:1]};
    wire [10:0] fcount   = (11'd256 << noise_freq) - 11'd1;
    reg  [10:0] count;

    always @(posedge clk_sys) begin
        if (rst) begin
            count <= fcount;
            lfsr  <= 17'd0;
        end else if (noise_freq != 2'd3) begin
            if (ce) begin
                if (count == 11'd0) begin
                    count <= fcount;
                    lfsr  <= new_lfsr;
                end else begin
                    count <= count - 11'd1;
                end
            end
        end else if (pulse_noise) begin
            lfsr <= new_lfsr;
        end
    end

    assign out = lfsr[0];

endmodule

// ----------------------------------------------------------------------------
//  One channel: tone/noise/envelope mixer and the 4-bit amplitude.
//  vol[3:0] is the left level, vol[7:4] the right one (as in the MiSTer
//  reference and in the register map above).
// ----------------------------------------------------------------------------
module saa1099_amp (
    input  wire        rst,
    input  wire        clk_sys,
    input  wire [7:0]  envreg,
    input  wire [1:0]  mixmode,
    input  wire        tone,
    input  wire        noise,
    input  wire        wr_addr,
    input  wire        wr_data,
    input  wire        pulse_envelope,
    input  wire [7:0]  vol,
    output reg  [17:0] out
);

    reg  [2:0] shape;
    reg        stereo;
    reg  [3:0] counter;
    reg        phase;
    reg        env_clock;
    reg        new_data;

    wire resolution = envreg[4];
    wire enable     = envreg[7];
    wire [3:0] mask = {3'b000, resolution};

    // Envelope shape table: 0 = zero, 1 = max, 2/3 = decay (single/repeat,
    // the difference is the counter wrap below), 4/5 = attack + decay
    // (triangle), 6/7 = attack (single/repeat).
    function [3:0] level_of;
        input [2:0] sh;
        input       ph;
        input [3:0] cnt;
        begin
            case (sh)
                3'd0: level_of = 4'd0;
                3'd1: level_of = 4'd15;
                3'd2,
                3'd3: level_of = ph ? 4'd0 : (4'd15 - cnt);
                3'd4,
                3'd5: level_of = ph ? (4'd15 - cnt) : cnt;
                default: level_of = cnt;                 // 6, 7: attack
            endcase
        end
    endfunction

    // Only shapes 4 and 5 have a second half (attack, then decay); shapes 2/3
    // and 6/7 repeat by wrapping the counter (single forms hold via the
    // `!shape[0]` reload below).  This matches the MiSTer reference, where
    // phases = {0,0,0,0,1,1,0,0}.
    wire phase2 = (shape == 3'd4) || (shape == 3'd5);

    always @(posedge clk_sys) begin
        if (rst | ~enable) begin
            new_data  <= 1'b0;
            stereo    <= envreg[0];
            shape     <= envreg[3:1];
            env_clock <= envreg[5];
            phase     <= 1'b0;
            counter   <= 4'd0;
        end else begin
            if (wr_data) new_data <= 1'b1;
            if (env_clock ? wr_addr : pulse_envelope) begin
                counter <= counter + {3'd0, resolution} + 4'd1;
                if ((counter | mask) == 4'd15) begin
                    if (phase >= phase2) begin
                        if (!shape[0]) counter <= 4'd15;
                        if (new_data | shape[0]) begin
                            new_data  <= 1'b0;
                            stereo    <= envreg[0];
                            shape     <= envreg[3:1];
                            env_clock <= envreg[5];
                            phase     <= 1'b0;
                            if (new_data) counter <= 4'd0;
                        end
                    end else begin
                        phase <= 1'b1;
                    end
                end
            end
        end
    end

    wire [3:0] env_l = level_of(shape, phase, counter) & ~mask;
    wire [3:0] env_r = stereo ? ((4'd15 & ~mask) - env_l) : env_l;

    reg  [1:0] outmix;
    always @* begin
        case (mixmode)
            2'd0: outmix = 2'b00;
            2'd1: outmix = {tone, 1'b0};
            2'd2: outmix = {noise, 1'b0};
            default: outmix = {tone & ~noise, tone & noise};
        endcase
    end

    wire [8:0] vol_mix_l = {vol[3:1], vol[0] & ~enable, 5'b00000} >> outmix[0];
    wire [8:0] vol_mix_r = {vol[7:5], vol[4] & ~enable, 5'b00000} >> outmix[0];

    wire [8:0] env_out_l, env_out_r;
    saa1099_mul_env mod_l (.vol (vol_mix_l[8:4]), .env (env_l), .out (env_out_l));
    saa1099_mul_env mod_r (.vol (vol_mix_r[8:4]), .env (env_r), .out (env_out_r));

    always @* begin
        case ({enable, outmix})
            3'b100, 3'b101: out = {env_out_r, env_out_l};
            3'b001, 3'b010: out = {vol_mix_r, vol_mix_l};
            default:        out = 18'd0;
        endcase
    end

endmodule

module saa1099_mul_env (
    input  wire [4:0] vol,
    input  wire [3:0] env,
    output wire [8:0] out
);

    assign out = vol * env;

endmodule

// ----------------------------------------------------------------------------
//  Left/right output mixer: sums two channel triplets and scales to 0..255.
// ----------------------------------------------------------------------------
module saa1099_output_mixer (
    input  wire        rst,
    input  wire        clk_sys,
    input  wire        ce,
    input  wire        en,
    input  wire [10:0] in0,
    input  wire [10:0] in1,
    output reg  [7:0]  out
);

    wire [17:0] o = 18'd91 * ({7'd0, in0} + {7'd0, in1});
    reg         ced;

    always @(posedge clk_sys) begin
        if (rst) begin
            ced <= 1'b0;
            out <= 8'h00;
        end else begin
            ced <= ce;
            if (ced) out <= ~en ? 8'h00 : o[17:10];
        end
    end

endmodule

