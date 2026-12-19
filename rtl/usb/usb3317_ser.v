`default_nettype none
//============================================================================
// usb3317_ser.v -- USB3317 bring-up and 6-pin FS/LS serial-mode pad mux.
//
// Phase 1, ULPI (synchronous, same clock as the old usb_host -- the inverted
// CLKOUT, so the link drives half a cycle before the PHY samples):
//   0A <- 06   OTG Control    DpPulldown + DmPulldown (default value, written
//                             anyway so the state does not depend on the PHY
//                             power-up defaults)
//   04 <- 46   Function Ctl   Table 5-1 "Host low Speed":
//                             XcvrSelect=10, TermSelect=1, OpMode=00, SuspendM=1
//                             (FUNC_CTL parameter: 45h = FS Host, XcvrSel=01)
//   07 <- 09   Interface Ctl  6-pin FsLsSerialMode=1 (bit0) and
//                             ClockSuspendM=1 (bit3).  Without bit3 the PHY
//                             stops the 60 MHz CLKOUT and with it every clock
//                             of the USB block.
//
// Phase 2, serial (Table 6-6): the PHY asserts DIR and redefines the bus.
//   DATA[0] tx_enable, DATA[1] tx_data, DATA[2] tx_se0  -> link drives
//   DATA[3] interrupt, DATA[4] rx_dp, DATA[5] rx_dm, DATA[6] rx_rcv <- PHY
//   STP must stay low: asserting it is the only way back to ULPI.
//
// Register write timing (datasheet 6.2.1, Figure 6-3): TXD CMD at T0, the PHY
// raises NXT at T2, the link puts the data byte on the bus for T3, at T4 it
// drives ULPI Idle plus STP, at T5 the PHY latches the byte and drops NXT.
// Everything here is clocked on the falling edge of CLKOUT, i.e. one FSM step
// per PHY sampling point.
//============================================================================

module usb3317_ser #(
    parameter [15:0] WAIT100US = 16'd6000,   // 100 us at 60 MHz
    parameter [7:0]  BYTE_TO   = 8'd250,     // ~4.2 us per NXT wait
    parameter [2:0]  GAP_C     = 3'd7,       // idle clocks between transactions
    parameter [15:0] SERW_TO   = 16'd60000,  // 1 ms to see DIR after the IF write
    parameter [19:0] FAIL_TO   = 20'd600000, // 10 ms pause before a full retry
    // Function Control (0x04) written during bring-up.
    //   8'h46 = Host low speed (XcvrSel=10, Term=1) -- default, unchanged
    //   8'h45 = FS Host (XcvrSel=01, Term=1, Table 5-1) for M9 G1 / usb_host_ser
    parameter [7:0]  FUNC_CTL  = 8'h46
) (
    input  wire       clk,          // 60 MHz, ULPI clock (~CLKOUT)
    input  wire       rst_n,        // synchronous, active low

    // ---- ULPI pads ------------------------------------------------------
    input  wire       dir_i,
    input  wire       nxt_i,
    input  wire [7:0] data_i,
    output wire [7:0] data_o,       // byte to drive during phase 1
    output wire       data_oe_all,  // drive DATA[7:0] (register transactions)
    output wire [2:0] ser_o,        // DATA[2:0] in serial mode
    output wire       ser_oe,       // drive DATA[2:0] in serial mode
    output wire       stp_o,

    // ---- serial side, Table 6-6 ----------------------------------------
    input  wire       tx_en,        // link wants to drive DP/DM
    input  wire       tx_data,      // DP level while tx_en (DM is the inverse)
    input  wire       tx_dm,        // DM level while tx_en, used for SE0 only
    output wire       rx_dp,        // DATA[4]
    output wire       rx_dm,        // DATA[5]
    output wire       rx_rcv,       // DATA[6]
    output wire       phy_irq,      // DATA[3]

    // ---- status ---------------------------------------------------------
    output reg  [3:0] st,           // FSM state
    output reg  [3:0] err,          // failed handshake steps, sticky
    output wire       ser_active,   // 1 = PHY is in 6-pin serial mode
    output reg  [7:0] nxt_cnt       // NXT-high samples seen (saturating)
);

    // ------------------------------------------------------------- FSM
    localparam [3:0] S_WAIT = 4'd0,     // 100 us after RESETB, DIR low
                     S_CMD  = 4'd1,     // TXD CMD on the bus, wait NXT
                     S_DATA = 4'd2,     // register data on the bus, wait NXT
                     S_STP  = 4'd3,     // ULPI Idle + STP for one clock
                     S_GAP  = 4'd4,     // release the bus, settle, next step
                     S_SERW = 4'd5,     // wait for DIR, the PHY is switching
                     S_SER  = 4'd6,     // serial mode, drive DATA[2:0]
                     S_FAIL = 4'd7;     // init failed, pause and start over

    reg [1:0]  ri;              // register index 0..2
    reg [2:0]  rtry;            // retries of the current register
    reg        wfail;           // last transaction failed
    reg [15:0] wcnt;            // wait / gap counter
    reg [7:0]  tcnt;            // NXT timeout
    reg [19:0] fcnt;            // fail pause
    reg [7:0]  serw_hi;         // consecutive DIR-high clocks while waiting

    // --------------------------------------------------- register sequence
    reg [5:0] raddr;
    reg [7:0] rdata;
    always @(*) begin
        case (ri)
            2'd0: begin raddr = 6'h0A; rdata = 8'h06; end   // OTG Control
            2'd1: begin raddr = 6'h04; rdata = FUNC_CTL; end  // Function Control
            default: begin raddr = 6'h07; rdata = 8'h09; end // Interface Control
        endcase
    end

    wire [7:0] cmd_byte = {2'b10, raddr};      // immediate register write

    // ------------------------------------------------------- bus driving
    reg [7:0] drv_byte;
    reg       drv_en;
    always @(*) begin
        // When the link owns the bus the ULPI transport wants it *driven*, not
        // floated: 00h is the Idle/NOOP byte (datasheet 6.2.1).  Only in serial
        // mode do the pads leave the link's hands (DATA[2:0] via ser_oe, the
        // rest belong to the PHY).
        drv_en   = 1'b1;
        drv_byte = 8'h00;
        case (st)
            S_CMD:  drv_byte = cmd_byte;
            S_DATA: drv_byte = rdata;
            S_SER:  begin drv_en = 1'b0; drv_byte = 8'h00; end
            default: ;                 // Idle 00h: WAIT/STP/GAP/SERW/FAIL
        endcase
    end

    assign data_o      = drv_byte;
    assign data_oe_all = drv_en & ~dir_i;

    // tx_enable / tx_data / tx_se0 (Table 6-6); SE0 only while transmitting
    assign ser_o[0] = tx_en;
    assign ser_o[1] = tx_data;
    assign ser_o[2] = tx_en & ~tx_data & ~tx_dm;
    assign ser_oe   = (st == S_SER);

    assign stp_o    = (st == S_STP);

    assign ser_active = (st == S_SER);

    // PHY outputs while in serial mode
    assign rx_dp   = data_i[4];
    assign rx_dm   = data_i[5];
    assign rx_rcv  = data_i[6];
    assign phy_irq = data_i[3];

    // ------------------------------------------------------------- FSM
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            st      <= S_WAIT;
            err     <= 4'd0;
            ri      <= 2'd0;
            rtry    <= 3'd0;
            wfail   <= 1'b0;
            wcnt    <= 16'd0;
            tcnt    <= 8'd0;
            fcnt    <= 20'd0;
            nxt_cnt <= 8'd0;
            serw_hi <= 8'd0;
        end else begin
            if (nxt_i && (nxt_cnt != 8'hFF))
                nxt_cnt <= nxt_cnt + 8'd1;

            case (st)
            // ---------------------------------------------- power-up wait
            S_WAIT: begin
                if (dir_i) begin
                    wcnt <= 16'd0;              // still a PHY RxCmd
                end else if (wcnt == WAIT100US - 16'd1) begin
                    wcnt <= 16'd0;
                    ri   <= 2'd0;
                    rtry <= 3'd0;
                    st   <= S_CMD;
                end else begin
                    wcnt <= wcnt + 16'd1;
                end
            end

            // --------------------------------------- register write, CMD
            S_CMD: begin
                if (dir_i) begin                // bus lost to an RxCmd
                    st   <= S_GAP;
                    wcnt <= 16'd0;
                    wfail <= 1'b1;
                    tcnt <= 8'd0;
                end else if (nxt_i) begin
                    tcnt <= 8'd0;
                    st   <= S_DATA;
                end else if (tcnt == BYTE_TO) begin
                    if (err != 4'hF) err <= err + 4'd1;
                    tcnt  <= 8'd0;
                    wfail <= 1'b1;
                    st    <= S_STP;             // orderly abort, STP still driven
                    wcnt  <= 16'd0;
                end else begin
                    tcnt <= tcnt + 8'd1;
                end
            end

            // -------------------------------------- register write, DATA
            S_DATA: begin
                if (dir_i) begin
                    if (err != 4'hF) err <= err + 4'd1;
                    st   <= S_GAP;
                    wcnt <= 16'd0;
                    wfail <= 1'b1;
                    tcnt <= 8'd0;
                end else if (nxt_i) begin
                    tcnt  <= 8'd0;
                    wfail <= 1'b0;
                    st    <= S_STP;
                end else if (tcnt == BYTE_TO) begin
                    if (err != 4'hF) err <= err + 4'd1;
                    tcnt  <= 8'd0;
                    wfail <= 1'b1;
                    st    <= S_STP;             // orderly abort, STP still driven
                    wcnt  <= 16'd0;
                end else begin
                    tcnt <= tcnt + 8'd1;
                end
            end

            // ------------------------------------------- end of transfer
            S_STP: begin
                wcnt <= 16'd0;
                // DIR during our STP pulse means the PHY took the bus for an
                // RxCmd instead of latching the byte.  For the middle registers
                // that is a failed write, so retry it.  For the Interface
                // Control write (ri == 2) DIR rose *because* the PHY acted on
                // that very write and switched to serial mode, so it counts as
                // success and S_SERW will complete the hand-off.
                if (dir_i && (ri != 2'd2)) begin
                    if (err != 4'hF) err <= err + 4'd1;
                    wfail <= 1'b1;
                end
                st <= S_GAP;
            end

            // ------------------------------------- settle, next / retry
            S_GAP: begin
                if (wcnt == {13'd0, GAP_C}) begin
                    wcnt <= 16'd0;
                    if (wfail) begin
                        if (rtry == 3'd7) begin
                            // give up: restart the whole sequence
                            ri    <= 2'd0;
                            rtry  <= 3'd0;
                            fcnt  <= 20'd0;
                            st    <= S_FAIL;
                        end else begin
                            rtry <= rtry + 3'd1;
                            st   <= S_CMD;
                        end
                    end else if (ri == 2'd2) begin
                        rtry <= 3'd0;
                        st   <= S_SERW;
                    end else begin
                        ri   <= ri + 2'd1;
                        rtry <= 3'd0;
                        st   <= S_CMD;
                    end
                end else begin
                    wcnt <= wcnt + 16'd1;
                end
            end

            // -------------------------------------- wait for serial entry
            S_SERW: begin
                // The PHY asserts DIR and keeps it high for the whole serial
                // mode (datasheet 6.3), while a normal RxCmd only pulses DIR.
                // Require DIR high for 64 consecutive clocks before committing,
                // so a stray RxCmd when the Interface-Control write did not
                // take cannot masquerade as serial entry and make the FPGA
                // fight the PHY for DATA[2:0].
                if (dir_i) begin
                    if (serw_hi == 8'd63)
                        st <= S_SER;
                    else
                        serw_hi <= serw_hi + 8'd1;
                end else begin
                    serw_hi <= 8'd0;
                    if (wcnt == SERW_TO - 16'd1) begin
                        if (err != 4'hF) err <= err + 4'd1;
                        fcnt <= 20'd0;
                        st   <= S_FAIL;
                    end else begin
                        wcnt <= wcnt + 16'd1;
                    end
                end
            end

            // ------------------------------------------- serial mode
            S_SER: begin
                // nothing to do: the pads are driven combinationally from
                // tx_en / tx_data / tx_dm, STP stays low.  A PHY reset pulls
                // rst_n low and restarts the FSM.
                wcnt <= 16'd0;
            end

            // ---------------------------------------- fail: pause, retry
            S_FAIL: begin
                if (fcnt == FAIL_TO - 20'd1) begin
                    fcnt  <= 20'd0;
                    wcnt  <= 16'd0;
                    rtry  <= 3'd0;
                    wfail <= 1'b0;
                    st    <= S_WAIT;
                end else begin
                    fcnt <= fcnt + 20'd1;
                end
            end

            default: st <= S_WAIT;
            endcase
        end
    end

endmodule

`default_nettype wire
