// ============================================================================
// ula.v -- reduced Spectrum ULA (port of mistang ula.sv)
//
// Stripped (the renderer in render.v takes over all pixel generation):
//   SRegister/hiSRegister/AttrOut/VidEN/Pixel/RGB, bits/attr sample regs,
//   palette, Timex/ULAP+, snow, m512/mode512, ce_7mp double-edge CPU clock.
//   * ce_7mn ticks (T/2): 48K 448x312, Sinclair 128 456x311, Pentagon 448x320
//   * Border, FlashCnt (bit 4 is the ink/paper flash rate)
//   * INT: 64 ticks (32 T), or 72 ticks (36 T) on Sinclair 128
//   * off_b[12:0]: region-relative screen fetch offset, latched at
//     hc_next[3:0]=='h8/'hC (bits) and 'hA/'hE (attr switch), gated ~Border
//   * ff_data: floating-bus / port-FF read value.  Nibbles 9/B/D/F inside
//     ~Border capture vq8 (the port-B fetch byte); hc nibble 1 captures $FF
//     (ungated, mistang-verbatim).  Quirk: the odd char's 'hD/'hF samples
//     fall outside the ULA window, so they capture renderer fetch bytes --
//     harmless, do not "fix".
//   * Contention, wait_n scheme: no clk7 stretch, wait_n stretches T2.
//     Latches mreqt23/ioreqtw3 while clk7 is low; contended sampled on
//     ce_7mn from clkwait_next & ~Border & hc[0] & (mem|io contend).
//   * border/ear/mic register: io_wr & ~addr[0] (OUT $FE, even ports)
//   * Syncs, 48K branch: HBlank 312..416, HSync 336..368, VSync 248..256,
//     VBlank 236..272 (debug exports; the renderer runs its own counters)
// ============================================================================

