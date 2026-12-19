`timescale 1ns/1ps
module tb_models;
    reg clk=0,usb=0,rst=1,report=0;
    reg [7:0] k1=0,k4=0;
    always #5 clk=~clk;
    always #11 usb=~usb;
    wire [1:0] model;
    wire halt,sw,tick;
    model_select keys(usb,rst,1'b1,report,k1,8'd0,8'd0,k4,clk,rst,model,halt,sw,tick);
    reg [15:0] addr=0;
    reg [7:0] din=0;
    reg page=0,wr=0,mapped=0,ramwin=0;
    reg [2:0] dpage=0;
    wire [7:0] rb,q,video;
    wire sys;
    wire [6:0] bank;
    reg nmi_fetch=0;
    reg accept=0;
    zx_models mem(.clk(clk), .rst_n(rst&&!sw), .model(model), .dpage(dpage), .opcode_accept(accept),
        .addr(addr), .tstate2(1'b1), .nMREQ(!wr), .nWR(!wr), .nmi_fetch(nmi_fetch),
        .din(din), .ula_window(1'b0), .render_fetch(1'b0), .off_b(13'd0),
        .render_addr(13'd0), .page_wr(page), .div_map(mapped), .div_ramwin(ramwin),
        .ddr_q(8'hdb), .trdos(1'b0), .page_rb(rb), .mem_q(q), .render_q(video),
        .sys_sel(sys), .sys_bank(bank));
    // Same DUT with the 48K BASIC ROM derived from ROM1 (zx48_rom_patch).
    wire [7:0] rb2,qc,video2;
    wire sysc;
    wire [6:0] bank2;
    zx_models #(.COMPACT48(1'b1)) memc(.clk(clk), .rst_n(rst&&!sw), .model(model), .opcode_accept(accept),
        .dpage(dpage), .addr(addr), .tstate2(1'b1), .nMREQ(!wr), .nWR(!wr),
        .nmi_fetch(nmi_fetch), .din(din), .ula_window(1'b0), .render_fetch(1'b0),
        .off_b(13'd0), .render_addr(13'd0), .page_wr(page), .div_map(mapped),
        .div_ramwin(ramwin), .ddr_q(8'hdb), .trdos(1'b0), .page_rb(rb2),
        .mem_q(qc), .render_q(video2), .sys_sel(sysc), .sys_bank(bank2));
    // Third instance: the production TRDOS=1 build (stage 2).  Its own
    // address/din so it cannot disturb the two instances above; `page` and
    // `dpage` are shared so it tracks the same paging state.
    reg  [15:0] taddr=0;
    reg         trdos=0;
    wire [7:0]  rb3,tq,video3;
    wire        sys3;
    wire [6:0]  bank3;
    zx_models #(.TRDOS(1'b1)) memt(.clk(clk), .rst_n(rst&&!sw), .model(model), .opcode_accept(accept),
        .dpage(dpage), .addr(taddr), .tstate2(1'b1), .nMREQ(1'b1), .nWR(1'b1),
        .nmi_fetch(1'b0), .din(din), .ula_window(1'b0), .render_fetch(1'b0),
        .off_b(13'd0), .render_addr(13'd0), .page_wr(page), .div_map(mapped),
        .div_ramwin(ramwin), .ddr_q(8'hdb), .trdos(trdos), .page_rb(rb3),
        .mem_q(tq), .render_q(video3), .sys_sel(sys3), .sys_bank(bank3));
    // Reference 48K image, the same hex the BSRAM build reads via ROMFILE.
    reg [7:0] ref [0:16383];
    initial $readmemh("zx48.hex",ref);
    // Reference TR-DOS image (board/trdos.hex, generated from trdos.rom).
    reg [7:0] tref [0:16383];
    initial $readmemh("trdos.hex",tref);
    task send(input [7:0] a,b);
        begin
            @(negedge usb); k1=a; k4=b; report=1;
            @(negedge usb); report=0;
            repeat(10) @(negedge clk);
        end
    endtask
    task choose(input [7:0] key,input [1:0] m);
        begin
            send(0,0); send(key,0);
            if (!halt || sw) $fatal(1,"no CPU quiesce");
            repeat(130) @(negedge clk);
            if (!sw || model!==m) $fatal(1,"wrong reset or model");
            repeat(4050) @(negedge clk);
            send(0,key);
            if (halt || sw || model!==m) $fatal(1,"held key retriggered");
            dpage=0;                    // zx_top clears the $DFFD latch on reset
        end
    endtask
    task setpage(input [7:0] value);
        begin
            din=value; page=1; @(negedge clk); page=0; #1;
        end
    endtask
    task write(input [15:0] a,input [7:0] value);
        begin
            addr=a; din=value; wr=1; @(negedge clk); wr=0; @(negedge clk);
        end
    endtask
    task check(input [15:0] a,input [7:0] value);
        begin
            addr=a; @(negedge clk);
            if (q!==value) $fatal(1,"model %d addr %h got %h want %h",model,a,q,value);
        end
    endtask
    task exit_to_rom(input [15:0] origin, input [7:0] expected);
        begin
            @(negedge clk); mapped=1; accept=1; addr=origin; taddr=origin;
            @(negedge clk); accept=0; addr=origin+1; taddr=addr;
            repeat(3) @(negedge clk);
            addr='h1ffb; taddr=addr; accept=1;
            @(negedge clk); mapped=0; accept=0; addr=1; taddr=1;
            @(negedge clk);
            if (rb!==expected || rb2!==expected || rb3!==expected)
                $fatal(1,"esxDOS return model=%d page=%h want=%h",model,rb,expected);
            if (q!==(expected[4] ? 8'haf : 8'h01) || qc!==q || tq!==q)
                $fatal(1,"wrong first ROM byte %h",q);
        end
    endtask
    task check_title(input [63:0] title);
        integer j;
        begin
            for (j=0; j<8; j=j+1) check('h2755+j,title[63-j*8 -: 8]);
            check('h275d,'hff);
        end
    endtask
    task boot_editor;
        begin
            ramwin=0; setpage('h13);
            exit_to_rom('h1234,'h13);
            exit_to_rom('h0270,'h03);
            if (model==2) check_title("PENTAGON");
            else check_title("128     ");
            setpage(0);
        end
    endtask
    integer i;
    initial begin
        #1 rst=0; repeat(6) @(negedge clk); rst=1;
        send('h3a,'h3b); if (halt) $fatal(1,"ambiguous report");
        k1='h3b; repeat(15) @(negedge clk);
        if (halt) $fatal(1,"partial report");
        choose('h3a,1); check(10117,'h61);
        boot_editor;
        check('h66,'h5b); nmi_fetch=1; check('h66,'hf5); nmi_fetch=0;
        // The TRDOS=1 instance must not change models 1/2: with trdos=0 it has
        // to return exactly what the plain instance returns (ROM1/editor ROM).
        trdos=0;
        addr=10117; taddr=10117; @(negedge clk);
        if (tq!==q) $fatal(1,"TRDOS=1 broke model 1 addr 10117: %h != %h",tq,q);
        addr='h3D00; taddr='h3D00; @(negedge clk);
        if (tq!==q) $fatal(1,"TRDOS=1 broke model 1 $3D00: %h != %h",tq,q);
        write('h4000,45);
        for(i=0;i<8;i=i+1) begin
            setpage(i); addr='he000; #1;
            if (!sys || bank!==2*i+1) $fatal(1,"upper half");
            addr='hc000; #1;
            if (sys!==(i!=5 && i!=7) || bank!==2*i) $fatal(1,"lower half");
        end
        write('hc000,47);
        if(video!==45) $fatal(1,"page 5 display");
        setpage(13); check('hc000,45);
        if(video!==47) $fatal(1,"page 7 display");
        // --- $DFFD: Pentagon 1024 high page bits (64 x 16K = 1 MB) --------
        // zx_top latches din[2:0] of OUT ($DFFD) into `dpage` for MULTI &&
        // model==2 only; here that register is driven directly.  The physical
        // page is ppage = {dpage,page[2:0]}, so page 63 needs dpage=7,page=7.
        dpage=1; setpage(4);                    // ppage = 8+4 = 12
        addr='he000; #1; if (!sys || bank!==7'd25) $fatal(1,"dpage upper half");
        addr='hc000; #1; if (!sys || bank!==7'd24) $fatal(1,"dpage lower half");
        check('hc000,'hdb);                     // page 12 lives in DDR, not BSRAM
        // $4000-$7FFF (page 5) and $8000-$BFFF (page 2) are fixed: dpage must
        // not reach them, only the $C000-$FFFF window is paged from $DFFD.
        addr='h6000; #1; if (!sys || bank!==7'd11) $fatal(1,"fixed 6000 window");
        addr='ha000; #1; if (!sys || bank!==7'd5)  $fatal(1,"fixed a000 window");
        // The screen is the two fixed PHYSICAL pages 5/7: $DFFD cannot move
        // it.  With dpage=7,page[2:0]=5 the physical page is {7,5}=61, so
        // $C000-$DFFF is plain RAM (8K banks 122/123 -> DDR3 186/187) and
        // must not answer with a BSRAM screen half.
        dpage=7; setpage(5); addr='hc000; #1;
        if (!sys || bank!==7'd122) $fatal(1,"page 61 lower half is RAM");
        addr='he000; #1; if (!sys || bank!==7'd123) $fatal(1,"page 61 upper half");
        write('hc000,99);                      // must not reach the screen
        if(video!==45) $fatal(1,"dpage write hit the screen half");
        check('hc000,'hdb);                    // read comes from RAM, not BSRAM
        // page[3] still selects the half, and it is not part of ppage:
        // same physical page 61, the displayed half becomes 1 (47).
        setpage(13);
        if(video!==47) $fatal(1,"dpage broke the screen half select");
        addr='hc000; #1; if (!sys || bank!==7'd122) $fatal(1,"half bit paged");
        // dpage=0: page 5/7 are the screen again, exactly as before $DFFD.
        dpage=0; setpage(5); addr='hc000; #1;
        if (sys) $fatal(1,"page 5 screen lost");
        write('hc000,53);
        if(video!==53) $fatal(1,"screen write after dpage=0");
        check('hc000,53);
        dpage=7; setpage(7);                    // ppage = 63 -> sys page 127
        addr='he000; #1; if (!sys || bank!==7'd127) $fatal(1,"page 63 upper");
        check('he000,'hdb);
        dpage=0;
        setpage('h32); setpage(0);
        if(rb!=='h32) $fatal(1,"lock");
        exit_to_rom('h0270,'h32);
        check(1,'haf);
        mapped=1; check(1,'h31); check('h2000,'hdb);
        ramwin=1; check(1,'hdb); mapped=0;
        choose('h3b,2); check(10117,'h52);
        // Same for model 2 (Pentagon: ROM1 + patch).
        addr='h0000; taddr='h0000; @(negedge clk);
        if (tq!==q) $fatal(1,"TRDOS=1 broke model 2 $0000: %h != %h",tq,q);
        if(rb!==0) $fatal(1,"lock not reset");
        boot_editor;
        // $DFFD is NOT gated by the $7FFD lock bit: on a Pentagon page[5] locks
        // only $7FFD, so the low bits freeze while dpage keeps moving.
        setpage('h30);                          // lock=1, ROM1, page[2:0]=0
        if (rb!=='h30) $fatal(1,"lock for DFFD case");
        dpage=2; addr='he000; #1;
        if (!sys || bank!==7'd33) $fatal(1,"dpage blocked by 7FFD lock");
        setpage(0);                             // still locked -> ignored
        if (rb!=='h30) $fatal(1,"lock leaked");
        dpage=0;
        choose('h3c,0); setpage(7);
        if(rb!==16) $fatal(1,"48K paging");
        exit_to_rom('h0270,'h10);
        check(1,'haf);
        // --- 48K ROM: full 16384-byte comparison ---------------------------
        // COMPACT48=0 keeps the real 16K BSRAM copy, COMPACT48=1 rebuilds the
        // same image from ROM1 (20 constants + forced $FF at $386E-$3CFF).
        // $0066, every patched byte and both window edges are covered by the
        // sweep, so a slip in either path fails with its own address.
        ramwin=0;
        check('h0066,ref['h0066]);
        check('h386D,ref['h386D]);
        check('h386E,ref['h386E]);
        check('h3CFF,ref['h3CFF]);
        check('h3D00,ref['h3D00]);
        for (i=0;i<16384;i=i+1) begin
            addr=i; @(negedge clk);
            if (q!==ref[i])  $fatal(1,"COMPACT48=0 ROM $%04h got %h want %h",addr,q,ref[i]);
            if (qc!==ref[i]) $fatal(1,"COMPACT48=1 ROM $%04h got %h want %h",addr,qc,ref[i]);
        end
        // A stable address alone cannot see a patch that compares the LIVE bus
        // instead of the registered one: both inputs then agree.  zx_rom is one
        // video_clk behind the bus, so stream addresses and check the byte in
        // the cycle after the bus has moved on -- that is where a patch on
        // `addr` instead of `rom_addr` corrupts the byte.
        addr=0; @(negedge clk);                 // rom_addr=0, r1=ref[0]
        for (i=0;i<16384;i=i+1) begin
            // Wrap inside $0000-$3FFF: past $4000 the call is RAM/screen, not ROM.
            addr=(i+1)&14'h3FFF; #1;            // bus moves on, same cycle
            if (q!==ref[i])  $fatal(1,"COMPACT48=0 stream $%04h got %h want %h",i,q,ref[i]);
            if (qc!==ref[i]) $fatal(1,"COMPACT48=1 stream $%04h got %h want %h",i,qc,ref[i]);
            @(negedge clk);                     // next cycle: rom_addr=i+1
        end
        // --- TR-DOS ROM (stage 2) ------------------------------------------
        // Third instance (TRDOS=1).  Reference: board/trdos.hex, generated by
        // prepare_models.py from ref/.../rom/src/trdos.rom.  Pin the bytes the
        // Beta entry sequence depends on, otherwise a wrong image would still
        // "agree with itself".
        if (tref['h3D00]!==8'h00) $fatal(1,"trdos.hex $3D00 is %h, not $00 (NOP)",tref['h3D00]);
        if (tref['h3D01]!==8'h18) $fatal(1,"trdos.hex $3D01 is %h, not $18 (JR)",tref['h3D01]);
        if (tref['h0066]!==8'hC3) $fatal(1,"trdos.hex $0066 is %h, not $C3 (JP)",tref['h0066]);
        // Guard for the DOCUMENTED entries: $3D00 (RANDOMIZE USR 15616) and
        // $3D03 (15619) are $00 in BOTH images, so the first opcode the CPU
        // executes is a NOP whichever branch of the window mux answers the
        // entry fetch.  A swapped or patched image that changes them fails
        // here, independently of the mux debate.
        if (ref['h3D03]!==8'h00) $fatal(1,"zx48.hex $3D03 is %h, not $00",ref['h3D03]);
        if (tref['h3D03]!==8'h00) $fatal(1,"trdos.hex $3D03 is %h, not $00",tref['h3D03]);
        // $3D00 is $00 (NOP) in the ZX ROMs too; $3D0E is where the images
        // really differ ($10 = font byte in the ZX ROM, $18 in TR-DOS), so it
        // proves the mux follows `trdos` (the LEVEL eff of rtl/trdos_ovl.v).
        if (ref['h3D0E]!==8'h10) $fatal(1,"zx48.hex $3D0E is %h, not $10",ref['h3D0E]);
        if (tref['h3D0E]!==8'h18) $fatal(1,"trdos.hex $3D0E is %h, not $18",tref['h3D0E]);
        if (ref['h3D00]!==8'h00) $fatal(1,"zx48.hex $3D00 is %h, not $00",ref['h3D00]);
        if (tref['h3D13]!==8'h00) $fatal(1,"trdos.hex $3D13 is %h, not $00",tref['h3D13]);
        // trdos=0: the same addresses are still the 48K image.
        trdos=0;
        taddr='h0000; @(negedge clk); if (tq!==ref['h0000]) $fatal(1,"trdos=0 $0000 got %h want %h",tq,ref['h0000]);
        taddr='h0066; @(negedge clk); if (tq!==ref['h0066]) $fatal(1,"trdos=0 $0066 got %h want %h",tq,ref['h0066]);
        taddr='h3D00; @(negedge clk); if (tq!==ref['h3D00]) $fatal(1,"trdos=0 $3D00 got %h want %h",tq,ref['h3D00]);
        taddr='h3D01; @(negedge clk); if (tq!==ref['h3D01]) $fatal(1,"trdos=0 $3D01 got %h want %h",tq,ref['h3D01]);
        taddr='h3D0E; @(negedge clk); if (tq!==ref['h3D0E]) $fatal(1,"trdos=0 $3D0E got %h want %h",tq,ref['h3D0E]);
        taddr='h3D13; @(negedge clk); if (tq!==ref['h3D13]) $fatal(1,"trdos=0 $3D13 got %h want %h",tq,ref['h3D13]);
        taddr='h3FFF; @(negedge clk); if (tq!==ref['h3FFF]) $fatal(1,"trdos=0 $3FFF got %h want %h",tq,ref['h3FFF]);
        // trdos=1: the same addresses come from trdos.hex.
        trdos=1;
        taddr='h0000; @(negedge clk); if (tq!==tref['h0000]) $fatal(1,"trdos=1 $0000 got %h want %h",tq,tref['h0000]);
        taddr='h0066; @(negedge clk); if (tq!==tref['h0066]) $fatal(1,"trdos=1 $0066 got %h want %h",tq,tref['h0066]);
        taddr='h3D00; @(negedge clk); if (tq!==tref['h3D00]) $fatal(1,"trdos=1 $3D00 got %h want %h",tq,tref['h3D00]);
        taddr='h3D01; @(negedge clk); if (tq!==tref['h3D01]) $fatal(1,"trdos=1 $3D01 got %h want %h",tq,tref['h3D01]);
        taddr='h3D13; @(negedge clk); if (tq!==tref['h3D13]) $fatal(1,"trdos=1 $3D13 got %h want %h",tq,tref['h3D13]);
        taddr='h3D0E; @(negedge clk); if (tq!==tref['h3D0E]) $fatal(1,"trdos=1 $3D0E got %h want %h",tq,tref['h3D0E]);
        taddr='h3FFF; @(negedge clk); if (tq!==tref['h3FFF]) $fatal(1,"trdos=1 $3FFF got %h want %h",tq,tref['h3FFF]);
        // Whole 16K window against the TR-DOS image.
        taddr=0; @(negedge clk);
        for (i=0;i<16384;i=i+1) begin
            taddr=i; @(negedge clk);
            if (tq!==tref[i]) $fatal(1,"TRDOS ROM $%04h got %h want %h",i,tq,tref[i]);
        end
        // And back: trdos=0 is the 48K image again (no sticky mux state).
        trdos=0; taddr=0; @(negedge clk);
        if (tq!==ref[0]) $fatal(1,"trdos=0 after the sweep got %h want %h",tq,ref[0]);
        $display("PASS tb_models"); $finish;
    end
endmodule
