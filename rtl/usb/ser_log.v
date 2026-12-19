`default_nettype none
//============================================================================
// ser_log.v -- one-line ASCII telemetry for the serial-mode USB bring-up.
//
// Runs in the USB HID clock domain: 12 MHz usb_hid_host in LS mode, 60 MHz
// ser_fs_link/usb_host_ser in FS mode (DIV and MS_CLK follow the selected
// clock).  No multi-bit CDC: everything it prints lives there, except the PHY
// receive levels which are asynchronous single bits on purpose.  Line every
// LOG_MS ms, 115200 8N1:
//
//   SER I=<ser FSM st> E=<init errors> R=<serial active> N=<NXT samples>
//       T=<device type> C=<conerr> A=<bus activity> S=<reports>
//       K=<40-bit key mask> V=<same mask, video domain> F=<port $FE reads>
//       D=<word read on row $FD> P=<raw column pins on that read>
//       X=<1 if row $FD ever showed a key> H=<half-rows scanned>
//       Q=<column pins seen low while a row was driven>\r\n
//
// A: transitions of {rx_dp,rx_dm} since the last line -- proves the PHY is
//    really receiving something on the cable.
// S: HID reports received since the last line.
// V: hid_mask after cdc_mask (coherent 4 ms snapshot).  V=0 while K!=0 means
//    the CDC never delivers.
// F: port-$FE reads since the last line (one per access).  F=0 means the ROM
//    never reached the editor loop -- the fault is then before the keyboard.
// D/P: matrix word the CPU gets and the RAW pins on the last quiet read of row
//    $FD ("A S D F G"), so a broken merge (D differs from P) and missing
//    pull-ups (P=00) look different.  D=1F is "no key".
// X: row $FD once returned a key.
// H: which half-rows the CPU has addressed since reset; FF means it walks the
//    whole matrix (KEY-SCAN), anything less means the scan stops early.
// Q: which column pins were low while a half-row was driven, in the last 4 ms.
//    Nothing is attached to the matrix, so this must stay 00; anything else
//    means the pins are driven elsewhere on the board, and the ROM then reads
//    keys nobody pressed (it stops the scan after three, Spectrum48.asm:764).
//============================================================================

module ser_log #(
    parameter integer DIV    = 104,     // clock / 115200 (104 @12MHz, 521 @60MHz)
    parameter integer LOG_MS = 250,
    parameter integer MS_CLK = 12000    // clocks per millisecond (12000 @12MHz, 60000 @60MHz)
) (
    input  wire        clk,             // usb_hid_clk (12 MHz LS / 60 MHz FS)
    input  wire        rst,
    input  wire [3:0]  st,
    input  wire [3:0]  err,
    input  wire        ser_active,
    input  wire [7:0]  nxt_cnt,
    input  wire [1:0]  typ,
    input  wire        conerr,
    input  wire        rx_dp,
    input  wire        rx_dm,
    input  wire        report,
    input  wire [39:0] keys,
    input  wire [39:0] vid_mask,        // coherent snapshot (toggle+data)
    input  wire        fe_rd,           // pulse: one port-$FE read
    input  wire [7:0]  fe_row,          // which half-rows were scanned
    input  wire [7:0]  fe_key,          // last word read on row $FD
    input  wire [7:0]  fe_col,          // raw pins on that read
    input  wire [4:0]  pins_low,        // pins low while a row was driven
    input  wire        fe_any,          // row $FD once showed a key
    output wire        txd
);

    // ------------------------------------------------------------ counters
    // act and repc are cleared on the fire edge in the same block that counts
    // them: a second always block would give them two drivers.
    reg [1:0]  ls_q;
    reg [7:0]  act;
    reg [7:0]  repc;
    reg [7:0]  fec;                 // port-$FE reads in this interval
    reg        fire;                // one-cycle strobe every LOG_MS ms
    // fe_rd comes from kbd_probe in the 12 MHz domain: one access is a 1-clock
    // pulse there, i.e. 5 clocks wide when ser_log runs at 60 MHz (FS_USB=1).
    // Synchronise it with 2FF first, then count rising edges only; in the
    // 12 MHz LS domain a 1-clock pulse still yields exactly one event.
    reg [1:0]  fe_rd_s;
    reg        fe_rd_q;
    wire       fe_rd_sync = fe_rd_s[1];
    wire       fe_rd_ev   = fe_rd_sync && !fe_rd_q;

    always @(posedge clk) begin
        if (rst) begin
            ls_q    <= 2'b00;
            act     <= 8'd0;
            repc    <= 8'd0;
            fec     <= 8'd0;
            fe_rd_s <= 2'b00;
            fe_rd_q <= 1'b0;
        end else begin
            fe_rd_s <= {fe_rd_s[0], fe_rd};
            fe_rd_q <= fe_rd_sync;
            if (fire) begin
                // clear here, not in the latch block: one always block per register
                act  <= 8'd0;
                // a report that lands on the fire cycle belongs to the next line,
                // otherwise it is counted by neither interval
                repc <= (report && (repc != 8'hFF)) ? 8'd1 : 8'd0;
                // same convention for a port-$FE read edge on the fire cycle:
                // it belongs to the next interval as a single event
                fec  <= fe_rd_ev ? 8'd1 : 8'd0;
            end else begin
                if (ls_q != {rx_dp, rx_dm}) begin
                    ls_q <= {rx_dp, rx_dm};
                    if (act != 8'hFF) act <= act + 8'd1;
                end
                if (report && (repc != 8'hFF)) repc <= repc + 8'd1;
                if (fe_rd_ev && (fec != 8'hFF)) fec <= fec + 8'd1;
            end
        end
    end

    // ------------------------------------------------------------- period
    reg [15:0] msdiv;
    reg [15:0] tcnt;

    always @(posedge clk) begin
        if (rst) begin
            msdiv <= 16'd0;
            tcnt  <= 16'd0;
            fire  <= 1'b0;
        end else begin
            fire <= 1'b0;
            if (msdiv == MS_CLK - 1) begin
                msdiv <= 16'd0;
                if (tcnt == LOG_MS - 1) begin
                    tcnt <= 16'd0;
                    fire <= 1'b1;
                end else begin
                    tcnt <= tcnt + 16'd1;
                end
            end else begin
                msdiv <= msdiv + 16'd1;
            end
        end
    end

    // latched copy, so the line does not change while it is sent
    reg [3:0]  s_st, s_err;
    reg        s_ser, s_cerr;
    reg [7:0]  s_nxt, s_act, s_rep;
    reg [1:0]  s_typ;
    reg [39:0] s_keys;
    reg [39:0] s_vid;
    reg [7:0]  s_fec, s_fer, s_fek, s_feco, s_plow;
    reg        s_fea;

    always @(posedge clk) begin
        if (rst) begin
            s_st   <= 4'd0;
            s_err  <= 4'd0;
            s_ser  <= 1'b0;
            s_nxt  <= 8'd0;
            s_act  <= 8'd0;
            s_rep  <= 8'd0;
            s_typ  <= 2'd0;
            s_cerr <= 1'b0;
            s_keys <= 40'd0;
            s_vid  <= 40'd0;
            s_fec  <= 8'd0;
            s_fer  <= 8'd0;
            s_fek  <= 8'hFF;
            s_feco <= 8'h1F;
            s_plow <= 8'h00;
            s_fea  <= 1'b0;
        end else if (fire) begin
            s_st   <= st;
            s_err  <= err;
            s_ser  <= ser_active;
            s_nxt  <= nxt_cnt;
            s_act  <= act;
            s_rep  <= repc;
            s_typ  <= typ;
            s_cerr <= conerr;
            s_keys <= keys;
            s_vid  <= vid_mask;
            s_fec  <= fec;
            s_fer  <= fe_row;
            s_fek  <= fe_key;
            s_feco <= fe_col;
            s_plow <= {3'b000, pins_low};
            s_fea  <= fe_any;
        end
    end

    // ------------------------------------------------------ line building
    localparam integer LEN = 95;

    function [7:0] hx;
        input [3:0] v;
        begin
            hx = (v < 4'd10) ? (8'h30 + {4'd0, v}) : (8'h41 + {4'd0, v} - 8'd10);
        end
    endfunction

    function [7:0] one;
        input b;
        begin
            one = b ? 8'h31 : 8'h30;
        end
    endfunction

    function [7:0] knib;
        input [39:0] k;
        input [3:0]  i;      // 0 = most significant nibble
        begin
            case (i)
                4'd0: knib = hx(k[39:36]);
                4'd1: knib = hx(k[35:32]);
                4'd2: knib = hx(k[31:28]);
                4'd3: knib = hx(k[27:24]);
                4'd4: knib = hx(k[23:20]);
                4'd5: knib = hx(k[19:16]);
                4'd6: knib = hx(k[15:12]);
                4'd7: knib = hx(k[11:8]);
                4'd8: knib = hx(k[7:4]);
                default: knib = hx(k[3:0]);
            endcase
        end
    endfunction

    function [7:0] line_byte;
        input [7:0] idx;
        begin
            case (idx)
            8'd0:  line_byte = "S";
            8'd1:  line_byte = "E";
            8'd2:  line_byte = "R";
            8'd3:  line_byte = " ";
            8'd4:  line_byte = "I";
            8'd5:  line_byte = "=";
            8'd6:  line_byte = hx(s_st);
            8'd7:  line_byte = " ";
            8'd8:  line_byte = "E";
            8'd9:  line_byte = "=";
            8'd10: line_byte = hx(s_err);
            8'd11: line_byte = " ";
            8'd12: line_byte = "R";
            8'd13: line_byte = "=";
            8'd14: line_byte = one(s_ser);
            8'd15: line_byte = " ";
            8'd16: line_byte = "N";
            8'd17: line_byte = "=";
            8'd18: line_byte = hx(s_nxt[7:4]);
            8'd19: line_byte = hx(s_nxt[3:0]);
            8'd20: line_byte = " ";
            8'd21: line_byte = "T";
            8'd22: line_byte = "=";
            8'd23: line_byte = hx({2'b00, s_typ});
            8'd24: line_byte = " ";
            8'd25: line_byte = "C";
            8'd26: line_byte = "=";
            8'd27: line_byte = one(s_cerr);
            8'd28: line_byte = " ";
            8'd29: line_byte = "A";
            8'd30: line_byte = "=";
            8'd31: line_byte = hx(s_act[7:4]);
            8'd32: line_byte = hx(s_act[3:0]);
            8'd33: line_byte = " ";
            8'd34: line_byte = "S";
            8'd35: line_byte = "=";
            8'd36: line_byte = hx(s_rep[7:4]);
            8'd37: line_byte = hx(s_rep[3:0]);
            8'd38: line_byte = " ";
            8'd39: line_byte = "K";
            8'd40: line_byte = "=";
            8'd41: line_byte = knib(s_keys, 4'd0);
            8'd42: line_byte = knib(s_keys, 4'd1);
            8'd43: line_byte = knib(s_keys, 4'd2);
            8'd44: line_byte = knib(s_keys, 4'd3);
            8'd45: line_byte = knib(s_keys, 4'd4);
            8'd46: line_byte = knib(s_keys, 4'd5);
            8'd47: line_byte = knib(s_keys, 4'd6);
            8'd48: line_byte = knib(s_keys, 4'd7);
            8'd49: line_byte = knib(s_keys, 4'd8);
            8'd50: line_byte = knib(s_keys, 4'd9);
            8'd51: line_byte = " ";
            8'd52: line_byte = "V";
            8'd53: line_byte = "=";
            8'd54: line_byte = knib(s_vid, 4'd0);
            8'd55: line_byte = knib(s_vid, 4'd1);
            8'd56: line_byte = knib(s_vid, 4'd2);
            8'd57: line_byte = knib(s_vid, 4'd3);
            8'd58: line_byte = knib(s_vid, 4'd4);
            8'd59: line_byte = knib(s_vid, 4'd5);
            8'd60: line_byte = knib(s_vid, 4'd6);
            8'd61: line_byte = knib(s_vid, 4'd7);
            8'd62: line_byte = knib(s_vid, 4'd8);
            8'd63: line_byte = knib(s_vid, 4'd9);
            8'd64: line_byte = " ";
            8'd65: line_byte = "F";
            8'd66: line_byte = "=";
            8'd67: line_byte = hx(s_fec[7:4]);
            8'd68: line_byte = hx(s_fec[3:0]);
            8'd69: line_byte = " ";
            8'd70: line_byte = "D";
            8'd71: line_byte = "=";
            8'd72: line_byte = hx(s_fek[7:4]);
            8'd73: line_byte = hx(s_fek[3:0]);
            8'd74: line_byte = " ";
            8'd75: line_byte = "P";
            8'd76: line_byte = "=";
            8'd77: line_byte = hx(s_feco[7:4]);
            8'd78: line_byte = hx(s_feco[3:0]);
            8'd79: line_byte = " ";
            8'd80: line_byte = "X";
            8'd81: line_byte = "=";
            8'd82: line_byte = one(s_fea);
            8'd83: line_byte = " ";
            8'd84: line_byte = "H";
            8'd85: line_byte = "=";
            8'd86: line_byte = hx(s_fer[7:4]);
            8'd87: line_byte = hx(s_fer[3:0]);
            8'd88: line_byte = " ";
            8'd89: line_byte = "Q";
            8'd90: line_byte = "=";
            8'd91: line_byte = hx(s_plow[7:4]);
            8'd92: line_byte = hx(s_plow[3:0]);
            8'd93: line_byte = 8'h0D;
            8'd94: line_byte = 8'h0A;
            default: line_byte = 8'h00;
            endcase
        end
    endfunction

    // ------------------------------------------------------------ send FSM
    // 0 idle, 1 pulse send, 2 wait for the transmitter to start, 3 wait for it
    // to finish.  Two wait states, because busy rises one clock after send.
    localparam [1:0] S_IDLE = 2'd0, S_GO = 2'd1, S_RUN = 2'd2, S_DRAIN = 2'd3;

    reg [1:0] sf;
    reg [7:0] idx;
    reg       send_q;
    wire      tx_busy;

    always @(posedge clk) begin
        if (rst) begin
            sf     <= S_IDLE;
            idx    <= 8'd0;
            send_q <= 1'b0;
        end else begin
            send_q <= 1'b0;
            case (sf)
            S_IDLE: if (fire) begin
                idx <= 8'd0;
                sf  <= S_GO;
            end
            S_GO: begin
                send_q <= 1'b1;
                sf     <= S_RUN;
            end
            S_RUN: if (tx_busy) sf <= S_DRAIN;
            S_DRAIN: if (!tx_busy) begin
                if (idx == LEN - 1) sf <= S_IDLE;
                else begin
                    idx <= idx + 8'd1;
                    sf  <= S_GO;
                end
            end
            default: sf <= S_IDLE;
            endcase
        end
    end

    uart_tx #(.DIV(DIV)) u_tx (
        .clk  (clk),
        .rst  (rst),
        .data (line_byte(idx)),
        .send (send_q),
        .txd  (txd),
        .busy (tx_busy)
    );

endmodule

`default_nettype wire
