`default_nettype none
// ============================================================================
//  sd_probe.v -- standalone SD-card probe for the bring-up log (diagnostics)
// ----------------------------------------------------------------------------
//  Runs once after every reset, before the Z80 is released, and drives the SD
//  slot in SPI mode directly (no Z80, no DivMMC, no esxDOS):
//
//      CS low, 16 x $FF  ->  CMD0  ->  R1
//                        ->  CMD8  ->  R1 + R7 (4 bytes)
//                        ->  CMD55/ACMD41 (retry up to 40 times) -> R1
//
//  Every response is latched for dbg_log.v so the PC can tell three very
//  different failures apart:
//    * all $FF          -> the card never answers (pins, power or level shift)
//    * $01 / $00        -> the card answers, the DivMMC bit-bang path is at fault
//    * $01 forever      -> the card is in the slot but does not finish init
//
//  Timing: SPI mode 0, bit period = 2*DBIT 27 MHz clocks ~ 2.4 us (~410 kHz),
//  i.e. exactly the "slow" clock the SD spec wants during initialisation.
// ============================================================================

module sd_probe #(
    parameter [6:0] DBIT = 7'd32          // half bit period, 27 MHz clocks
) (
    input  wire        clk,               // 27 MHz
    input  wire        rst,               // async, active high
    output reg         sd_clk,            // idle low
    output reg         sd_mosi,
    output reg         sd_cs,             // active low
    input  wire        sd_miso,
    output reg         busy,              // owns the SD pins
    output reg         done,
    output reg  [7:0]  r1_c0,             // R1 of CMD0   ($01 = idle, OK)
    output reg  [7:0]  r1_c8,             // R1 of CMD8
    output reg  [7:0]  r1_c41,            // R1 of ACMD41 ($00 = ready)
    output reg  [31:0] r7,                // R7 of CMD8 (bits 31:12 = echo of $1AA)
    output reg  [7:0]  code               // 1 clk80, 2 cmd0, 3 cmd8, 4 acmd41,
                                          // 6 ready, 7 no answer
);

    localparam [5:0] DBITS = DBIT;        // widen for arithmetic

    // byte engine tick: 0..2*DBIT-1
    reg        xrun;
    reg        xstart;
    reg        xdone;
    reg [7:0]  txb;
    reg [7:0]  rxb;
    reg [3:0]  bcnt;
    reg [7:0]  tcnt;

    // FSM
    localparam [3:0] S_IDLE = 4'd0, S_DLY = 4'd1, S_PRE = 4'd2,
                     S_C0   = 4'd3, S_R0  = 4'd4, S_C8  = 4'd5,
                     S_R8   = 4'd6, S_R7  = 4'd7, S_C55 = 4'd8,
                     S_R55  = 4'd9, S_C41 = 4'd10, S_R41 = 4'd11,
                     S_WAIT = 4'd12, S_HOLD = 4'd13;

    reg [3:0]  st;
    reg [4:0]  n;                         // generic byte / retry counter
    reg [47:0] pbuf;                      // 6 bytes to send
    reg [31:0] r7s;
    reg [7:0]  tries;
    reg [19:0] dly;

    localparam [47:0] CMD0  = {8'h40, 8'h00, 8'h00, 8'h00, 8'h00, 8'h95};
    localparam [47:0] CMD8  = {8'h48, 8'h00, 8'h00, 8'h01, 8'hAA, 8'h87};
    localparam [47:0] CMD55 = {8'h77, 8'h00, 8'h00, 8'h00, 8'h00, 8'h01};
    localparam [47:0] CMD41 = {8'h69, 8'h40, 8'h00, 8'h00, 8'h00, 8'h01};

    always @(posedge clk) begin
        xdone <= 1'b0;

        // --------------------------------------------------------- byte engine
        if (xrun) begin
            if (tcnt == 8'd0) begin
                sd_mosi <= txb[7];
                sd_clk  <= 1'b0;
                tcnt    <= 8'd1;
            end else if (tcnt == {1'b0, DBIT} - 8'd1) begin
                sd_clk <= 1'b1;                   // rising edge: sample MISO
                rxb    <= {rxb[6:0], sd_miso};
                tcnt   <= tcnt + 8'd1;
            end else if (tcnt == 2 * {1'b0, DBIT} - 8'd1) begin
                sd_clk <= 1'b0;
                txb    <= {txb[6:0], 1'b0};
                bcnt   <= bcnt - 4'd1;
                tcnt   <= 8'd0;
                if (bcnt == 4'd1) begin
                    xrun  <= 1'b0;
                    xdone <= 1'b1;
                end
            end else begin
                tcnt <= tcnt + 8'd1;
            end
        end else if (xstart) begin
            xstart <= 1'b0;
            xrun   <= 1'b1;
            tcnt   <= 8'd0;
        end else begin
            sd_clk <= 1'b0;
        end

        // ------------------------------------------------------------- sequencer
        if (rst) begin
            st     <= S_IDLE;
            busy   <= 1'b0;
            done   <= 1'b0;
            sd_cs  <= 1'b1;
            sd_mosi <= 1'b1;
            r1_c0  <= 8'hFF;
            r1_c8  <= 8'hFF;
            r1_c41 <= 8'hFF;
            r7     <= 32'h0000_0000;
            code   <= 8'h00;
            n      <= 5'd0;
            tries  <= 8'd0;
            dly    <= 20'd0;
            xrun   <= 1'b0;
            xstart <= 1'b0;
            txb    <= 8'hFF;
            rxb    <= 8'hFF;
            bcnt   <= 4'd0;
            tcnt   <= 8'd0;
            pbuf   <= 48'd0;
            r7s    <= 32'd0;
        end else begin
            case (st)
            // ---------------------------------------------------------- idle
            S_IDLE: begin
                busy  <= 1'b1;
                sd_cs <= 1'b0;                    // CS low before the clock
                dly   <= 20'd0;
                code  <= 8'd1;
                st    <= S_DLY;
            end

            // ------------------------------------------- 4 ms after power-up
            S_DLY: begin
                if (dly == 20'd107_999) begin
                    dly <= 20'd0;
                    n   <= 5'd16;
                    code <= 8'd2;
                    st  <= S_PRE;
                end else begin
                    dly <= dly + 20'd1;
                end
            end

            // --------------------------------------- 16 bytes $FF = 128 clocks
            S_PRE: begin
                if (!xrun && !xstart && n != 5'd0) begin
                    txb    <= 8'hFF;
                    xstart <= 1'b1;
                end else if (xdone) begin
                    n <= n - 5'd1;
                    if (n == 5'd1) begin
                        pbuf <= CMD0;
                        n    <= 5'd6;
                        st   <= S_C0;
                    end
                end
            end

            // ------------------------------------------------ CMD0 / CMD8 / ...
            S_C0, S_C8, S_C55, S_C41: begin
                if (!xrun && !xstart && n != 5'd0) begin
                    txb    <= pbuf[47:40];
                    pbuf   <= {pbuf[39:0], 8'h00};
                    xstart <= 1'b1;
                end else if (xdone) begin
                    n <= n - 5'd1;
                    if (n == 5'd1) begin
                        n <= 5'd16;
                        case (st)
                        S_C0:  st <= S_R0;
                        S_C8:  st <= S_R8;
                        S_C55: st <= S_R55;
                        S_C41: st <= S_R41;
                        default: st <= S_R41;
                        endcase
                    end
                end
            end

            // ---------------------------- R1 after CMD0: needs $01 to continue
            S_R0: begin
                if (!xrun && !xstart && n != 5'd0) begin
                    txb    <= 8'hFF;
                    xstart <= 1'b1;
                end else if (xdone) begin
                    n <= n - 5'd1;
                    if (rxb[7] == 1'b0 || n == 5'd1) begin
                        r1_c0 <= rxb;
                        pbuf  <= CMD8;
                        n     <= 5'd6;
                        code  <= 8'd3;
                        st    <= S_C8;
                    end
                end
            end

            // --------------------------------------------- R1 + R7 after CMD8
            S_R8: begin
                if (!xrun && !xstart && n != 5'd0) begin
                    txb    <= 8'hFF;
                    xstart <= 1'b1;
                end else if (xdone) begin
                    n <= n - 5'd1;
                    if (rxb[7] == 1'b0 || n == 5'd1) begin
                        r1_c8 <= rxb;
                        if (rxb[7] == 1'b0) begin
                            r7s <= 32'd0;
                            n   <= 5'd4;
                            st  <= S_R7;
                        end else begin
                            pbuf  <= CMD55;
                            n     <= 5'd6;
                            tries <= 8'd0;
                            code  <= 8'd4;
                            st    <= S_C55;
                        end
                    end
                end
            end

            // -------------------------------------------- 4 R7 bytes (echo/OCR)
            S_R7: begin
                if (!xrun && !xstart && n != 5'd0) begin
                    txb    <= 8'hFF;
                    xstart <= 1'b1;
                end else if (xdone) begin
                    r7s <= {r7s[23:0], rxb};
                    n   <= n - 5'd1;
                    if (n == 5'd1) begin
                        r7    <= {r7s[23:0], rxb};
                        pbuf  <= CMD55;
                        n     <= 5'd6;
                        tries <= 8'd0;
                        code  <= 8'd4;
                        st    <= S_C55;
                    end
                end
            end

            // ------------------------------------------ CMD55 R1 (not checked)
            S_R55: begin
                if (!xrun && !xstart && n != 5'd0) begin
                    txb    <= 8'hFF;
                    xstart <= 1'b1;
                end else if (xdone) begin
                    n <= n - 5'd1;
                    if (rxb[7] == 1'b0 || n == 5'd1) begin
                        pbuf <= CMD41;
                        n    <= 5'd6;
                        st   <= S_C41;
                    end
                end
            end

            // -------------------------------------- ACMD41 R1: $00 = card ready
            S_R41: begin
                if (!xrun && !xstart && n != 5'd0) begin
                    txb    <= 8'hFF;
                    xstart <= 1'b1;
                end else if (xdone) begin
                    n <= n - 5'd1;
                    if (rxb[7] == 1'b0 || n == 5'd1) begin
                        r1_c41 <= rxb;
                        if (rxb == 8'h00) begin
                            code <= 8'd6;             // ready
                            st   <= S_HOLD;
                        end else if (tries == 8'd39) begin
                            code <= 8'd7;             // no answer / stuck
                            st   <= S_HOLD;
                        end else begin
                            tries <= tries + 8'd1;
                            dly   <= 20'd0;
                            st    <= S_WAIT;
                        end
                    end
                end
            end

            // ------------------------------------------- 500 us between ACMD41
            S_WAIT: begin
                if (dly == 20'd13_499) begin
                    dly  <= 20'd0;
                    pbuf <= CMD55;
                    n    <= 5'd6;
                    st   <= S_C55;
                end else begin
                    dly <= dly + 20'd1;
                end
            end

            // ------------------------------------------------------- finished
            S_HOLD: begin
                busy <= 1'b0;
                done <= 1'b1;
                sd_cs <= 1'b1;
            end

            default: st <= S_IDLE;
            endcase
        end
    end

endmodule

`default_nettype wire