module ula #(
    parameter MULTI = 0
) (
    input  wire        clk,          // video_clk, 25.2 MHz
    input  wire        rst_n,        // synchronised reset (button & PLL lock)
    input  wire        ce_7mn,       // ULA tick, ~7.005 MHz

    // CPU bus (contention + border/ear/mic writes)
    input  wire [15:0] addr,
    input  wire        nMREQ,
    input  wire        nIORQ,
    input  wire        nWR,
    input  wire        io_wr,        // M1-gated I/O write strobe
    input  wire [7:0]  din,          // bus data (CPU dout during OUT $FE)

    input  wire [7:0]  vq8,          // port-B read data (ULA window fetch)

    // debug / port-B offset
    output wire [8:0]  hc_dbg,
    output wire [8:0]  vc_dbg,
    output wire [12:0] off_b,        // region-relative screen offset

    // CPU side
    output wire        clk7,         // Z80 CLK, 3.5025 MHz (phase == hc[0])
    output wire        wait_n,       // contention wait (stretches T2)
    output wire        nINT,         // active-low interrupt
    output wire [7:0]  ff_data,      // port-FF / floating-bus read value

    // ULA registers
    output wire [4:0]  flash,        // FlashCnt (bit 4: flash rate)
    output wire [3:0]  border,       // {bright, color} -- real ULA has the D6 bright bit
    output wire        ear,
    output wire        mic,

    // syncs (debug)
    output wire        HSync_dbg,
    output wire        VSync_dbg,
    output wire        HBlank_dbg,
    output wire        VBlank_dbg,

    input  wire [1:0]  model,        // select during reset: 0=48K, 1=Sinclair 128, 2=Pentagon
    input  wire [2:0]  ram_page      // $7FFD[2:0], bank at $C000
);

    // ------------------------------------------------------------- hc / vc
    wire sinclair128 = MULTI && (model == 2'd1);
    wire pentagon    = MULTI && (model == 2'd2);
    wire [8:0] hc_last = sinclair128 ? 9'd455 : 9'd447;
    wire [8:0] vc_last = pentagon ? 9'd319 : sinclair128 ? 9'd310 : 9'd311;
    reg [8:0] hc = 9'd0;
    reg [8:0] vc = 9'd0;
    reg [8:0] hc_next;
    reg [8:0] vc_next;

    reg       Border   = 1'b0;
    reg [4:0] FlashCnt = 5'd0;
    reg [4:0] FlashCnt_next;

    always @(*) begin
        vc_next       = vc;
        FlashCnt_next = FlashCnt;
        if (hc == hc_last) begin
            hc_next = 9'd0;
            if (vc == vc_last) begin
                vc_next       = 9'd0;
                FlashCnt_next = FlashCnt + 5'd1;
            end else begin
                vc_next = vc + 9'd1;
            end
        end else begin
            hc_next = hc + 9'd1;
        end
    end

    wire Border_next = (vc_next[7] & vc_next[6]) | vc_next[8] | hc_next[8];

    // ------------------------------------------------------------------ INT
    reg       INT    = 1'b0;
    reg [6:0] INTCnt = 7'd1;
    wire [8:0] int_h = pentagon ? 9'd326 : sinclair128 ? 9'd8 : 9'd4;
    wire [8:0] int_v = pentagon ? 9'd239 : 9'd248;
    wire [6:0] int_last = sinclair128 ? 7'd71 : 7'd63;

    // --------------------------------------------- port-B offset, ff_data
    reg [12:0] off_b_r = 13'd0;
    reg [7:0]  ff_data_r = 8'h00;

    // --------------------------------------------------------- contention
    reg clk7_r    = 1'b0;
    reg contended = 1'b1;
    reg mreqt23   = 1'b1;
    reg ioreqtw3  = 1'b1;

    wire ioreq_n      = addr[0] | nIORQ;
    wire clkwait_next = hc_next[2] | hc_next[3];
    wire contendAddr  = (addr[15:14] == 2'b01) |
                        (sinclair128 & (addr[15:14] == 2'b11) & ram_page[0]);
    wire memContend   = ioreq_n & mreqt23 & contendAddr;
    wire ioContend    = ~ioreq_n;

    // ---------------------------------------------------- border / ear / mic
    reg [3:0] border_r = 4'b0;
    reg       ear_r    = 1'b0;
    reg       mic_r    = 1'b0;

    // --------------------------------------------------------------- syncs
    wire [8:0] hblank_end = pentagon ? 9'd420 : sinclair128 ? 9'd424 : 9'd416;
    wire [8:0] hsync_start = pentagon ? 9'd338 : sinclair128 ? 9'd340 : 9'd336;
    reg HSync_r  = 1'b0;
    reg VSync_r  = 1'b0;
    reg HBlank_r = 1'b1;
    reg VBlank_r = 1'b1;

    always @(posedge clk) begin
        if (!rst_n) begin
            hc        <= 9'd0;
            vc        <= 9'd0;
            Border    <= 1'b0;
            FlashCnt  <= 5'd0;
            INT       <= 1'b0;
            INTCnt    <= 7'd1;
            off_b_r   <= 13'd0;
            ff_data_r <= 8'h00;
            clk7_r    <= 1'b0;
            contended <= ~pentagon;
            mreqt23   <= 1'b1;
            ioreqtw3  <= 1'b1;
            border_r  <= 4'b0;
            ear_r     <= 1'b0;
            mic_r     <= 1'b0;
            HSync_r   <= 1'b0;
            VSync_r   <= 1'b0;
            HBlank_r  <= 1'b1;
            VBlank_r  <= 1'b1;
        end else begin
            // Z80 CLK: phase-locked to hc by construction (clk7 == hc[0])
            if (ce_7mn) clk7_r <= hc_next[0];

            // transparent latches while the Z80 CLK is low
            if (!clk7_r) begin
                mreqt23  <= nMREQ;
                ioreqtw3 <= ioreq_n;
            end

            if (ce_7mn) begin
                hc       <= hc_next;
                vc       <= vc_next;
                Border   <= Border_next;
                FlashCnt <= FlashCnt_next;

                // ---- INT (mistang: Pentagon has mZX=0, m128=0) ----
                if (vc_next == int_v && hc_next == int_h) INT <= 1'b1;
                if (INT) INTCnt <= (INTCnt == int_last) ? 7'd0 : (INTCnt + 7'd1);
                if (INTCnt == 7'd0) INT <= 1'b0;

                // ---- contention wait (wait_n scheme) ----
                contended <= ~pentagon & clkwait_next & ~Border_next & hc[0]
                             & (memContend | ioContend);

                // ---- port-B offset + ff_data sampling ----
                if (~Border_next) begin
                    case (hc_next[3:0])
                        // bits fetch: even char at 'h8, odd char at 'hC.
                        // c = {hc[7:4], hc[2]}; off = 2048*(r>>3) + 32*(r&7)
                        //                    + 256*y_row + c,  r = vc[7:3]
                        'h8, 'hC:
                            off_b_r <= {vc[7:6], vc[2:0], vc[5:3],
                                        hc_next[7:4], hc_next[2]};
                        // attr switch: off = 6144 + 32*r (+ c carried in
                        // off_b[6:0]); only the high bits change
                        'hA, 'hE: begin
                            off_b_r[12:10] <= 3'b110;
                            off_b_r[9:7]   <= vc[7:5];
                        end
                    endcase

                    // floating-bus sample: nibbles 9/B/D/F
                    if (hc_next[3] & hc_next[0]) ff_data_r <= vq8;
                end
                // ungated (mistang line 240): nibble 1 -> $FF
                if (hc_next[3:0] == 'h1) ff_data_r <= 8'hFF;

                // ---- syncs (normal overscan; retain legacy 48K vertical timing) ----
                if (hc_next == 9'd312)      HBlank_r <= 1'b1;
                else if (hc_next == hblank_end) HBlank_r <= 1'b0;
                if (hc_next == hsync_start) HSync_r <= 1'b1;
                else if (hc_next == hsync_start + 9'd32) HSync_r <= 1'b0;
                if (vc_next == (sinclair128 ? 9'd240 : 9'd248)) VSync_r <= 1'b1;
                else if (vc_next == (sinclair128 ? 9'd244 : 9'd256)) VSync_r <= 1'b0;
                if (vc_next == 9'd236)      VBlank_r <= 1'b1;
                else if (vc_next == (sinclair128 ? 9'd264 : 9'd272)) VBlank_r <= 1'b0;
            end

            // ---- border / ear / mic (OUT $FE etc., even-port writes) ----
            if (io_wr & ~addr[0]) begin
                border_r <= {din[6], din[2:0]};
                ear_r    <= din[4];
                mic_r    <= din[3];
            end
        end
    end

    assign hc_dbg     = hc;
    assign vc_dbg     = vc;
    assign off_b      = off_b_r;
    assign clk7       = clk7_r;
    assign wait_n     = ~contended;
    assign nINT       = ~INT;
    assign ff_data    = pentagon ? 8'hFF : ff_data_r;
    assign flash      = FlashCnt;
    assign border     = border_r;
    assign ear        = ear_r;
    assign mic        = mic_r;
    assign HSync_dbg  = HSync_r;
    assign VSync_dbg  = VSync_r;
    assign HBlank_dbg = HBlank_r;
    assign VBlank_dbg = VBlank_r;

endmodule
