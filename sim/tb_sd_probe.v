`timescale 1ns / 1ps
`default_nettype none
// ============================================================================
//  tb_sd_probe.v -- unit test for rtl/dbg/sd_probe.v
//
//  Models a microSD card in SPI mode (CMD0 -> $01, CMD8 -> $01 + $000001AA,
//  CMD55 -> $01, ACMD41 -> $00) and checks that the probe reports
//      code = 6 (ready), R1(CMD0) = $01, R1(CMD8) = $01, R1(ACMD41) = $00,
//      R7 = $000001AA.
//  The +nocase run ties MISO high (empty slot) and expects $FF everywhere.
//
//     iverilog -g2005 -o sdprobe.vvp ../rtl/dbg/sd_probe.v tb_sd_probe.v
//     vvp sdprobe.vvp            # card present
//     vvp sdprobe.vvp +nocase    # no card
// ============================================================================

module tb_sd_probe;

    localparam integer BITDIV = 8;          // keep the test short

    reg         clk = 1'b0;
    always #10 clk = ~clk;                  // 50 MHz stand-in for 27 MHz

    reg         rst = 1'b1;
    wire        sd_clk, sd_mosi, sd_cs, miso;
    wire        busy, done;
    wire [7:0]  r1_c0, r1_c8, r1_c41, code;
    wire [31:0] r7;

    reg no_card = 1'b0;
    assign miso = no_card ? 1'b1 : card_miso;

    // ---------------------------------------------------------------- card model
    reg        card_miso = 1'b1;
    reg [7:0]  outreg = 8'hFF;
    reg [7:0]  q [0:7];
    integer    qh = 0, qt = 0;
    reg [47:0] sh;
    integer    bitcnt = 0;
    integer    fpos = 0;
    reg [7:0]  cmd = 8'hFF;

    task push(input [7:0] b);
        begin
            q[qt] = b;
            qt = (qt + 1) % 8;
        end
    endtask

    // Card shifts its output on the falling edge, one bit per clock.
    always @(negedge sd_clk) begin
        if (!sd_cs) begin
            if (bitcnt == 0 && qh != qt) begin
                outreg = q[qh];
                qh = (qh + 1) % 8;
            end else begin
                outreg = {outreg[6:0], 1'b1};
            end
            card_miso <= outreg[7];
        end
    end

    // Card receives on the rising edge.
    always @(posedge sd_clk) begin
        if (!sd_cs) begin
            sh     <= {sh[46:0], sd_mosi};
            bitcnt  = bitcnt + 1;
            if (bitcnt == 8) begin
                bitcnt = 0;
                if (fpos == 0) begin
                    cmd  = sh[7:0];
                    fpos = 1;
                end else begin
                    fpos = fpos + 1;
                    if (fpos == 6) begin
                        fpos = 0;
                        case (cmd[5:0])
                        6'h00: push(8'h01);                    // CMD0
                        6'h08: begin push(8'h01); push(8'h00);
                                     push(8'h00); push(8'h01);
                                     push(8'hAA); end          // CMD8 + R7
                        6'h37: push(8'h01);                    // CMD55
                        6'h29: push(8'h00);                    // ACMD41 ready
                        default: push(8'h05);
                        endcase
                    end
                end
            end
        end else begin
            bitcnt = 0;
            fpos   = 0;
        end
    end

    sd_probe #(.DBIT(BITDIV)) dut (
        .clk     (clk),
        .rst     (rst),
        .sd_clk  (sd_clk),
        .sd_mosi (sd_mosi),
        .sd_cs   (sd_cs),
        .sd_miso (miso),
        .busy    (busy),
        .done    (done),
        .r1_c0   (r1_c0),
        .r1_c8   (r1_c8),
        .r1_c41  (r1_c41),
        .r7      (r7),
        .code    (code)
    );

    integer errors = 0;
    initial begin
        if ($test$plusargs("nocase")) no_card = 1'b1;
        #200 rst = 1'b0;

        // 4 ms delay inside the probe -> wait a little longer in sim time
        #4_000_000;

        $display("code=%0d r1_c0=%02h r1_c8=%02h r1_c41=%02h r7=%08h",
                 code, r1_c0, r1_c8, r1_c41, r7);
        if (no_card) begin
            if (code !== 8'd7 || r1_c0 !== 8'hFF)
                begin $display("FAIL: empty slot expected code=7 r1_c0=FF"); errors = errors + 1; end
        end else begin
            if (code !== 8'd6)  begin $display("FAIL: code=%0d, want 6", code); errors = errors + 1; end
            if (r1_c0 !== 8'h01) begin $display("FAIL: r1_c0=%02h", r1_c0); errors = errors + 1; end
            if (r1_c8 !== 8'h01) begin $display("FAIL: r1_c8=%02h", r1_c8); errors = errors + 1; end
            if (r1_c41 !== 8'h00) begin $display("FAIL: r1_c41=%02h", r1_c41); errors = errors + 1; end
            if (r7 !== 32'h0000_01AA) begin $display("FAIL: r7=%08h", r7); errors = errors + 1; end
        end
        if (errors == 0) $display("PASS");
        $finish;
    end

    // watchdog
    initial begin
        #20_000_000;
        $display("FAIL: timeout (code=%0d st stuck)", code);
        $finish;
    end

endmodule

`default_nettype wire
