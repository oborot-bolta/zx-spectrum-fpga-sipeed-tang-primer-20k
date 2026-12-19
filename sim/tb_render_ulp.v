`timescale 1ns/1ps
`default_nettype none
//============================================================================
// tb_render_ulp.v -- ULAplus end to end through the real port decoder.
//
//   CPU bus -> ulp_ports ($BF3B/$FF3B) -> render (CLUT) -> rgb
//
//   Stub line store: attrs $47 for cells 0..1 (bright, ink 7, paper 0) and
//   $C7 for cells 2..3 (same plus FLASH), bitmaps $FF / $00 / $FF / $00, so
//   cell 0 is all ink, cell 1 all paper, cell 2 all ink in a flashing cell.
//   Checks: classic colours with the palette off, CLUT ink/paper/border after
//   programming, FLASH selecting CLUT2/3 (the pixel inversion of the classic
//   ULA swaps ink/paper for a flashing cell), border bright bit -> CLUT1,
//   and the classic colours coming back when the palette is switched off.
//============================================================================
module tb_render_ulp;

    reg clk = 1'b0;
    always #19.841 clk = ~clk;              // 25.2 MHz

    reg rst_n = 1'b0;
    reg tstate2 = 1'b0, ula_window = 1'b0;

    wire        render_fetch;
    wire [12:0] render_addr;
    reg  [7:0]  render_q = 8'h00;

    reg  [4:0] flash  = 5'd0;
    reg  [3:0] border = 4'h7;

    // ---- CPU-side port writes ----
    reg        io_wr = 1'b0;
    reg [15:0] addr  = 16'h0000;
    reg [7:0]  din   = 8'h00;
    wire       ulp_pal_wr, ulp_mode_wr;
    wire [5:0] ulp_pal_addr;
    wire [7:0] ulp_pal_data;
    wire       ulp_mode_bit;
    wire [7:0] ulp_rd_q;
    wire       ulp_en_out;
    wire [7:0] ulp_dout;

    ulp_ports u_ports (
        .clk(clk), .rst_n(rst_n),
        .io_wr(io_wr), .addr(addr), .din(din),
        .pal_wr(ulp_pal_wr), .pal_addr(ulp_pal_addr), .pal_data(ulp_pal_data),
        .mode_wr(ulp_mode_wr), .mode_data(ulp_mode_bit),
        .pal_q(ulp_rd_q), .mode_en(ulp_en_out), .dout(ulp_dout)
    );

    wire [9:0]  h, v;
    wire        den, hsync, vsync;
    wire [15:0] rgb;

    // ---- stub line store ----
    function [7:0] mem_q;
        input [12:0] a;
        begin
            if (a[12:10] == 3'b110)
                mem_q = (a[4:0] <= 5'd1) ? 8'h47 :
                        (a[4:0] <= 5'd3) ? 8'hC7 : 8'h00;
            else
                mem_q = (a[4:0] == 5'd0 || a[4:0] == 5'd2) ? 8'hFF : 8'h00;
        end
    endfunction

    always @(posedge clk) render_q <= mem_q(render_addr);

    render u_dut (
        .clk          (clk),
        .rst_n        (rst_n),
        .tstate2      (tstate2),
        .ula_window   (ula_window),
        .render_fetch (render_fetch),
        .render_addr  (render_addr),
        .render_q     (render_q),
        .flash        (flash),
        .border       (border),
        .ulp_wr       (ulp_pal_wr),
        .ulp_addr     (ulp_pal_addr),
        .ulp_data     (ulp_pal_data),
        .ulp_mode_wr  (ulp_mode_wr),
        .ulp_mode     (ulp_mode_bit),
        .ulp_rd_q     (ulp_rd_q),
        .ulp_en_out   (ulp_en_out),
        .h            (h),
        .v            (v),
        .den          (den),
        .hsync        (hsync),
        .vsync        (vsync),
        .rgb          (rgb)
    );

    integer frame = 0;
    integer fails = 0;

    // rgb is registered: at the edge where h == hh the value belongs to hh-1,
    // which still lies inside the same 16-px cell as hh.
    task sample;
        input integer fr;
        input [9:0] vv, hh;
        input [15:0] want;
        input [8*24-1:0] what;
        integer n;
        begin
            n = 0;
            while (!(frame >= fr && v == vv && h == hh) && n < 4000000) begin
                @(posedge clk);
                n = n + 1;
            end
            if (n >= 4000000) begin
                $display("FAIL %0s: timeout (frame=%0d h=%0d v=%0d)", what, frame, h, v);
                fails = fails + 1;
            end else if (rgb !== want) begin
                $display("FAIL %0s: rgb=%04h want=%04h", what, rgb, want);
                fails = fails + 1;
            end else
                $display("ok   %0s: rgb=%04h", what, rgb);
        end
    endtask

    task bus_write;                      // one IORQ cycle
        input [15:0] a;
        input [7:0]  d;
        begin
            addr = a; din = d; io_wr = 1'b1;
            @(posedge clk);
            @(posedge clk);
            io_wr = 1'b0;
            addr = 16'h0000;
            @(posedge clk);
        end
    endtask

    task set_entry;                      // select + data, like the CPU would
        input [5:0] a;
        input [7:0] d;
        begin
            bus_write(16'hBF3B, {2'b00, a});
            bus_write(16'hFF3B, d);
        end
    endtask

    task set_mode;
        input m;
        begin
            bus_write(16'hBF3B, 8'h40);
            bus_write(16'hFF3B, {7'd0, m});
        end
    endtask

    initial begin
        #300 rst_n = 1'b1;

        // ---- classic colours: palette off after reset ----
        sample(3, 10'd100, 10'd70, 16'hFFFF, "classic ink (bright white)");
        sample(3, 10'd100, 10'd88, 16'h0000, "classic paper (bright black)");
        sample(3, 10'd10,  10'd300, 16'hCE79, "classic border (normal white)");

        // ---- program the entries the picture uses, through the ports ----
        while (frame < 4) @(posedge clk);
        set_entry(6'h17, 8'hE0);         // bright ink 7      -> green
        set_entry(6'h18, 8'h1C);         // bright paper 0    -> red
        set_entry(6'h0F, 8'h03);         // normal paper 7    -> blue
        set_entry(6'h37, 8'hFC);         // flash bright ink 7  -> yellow
        set_entry(6'h38, 8'h1F);         // flash bright paper 0 -> magenta
        set_entry(6'h1F, 8'hE0);         // bright paper 7    -> green

        while (frame < 5) @(posedge clk);
        set_mode(1'b1);                  // OUT ($FF3B),1 after selecting group 1

        sample(6, 10'd100, 10'd70, 16'h07E0, "ULAplus ink (green)");
        sample(6, 10'd100, 10'd88, 16'hF800, "ULAplus paper (red)");
        sample(6, 10'd10,  10'd300, 16'h001F, "ULAplus border (blue)");

        // ---- FLASH: attribute bit 7 selects the FLASH CLUT and there is no
        //      ink/paper inversion in 64-colour mode; both phases of the
        //      counter must show the same colours ----
        sample(6, 10'd100, 10'd104, 16'hFFE0, "flash cell ink, phase 0 (yellow)");
        sample(6, 10'd100, 10'd120, 16'hF81F, "flash cell paper, phase 0 (magenta)");
        while (frame < 7) @(posedge clk);
        flash = 5'd16;                   // flash[4] = 1
        @(posedge clk);
        sample(7, 10'd100, 10'd104, 16'hFFE0, "flash cell ink, phase 1 (yellow)");
        sample(7, 10'd100, 10'd120, 16'hF81F, "flash cell paper, phase 1 (magenta)");
        sample(7, 10'd100, 10'd70,  16'h07E0, "non-flash ink not inverted");
        flash = 5'd0;
        @(posedge clk);

        // ---- spec: border is CLUT0 paper, D6 of $FE must not brighten it ----
        while (frame < 8) @(posedge clk);
        border = 4'hF;                   // din[6]=1, ignored in 64-colour mode
        @(posedge clk);
        sample(9, 10'd10, 10'd300, 16'h001F, "border D6 ignored, still CLUT0 paper");
        border = 4'h7;
        @(posedge clk);

        // ---- palette off again: classic colours come back ----
        while (frame < 10) @(posedge clk);
        set_mode(1'b0);
        sample(11, 10'd100, 10'd70, 16'hFFFF, "classic ink restored");
        sample(11, 10'd10,  10'd300, 16'hCE79, "classic border restored");

        // ---- and the classic flash inversion is back too ($C7, phase 0) ----
        sample(11, 10'd100, 10'd104, 16'hFFFF, "classic flash ink, phase 0");
        flash = 5'd16;
        @(posedge clk);
        sample(12, 10'd100, 10'd104, 16'h0000, "classic flash ink, phase 1 (inverted)");
        flash = 5'd0;
        @(posedge clk);

        // ---- $FF3B read path through the real decoder + CLUT ----
        if (ulp_dout !== 8'h00) begin
            $display("FAIL read-back in mode group = %02h want 00", ulp_dout);
            fails = fails + 1;
        end else
            $display("ok   read-back in mode group = 00");

        bus_write(16'hBF3B, 8'h17);
        #1;
        if (ulp_dout !== 8'hE0) begin
            $display("FAIL read-back entry $17 = %02h want e0", ulp_dout);
            fails = fails + 1;
        end else
            $display("ok   read-back entry $17 = e0");

        // a second entry, to be sure the index really reaches the CLUT
        bus_write(16'hBF3B, 8'h0F);
        #1;
        if (ulp_dout !== 8'h03) begin
            $display("FAIL read-back entry $0F = %02h want 03", ulp_dout);
            fails = fails + 1;
        end else
            $display("ok   read-back entry $0F = 03");

        if (fails == 0) $display("ULAPLUS-RENDER PASS");
        else            $display("ULAPLUS-RENDER FAIL (%0d)", fails);
        $finish;
    end

    always @(posedge clk) if (h == 10'd799 && v == 10'd524) frame <= frame + 1;

endmodule
