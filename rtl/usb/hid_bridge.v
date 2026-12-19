`default_nettype none
//============================================================================
// hid_bridge.v -- usb_hid_host boot report -> hid_kbd -> ZX matrix mask.
//
// Replaces the report path of the old usb_host: a report pulse from the
// selected host (12 MHz usb_hid_host in LS mode, 60 MHz usb_host_ser in FS
// mode), four usage codes and the modifier byte are packed into the 8-byte
// boot report that hid_kbd.v already understands, and the resulting mask is
// handed to the 25.2 MHz video domain through the same toggle/handshake as
// before (cdc_mask).
//============================================================================

module hid_bridge (
    input  wire        clk,          // usb_hid_clk: 12 MHz LS / 60 MHz FS
    input  wire        rst,          // active high
    input  wire        report,       // one-cycle pulse after a report
    input  wire [7:0]  mods,         // boot keyboard modifier byte
    input  wire [7:0]  k1, k2, k3, k4,
    input  wire [1:0]  typ,          // 0 = nothing connected (device type)
    output reg  [39:0] hid_mask,
    output reg         hid_mask_v,
    input  wire        hid_mask_ack
);

    // byte0 modifiers, byte1 reserved, bytes 2..5 the keys, 6..7 unused
    reg [63:0] rep_q;
    reg        rep_q_v;
    reg        rep_d;

    wire shift_m = rep_q[1] | rep_q[5];
    wire ctrl_m  = rep_q[0] | rep_q[4];
    wire cl_key  = (rep_q[23:16] == 8'h39) | (rep_q[31:24] == 8'h39) |
                   (rep_q[39:32] == 8'h39) | (rep_q[47:40] == 8'h39);

    reg         caps_lock, cl_prev, pend;
    reg  [1:0]  typ_r;
    wire [39:0] kb_mask;

    // A keyboard yanked out with a key held never sends an empty report, so the
    // only "release" we can see is the device type falling back to 0.
    wire disc = (typ_r != 2'd0) && (typ == 2'd0);

    // Only a keyboard produces a ZX key mask.  A mouse / gamepad report, or a
    // disconnect, must publish an empty mask -- otherwise a report from a
    // mouse would republish the stale keyboard keys held in rep_q.
    wire        kbd      = (typ == 2'd1);

    hid_kbd u_hid (
        .clk       (clk),
        .rst       (rst),
        .rep_valid (rep_q_v),
        .rep       (rep_q),
        .shift     (shift_m),
        .ctrl      (ctrl_m),
        .caps_lock (caps_lock),
        .key_mask  (kb_mask)
    );

    wire [39:0] mask_out = kbd ? kb_mask : 40'd0;
    wire        pub      = rep_d | disc;

    always @(posedge clk) begin
        if (rst) begin
            rep_q      <= 64'd0;
            rep_q_v    <= 1'b0;
            rep_d      <= 1'b0;
            caps_lock  <= 1'b0;
            cl_prev    <= 1'b0;
            pend       <= 1'b0;
            typ_r      <= 2'd0;
            hid_mask   <= 40'd0;
            hid_mask_v <= 1'b0;
        end else begin
            rep_q_v <= report;
            rep_d   <= rep_q_v;         // rep_q and rep_q_v are valid here
            typ_r   <= typ;
            if (report)
                rep_q <= {16'h0000, k4, k3, k2, k1, 8'h00, mods};

            if (rep_q_v) begin
                if (cl_key && !cl_prev) caps_lock <= ~caps_lock;
                cl_prev <= cl_key;
            end
            // Keyboard type lost (LS disconnect clears typ to 0; port
            // changes may also drop typ==1): release the Caps edge detector
            // without changing the sticky caps_lock state.
            if ((typ_r == 2'd1) && (typ != 2'd1))
                cl_prev <= 1'b0;

            if (pub) pend <= 1'b1;
            if (pend && (hid_mask_v == hid_mask_ack)) begin
                hid_mask   <= mask_out;
                hid_mask_v <= ~hid_mask_v;
                pend       <= 1'b0;
            end
        end
    end

endmodule

`default_nettype wire
