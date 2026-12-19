`default_nettype none
`timescale 1ps/1ps
// ============================================================================
//  tb_trace.v -- self-checking unit test for rtl/dbg/trace_buf.v
// ----------------------------------------------------------------------------
//  A small ring (8 lines) keeps the run short; the DDR line port is a
//  behavioural model with a 3-clk latency and a `stall` input that holds
//  tr_ready low.  Nothing here touches rtl/div_ram.v.
//
//  Proven by explicit byte comparisons on the decoded dump:
//    A  discontinuity filter: two records out of six fetches, byte layout
//    B  full mode: every fetch stored, two records per line, oldest first
//    C  context byte: overlay/TRDOS/automap/conmem, /INT, WAIT, NMI-once
//    D  wrap: ring index wraps, dump reports the newest DUMP_LINES lines
//    E  loss: a stalled port fills the queue, records are dropped and counted
//    F  framing: AA 5A 54 01 / fields / AA 5A 54 02, tx_hold span
//    G  ddr_fault aborts a dump and the module still accepts a new session
//    H  a dump of an empty ring still emits header (n=0) + trailer
// ============================================================================
module tb_trace;

    localparam integer DIV  = 4;              // UART divider, clk cycles
    localparam integer RING = 8;
    localparam integer DLIN = 4;
    localparam integer HALF = DIV / 2;

    reg clk = 1'b0;
    always #10000 clk = ~clk;                 // 20 ns, 50 MHz

    reg rst_n = 1'b0;
    reg        m1 = 1'b0;
    reg [15:0] pc = 16'h0000;
    reg [7:0]  op = 8'h00, page = 8'h00, bank = 8'h00;
    reg [3:0]  ctx = 4'h0;
    reg        wait_now = 1'b0, int_req = 1'b0, nmi = 1'b0;
    reg        start = 1'b0, stop = 1'b0, dump_req = 1'b0, full = 1'b0;
    reg        stat_busy = 1'b0, ddr_fault = 1'b0;

    wire        active, dumping, lost, tx_hold, txd;
    wire        tr_valid, tr_write;
    wire [14:0]  tr_line;
    wire [127:0] tr_wdata;
    reg         tr_done  = 1'b0;
    reg [127:0] tr_rdata = 128'd0;

    // ------------------------------------------------------------- fake DDR
    reg [127:0] mem [0:RING-1];
    reg         stall   = 1'b0;
    reg         dd_busy = 1'b0;
    reg [2:0]   dd_dly  = 3'd0;
    reg         dd_wr   = 1'b0;
    reg [14:0]  dd_addr = 15'd0;
    wire        tr_ready = !dd_busy && !stall;
    integer     nacc = 0;

    trace_buf #(.RING_LINES(RING[15:0]), .DUMP_LINES(DLIN[15:0]),
                .UART_DIV(DIV)) dut (
        .clk       (clk),
        .rst_n     (rst_n),
        .m1        (m1),
        .pc        (pc),
        .op        (op),
        .page      (page),
        .bank      (bank),
        .ctx       (ctx),
        .wait_now  (wait_now),
        .int_req   (int_req),
        .nmi       (nmi),
        .start     (start),
        .stop      (stop),
        .dump_req  (dump_req),
        .full      (full),
        .active    (active),
        .dumping   (dumping),
        .lost      (lost),
        .tx_hold   (tx_hold),
        .txd       (txd),
        .stat_busy (stat_busy),
        .ddr_fault (ddr_fault),
        .tr_valid  (tr_valid),
        .tr_ready  (tr_ready),
        .tr_write  (tr_write),
        .tr_line   (tr_line),
        .tr_wdata  (tr_wdata),
        .tr_done   (tr_done),
        .tr_rdata  (tr_rdata)
    );

    // One line buffer of 128 bits per ring slot; latency 4 clk, one outstanding.
    always @(posedge clk) begin
        tr_done <= 1'b0;
        if (!rst_n) begin
            dd_busy <= 1'b0;
            dd_dly  <= 3'd0;
        end else if (!dd_busy) begin
            if (tr_ready && tr_valid) begin
                dd_busy <= 1'b1;
                dd_dly  <= 3'd0;
                dd_addr <= tr_line;
                dd_wr   <= tr_write;
                nacc    <= nacc + 1;
                if (tr_write) mem[tr_line[2:0]] <= tr_wdata;
            end
        end else if (dd_dly == 3'd3) begin
            dd_busy <= 1'b0;
            tr_done <= 1'b1;
            if (!dd_wr) tr_rdata <= mem[dd_addr[2:0]];
        end else begin
            dd_dly <= dd_dly + 3'd1;
        end
    end

    // ---------------------------------------------------------- UART receiver
    reg [7:0]  rxq [0:2047];
    integer    rxw = 0;
    integer    rx_framing = 0;
    reg        rx_act = 1'b0;
    reg [15:0] rxc = 16'd0;
    reg [15:0] rx_next = 16'd0;
    reg [3:0]  rxb = 4'd0;
    reg [7:0]  rxs = 8'h00;

    always @(posedge clk) begin
        if (!rx_act) begin
            if (!txd) begin
                rx_act  <= 1'b1;
                rxc     <= 16'd0;
                rx_next <= HALF[15:0];
                rxb     <= 4'd0;
                rxs     <= 8'h00;
            end
        end else begin
            rxc <= rxc + 16'd1;
            if (rxc == rx_next) begin
                case (rxb)
                4'd0: begin
                    if (txd !== 1'b0) rx_act <= 1'b0;      // false start
                    else begin
                        rxb     <= 4'd1;
                        rx_next <= rx_next + DIV[15:0];
                    end
                end
                4'd1, 4'd2, 4'd3, 4'd4, 4'd5, 4'd6, 4'd7, 4'd8: begin
                    rxs     <= {txd, rxs[7:1]};            // LSB first
                    rxb     <= rxb + 4'd1;
                    rx_next <= rx_next + DIV[15:0];
                end
                default: begin
                    if (txd !== 1'b1) rx_framing <= rx_framing + 1;
                    if (rxw < 2048) begin
                        rxq[rxw] <= rxs;
                        rxw      <= rxw + 1;
                    end
                    rx_act <= 1'b0;
                end
                endcase
            end
        end
    end

    // ---------------------------------------------------------------- helpers
    integer errors  = 0;
    integer m1n     = 0;
    integer last_cnt = 0;

    task expect_eq(input integer id, input [31:0] got, input [31:0] exp);
        begin
            if (got !== exp) begin
                errors = errors + 1;
                $display("FAIL check %0d: got %08h expected %08h (t=%0t)",
                         id, got, exp, $time);
            end
        end
    endtask

    task do_start(input f);
        begin
            @(negedge clk);
            full  = f;
            start = 1'b1;
            @(negedge clk);
            start = 1'b0;
            @(posedge clk);            // let active_r drop before waiting
            wait (active === 1'b1);
            @(posedge clk);
        end
    endtask

    task do_fetch(input [15:0] p, input [7:0] o);
        begin
            last_cnt = m1n;
            pc = p;
            op = o;
            @(negedge clk);
            m1   = 1'b1;
            @(posedge clk);
            @(negedge clk);
            m1   = 1'b0;
            m1n  = m1n + 1;
            repeat (6) @(posedge clk);
        end
    endtask

    task do_pulse_nmi;
        begin
            @(negedge clk);
            nmi = 1'b1;
            @(negedge clk);
            nmi = 1'b0;
        end
    endtask

    task do_dump;
        integer k;
        begin
            @(negedge clk);
            dump_req = 1'b1;
            @(negedge clk);
            dump_req = 1'b0;
            k = 0;
            while (tx_hold !== 1'b1 && k < 200) begin
                @(posedge clk);
                k = k + 1;
            end
            if (tx_hold !== 1'b1) begin
                errors = errors + 1;
                $display("FAIL check 90: tx_hold never rose (t=%0t)", $time);
            end
            k = 0;
            while (tx_hold === 1'b1 && k < 400000) begin
                @(posedge clk);
                k = k + 1;
            end
            if (tx_hold === 1'b1) begin
                errors = errors + 1;
                $display("FAIL check 91: dump never finished (t=%0t)", $time);
            end
            repeat (4) @(posedge clk);
            if (dumping !== 1'b0) begin
                errors = errors + 1;
                $display("FAIL check 92: dumping still high (t=%0t)", $time);
            end
        end
    endtask

    function [7:0] line_byte;
        input integer slot;
        input integer k;
        begin
            line_byte = rxq[10 + slot * 16 + k];
        end
    endfunction

    function [7:0] hdr_byte;
        input integer k;
        begin
            hdr_byte = rxq[k];
        end
    endfunction

    // ------------------------------------------------------------------- test
    integer i;

    initial begin
        rst_n = 1'b0;
        repeat (4) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        // ------------------------------------------------ A: the PC filter
        $display("--- A: discontinuity filter ---");
        rxw = 0;
        ctx = 4'h0; wait_now = 1'b0; int_req = 1'b0;
        do_start(1'b0);
        page = 8'h10; bank = 8'h22;
        do_fetch(16'h0000, 8'h11);         // stored: first fetch of the session
        do_fetch(16'h0001, 8'h22);         // sequential
        do_fetch(16'h0002, 8'h33);
        do_fetch(16'h0003, 8'h44);
        page = 8'h30; bank = 8'h44;
        do_fetch(16'h0100, 8'h55);         // stored: prev+4 is 0x0007
        do_fetch(16'h0101, 8'h66);         // sequential
        do_dump();

        expect_eq( 1, hdr_byte(0), 8'hAA);
        expect_eq( 2, hdr_byte(1), 8'h5A);
        expect_eq( 3, hdr_byte(2), 8'h54);
        expect_eq( 4, hdr_byte(3), 8'h01);
        expect_eq( 5, hdr_byte(4), 8'd1);           // n = 1 line
        expect_eq( 6, hdr_byte(5), 8'd0);
        expect_eq( 7, hdr_byte(6), 8'd0);           // first = 0
        expect_eq( 8, hdr_byte(7), 8'd0);
        expect_eq( 9, hdr_byte(8), 8'd0);           // lost = 0
        expect_eq(10, hdr_byte(9), 8'd0);
        expect_eq(11, line_byte(0, 0), 8'h00);      // pc lo
        expect_eq(12, line_byte(0, 1), 8'h00);      // pc hi
        expect_eq(13, line_byte(0, 2), 8'h11);      // op
        expect_eq(14, line_byte(0, 3), 8'h00);      // ctx
        expect_eq(15, line_byte(0, 4), 8'h10);      // page
        expect_eq(16, line_byte(0, 5), 8'h22);      // bank
        expect_eq(17, line_byte(0, 6), 8'd0);       // m1 counter lo
        expect_eq(18, line_byte(0, 7), 8'd0);
        expect_eq(19, line_byte(0, 8), 8'h00);      // pc lo
        expect_eq(20, line_byte(0, 9), 8'h01);      // pc hi
        expect_eq(21, line_byte(0,10), 8'h55);      // op
        expect_eq(22, line_byte(0,11), 8'h00);      // ctx
        expect_eq(23, line_byte(0,12), 8'h30);      // page
        expect_eq(24, line_byte(0,13), 8'h44);      // bank
        expect_eq(25, line_byte(0,14), 8'd4);       // m1 counter lo
        expect_eq(26, line_byte(0,15), 8'd0);
        expect_eq(27, hdr_byte(26), 8'hAA);
        expect_eq(28, hdr_byte(27), 8'h5A);
        expect_eq(29, hdr_byte(28), 8'h54);
        expect_eq(30, hdr_byte(29), 8'h02);
        expect_eq(31, rxw, 30);
        expect_eq(32, active, 1'b0);                // a dump stops capture

        // ---------------------------------------------- B: full mode, order
        $display("--- B: full mode ---");
        rxw = 0;
        do_start(1'b1);
        page = 8'h08; bank = 8'h77;
        do_fetch(16'h1000, 8'hA0);                  // m1_cnt 6
        do_fetch(16'h1001, 8'hA1);
        do_fetch(16'h1002, 8'hA2);
        do_fetch(16'h1003, 8'hA3);                  // m1_cnt 9
        do_dump();

        expect_eq(40, hdr_byte(4), 8'd2);           // n = 2 lines
        expect_eq(41, hdr_byte(5), 8'd0);
        expect_eq(42, hdr_byte(6), 8'd0);           // first = 0
        expect_eq(43, line_byte(0, 0), 8'h00);      // 0x1000
        expect_eq(44, line_byte(0, 1), 8'h10);
        expect_eq(45, line_byte(0, 2), 8'hA0);
        expect_eq(46, line_byte(0, 6), 8'd6);       // counter follows the fetch
        expect_eq(47, line_byte(0, 8), 8'h01);      // 0x1001
        expect_eq(48, line_byte(0, 9), 8'h10);
        expect_eq(49, line_byte(0,10), 8'hA1);
        expect_eq(50, line_byte(0,14), 8'd7);
        expect_eq(51, line_byte(1, 0), 8'h02);      // 0x1002
        expect_eq(52, line_byte(1, 1), 8'h10);
        expect_eq(53, line_byte(1, 2), 8'hA2);
        expect_eq(54, line_byte(1, 6), 8'd8);
        expect_eq(55, line_byte(1, 8), 8'h03);      // 0x1003
        expect_eq(56, line_byte(1, 9), 8'h10);
        expect_eq(57, line_byte(1,10), 8'hA3);
        expect_eq(58, line_byte(1,14), 8'd9);
        expect_eq(59, hdr_byte(10 + 32 + 0), 8'hAA);
        expect_eq(60, hdr_byte(10 + 32 + 3), 8'h02);
        expect_eq(61, rxw, 10 + 32 + 4);

        // ----------------------------------------------------- C: context byte
        $display("--- C: context byte and NMI ---");
        rxw = 0;
        do_start(1'b0);
        ctx = 4'b1011; wait_now = 1'b1; int_req = 1'b1;
        page = 8'h55; bank = 8'hAA;
        do_fetch(16'h3000, 8'h3E);                  // {0,1,1,0,1011} = 0x3B
        do_pulse_nmi;
        wait_now = 1'b0; int_req = 1'b0;            // ctx {0,0,0,1,1011} = 0x1B
        do_fetch(16'h3001, 8'h76);                  // stored: NMI pending
        do_dump();

        expect_eq(70, hdr_byte(4), 8'd1);
        expect_eq(71, line_byte(0, 3), 8'h6B);      // {0,wait,int,0,1011}
        expect_eq(72, line_byte(0,11), 8'h1B);
        expect_eq(73, line_byte(0, 0), 8'h00);      // 0x3000
        expect_eq(74, line_byte(0, 8), 8'h01);      // 0x3001
        expect_eq(75, line_byte(0, 9), 8'h30);
        expect_eq(76, line_byte(0,12), 8'h55);      // page unchanged
        expect_eq(77, line_byte(0,13), 8'hAA);

        // ----------------------------------------------------------- D: wrap
        $display("--- D: ring wrap ---");
        rxw = 0;
        ctx = 4'h0;
        do_start(1'b1);
        page = 8'hC0; bank = 8'h01;
        for (i = 0; i < 20; i = i + 1)
            do_fetch(16'h4000 + i[15:0], 8'h40 + i[7:0]);
        do_dump();

        expect_eq(80, hdr_byte(4), 8'd4);           // DUMP_LINES = 4
        expect_eq(81, hdr_byte(5), 8'd0);
        expect_eq(82, hdr_byte(6), 8'd6);           // wr_line 2 -> first 6
        expect_eq(83, hdr_byte(7), 8'd0);
        expect_eq(84, line_byte(0, 0), 8'h0C);      // 0x400C
        expect_eq(85, line_byte(0, 1), 8'h40);
        expect_eq(86, line_byte(0, 8), 8'h0D);      // 0x400D
        expect_eq(87, line_byte(1, 0), 8'h0E);      // 0x400E
        expect_eq(88, line_byte(3, 8), 8'h13);      // 0x4013 (last stored)
        expect_eq(89, hdr_byte(10 + 64 + 0), 8'hAA);
        expect_eq(90, hdr_byte(10 + 64 + 3), 8'h02);
        expect_eq(91, rxw, 10 + 64 + 4);

        // ----------------------------------------------------------- E: loss
        // Every fetch is taken (full mode) while the port is stalled: one line
        // sticks in the writer, two fill the queue, and from the 7th record on
        // each *pair* is dropped and counted.  11 records -> 3 lines stored,
        // 4 records dropped, plus the dangling half record at the dump request
        // = 5.
        $display("--- E: loss accounting ---");
        rxw = 0;
        stall = 1'b1;
        do_start(1'b1);
        page = 8'h00; bank = 8'h10;
        for (i = 0; i < 11; i = i + 1)
            do_fetch(16'h5000 + i[15:0], 8'h50 + i[7:0]);
        expect_eq(100, lost, 1'b1);                 // records were dropped
        expect_eq(101, dut.lost_cnt, 16'd4);        // two whole lines
        expect_eq(102, dut.written, 16'd0);         // nothing reached the DDR yet
        stall = 1'b0;
        repeat (60) @(posedge clk);
        do_dump();

        expect_eq(103, hdr_byte(4), 8'd3);          // three complete lines
        expect_eq(104, hdr_byte(8), 8'd5);          // lost = 5 records
        expect_eq(105, hdr_byte(9), 8'd0);
        expect_eq(106, line_byte(0, 0), 8'h00);     // 0x5000
        expect_eq(107, line_byte(0, 8), 8'h01);     // 0x5001
        expect_eq(108, line_byte(1, 0), 8'h02);     // 0x5002
        expect_eq(109, line_byte(1, 8), 8'h03);     // 0x5003
        expect_eq(110, line_byte(2, 0), 8'h04);     // 0x5004
        expect_eq(111, line_byte(2, 8), 8'h05);     // 0x5005
        expect_eq(112, rxw, 10 + 48 + 4);

        // --------------------------------------------------- G: ddr_fault
        $display("--- G: ddr_fault abort and restart ---");
        rxw = 0;
        do_start(1'b1);
        page = 8'h00; bank = 8'h00;
        do_fetch(16'h6000, 8'h00);
        do_fetch(16'h6001, 8'h01);
        @(negedge clk);
        dump_req = 1'b1;
        @(negedge clk);
        dump_req = 1'b0;
        i = 0;
        while (rxw < 4 && i < 4000) begin
            @(posedge clk);
            i = i + 1;
        end
        if (rxw < 4) begin
            errors = errors + 1;
            $display("FAIL check 120: dump produced no bytes (t=%0t)", $time);
        end
        // Abort inside the next byte, rather than in the inter-byte gap.
        while (!dut.tx_send) @(negedge clk);
        if (dut.tx_busy) $fatal(1, "G: expected old tx_send before UART acceptance");
        ddr_fault = 1'b1;
        @(negedge clk);
        expect_eq(121, dumping, 1'b0);
        if (!dut.tx_busy || !tx_hold) $fatal(1, "G: fault lost pending UART byte ownership");
        i = 0;
        while (dut.tx_busy && i < 12*DIV) begin
            if (!tx_hold) $fatal(1, "G: tx_hold fell inside UART byte");
            @(negedge clk);
            i = i + 1;
        end
        repeat (3) @(negedge clk);
        if (dut.tx_busy || tx_hold || rx_act) $fatal(1, "G: UART did not drain/release");
        expect_eq(122, rxw, 5);
        expect_eq(131, rxq[4], 1);                   // pending header n_lo completed
        ddr_fault = 1'b0;

        rxw = 0;
        do_start(1'b1);                             // a new session still works
        do_fetch(16'h6100, 8'h11);
        do_fetch(16'h6101, 8'h22);
        do_dump();
        expect_eq(123, hdr_byte(4), 8'd1);
        expect_eq(124, line_byte(0, 0), 8'h00);     // 0x6100
        expect_eq(125, line_byte(0, 1), 8'h61);
        expect_eq(126, line_byte(0, 8), 8'h01);
        expect_eq(127, line_byte(0, 9), 8'h61);
        expect_eq(128, line_byte(0, 2), 8'h11);
        expect_eq(129, line_byte(0,10), 8'h22);
        expect_eq(130, rx_framing, 0);

        // -------------------------------------------- H: empty ring dump
        // A dump with no stored line must still emit the header (n=0) followed
        // by the trailer; a lone trailer is not a parseable frame.
        $display("--- H: empty ring dump ---");
        rxw = 0;
        do_start(1'b0);
        do_dump();

        expect_eq(140, hdr_byte(0), 8'hAA);
        expect_eq(141, hdr_byte(1), 8'h5A);
        expect_eq(142, hdr_byte(2), 8'h54);
        expect_eq(143, hdr_byte(3), 8'h01);
        expect_eq(144, hdr_byte(4), 8'd0);          // n = 0 lines
        expect_eq(145, hdr_byte(5), 8'd0);
        expect_eq(146, hdr_byte(8), 8'd0);          // lost = 0
        expect_eq(147, hdr_byte(10), 8'hAA);        // trailer follows the header
        expect_eq(148, hdr_byte(11), 8'h5A);
        expect_eq(149, hdr_byte(12), 8'h54);
        expect_eq(150, hdr_byte(13), 8'h02);
        expect_eq(151, rxw, 14);
        expect_eq(152, rx_framing, 0);

        // I: preserve the existing nonzero loss history across cancelled START.
        $display("--- I: pending START + DUMP preserves history/losses ---");
        do_start(1'b1);
        stall = 1'b1;
        for (i = 0; i < 10; i = i + 1)
            do_fetch(16'h7000+i, 8'h80+i);
        stall = 1'b0;
        repeat (60) @(negedge clk);
        expect_eq(160, dut.written, 3);
        expect_eq(161, dut.lost_cnt, 4);
        rxw = 0;
        @(negedge clk); start = 1;
        @(negedge clk); start = 0; dump_req = 1;
        if (!dut.start_wait || !dut.f_empty || dut.wst != 0)
            $fatal(1, "I: pending START collision not reached");
        @(negedge clk); dump_req = 0;
        expect_eq(162, active, 0);
        expect_eq(163, dut.written, 3);
        expect_eq(164, dut.lost_cnt, 4);
        while (tx_hold) begin
            if (active) $fatal(1, "I: capture rearmed during dump");
            @(negedge clk);
        end
        expect_eq(165, rxw, 62);
        expect_eq(166, hdr_byte(4), 3);
        expect_eq(167, hdr_byte(8), 4);
        for (i = 0; i < 6; i = i + 1) begin
            expect_eq(168, line_byte(i/2, (i%2)*8), i);
            expect_eq(169, line_byte(i/2, (i%2)*8+1), 8'h70);
            expect_eq(185, line_byte(i/2, (i%2)*8+2), 8'h80+i);
        end

        $display("--- J: pending START + STOP accounts half exactly once ---");
        do_start(1'b1);
        do_fetch(16'h7200, 8'h12);
        do_fetch(16'h7201, 8'h34);
        do_fetch(16'h7202, 8'h56);
        @(negedge clk); start = 1;
        @(negedge clk); start = 0; stop = 1;
        if (!dut.start_wait || !dut.s_half || !dut.f_empty || dut.wst != 0)
            $fatal(1, "J: pending START/half collision not reached");
        @(negedge clk); stop = 0;
        repeat (4) @(negedge clk);
        expect_eq(170, active, 0);
        expect_eq(171, dut.start_wait, 0);
        expect_eq(172, dut.s_half, 0);
        expect_eq(173, dut.lost_cnt, 1);
        expect_eq(174, dut.written, 1);
        rxw = 0;
        do_dump();
        expect_eq(175, hdr_byte(8), 1);
        expect_eq(176, hdr_byte(4), 1);
        expect_eq(177, dut.lost_cnt, 1);

        // Unit-level digital timing contract using a modeled stat_busy input.
        // This does not cover the full stat_log + UART mux integration or
        // analog metastability; no synchronizer-flop stimulus models that.
        $display("--- K: saturated idle, delayed stat_busy after DUMP ---");
        repeat (260) @(negedge clk);
        if (dut.sb_idle !== 255) $fatal(1, "K: idle counter not saturated");
        rxw = 0;
        @(negedge clk); dump_req = 1;
        @(negedge clk); dump_req = 0;
        for (i = 0; i < 6; i = i + 1) begin
            if (!txd || dut.tx_send || dut.tx_busy) $fatal(1, "K: UART started before delayed busy");
            @(negedge clk);
        end
        stat_busy = 1;
        repeat (12) begin
            @(negedge clk);
            if (!txd || dut.tx_send || dut.tx_busy) $fatal(1, "K: UART overlaps status frame");
        end
        stat_busy = 0;
        repeat (64) begin
            @(negedge clk);
            if (!txd || dut.tx_send || dut.tx_busy) $fatal(1, "K: UART started before 64 post-busy clocks");
        end
        while (tx_hold) @(negedge clk);
        expect_eq(180, rxw, 30);

        $display("--- L: sticky fault blocks START metadata reset ---");
        @(negedge clk); start = 1;
        @(negedge clk); start = 0; ddr_fault = 1;
        if (!dut.start_wait) $fatal(1, "L: fault did not meet pending START");
        @(negedge clk); start = 1;
        repeat (6) @(negedge clk);
        start = 0;
        expect_eq(181, dut.written, 1);
        expect_eq(182, dut.lost_cnt, 1);
        expect_eq(183, dut.start_wait, 0);
        expect_eq(184, active, 0);

        if (errors == 0) $display("PASS tb_trace (lines accepted=%0d)", nacc);
        else begin
            $display("FAIL tb_trace: %0d error(s)", errors);
            $fatal;
        end
        $finish;
    end

    initial begin
        repeat (250000) @(posedge clk);              // 5 ms watchdog
        $display("FAIL tb_trace: timeout at %0t", $time);
        $fatal;
    end

endmodule

`default_nettype wire
