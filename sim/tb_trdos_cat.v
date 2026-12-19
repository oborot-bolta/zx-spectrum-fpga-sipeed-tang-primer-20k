`timescale 1ns/1ps
// Routing diagnostic only. No disk data is supplied by this bench.
module tb_trdos_cat;
    reg clk_27 = 0, rst_n = 0;
    always #50 clk_27 = ~clk_27;
    initial #4000 rst_n = 1;
    wire [7:0] rows;
    reg caps = 0, sym = 0, nine = 0, enter = 0;
    wire [4:0] cols = {3'b111, (rows[7] | ~sym) & (rows[4] | ~nine),
                               (rows[0] | ~caps) & (rows[6] | ~enter)};
    zx_top #(.ROMFILE("zx48.hex"), .COMPACT48(1'b0), .MULTI(1'b1),
             .TRDOS(1'b1), .DIVMMC_EN(1'b0), .DBG_STAT(1'b0),
             .AUTO_NMI(1'b0)) dut (
        .clk_27(clk_27), .rst_n(rst_n), .kbd_row_n(rows), .kbd_col_n(cols),
        .ulpi_clk(1'b0), .ulpi_dir(1'b0), .ulpi_nxt(1'b1),
        .audio_l(16'd0), .audio_r(16'd0), .sd_miso(1'b1), .btn_nmi(1'b1)
    );
    integer i;
    task patch_rom(input [15:0] a, input [7:0] d);
        dut.g_models.memory.g_basic48.basic48.mem[a] = d;
    endtask
    initial begin
        #1;
        // As in tb_trdos_boot +BASIC_INIT, skip sizing and call TR-DOS at CLS.
        patch_rom(16'h11DA, 8'h21); patch_rom(16'h11DB, 8'hFF);
        patch_rom(16'h11DC, 8'hFF); patch_rom(16'h11DD, 8'hC3);
        patch_rom(16'h11DE, 8'hF0); patch_rom(16'h11DF, 8'h11);
        patch_rom(16'h1292, 8'hCD); patch_rom(16'h1293, 8'h00);
        patch_rom(16'h1294, 8'h3D);
        for (i = 0; i < 8192; i = i + 1) begin
            dut.g_models.memory.screens[0].mem[i] = 0;
            dut.g_models.memory.screens[1].mem[i] = 0;
        end
    end

    reg entered = 0, mode_e = 0, cat_seen = 0, submitted = 0;
    reg [15:0] pc = 0;
    reg wr_d = 0, mem_d = 0, selected = 0;
    reg [1:0] drive = 0;
    integer scans = 0, dffd = 0, p7ffd = 0;
    wire mem_wr = ~dut.nMREQ & ~dut.nWR;
    wire [7:0] d = dut.cpu_dout;
    always @(posedge dut.video_clk) begin
        wr_d <= dut.io_wr;
        mem_d <= mem_wr;
        if (dut.opcode_accept) begin
            pc <= dut.addr;
            if (dut.trdos_eff) entered <= 1;
            if (entered && !dut.trdos_eff && dut.addr == 16'h028E)
                scans <= scans + 1;
        end
        if (mem_wr && !mem_d && entered) begin
            if (caps && sym && dut.addr == 16'h5C41 && d == 1) mode_e <= 1;
            if (dut.addr == 16'h5C08) begin
                $display("LASTK=%02h PC=%04h", d, pc);
                if (nine && sym && mode_e && d == 8'hCF) cat_seen <= 1;
                if (enter && cat_seen && d == 8'h0D) submitted <= 1;
            end
        end
        if (submitted && dut.io_wr && !wr_d) begin
            if (dut.addr == 16'hDFFD) dffd <= dffd + 1;
            if (dut.addr == 16'h7FFD) p7ffd <= p7ffd + 1;
            if (dut.trdos_eff && (&dut.addr[4:0]) &&
                    (!dut.addr[7] || (&dut.addr[6:5]))) begin
                $display("CAT PC=%04h OUT %04h=%02h", pc, dut.addr, d);
                if (dut.addr[7:0] == 8'hFF) begin
                    selected <= d[2];
                    drive <= d[1:0];
                end
                // Require a real data or ID request. Ignore resets and $D0.
                if (dut.addr[7:0] == 8'h1F && selected &&
                        (d[7:5] == 3'b100 || d[7:4] == 4'hC)) begin
                    $display("CAT ROUTING PASS drive=%0d cmd=%02h DFFD=%0d 7FFD=%0d", drive, d, dffd, p7ffd);
                    $finish;
                end
            end
        end
    end
    initial begin
        wait (scans >= 10);
        // Spectrum48.asm L0284 and L034A. Extended mode, then SYMBOL+9.
        @(negedge dut.nINT); caps = 1; sym = 1;
        wait (mode_e);
        caps = 0; sym = 0;
        repeat (4) @(negedge dut.nINT);
        sym = 1; nine = 1;
        wait (cat_seen);
        sym = 0; nine = 0;
        repeat (4) @(negedge dut.nINT);
        enter = 1;
        wait (submitted);
        enter = 0;
        repeat (50) @(negedge dut.nINT);
        $fatal(1,"CAT no drive read after ENTER PC=%h DFFD=%0d 7FFD=%0d",pc,dffd,p7ffd);
    end
    initial begin
        repeat (200) #100000000;
        $fatal(1,"CAT timeout PC=%h scans=%0d mode=%b cat=%b enter=%b",pc,scans,mode_e,cat_seen,submitted);
    end
endmodule
