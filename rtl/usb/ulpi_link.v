`default_nettype none
//============================================================================
// ulpi_link.v -- ULPI link layer (register window + packet pipe) for the
//                USB3317 PHY on the Tang Primer 20K dock.
//
// Timing model copied from LUNA's ULPIRegisterWindow / ULPIRxEventDecoder
// (greatscottgadgets/luna), which is known-good on SMSC ULPI PHYs and is the
// same code base the Sipeed USB example on this board was generated from:
//
//   * the PHY drives DIR and NXT, the link only drives DATA and STP;
//   * the link owns the bus whenever DIR is low, so the data drivers are
//     enabled with ~DIR directly (no extra turnaround cycle);
//   * a register read is: command -> wait NXT -> release the bus -> one
//     turnaround cycle -> take the byte while DIR is high;
//   * an RxCmd is present when DIR has been high for more than one cycle and
//     NXT is low;
//   * DIR high is a normal state for the PHY, so there is no global "DIR held
//     high" watchdog.  There is one narrow exception: a *register* request
//     that cannot get the bus for ~273 us of continuous DIR, or that lives
//     ~273 us in total (DIR toggling short and often), is aborted with
//     reg_error, because otherwise reg_pend would stay set forever and busy
//     would latch at 1 (no more TX, P=1 in the telemetry for good).  That
//     check runs in S_IDLE before the DIR test, so the DIR-low phase cannot
//     keep restarting the deadline.
//
// Protocol (all in the ulpi_clk domain):
//   TX packet: tx_valid with tx_data (first byte = TXCMD 0x40|PID[3:0]),
//              tx_last on the final byte. tx_ack is combinational.
//   REG:       reg_req pulse -> reg_done pulse with reg_rdata (reads).
//              reg_done is issued one cycle AFTER reg_rdata is loaded, so the
//              consumer always samples a stable byte.
//   RX:        rxcmd / rxcmd_valid (RxCmd byte), rx_valid / rx_data, rx_end.
//============================================================================

module ulpi_link #(
    parameter POST_STP = 18          // idle clocks after STP before a new TXCMD
) (
    input  wire       clk,
    input  wire       rst,

    // ---- pads (I/O buffers are outside; data_oe drives their OE) ----
    input  wire       dir_i,
    input  wire       nxt_i,
    input  wire [7:0] data_i,
    output reg  [7:0] data_o,
    output wire       data_oe,
    output reg        stp_o,

    // ---- register window ----
    input  wire       reg_req,
    input  wire       reg_we,
    input  wire [5:0] reg_addr,
    input  wire [7:0] reg_wdata,
    output reg        reg_done,
    output reg  [7:0] reg_rdata,
    output reg        reg_error,       // sticky: last register read timed out

    // ---- packet transmit ----
    input  wire       tx_valid,
    input  wire [7:0] tx_data,
    input  wire       tx_last,
    output wire       tx_ack,
    output reg        tx_done,
    output reg        tx_abort,
    output wire       tx_eop,

    // ---- receive ----
    output reg  [7:0] rxcmd,
    output reg        rxcmd_valid,
    output reg        rx_active,
    output reg  [7:0] rx_data,
    output reg        rx_valid,
    output reg        rx_end,
    output reg        rx_err,

    output wire       busy,
    output wire [2:0] st_dbg,          // debug: current FSM state
    output wire       pend_dbg         // debug: register request pending
);

    initial begin
        data_o     = 8'h00;
        stp_o      = 1'b0;
        reg_done   = 1'b0;
        reg_rdata  = 8'h00;
        reg_error  = 1'b0;
        tx_done    = 1'b0;
        tx_abort   = 1'b0;
        rxcmd      = 8'h00;
        rxcmd_valid= 1'b0;
        rx_active  = 1'b0;
        rx_data    = 8'h00;
        rx_valid   = 1'b0;
        rx_end     = 1'b0;
        rx_err     = 1'b0;
    end

    // ---- pad input registers (same bus cycle) ----
    reg [7:0] data_q;
    reg       dir_q, nxt_q;

    initial begin
        data_q = 8'h00;
        dir_q  = 1'b1;
        nxt_q  = 1'b0;
    end

    always @(posedge clk) begin
        data_q <= data_i;
        dir_q  <= dir_i;
        nxt_q  <= nxt_i;
    end

    // ---- transmit side ----
    localparam [2:0] S_IDLE    = 3'd0, S_REG_CMD = 3'd1, S_REG_DATA = 3'd2,
                     S_PKT     = 3'd3, S_STP     = 3'd4, S_RD_TURN  = 3'd5,
                     S_RD_DATA = 3'd6, S_RD_DONE = 3'd7;

    reg [2:0] st;
    reg       drive_en;
    reg       reg_pend, reg_pend_we;
    reg [5:0] reg_pend_addr;
    reg [7:0] reg_pend_wdata;
    reg       pkt_last;
    reg [15:0] pkt_wait;    // low-speed: one byte is 320 ULPI clocks, so 255 was far too short
    reg [4:0] wait_cnt;
    reg [13:0] reg_dir_to;   // DIR held while a register op is pending
    reg [15:0] reg_age;      // total lifetime of a register request, any DIR
    reg [3:0] rd_wait;
    reg [1:0] rd_cnt;
    reg [7:0] rd_byte;

    // End-of-packet wait.  tx_done fires when the PHY *accepts* the last byte,
    // not when it is on the wire: at low speed the last byte takes 5.3 us and
    // the EOP adds SE0 (2 bit times) + J (1 bit time) = 2 us.  Presenting the
    // next TXCMD 300 ns after STP therefore lands in the middle of the EOP and
    // the packet is lost.  Wait for the PHY's own report instead: an RxCmd with
    // linestate SE0 (the EOP) followed by one with the idle J state, then one
    // bit time of margin.  Fixed fallback covers a PHY that does not report.
    reg        stp_pkt;                 // STP came from a packet (not a reg write)
    reg        seen_se0, j_seen;
    reg [7:0]  j_cnt;
    reg [11:0] stp_cnt;

    initial begin
        st           = S_IDLE;
        drive_en     = 1'b0;
        reg_pend     = 1'b0;
        reg_pend_we  = 1'b0;
        reg_pend_addr= 6'd0;
        reg_pend_wdata=8'h00;
        pkt_last     = 1'b0;
        pkt_wait     = 16'd0;
        wait_cnt     = 5'd0;
        reg_dir_to   = 14'd0;
        reg_age      = 16'd0;
        rd_wait      = 4'd0;
        rd_cnt       = 2'd0;
        rd_byte      = 8'h00;
        stp_pkt      = 1'b0;
        seen_se0     = 1'b0;
        j_seen       = 1'b0;
        j_cnt        = 8'd0;
        stp_cnt      = 12'd0;
    end

    // The PHY owns the bus while DIR is high; otherwise the link may drive.
    // No turnaround register is needed: DIR is asserted by the PHY a cycle
    // before it starts to drive.
    assign data_oe = drive_en & ~dir_i;
    assign busy    = (st != S_IDLE) | reg_pend;
    assign st_dbg  = st;
    assign pend_dbg = reg_pend;
    assign tx_eop = st == S_STP && stp_pkt && seen_se0 && !j_seen &&
                    rxcmd_valid && rxcmd[1:0] != 2'b00;

    assign tx_ack = rst ? 1'b0 :
                    (st == S_IDLE) ? (~dir_i & ~reg_pend & tx_valid) :
                    (st == S_PKT)  ? (~dir_i & nxt_i & ~pkt_last) : 1'b0;

    always @(posedge clk) begin
        reg_done <= 1'b0;
        tx_done  <= 1'b0;
        tx_abort <= 1'b0;
        stp_o    <= 1'b0;

        if (reg_req && !reg_pend) begin
            reg_pend       <= 1'b1;
            reg_pend_we    <= reg_we;
            reg_pend_addr  <= reg_addr;
            reg_pend_wdata <= reg_wdata;
            reg_error      <= 1'b0;      // new operation: clear the status
            reg_dir_to     <= 14'd0;     // ... and the DIR-hold budget
        end

        // Absolute lifetime of a pending register request.  reg_dir_to alone is
        // not enough: a PHY that pulses DIR short and often (RxCmd) lets S_IDLE
        // reset reg_dir_to on every ~DIR, so a request can never finish while
        // reg_pend stays set and busy latches at 1.  16383 clocks = ~273 us,
        // well below the host's 546 us G_WAIT watchdog.
        if (!reg_pend)                 reg_age <= 16'd0;
        else if (reg_age != 16'h3FFF)  reg_age <= reg_age + 16'd1;

        if (rst) begin
            st       <= S_IDLE;
            drive_en <= 1'b0;
            data_o   <= 8'h00;
            reg_pend <= 1'b0;
            reg_dir_to <= 14'd0;
            reg_age    <= 16'd0;
        end else case (st)
        S_IDLE: begin
            drive_en <= 1'b1;
            data_o   <= 8'h00;            // NOOP while the link owns the bus
            if (reg_pend && (reg_age == 16'h3FFF || reg_dir_to == 14'h3FFF)) begin
                // Hard cap on a pending register request: 273 us of held DIR,
                // or 273 us of lifetime in total.  Two bounds, whichever comes
                // first: 16383 clocks of *continuous* DIR (~273 us, longer than
                // any low-speed packet on the wire, so normal traffic never
                // trips it) and 16383 clocks of request lifetime in total
                // (reg_age, covers a PHY that pulses DIR short and often).
                // Checked BEFORE the DIR test: a PHY that pulses DIR short and
                // hits S_IDLE exactly on the low phase would otherwise spin
                // S_IDLE <-> S_REG_CMD forever, resetting reg_dir_to every
                // cycle and never reaching the bounds above.
                // Either way reg_pend no longer latches busy=1 and kills TX.
                reg_age    <= 16'd0;
                reg_dir_to <= 14'd0;
                reg_pend   <= 1'b0;
                reg_error  <= 1'b1;    // the host must see a failed access
                reg_done   <= 1'b1;    // ... and see it now, not at watchdog
                data_o     <= 8'h00;
                wait_cnt   <= 5'd0;
                if (~dir_i) begin
                    // DIR is low: the link owns the bus, an orderly abort
                    // with STP is safe.
                    stp_o   <= 1'b1;
                    stp_pkt <= 1'b0;
                    stp_cnt <= 12'd0;
                    st      <= S_STP;
                end
                // DIR high: the PHY is driving.  STP now would abort its
                // inbound packet, so stay in IDLE and just drop the request.
            end else if (~dir_i) begin
                reg_dir_to <= 14'd0;
                if (reg_pend) begin
                    data_o  <= {reg_pend_we ? 2'b10 : 2'b11, reg_pend_addr};
                    wait_cnt <= 5'd0;
                    st      <= S_REG_CMD;
                end else if (tx_valid) begin
                    data_o   <= tx_data;  // TXCMD
                    pkt_last <= tx_last;
                    pkt_wait <= 16'd0;
                    st       <= S_PKT;
                end
            end else if (reg_pend) begin
                reg_dir_to <= reg_dir_to + 14'd1;
            end else begin
                reg_dir_to <= 14'd0;
            end
        end

        S_REG_CMD: begin
            drive_en <= 1'b1;
            if (dir_i) begin
                // The PHY took the bus for an RxCmd: keep the request (this is
                // a retry, not an error) and go back to IDLE.  A DIR that never
                // drops is bounded by the reg_dir_to counter in S_IDLE.
                wait_cnt <= 5'd0;
                st       <= S_IDLE;
            end else if (nxt_i) begin
                if (reg_pend_we) begin
                    data_o <= reg_pend_wdata;
                    wait_cnt <= 5'd0;     // 32 clocks for the data byte, not 2
                    st     <= S_REG_DATA;
                end else begin
                    data_o   <= 8'h00;
                    drive_en <= 1'b0;     // release for the turnaround
                    rd_wait  <= 4'd0;
                    st       <= S_RD_TURN;
                end
            end else if (wait_cnt == 5'd31) begin
                // PHY never accepted the command: drop the request and flag the
                // error, otherwise the host would take its own watchdog's
                // reg_done as this access completing and compare a stale
                // reg_rdata.
                data_o    <= 8'h00;
                stp_o     <= 1'b1;        // take the bus down in order
                stp_pkt   <= 1'b0;
                stp_cnt   <= 12'd0;
                wait_cnt  <= 5'd0;
                reg_pend  <= 1'b0;
                reg_error <= 1'b1;
                reg_done  <= 1'b1;        // report the failure at once
                st        <= S_STP;
            end else begin
                wait_cnt <= wait_cnt + 5'd1;
            end
        end

        S_REG_DATA: begin
            drive_en <= 1'b1;
            if (dir_i) begin
                // DIR rose while the data byte was on the bus: the PHY is
                // taking the bus for an RxCmd, not asking us to abort.  Keep
                // the request pending and go back to IDLE exactly like the
                // S_REG_CMD retry; S_IDLE re-sends the whole access when DIR
                // drops (reg_age bounds how long that may take).
                data_o   <= 8'h00;
                wait_cnt <= 5'd0;
                st       <= S_IDLE;
            end else if (nxt_i) begin
                // NXT is checked before the timeout: a byte accepted on the
                // 32nd clock is a byte, not a timeout.
                data_o   <= 8'h00;
                stp_o    <= 1'b1;
                reg_pend <= 1'b0;
                reg_done <= 1'b1;         // write complete: no data phase
                stp_pkt  <= 1'b0;         // register write: nothing on the USB bus
                stp_cnt  <= 12'd0;
                wait_cnt <= 5'd0;
                st       <= S_STP;
            end else if (wait_cnt == 5'd31) begin
                // PHY never took the data byte: same timeout as S_REG_CMD.
                data_o    <= 8'h00;
                stp_o     <= 1'b1;
                stp_pkt   <= 1'b0;
                stp_cnt   <= 12'd0;
                wait_cnt  <= 5'd0;
                reg_pend  <= 1'b0;
                reg_error <= 1'b1;
                reg_done  <= 1'b1;        // report the failure at once
                st        <= S_STP;
            end else begin
                wait_cnt <= wait_cnt + 5'd1;
            end
        end

        // one cycle of bus turnaround after the read command was accepted
        S_RD_TURN: begin
            drive_en <= 1'b0;
            data_o   <= 8'h00;
            rd_cnt   <= 2'd0;
            rd_wait  <= 4'd0;
            st       <= S_RD_DATA;
        end

        // The PHY hands the register value over exactly one cycle after the
        // command was accepted (LUNA ULPIRegisterWindow: SEND -> TURNAROUND ->
        // READ_COMPLETE latches data_in unconditionally).  Waiting for a
        // second DIR-high cycle here returned the *next* byte on the bus -- an
        // RxCmd -- instead of the register value.
        S_RD_DATA: begin
            drive_en <= 1'b0;
            rd_byte  <= data_i;
            st       <= S_RD_DONE;
        end

        // reg_rdata is stable for a full cycle before reg_done is raised
        S_RD_DONE: begin
            reg_rdata <= rd_byte;
            reg_done  <= 1'b1;
            reg_pend  <= 1'b0;
            drive_en  <= 1'b1;
            st        <= S_IDLE;
        end

        S_PKT: begin
            drive_en <= 1'b1;
            pkt_wait <= nxt_i ? 16'd0 : pkt_wait + 16'd1;
            if (dir_i) begin
                tx_abort <= 1'b1;
                st       <= S_IDLE;
            end else if (!nxt_i && pkt_wait == 16'd4095) begin
                data_o   <= 8'h00;
                stp_o    <= 1'b1;
                tx_abort <= 1'b1;
                 stp_pkt  <= 1'b1;
                stp_cnt  <= 12'd0;
                seen_se0 <= 1'b0;
                j_seen   <= 1'b0;
                j_cnt    <= 8'd0;
                wait_cnt <= 5'd0;
                st       <= S_STP;
            end else if (nxt_i) begin
                if (pkt_last) begin
                    data_o   <= 8'h00;
                    stp_o    <= 1'b1;
                    tx_done  <= 1'b1;
                    stp_pkt  <= 1'b1;
                    stp_cnt  <= 12'd0;
                    seen_se0 <= 1'b0;
                    j_seen   <= 1'b0;
                    j_cnt    <= 8'd0;
                    wait_cnt <= 5'd0;
                    st       <= S_STP;
                end else begin
                    data_o   <= tx_data;
                    pkt_last <= tx_last;
                end
            end
        end

        S_STP: begin
            stp_cnt <= stp_cnt + 12'd1;
            if (!stp_pkt) begin
                // register write / read: no EOP on the USB bus
                wait_cnt <= wait_cnt + 5'd1;
                if (wait_cnt == POST_STP - 1) st <= S_IDLE;
            end else begin
                // EOP watchdog.  Look for the SE0 of the EOP first, then the
                // return to J, then one bit time (40 clocks covers both 1.5 and
                // 12 Mbit/s) before the next TXCMD may be presented.
                if (rxcmd_valid) begin
                    if (rxcmd[1:0] == 2'b00)      seen_se0 <= 1'b1;
                    else if (seen_se0)            j_seen   <= 1'b1;
                end
                if (j_seen) j_cnt <= j_cnt + 8'd1;
                if (j_cnt == 8'd40)                   st <= S_IDLE;
                else if (stp_cnt == 12'd1279)         st <= S_IDLE;  // 21 us
            end
        end

        default: st <= S_IDLE;
        endcase
    end

    // ---- receive side ----
    // An RxCmd is present when DIR has been high for more than one cycle and
    // NXT is low (LUNA ULPIRxEventDecoder); otherwise a byte with NXT high is
    // USB packet payload.
    // Real ULPI timing: DIR rises one cycle before the data as the bus
    // turnaround, so the byte is only valid once DIR has already been high.
    // A one-byte ACK handshake is DIR high for exactly two cycles, which this
    // rule still catches (that is why the "first DIR cycle" variant is wrong).
    wire phy_rx   = dir_q & dir_i &  nxt_i;
    wire phy_cmd  = dir_q & dir_i & ~nxt_i;
    wire rd_phase = (st == S_RD_TURN) | (st == S_RD_DATA) | (st == S_RD_DONE);

    always @(posedge clk) begin
        rxcmd_valid <= 1'b0;
        rx_valid    <= 1'b0;
        rx_end      <= 1'b0;

        if (rst) begin
            rx_active <= 1'b0;
            rx_err    <= 1'b0;
        end else begin
            // Exactly the LUNA rule: the byte is on the bus in the same cycle
            // DIR has already been high for one cycle, so take data_i (NOT the
            // registered copy).  NXT is also sampled undelayed for the same
            // reason: on the first byte of a packet NXT rises together with
            // the data.
            if (!rd_phase) begin
                if (phy_rx) begin
                    rx_data   <= data_i;
                    rx_valid  <= 1'b1;
                    rx_active <= 1'b1;
                end else if (phy_cmd) begin
                    rxcmd       <= data_i;
                    rxcmd_valid <= 1'b1;
                    // 11 is RxActive=1 with RxError=1.  It is still the
                    // beginning/continuation of the current packet; treating
                    // it as error-only loses the packet end that follows it.
                    if (data_i[5:4] == 2'b11) begin
                        rx_active <= 1'b1;
                        rx_err    <= 1'b1;
                    end else if (rx_active && (data_i[4] == 1'b0)) begin
                        rx_active <= 1'b0;
                        rx_end    <= 1'b1;
                    end else if (!rx_active && data_i[4]) begin
                        rx_active <= 1'b1;
                        rx_err    <= 1'b0;
                    end
                end
            end

            if (rx_active && !dir_i && dir_q) begin
                rx_active <= 1'b0;
                rx_end    <= 1'b1;
            end
        end
    end

endmodule

`default_nettype wire
