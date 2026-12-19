`default_nettype none
//============================================================================
// usb_log.v -- ASCII telemetry for USB bring-up, out of the FPGA UART pin.
//
// Runs in the ulpi_clk (60 MHz) domain on purpose: every value it prints is
// already in that domain (sequencer state, linestate, PHY product ID), so no
// multi-bit CDC is needed and the log cannot lie because of a synchroniser.
//
// Line every LOG_MS milliseconds (fields in the order they are emitted):
//   PHY=<pid hi><pid lo> PST=<pst hex> LS=<linestate> OK=<ok> K=<mask hex>
//   C=<ctl_fsm hex> S=<sie state> L=<link state> G=<reg helper> P=<reg pending>
//   D=<DIR> N=<NXT> B=<bus hex> T=<rxcnt> SC=<scratch> RS=<sie result>
//   RP=<last PID> RL=<last len> AB=<aborts> RB=<FC readback 0x04>
//   RG=<OTG readback 0x08> RE=<retry counter> LK=<pins> RA=<RxActive events>
//   XE=<RxError events> TX=<accepted TX> EO=<EOP reports> VB=<VBUS>\r\n
// e.g.
//   PHY=B954 PST=09 LS=1 OK=0 K=00 C=0 S=0 L=0 G=0 P=0 D=0 N=0 B=00 T=00
//   SC=00 RS=00 RP=00 RL=00 AB=00 RB=00 RG=00 RE=00 LK=0 RA=0 XE=0 TX=0
//   EO=0 VB=0   (written as one 147-byte line)
//   PHY=B954 PST=08 LS=1 OK=1 K=00 ...   RUN, keyboard configured
//   PHY=0000 PST=0F LS=0 OK=0 K=00 ...   ULPI link never answered a read
//
// PID 0x0000/0x00FF means the register read timed out (link/pads/clock dead).
//============================================================================

module usb_log #(
    parameter integer DIV    = 521,      // 60 MHz / 115200
    parameter integer LOG_MS = 60        // ms between lines
) (
    input  wire        clk,              // ulpi_clk, 60 MHz
    input  wire        rst_n,            // active low, async (ulpi_rst_n)
    input  wire [5:0]  pst,
    input  wire [1:0]  linestate,
    input  wire [1:0]  phy_vbus,         // last RxCmd VBUS[1:0]
    input  wire [7:0]  pid_lo,
    input  wire [7:0]  pid_hi,
    input  wire        ok,
    input  wire [39:0] keys,
    input  wire [7:0]  rxcmd,            // last ULPI RxCmd byte
    input  wire [7:0]  phy_bus,          // live ULPI data bus
    input  wire        phy_nxt,          // live ULPI NXT
    input  wire [7:0]  phy_rxcnt,        // RxCmd byte counter
    input  wire [3:0]  dbg_ctl,          // control engine state (4 bits)
    input  wire [2:0]  dbg_sie,          // SIE state
    input  wire [2:0]  dbg_link,         // ULPI link state
    input  wire [1:0]  dbg_g,            // ULPI register helper state
    input  wire        dbg_rp,           // link has a register request pending
    input  wire        dbg_dir,          // ULPI DIR pin (PHY owns the bus)
    input  wire [7:0]  reg_fc,           // FuncControl readback  (0x04)
    input  wire [7:0]  reg_otg,          // OTGControl readback   (0x08)
    input  wire [3:0]  reg_err,          // register reads that timed out
    input  wire [7:0]  scratch,          // scratch reg 0x16 round-trip
    input  wire [1:0]  sres,             // SIE result of the last transaction
    input  wire [7:0]  reg_ok,           // register accesses that completed without error
    input  wire [3:0]  rlen,             // its payload length
    input  wire [7:0]  abrt,             // transaction aborts
    input  wire [3:0]  ev_ra,            // RxActive events during control xfer
    input  wire [3:0]  ev_re,            // RxError events during control xfer
    input  wire [3:0]  ev_tx,
    input  wire [3:0]  ev_eop,
    input  wire [2:0]  pins,             // {rst_n, tmds_lock, ulpi_rst_n}
    output wire        txd
);

    // The rest of the design (and zx_top's wiring) uses active-low reset.
    // The counters/FSM below keep the usual active-high convention, so invert
    // here once instead of at every call site.
    wire rst = ~rst_n;

    // ------------------------------------------------------------- hex digit
    function [7:0] hexc;
        input [3:0] v;
        begin
            hexc = (v < 4'd10) ? (8'h30 + {4'd0, v}) : (8'h37 + {4'd0, v});
        end
    endfunction

    // ------------------------------------------------------------- line build
    // "PHY=xxxx PST=yy LS=z OK=n K=hh C=x S=x L=x G=x P=x D=x N=x B=hh T=hh
    //  SC=hh RS=hh RP=hh RL=hh AB=hh RB=hh RG=hh RE=h LK=h RA=h XE=h TX=h EO=h
    //  VB=h\r\n" -- see the header comment for the full field order.
    // A function is used instead of a memory + always@* so that Icarus (which
    // rejects combinational writes to big memories) and Gowin both accept it.
    localparam integer LEN = 147;

    function [7:0] line_byte;
        input [7:0] idx;
        begin
            case (idx)
            7'd0:  line_byte = "P";
            7'd1:  line_byte = "H";
            7'd2:  line_byte = "Y";
            7'd3:  line_byte = "=";
            7'd4:  line_byte = hexc(pid_hi[7:4]);
            7'd5:  line_byte = hexc(pid_hi[3:0]);
            7'd6:  line_byte = hexc(pid_lo[7:4]);
            7'd7:  line_byte = hexc(pid_lo[3:0]);
            7'd8:  line_byte = " ";
            7'd9:  line_byte = "P";
            7'd10: line_byte = "S";
            7'd11: line_byte = "T";
            7'd12: line_byte = "=";
            7'd13: line_byte = hexc({2'b00, pst[5:4]});
            7'd14: line_byte = hexc(pst[3:0]);
            7'd15: line_byte = " ";
            7'd16: line_byte = "L";
            7'd17: line_byte = "S";
            7'd18: line_byte = "=";
            7'd19: line_byte = 8'h30 + {6'd0, linestate};
            7'd20: line_byte = " ";
            7'd21: line_byte = "O";
            7'd22: line_byte = "K";
            7'd23: line_byte = "=";
            7'd24: line_byte = ok ? "1" : "0";
            7'd25: line_byte = " ";
            7'd26: line_byte = "K";
            7'd27: line_byte = "=";
            7'd28: line_byte = hexc(keys[7:4]);
            7'd29: line_byte = hexc(keys[3:0]);
            7'd30: line_byte = " ";
            7'd31: line_byte = "C";
            7'd32: line_byte = "=";
            7'd33: line_byte = hexc(dbg_ctl);
            7'd34: line_byte = " ";
            7'd35: line_byte = "S";
            7'd36: line_byte = "=";
            7'd37: line_byte = hexc({1'b0, dbg_sie});
            7'd38: line_byte = " ";
            7'd39: line_byte = "L";
            7'd40: line_byte = "=";
            7'd41: line_byte = hexc({1'b0, dbg_link});
            7'd42: line_byte = " ";
            7'd43: line_byte = "G";
            7'd44: line_byte = "=";
            7'd45: line_byte = hexc({2'b0, dbg_g});
            7'd46: line_byte = " ";
            7'd47: line_byte = "P";
            7'd48: line_byte = "=";
            7'd49: line_byte = dbg_rp ? "1" : "0";
            7'd50: line_byte = " ";
            7'd51: line_byte = "D";
            7'd52: line_byte = "=";
            7'd53: line_byte = dbg_dir ? "1" : "0";
            7'd54: line_byte = " ";
            7'd55: line_byte = "N";
            7'd56: line_byte = "=";
            7'd57: line_byte = phy_nxt ? "1" : "0";
            7'd58: line_byte = " ";
            7'd59: line_byte = "B";
            7'd60: line_byte = "=";
            7'd61: line_byte = hexc(phy_bus[7:4]);
            7'd62: line_byte = hexc(phy_bus[3:0]);
            7'd63: line_byte = " ";
            7'd64: line_byte = "T";
            7'd65: line_byte = "=";
            7'd66: line_byte = hexc(phy_rxcnt[7:4]);
            7'd67: line_byte = hexc(phy_rxcnt[3:0]);
            // SC bit field (no new bytes, layout unchanged):
            //   SC[7]=1  the PHY read FuncControl back as 0x40, i.e. it accepted
            //            the HS row and the write went through.  A register
            //            round-trip only, NOT a measurement of SE0 on the bus.
            //   SC[6]=1  FC readback after the speed write == the value written
            //   SC[5]=1  SE0 (LINESTATE=00) was seen at least once during the
            //            50 ms hold: the bus reset really reached DP/DM
            //   SC[4]=1  idle J (LINESTATE=10) was seen during the same hold
            //   SC[3]=1  the FC=0x40 write itself reported an error (r_err)
            //   SC[2]=1  the FC=0x46 (LS) write itself reported an error
            //   SC[1:0]  Linestate after the reset; overwritten on every later
            //            port re-probe as well
            // Diagnostic mapping on the second half of the line (same bytes):
            //   RP = register accesses that completed without error (0x00 = none)
            //   RL = OR of every ULPI data byte seen while DIR was high
            //   RA = NXT-high cycles in this 60 ms window (0 = NXT never asserted)
            //   XE = longest DIR-high run, cycles (0xF = >= 15 clocks)
            //   AB = transaction aborts, RS = SIE result, RE = register errors
            //   RB = raw FuncControl readback at the last reset attempt.
            7'd68: line_byte = " ";
            7'd69: line_byte = "S";
            7'd70: line_byte = "C";
            7'd71: line_byte = "=";
            7'd72: line_byte = hexc(scratch[7:4]);
            7'd73: line_byte = hexc(scratch[3:0]);
            7'd74: line_byte = " ";
            7'd75: line_byte = "R";
            7'd76: line_byte = "S";
            7'd77: line_byte = "=";
            7'd78: line_byte = hexc(4'd0);
            7'd79: line_byte = hexc({2'b00, sres});
            7'd80: line_byte = " ";
            7'd81: line_byte = "R";
            7'd82: line_byte = "P";
            7'd83: line_byte = "=";
            7'd84: line_byte = hexc(s_ok[7:4]);
            7'd85: line_byte = hexc(s_ok[3:0]);
            7'd86: line_byte = " ";
            7'd87: line_byte = "R";
            7'd88: line_byte = "L";
            7'd89: line_byte = "=";
            7'd90: line_byte = hexc(s_dor[7:4]);
            7'd91: line_byte = hexc(s_dor[3:0]);
            7'd92: line_byte = " ";
            7'd93: line_byte = "A";
            7'd94: line_byte = "B";
            7'd95: line_byte = "=";
            7'd96: line_byte = hexc(abrt[7:4]);
            7'd97: line_byte = hexc(abrt[3:0]);
            7'd98: line_byte = " ";
            7'd99: line_byte = "R";
            7'd100: line_byte = "B";
            7'd101: line_byte = "=";
            7'd102: line_byte = hexc(reg_fc[7:4]);
            7'd103: line_byte = hexc(reg_fc[3:0]);
            7'd104: line_byte = " ";
            7'd105: line_byte = "R";
            7'd106: line_byte = "G";
            7'd107: line_byte = "=";
            7'd108: line_byte = hexc(reg_otg[7:4]);
            7'd109: line_byte = hexc(reg_otg[3:0]);
            7'd110: line_byte = " ";
            7'd111: line_byte = "R";
            7'd112: line_byte = "E";
            7'd113: line_byte = "=";
            7'd114: line_byte = hexc(reg_err);
            7'd115: line_byte = " ";
            7'd116: line_byte = "L";
            7'd117: line_byte = "K";
            7'd118: line_byte = "=";
             8'd119: line_byte = hexc({1'b0, pins});
             8'd120: line_byte = " ";
             8'd121: line_byte = "R";
             8'd122: line_byte = "A";
             8'd123: line_byte = "=";
             8'd124: line_byte = hexc(s_ncy);
             8'd125: line_byte = " ";
             8'd126: line_byte = "X";
             8'd127: line_byte = "E";
             8'd128: line_byte = "=";
             8'd129: line_byte = hexc((s_dwmax[7:4] != 4'h0) ? 4'hF : s_dwmax[3:0]);
              8'd130: line_byte = " ";
              8'd131: line_byte = "T";
              8'd132: line_byte = "X";
              8'd133: line_byte = "=";
              8'd134: line_byte = hexc(ev_tx);
              8'd135: line_byte = " ";
              8'd136: line_byte = "E";
              8'd137: line_byte = "O";
              8'd138: line_byte = "=";
              8'd139: line_byte = hexc(ev_eop);
              8'd140: line_byte = " ";
              8'd141: line_byte = "V";
              8'd142: line_byte = "B";
              8'd143: line_byte = "=";
              8'd144: line_byte = hexc({2'b00, phy_vbus});
              8'd145: line_byte = 8'h0D;   // \r
              8'd146: line_byte = 8'h0A;   // \n
            default: line_byte = 8'h3F;   // '?' for an out-of-range index
            endcase
        end
    endfunction

    // ------------------------------------------- DIR / bus activity counters
    // Measured over one log period: how often DIR rises, how long it stays
    // high, and what the data bus looks like while it does (OR and AND of
    // every byte sampled with DIR high).
    reg [7:0]  dcnt;        // DIR rising edges (saturating)
    reg [7:0]  dwrun;       // current DIR-high run, cycles (saturating)
    reg [7:0]  dwmax;       // longest run seen
    reg [13:0] dhcy;        // total DIR-high cycles
    reg [7:0]  dor, dand;   // OR / AND of bus bytes seen while DIR high
    reg [3:0]  ncy;         // NXT-high cycles per period (saturating)
    reg        dprev;

    // latched copy, so the line stays stable while it is transmitted
    reg [7:0]  s_dcnt, s_dwmax, s_dhcnt, s_dor, s_dand, s_ok;
    reg [3:0]  s_ncy;

    always @(posedge clk) begin
        if (rst) begin
            dcnt <= 8'd0; dwrun <= 8'd0; dwmax <= 8'd0; dhcy <= 14'd0;
            dor <= 8'h00; dand <= 8'hFF; dprev <= 1'b0; ncy <= 4'd0;
            s_dcnt <= 8'd0; s_dwmax <= 8'd0; s_dhcnt <= 8'd0;
            s_dor <= 8'h00; s_dand <= 8'hFF; s_ok <= 8'd0; s_ncy <= 4'd0;
        end else if (fire) begin
            s_dcnt  <= dcnt;
            s_dwmax <= dwmax;
            s_dhcnt <= (dhcy[13:12] != 2'b00) ? 8'hFF : dhcy[11:4];
            s_dor   <= dor;
            s_dand  <= dand;
            s_ok    <= reg_ok;
            s_ncy   <= ncy;
            dcnt <= 8'd0; dwmax <= 8'd0; dhcy <= 14'd0;
            dor  <= 8'h00; dand <= 8'hFF; ncy <= 4'd0;
        end else begin
            dprev <= dbg_dir;
            if (phy_nxt && ncy != 4'hF) ncy <= ncy + 4'd1;
            if (dbg_dir) begin
                if (!dprev && (dcnt != 8'hFF)) dcnt <= dcnt + 8'd1;
                if (dwrun != 8'hFF) begin
                    dwrun <= dwrun + 8'd1;
                    if ((dwrun + 8'd1) > dwmax) dwmax <= dwrun + 8'd1;
                end
                dhcy <= dhcy + 14'd1;
                dor  <= dor | phy_bus;
                dand <= dand & phy_bus;
            end else begin
                dwrun <= 8'd0;
            end
        end
    end

    // ------------------------------------------------------------- period
    localparam integer MS_CLK = 60000;   // 1 ms at 60 MHz
    reg [19:0] msdiv;
    reg [15:0] tcnt;
    reg        fire;

    always @(posedge clk) begin
        if (rst) begin
            msdiv <= 20'd0;
            tcnt  <= 16'd0;
            fire  <= 1'b0;
        end else begin
            fire <= 1'b0;
            if (msdiv == MS_CLK - 1) begin
                msdiv <= 20'd0;
                if (tcnt == LOG_MS - 1) begin
                    tcnt <= 16'd0;
                    fire <= 1'b1;
                end else begin
                    tcnt <= tcnt + 16'd1;
                end
            end else begin
                msdiv <= msdiv + 20'd1;
            end
        end
    end

    // ------------------------------------------------------------- send FSM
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
