`default_nettype none
// ============================================================================
//  stat_log.v -- 27 MHz-domain bring-up log (independent of the USB PHY)
// ----------------------------------------------------------------------------
//  ser_log lives in the usb_clk12 domain and is therefore silent whenever the
//  USB PHY does not deliver CLKOUT (broken PHY, missing 60 MHz, RESETB left
//  low).  That is exactly the state we cannot afford to be blind in: no log
//  and no keyboard look the same from the PC.
//
//  This transmitter is clocked by the always-on 27 MHz oscillator, so it works
//  regardless of the PLLs, the PHY and the HDMI.  Every PERIOD it sends one
//  binary frame at 115200 8N1:
//
//      $AA $55 <status> <addr_hi> <addr_lo> $0D <frame_cnt> <tele 7 bytes>
//
//  The last seven bytes carry the bring-up state: the div_ram line cache, the
//  cold-wipe / DDR3 handshake, the esxDOS boot landmarks and a signature.
//
//      tele[55:48] = {ddr_fault, tag_v, bank[5:0]}   div_ram line-cache state
//      tele[47:40] = {cold_done, pres, calib, dstate[2:0], cmd_rdy, wrdy}
//      tele[39:32] = mt_addr[15:8]   first entry-point fetch (overlay closed)
//      tele[31:24] = mt_addr[7:0]    $FFFF = none after the cold-init exit
//      tele[23:16] = {ddr_ok, cal_v1, cold_ready, st_wr_req[4:0]}
//      tele[15:8]  = flags2 {mapOff, 012A, first38v, mt_seen, 0101,
//                            1FF8exit, mapram, calib}
//      tele[7:0]   = {sig, nmi_cnt[3:0]}  frame signature: $80..$8F normally,
//                                         $90..$9F in the AUTO_NMI build
//
//  status[3:0] = the high nibble of the byte the CPU sampled at the first
//                $0038 fetch: $F = 48K ROM vector (correct automap lag),
//                $1 = overlay stub (overlay was already mapped: derail).
//
//  The last byte is a deliberate marker: a frame that ends in neither $8x
//  nor $9x is not the current format, and a decoder that expects $8x must not
//  be pointed at an AUTO_NMI build.
//
//  status = {usb_alive, tmds_lock, div_map, rst_sync, flags_lo}
//
//    usb_alive : usb_beat (a ~0.35 s square wave from the usb_clk12 domain)
//                changed within the last WD_CLKS 27 MHz clocks.  0 = the USB
//                clock domain is dead, so no keyboard and no ser_log.
//    div_map   : DivMMC overlay currently on ($0000-$3FFF from the DivMMC).
//    rst_sync  : the CPU/ULA reset has been released.
//    addr      : the Z80 address bus, sampled once per frame.  A few lines
//                are enough to see whether the CPU sits in a loop and where.
// ============================================================================

module stat_log #(
    parameter integer DIV     = 234,            // 27 MHz / 115200
    parameter [21:0]  PERIOD  = 22'd270_000,    // 10 ms at 27 MHz
    parameter [21:0]  WD_CLKS = 22'd2_700_000   // usb_beat watchdog, 100 ms
) (
    input  wire        clk,          // 27 MHz, always on
    input  wire        rst_n,
    input  wire [15:0] addr,         // Z80 address bus (video_clk domain)
    input  wire        mreq_n,       // low while the CPU drives a memory address
    input  wire        map,          // DivMMC overlay active
    input  wire        tmds_lock,
    input  wire        rst_sync,     // rst_n_sync
    input  wire [3:0]  flags_lo,     // low nibble of the status byte
    input  wire        usb_beat,     // square wave from usb_clk12, ~0.35 s
    input  wire [55:0] tele,         // 7 diagnostic bytes, 27 MHz domain
    input  wire        hold,         // trace dump owns the wire: start no frame
    output wire        sending,      // a frame is in flight (idx != 0)
    output wire        txd
);

    // ------------------------------------------------- USB clock watchdog
    reg  [1:0]  ub_ff = 2'b00;
    reg  [21:0] wd    = 22'd0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ub_ff <= 2'b00;
            wd    <= 22'd0;
        end else begin
            ub_ff <= {ub_ff[0], usb_beat};
            if (ub_ff[1] != ub_ff[0]) wd <= 22'd0;
            else if (wd != WD_CLKS)   wd <= wd + 22'd1;
        end
    end

    wire usb_alive = (wd != WD_CLKS);

    // ------------------------------------------------------------ frame
    // Diagnostic sampling only; no atomic CDC guarantee.
    reg  [15:0] addr_r   = 16'h0000;
    wire [7:0] status_r = {usb_alive, tmds_lock, map, rst_sync, flags_lo};

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            addr_r   <= 16'h0000;
        end else begin
            if (!mreq_n) addr_r <= addr;   // only a real memory access
        end
    end

    wire       busy;
    reg  [7:0] data    = 8'hAA;
    reg        send    = 1'b0;
    reg  [1:0] st      = 2'd0;      // 0 idle, 1 strobe, 2 wait busy, 3 wait done
    reg  [3:0] idx     = 4'd0;      // 0 = idle period, 1..13 = byte slot
    reg  [21:0] div    = 22'd0;
    reg  [7:0]  cnt    = 8'd0;

    // A frame is 13 bytes and idx is only bumped when a byte is finished, so
    // idx alone would leave the first byte of a frame invisible.  st != 0 from
    // the moment the frame starts, so `sending` covers the whole frame --
    // trace_buf must not start a dump into the first byte of the telemetry.
    assign sending = (idx != 4'd0) || (st != 2'd0);

    // `hold` is driven from the video_clk domain by trace_buf and is stable
    // for milliseconds: a 2FF synchroniser is enough.  While it is high no new
    // frame is started, so the dump cannot collide with the 10 ms cadence.
    reg  [1:0]  hold_ff = 2'b00;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) hold_ff <= 2'b00;
        else        hold_ff <= {hold_ff[0], hold};

    // Freeze fields between UART slots. Asynchronous diagnostic buses can
    // still tear at capture; this is not an atomic CDC handshake.
    reg [15:0] frame_addr = 0;
    reg [7:0] frame_status = 0;
    reg  [55:0] tele_r = 56'd0;

    // Explicit handshake: a byte is only issued when uart_tx is idle, and the
    // next one waits for busy to rise and then fall.  The old "!busy && !send_d"
    // check sampled `busy` one cycle stale and lost every second byte.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            data <= 8'hAA;
            send <= 1'b0;
            st   <= 2'd0;
            idx  <= 4'd0;
            div  <= 22'd0;
            cnt  <= 8'd0;
        end else begin
            send <= 1'b0;
            case (st)
            2'd0: begin
                if (idx == 4'd0) begin
                    if (div == PERIOD - 22'd1) begin
                        if (!hold_ff[1]) begin
                            div  <= 22'd0;
                            data <= 8'hAA;
                            send <= 1'b1;
                            st   <= 2'd1;
                            cnt  <= cnt + 8'd1;
                            tele_r <= tele;
                            frame_addr <= addr_r;
                            frame_status <= status_r;
                        end
                    end else begin
                        div <= div + 22'd1;
                    end
                end else begin
                    case (idx)
                    4'd1:    data <= 8'h55;
                    4'd2:    data <= frame_status;
                    4'd3:    data <= frame_addr[15:8];
                    4'd4:    data <= frame_addr[7:0];
                    4'd5:    data <= 8'h0D;
                    4'd6:    data <= cnt;
                    4'd7:    data <= tele_r[55:48];
                    4'd8:    data <= tele_r[47:40];
                    4'd9:    data <= tele_r[39:32];
                    4'd10:   data <= tele_r[31:24];
                    4'd11:   data <= tele_r[23:16];
                    4'd12:   data <= tele_r[15:8];
                    default: data <= tele_r[7:0];
                    endcase
                    send <= 1'b1;
                    st   <= 2'd1;
                end
            end
            2'd1: begin send <= 1'b0; st <= 2'd2; end   // uart_tx latches here
            2'd2: if (busy) st <= 2'd3;                 // accepted
            2'd3: if (!busy) begin                      // stop bit finished
                idx <= (idx == 4'd13) ? 4'd0 : (idx + 4'd1);
                st  <= 2'd0;
            end
            endcase
        end
    end

    uart_tx #(.DIV(DIV)) u_tx (
        .clk  (clk),
        .rst  (~rst_n),
        .data (data),
        .send (send),
        .txd  (txd),
        .busy (busy)
    );

endmodule

`default_nettype wire
