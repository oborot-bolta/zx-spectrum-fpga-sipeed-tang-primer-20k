`timescale 1ns/1ps
`default_nettype none
//============================================================================
// ser_fs_phy_model.v -- bit-level Full-Speed device/bus model for
//                       ser_fs_link (Verilog-2005, simulation only).
//
// Drives raw DP/DM levels into the link (device -> host direction):
// SYNC, PID byte, payload, CRC5/CRC16, bit stuffing, NRZI, EOP.
// send_packet() is the standard wrapper (nominal EOP, no dribble/errors).
// send_packet_ext() adds fault/behaviour injection for directed tests:
//   eop_se0_clks : width of the EOP SE0 portion (nominal 10 clocks)
//   dribble_bits : extra bit times of the last line level before EOP
//                  (with eop_end_k=1: number of clocks of the K terminator)
//   extra_zero   : an explicit additional raw 0 bit (NRZI transition) before EOP
//   eop_end_k    : EOP SE0 is followed by K instead of J (illegal)
//   inject_se1   : drive SE1 after SYNC (illegal)
//============================================================================

module ser_fs_phy_model (
    input  wire clk,
    output reg  oe,          // 1 = model drives DP/DM
    output reg  dp,
    output reg  dm
);

    localparam [3:0] PN_OUT   = 4'h1,
                     PN_IN    = 4'h9,
                     PN_SOF   = 4'h5,
                     PN_SETUP = 4'hD,
                     PN_DATA0 = 4'h3,
                     PN_DATA1 = 4'hB,
                     PN_ACK   = 4'h2,
                     PN_NAK   = 4'hA,
                     PN_STALL = 4'hE;

    // ---------------------------------------------------------------- CRC
    function [4:0] crc5fn;
        input [10:0] d;
        integer i;
        reg [4:0] c;
        begin
            c = 5'h1F;
            for (i = 0; i < 11; i = i + 1)
                c = (c[0] ^ d[i]) ? ((c >> 1) ^ 5'h14) : (c >> 1);
            crc5fn = ~c;
        end
    endfunction

    function [15:0] crc16fn;
        input [127:0] d;
        input [7:0]   len;
        integer i, b;
        reg [15:0] c;
        reg [7:0]  by;
        begin
            c = 16'hFFFF;
            for (i = 0; i < 16; i = i + 1) begin
                if (i < len) begin
                    by = d[8*i +: 8];
                    for (b = 0; b < 8; b = b + 1)
                        c = (c[0] ^ by[b]) ? ((c >> 1) ^ 16'hA001) : (c >> 1);
                end
            end
            crc16fn = ~c;
        end
    endfunction

    // ---------------------------------------------------------------- scratch
    reg [7:0]  t_bytes [0:39];
    integer    t_nb;
    integer    t_i, t_b;
    reg [7:0]  t_by;
    reg [15:0] t_c16;
    reg [4:0]  t_c5;
    reg        t_raw, t_ln;
    integer    t_ones;
    reg        t_stuff_swallowed;

    initial begin
        oe = 1'b0;
        dp = 1'b0;
        dm = 1'b0;
    end

    // ---------------------------------------------------------------- driver
    task send_packet;
        input [3:0]   pid;
        input [1:0]   kind;
        input [127:0] payload;
        input [7:0]   plen;
        input [10:0]  field;
        input         bad_crc;
        input         bad_stuff;
        begin
            send_packet_ext(pid, kind, payload, plen, field, bad_crc, bad_stuff,
                            8'd10, 2'd0, 1'b0, 1'b0, 1'b0);
        end
    endtask

    // kind: 0 = DATA packet   (payload[plen] + CRC16)
    //       1 = TOKEN packet  (field[10:0] + CRC5)
    //       2 = HANDSHAKE     (PID only)
    task send_packet_ext;
        input [3:0]   pid;
        input [1:0]   kind;
        input [127:0] payload;
        input [7:0]   plen;
        input [10:0]  field;
        input         bad_crc;
        input         bad_stuff;
        input [7:0]   eop_se0_clks;
        input [1:0]   dribble_bits;
        input         extra_zero;
        input         eop_end_k;
        input         inject_se1;
        begin
            send_packet_full(pid, kind, payload, plen, field, bad_crc,
                             bad_stuff, eop_se0_clks, dribble_bits,
                             extra_zero, eop_end_k, inject_se1, 1'b0, 1'b0);
        end
    endtask

    task send_packet_full;
        input [3:0]   pid;
        input [1:0]   kind;
        input [127:0] payload;
        input [7:0]   plen;
        input [10:0]  field;
        input         bad_crc;
        input         bad_stuff;
        input [7:0]   eop_se0_clks;
        input [1:0]   dribble_bits;
        input         extra_zero;
        input         eop_end_k;
        input         inject_se1;
        input         zero_after_dribble;
        input         one_hold_after_badstuff;
        begin
            // ---- build byte list after the PID byte
            t_bytes[0] = {~pid, pid};
            t_nb       = 1;

            if (kind == 2'd0) begin
                for (t_i = 0; t_i < 16; t_i = t_i + 1)
                    if (t_i < plen)
                        t_bytes[1 + t_i] = payload[8*t_i +: 8];
                t_c16 = crc16fn(payload, plen);
                if (bad_crc) t_c16 = t_c16 ^ 16'h0001;
                t_bytes[1 + plen] = t_c16[7:0];
                t_bytes[2 + plen] = t_c16[15:8];
                t_nb = plen + 3;
            end else if (kind == 2'd1) begin
                t_bytes[1] = field[7:0];
                t_c5 = crc5fn(field);
                if (bad_crc) t_c5 = t_c5 ^ 5'h01;
                t_bytes[2] = {t_c5, field[10:8]};
                t_nb = 3;
            end

            // ---- waveform: one bit = 5 clocks, changes on negedge clk
            @(negedge clk);
            oe = 1'b1;
            dp = 1'b1; dm = 1'b0;       // start from idle J
            t_ln = 1'b0;                // J
            t_ones = 0;
            t_stuff_swallowed = 1'b0;

            // SYNC 0x80 LSB-first: bits 0..6 = 0, bit 7 = 1 (not stuffed)
            for (t_i = 0; t_i < 8; t_i = t_i + 1) begin
                t_raw = (t_i == 7);
                if (!t_raw) t_ln = ~t_ln;
                dp = ~t_ln; dm = t_ln;
                repeat (5) @(negedge clk);
            end

            if (inject_se1) begin
                dp = 1'b1; dm = 1'b1;   // illegal SE1
                repeat (5) @(negedge clk);
            end

            // PID + payload/CRC bytes, LSB-first, bit stuffing
            for (t_i = 0; t_i < t_nb; t_i = t_i + 1) begin
                t_by = t_bytes[t_i];
                for (t_b = 0; t_b < 8; t_b = t_b + 1) begin
                    t_raw = t_by[t_b];
                    if (t_ones == 6) begin
                        if (bad_stuff && !t_stuff_swallowed) begin
                            // corrupt packet: omit the stuff bit once
                            t_stuff_swallowed = 1'b1;
                            if (one_hold_after_badstuff) begin
                                // insert an extra raw 1 bit (7th one) before
                                // the next real data bit, then resume stuffing
                                dp = ~t_ln; dm = t_ln;
                                repeat (5) @(negedge clk);
                                t_ones = 0;
                            end
                        end else begin
                            t_ln = ~t_ln;       // stuff 0: NRZI transition
                            dp = ~t_ln; dm = t_ln;
                            repeat (5) @(negedge clk);
                            t_ones = 0;
                        end
                    end
                    if (!t_raw) t_ln = ~t_ln;
                    dp = ~t_ln; dm = t_ln;
                    repeat (5) @(negedge clk);
                    if (t_raw) t_ones = t_ones + 1;
                    else       t_ones = 0;
                end
            end

            // trailing stuff bit before EOP (USB 2.0 7.1.9)
            if (t_ones == 6 && !(bad_stuff && !t_stuff_swallowed)) begin
                t_ln = ~t_ln;
                dp = ~t_ln; dm = t_ln;
                repeat (5) @(negedge clk);
            end

            // optional explicit extra raw 0 bit before EOP
            if (extra_zero) begin
                t_ln = ~t_ln;
                dp = ~t_ln; dm = t_ln;
                repeat (5) @(negedge clk);
            end

            // optional dribble: hold the last level for extra bit times
            // (with eop_end_k=1 dribble_bits is the K terminator length)
            if (dribble_bits != 2'd0 && !eop_end_k) begin
                dp = ~t_ln; dm = t_ln;
                for (t_i = 0; t_i < dribble_bits; t_i = t_i + 1)
                    repeat (5) @(negedge clk);
            end

            // optional explicit raw 0 bit AFTER the dribble (7th one + 0 test)
            if (zero_after_dribble) begin
                t_ln = ~t_ln;
                dp = ~t_ln; dm = t_ln;
                repeat (5) @(negedge clk);
            end

            // EOP: SE0 for eop_se0_clks, then J (or K for the illegal test)
            dp = 1'b0; dm = 1'b0;
            repeat (eop_se0_clks) @(negedge clk);
            if (eop_end_k) begin
                dp = 1'b0; dm = 1'b1;
                // with dribble_bits != 0 the K terminator lasts only that
                // many clocks (short-illegal-terminator test)
                repeat ((dribble_bits == 2'd0) ? 5 : dribble_bits) @(negedge clk);
            end else begin
                dp = 1'b1; dm = 1'b0;
                repeat (5) @(negedge clk);
            end

            // release the bus, idle gap
            oe = 1'b0;
            dp = 1'b0; dm = 1'b0;
            repeat (6) @(negedge clk);
        end
    endtask

    // ---------------------------------------------------------------- LS driver
    // Low-Speed response packet: 40 clocks per bit at 60 MHz, same SYNC/PID/
    // payload/CRC/bit-stuff/NRZI rules as FS, nominal EOP = 80 clocks SE0 +
    // 40 clocks J.  No PRE: a hub downstream LS device answers at LS rate.
    task send_ls_packet;
        input [3:0]   pid;
        input [1:0]   kind;
        input [127:0] payload;
        input [7:0]   plen;
        input [10:0]  field;
        input         bad_crc;
        input         bad_stuff;
        begin
            send_ls_packet_ext(pid, kind, payload, plen, field, bad_crc,
                               bad_stuff, 16'd80, 2'd0, 1'b0, 1'b0, 1'b0);
        end
    endtask

    task send_ls_packet_ext;
        input [3:0]   pid;
        input [1:0]   kind;
        input [127:0] payload;
        input [7:0]   plen;
        input [10:0]  field;
        input         bad_crc;
        input         bad_stuff;
        input [15:0]  eop_se0_clks;
        input [1:0]   dribble_bits;
        input         extra_zero;
        input         eop_end_k;
        input         inject_se1;
        begin
            send_ls_packet_full(pid, kind, payload, plen, field, bad_crc,
                                bad_stuff, eop_se0_clks, dribble_bits,
                                extra_zero, eop_end_k, inject_se1, 1'b0);
        end
    endtask

    // nominal LS packet whose EOP SE0 is followed by SE1 instead of J
    task send_ls_packet_eop_se1;
        input [3:0]   pid;
        input [1:0]   kind;
        input [127:0] payload;
        input [7:0]   plen;
        input [10:0]  field;
        begin
            send_ls_packet_full(pid, kind, payload, plen, field, 1'b0, 1'b0,
                                16'd80, 2'd0, 1'b0, 1'b0, 1'b0, 1'b1);
        end
    endtask

    task send_ls_packet_full;
        input [3:0]   pid;
        input [1:0]   kind;
        input [127:0] payload;
        input [7:0]   plen;
        input [10:0]  field;
        input         bad_crc;
        input         bad_stuff;
        input [15:0]  eop_se0_clks;
        input [1:0]   dribble_bits;
        input         extra_zero;
        input         eop_end_k;
        input         inject_se1;
        input         eop_end_se1;
        begin
            // ---- build byte list after the PID byte
            t_bytes[0] = {~pid, pid};
            t_nb       = 1;

            if (kind == 2'd0) begin
                for (t_i = 0; t_i < 16; t_i = t_i + 1)
                    if (t_i < plen)
                        t_bytes[1 + t_i] = payload[8*t_i +: 8];
                t_c16 = crc16fn(payload, plen);
                if (bad_crc) t_c16 = t_c16 ^ 16'h0001;
                t_bytes[1 + plen] = t_c16[7:0];
                t_bytes[2 + plen] = t_c16[15:8];
                t_nb = plen + 3;
            end else if (kind == 2'd1) begin
                t_bytes[1] = field[7:0];
                t_c5 = crc5fn(field);
                if (bad_crc) t_c5 = t_c5 ^ 5'h01;
                t_bytes[2] = {t_c5, field[10:8]};
                t_nb = 3;
            end

            // ---- waveform: one LS bit = 40 clocks, changes on negedge clk
            @(negedge clk);
            oe = 1'b1;
            dp = 1'b1; dm = 1'b0;       // start from idle J
            t_ln = 1'b0;                // J
            t_ones = 0;
            t_stuff_swallowed = 1'b0;

            // SYNC 0x80 LSB-first: bits 0..6 = 0, bit 7 = 1 (not stuffed)
            for (t_i = 0; t_i < 8; t_i = t_i + 1) begin
                t_raw = (t_i == 7);
                if (!t_raw) t_ln = ~t_ln;
                dp = ~t_ln; dm = t_ln;
                repeat (40) @(negedge clk);
            end

            if (inject_se1) begin
                dp = 1'b1; dm = 1'b1;   // illegal SE1
                repeat (40) @(negedge clk);
            end

            // PID + payload/CRC bytes, LSB-first, bit stuffing
            for (t_i = 0; t_i < t_nb; t_i = t_i + 1) begin
                t_by = t_bytes[t_i];
                for (t_b = 0; t_b < 8; t_b = t_b + 1) begin
                    t_raw = t_by[t_b];
                    if (t_ones == 6) begin
                        if (bad_stuff && !t_stuff_swallowed) begin
                            t_stuff_swallowed = 1'b1;
                        end else begin
                            t_ln = ~t_ln;       // stuff 0: NRZI transition
                            dp = ~t_ln; dm = t_ln;
                            repeat (40) @(negedge clk);
                            t_ones = 0;
                        end
                    end
                    if (!t_raw) t_ln = ~t_ln;
                    dp = ~t_ln; dm = t_ln;
                    repeat (40) @(negedge clk);
                    if (t_raw) t_ones = t_ones + 1;
                    else       t_ones = 0;
                end
            end

            // trailing stuff bit before EOP (USB 2.0 7.1.9)
            if (t_ones == 6 && !(bad_stuff && !t_stuff_swallowed)) begin
                t_ln = ~t_ln;
                dp = ~t_ln; dm = t_ln;
                repeat (40) @(negedge clk);
            end

            if (extra_zero) begin
                t_ln = ~t_ln;
                dp = ~t_ln; dm = t_ln;
                repeat (40) @(negedge clk);
            end

            if (dribble_bits != 2'd0) begin
                dp = ~t_ln; dm = t_ln;
                for (t_i = 0; t_i < dribble_bits; t_i = t_i + 1)
                    repeat (40) @(negedge clk);
            end

            // LS EOP: SE0 for eop_se0_clks (nominal 80), then J for 40
            // (or K / SE1 for the illegal-end tests)
            dp = 1'b0; dm = 1'b0;
            repeat (eop_se0_clks) @(negedge clk);
            if (eop_end_se1) begin
                dp = 1'b1; dm = 1'b1;
            end else if (eop_end_k) begin
                dp = 1'b0; dm = 1'b1;
            end else begin
                dp = 1'b1; dm = 1'b0;
            end
            repeat (40) @(negedge clk);

            // release the bus, LS inter-packet gap (2 bit times)
            oe = 1'b0;
            dp = 1'b0; dm = 1'b0;
            repeat (80) @(negedge clk);
        end
    endtask

    // idle-line SE0 pulse (false-EOP / glitch injection)
    task se0_pulse;
        input [15:0] clks;
        begin
            @(negedge clk);
            oe = 1'b1;
            dp = 1'b0; dm = 1'b0;
            repeat (clks) @(negedge clk);
            oe = 1'b0;
            dp = 1'b0; dm = 1'b0;
            repeat (40) @(negedge clk);
        end
    endtask

    // short illegal K pulse on an otherwise idle bus (noise / false start)
    task k_pulse;
        input [7:0] clks;
        begin
            @(negedge clk);
            oe = 1'b1;
            dp = 1'b0; dm = 1'b1;
            repeat (clks) @(negedge clk);
            oe = 1'b0;
            dp = 1'b0; dm = 1'b0;
            repeat (6) @(negedge clk);
        end
    endtask

endmodule

`default_nettype wire
