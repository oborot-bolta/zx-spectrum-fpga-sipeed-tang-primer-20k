// ============================================================================
//  tb_divmmc_sd.v -- DivMMC $EB SPI engine against a real-ish SD card model
// ----------------------------------------------------------------------------
//  The access pattern is taken from the esxDOS 0.9.0 boot ROM
//  (board/esxdos090.hex, addresses $1E17-$1F4B), not invented:
//
//      $1E1E  out ($eb),a   x10        CS high, then 80 idle clocks
//      $1E76  out ($eb),a   x6         command frame: 5 bytes + CRC, no reads
//      $1EAE  in a,($eb)               response: single reads until != $FF
//      $1F33  in a,($eb)               data token $FE
//      $1F40  ed b2 x2                 two INIR = 512 data bytes
//
//  So one $EB access is exactly one byte in each direction, and the received
//  byte lags by one access (the shift happens after the access ends, exactly as
//  in the CPLD).  There is no OUT/IN pair inside one byte anywhere in that ROM:
//  a scan for "D3 EB DB EB" and for an OUT($EB) closer than 4 bytes before any
//  IN($EB) finds nothing, so the counter reload on a read cannot cut a burst.
//
//  The card model is byte oriented, SPI mode 0: MISO changes on the falling
//  edge of SCK (and is one bit ahead, because the host samples the line just
//  before the edge), MOSI is sampled on the rising edge.  It also checks every
//  byte of the command frame it receives, so a corrupted MOSI byte turns into
//  R1 = $04 instead of the expected answer.
//
//  The run is repeated with a widened and with a narrowed OUT->IN gap to show
//  how much margin the 9-clock burst really has.
//
//    iverilog -g2005 -o divmmc_sd.vvp ..\rtl\divmmc.v tb_divmmc_sd.v
//    vvp divmmc_sd.vvp
// ============================================================================
`timescale 1ps / 1ps
`default_nettype none

module tb_divmmc_sd;

  // ------------------------------------------------------------- Z80 clock
  localparam integer T7 = 285700;          // 3.5025 MHz, ps
  reg clk7 = 1'b0;
  always #(T7/2) clk7 = ~clk7;

  reg  rst_n = 1'b0;
  initial #(4*T7) rst_n = 1'b1;

  // --------------------------------------------------------- DUT + card
  reg  [15:0] addr   = 16'h0000;
  reg  [7:0]  din    = 8'h00;
  reg         m1_n   = 1'b1, mreq_n = 1'b1, iorq_n = 1'b1;
  reg         rd_n   = 1'b1, wr_n   = 1'b1;

  wire        sd_cs, sd_clk, sd_mosi, map;
  wire [7:0]  dout;
  wire [5:0]  bank_o;
  reg         miso = 1'b1;

  divmmc dut (
    .bus_clk(clk7),
    .clk    (clk7),
    .rst_n  (rst_n),
    .addr   (addr),
    .din    (din),
    .m1_n   (m1_n),
    .mreq_n (mreq_n),
    .iorq_n (iorq_n),
    .rd_n   (rd_n),
    .wr_n   (wr_n),
    .map    (map),
    .trdos  (1'b0),
    .bank_o (bank_o),
    .sd_miso(miso),
    .sd_cs  (sd_cs),
    .sd_clk (sd_clk),
    .sd_mosi(sd_mosi),
    .dout   (dout)
  );

  // ======================================================================
  //  Measurement: one SCK burst per $EB access, gap between accesses
  // ======================================================================
  integer nedge = 0, sck = 0;
  integer last_rise = -1, gap_min = 1000000, gap_max = 0;
  integer sck_last = 0, bad_sck = 0, nacc = 0;
  reg     p_spi_d = 1'b0;
  wire    p_spi = dut.p_spi;

  always @(posedge sd_clk) sck = sck + 1;

  always @(negedge clk7) begin
    nedge   = nedge + 1;
    p_spi_d <= p_spi;
    if (p_spi && !p_spi_d) begin
      if (last_rise >= 0) begin
        if ((nedge - last_rise) < gap_min) gap_min = nedge - last_rise;
        if ((nedge - last_rise) > gap_max) gap_max = nedge - last_rise;
        nacc = nacc + 1;
        if ((sck - sck_last) != 8) bad_sck = bad_sck + 1;
      end
      last_rise = nedge;
      sck_last  = sck;
    end
  end

  // ======================================================================
  //  SD card model
  // ======================================================================
  reg  [7:0]  fq [0:1023];
  integer     qh = 0, qt = 0;
  reg  [7:0]  outreg = 8'hFF;
  integer     nbit_tx = 0, nbit_rx = 0;
  reg  [7:0]  rx = 8'hFF;
  reg  [7:0]  frame [0:5];
  integer     fcnt = 0;
  reg         acmd = 1'b0;
  reg  [7:0]  sec [0:511];
  integer     i;
  integer     frame_err = 0;

  task push(input [7:0] b);
    begin
      fq[qt] = b;
      qt = (qt + 1) & 1023;
    end
  endtask

  initial for (i = 0; i < 512; i = i + 1) sec[i] = i[7:0];

  // ---- transmit: the host samples the line *before* it changes on a falling
  //      edge, so the card must be one bit ahead: at each falling edge it
  //      presents the next bit, and the header byte's MSB is preloaded when
  //      the previous byte finishes (SCK idles low afterwards).
  always @(negedge sd_clk) begin
    if (!sd_cs) begin
      outreg = {outreg[6:0], 1'b1};
      if (nbit_tx == 7) begin            // byte finished: preload the next
        if (qh != qt) begin
          outreg = fq[qh];
          qh = (qh + 1) & 1023;
        end else begin
          outreg = 8'hFF;
        end
        miso    <= outreg[7];
        nbit_tx  = 0;
      end else begin
        miso    <= outreg[7];
        nbit_tx  = nbit_tx + 1;
      end
    end else begin
      nbit_tx = 0;
      outreg  = 8'hFF;
    end
  end

  // ---- receive: one bit per rising edge, whole frame checked on execution
  always @(posedge sd_clk) begin
    if (!sd_cs) begin
      rx      = {rx[6:0], sd_mosi};
      nbit_rx = (nbit_rx + 1) & 7;
      if (nbit_rx == 0) begin
        if (fcnt == 0) begin
          // only $40..$7F starts a command, anything else is idle padding
          if (rx[7:6] == 2'b01) begin
            frame[0] = rx;
            fcnt     = 1;
          end
        end else begin
          frame[fcnt] = rx;
          fcnt = fcnt + 1;
          if (fcnt == 6) begin
            fcnt = 0;
            // the driver of record: CRC is $95 for CMD0, $87 for CMD8, $FF else
            case (frame[0][5:0])
              6'h00: begin push(8'h01); acmd = 1'b0;
                     if ({frame[1],frame[2],frame[3],frame[4],frame[5]} !==
                         {8'h00,8'h00,8'h00,8'h00,8'h95}) frame_bad; end
              6'h08: begin push(8'h01); push(8'h00); push(8'h00);
                           push(8'h01); push(8'hAA);
                     if ({frame[1],frame[2],frame[3],frame[4],frame[5]} !==
                         {8'h00,8'h00,8'h01,8'hAA,8'h87}) frame_bad; end
              6'h37: begin push(8'h01); acmd = 1'b1;
                     if ({frame[1],frame[2],frame[3],frame[4],frame[5]} !==
                         {8'h00,8'h00,8'h00,8'h00,8'hFF}) frame_bad; end
              6'h29: begin
                       if (acmd) begin push(8'h00); acmd = 1'b0; end
                       else      begin push(8'h05); end
                     if ({frame[1],frame[2],frame[3],frame[4],frame[5]} !==
                         {8'h40,8'h00,8'h00,8'h00,8'hFF}) frame_bad;
                     end
              6'h3A: begin push(8'h00); push(8'hC0); push(8'hFF);
                           push(8'h80); push(8'h00);
                     if ({frame[1],frame[2],frame[3],frame[4],frame[5]} !==
                         {8'h00,8'h00,8'h00,8'h00,8'hFF}) frame_bad; end
              6'h11: begin push(8'h00); push(8'hFE);
                           for (i = 0; i < 512; i = i + 1) push(sec[i]);
                           push(8'hAA); push(8'h55);
                     if ({frame[1],frame[2],frame[3],frame[4],frame[5]} !==
                         {8'h00,8'h00,8'h00,8'h00,8'hFF}) frame_bad; end
              default: push(8'h05);
            endcase
          end
        end
      end
    end else begin
      nbit_rx = 0;
      fcnt    = 0;
    end
  end

  task frame_bad;
    begin
      frame_err = frame_err + 1;
      $display("CARD: command frame corrupted: %02h %02h %02h %02h %02h %02h",
               frame[0], frame[1], frame[2], frame[3], frame[4], frame[5]);
    end
  endtask

  // ======================================================================
  //  Z80-style IO driver.  Strobe changes are driven right after a rising
  //  edge, so the DUT sees them at the following falling edges and nothing
  //  depends on event ordering inside one time step.
  // ======================================================================
  integer GAP = 13;             // nominal clk7 between the two accesses

  task io_access(input is_write, input [15:0] a, input [7:0] wd,
                 output [7:0] rd);
    begin
      @(posedge clk7);
      addr   = a;
      din    = wd;
      if (is_write) begin wr_n = 1'b0; rd_n = 1'b1; end
      else           begin wr_n = 1'b1; rd_n = 1'b0; end
      iorq_n = 1'b0;
      @(negedge clk7);                 // DUT latches the access here
      @(negedge clk7);
      rd     = dout;                   // the CPU samples while /RD is low
      @(posedge clk7);
      iorq_n = 1'b1; wr_n = 1'b1; rd_n = 1'b1;
      addr   = 16'h0000;
      repeat (GAP - 4) @(negedge clk7);
    end
  endtask

  task out_byte(input [7:0] b);
    reg [7:0] dummy;
    begin
      io_access(1'b1, 16'h00EB, b, dummy);
    end
  endtask

  task in_byte(output [7:0] b);
    begin
      io_access(1'b0, 16'h00EB, 8'h00, b);
    end
  endtask

  // ---- 6-byte command frame: 5 bytes + the CRC the real driver sends
  task send_frame(input [5:0] c, input [31:0] arg, input [7:0] crc);
    begin
      out_byte({2'b01, c});
      out_byte(arg[31:24]); out_byte(arg[23:16]);
      out_byte(arg[15:8]);  out_byte(arg[7:0]);
      out_byte(crc);
    end
  endtask

  // ---- response byte, polled until the line stops sending $FF
  task get_r1(output [7:0] r1);
    reg [7:0] g;
    integer   n;
    begin
      r1 = 8'hFF;
      n  = 0;
      while ((r1 == 8'hFF) && (n < 12)) begin
        in_byte(g);
        r1 = g;
        n  = n + 1;
      end
    end
  endtask

  // ======================================================================
  //  One full pass: init + CMD17 read
  // ======================================================================
  integer   errors = 0;
  integer   neg_before = 0, neg_bad = 0;
  reg [7:0] r1, g, r;
  reg [31:0] r7;
  integer   k;

  task chk(input [127:0] what, input [7:0] got, input [7:0] exp);
    begin
      if (got !== exp) begin
        errors = errors + 1;
        $display("FAIL %0s: got %02h, want %02h", what, got, exp);
      end else begin
        $display("ok   %0s = %02h", what, got);
      end
    end
  endtask

  task run_pass(input integer gap);
    begin
      GAP = gap;
      qh  = 0;
      qt  = 0;
      frame_err = 0;
      $display("==== gap %0d clk7", gap);

      // ------------------------- CS high, then CS low + 80 idle clocks ($1E17)
      io_access(1'b1, 16'h00E7, 8'h01, g);
      for (k = 0; k < 10; k = k + 1) out_byte(8'hFF);
      io_access(1'b1, 16'h00E7, 8'h00, g);
      for (k = 0; k < 10; k = k + 1) out_byte(8'hFF);

      // --------------------------------------------------------------- CMD0
      send_frame(6'h00, 32'h0000_0000, 8'h95);
      get_r1(r1);
      chk("R1(CMD0)", r1, 8'h01);

      // --------------------------------------------------------------- CMD8
      send_frame(6'h08, 32'h0000_01AA, 8'h87);
      get_r1(r1);
      chk("R1(CMD8)", r1, 8'h01);
      in_byte(g); r7[31:24] = g;
      in_byte(g); r7[23:16] = g;
      in_byte(g); r7[15:8]  = g;
      in_byte(g); r7[7:0]   = g;
      if (r7 !== 32'h0000_01AA) begin
        errors = errors + 1;
        $display("FAIL R7(CMD8): got %08h", r7);
      end else begin
        $display("ok   R7(CMD8) = %08h", r7);
      end

      // --------------------------------------------------------- CMD55/ACMD41
      send_frame(6'h37, 32'h0000_0000, 8'hFF);
      get_r1(r1);
      chk("R1(CMD55)", r1, 8'h01);
      send_frame(6'h29, 32'h4000_0000, 8'hFF);
      get_r1(r1);
      chk("R1(ACMD41)", r1, 8'h00);

      // --------------------------------------------------------------- CMD58
      send_frame(6'h3A, 32'h0000_0000, 8'hFF);
      get_r1(r1);
      chk("R1(CMD58)", r1, 8'h00);
      for (k = 3; k >= 0; k = k - 1) begin
        in_byte(g);
        $display("     OCR byte %0d = %02h", k, g);
      end

      // ------------------------------------------------------------- CMD17
      send_frame(6'h11, 32'h0000_0000, 8'hFF);
      get_r1(r1);
      chk("R1(CMD17)", r1, 8'h00);
      r1 = 8'hFF;
      k  = 0;
      while ((r1 !== 8'hFE) && (k < 16)) begin      // data token
        in_byte(g);
        r1 = g;
        k  = k + 1;
      end
      chk("data token", r1, 8'hFE);
      for (k = 0; k < 512; k = k + 1) begin
        in_byte(g);
        r = k[7:0];
        if (g !== r) begin
          errors = errors + 1;
          if (errors < 6) $display("FAIL data[%0d]: got %02h want %02h", k, g, r);
        end
      end
      in_byte(g); chk("CRC hi", g, 8'hAA);
      in_byte(g); chk("CRC lo", g, 8'h55);

      // ------------------------------------------------------ CS release
      io_access(1'b1, 16'h00E7, 8'h01, g);
      if (sd_cs !== 1'b1) begin
        errors = errors + 1;
        $display("FAIL: CS not released");
      end

      if (frame_err != 0) begin
        errors = errors + frame_err;
        $display("FAIL: %0d corrupted command frames", frame_err);
      end
    end
  endtask

  // ======================================================================
  //  Test
  // ======================================================================
  initial begin
    @(posedge rst_n);
    repeat (4) @(negedge clk7);

    // bank 0, conmem off
    io_access(1'b1, 16'h00E3, 8'h00, g);

    run_pass(13);            // typical: minimum gap seen is 11 clk7
    $display("---- pass 1: %0d accesses, gap min %0d / max %0d clk7",
             nacc, gap_min, gap_max);
    if (bad_sck != 0) begin
      errors = errors + bad_sck;
      $display("FAIL: %0d accesses did not shift exactly 8 SCK pulses", bad_sck);
    end else begin
      $display("SCK count ok: exactly 8 pulses on all %0d accesses", nacc);
    end

    run_pass(24);            // slow accesses (wait states): must also pass
    $display("---- pass 2 (slow): %0d accesses, gap min %0d / max %0d clk7",
             nacc, gap_min, gap_max);

    // Negative control: a gap shorter than the 9-clock burst must truncate the
    // byte.  If it does not, the test cannot detect a real truncation and the
    // two passes above prove nothing.
    neg_before = errors;
    run_pass(10);
    if (errors > neg_before) begin
      $display("negative control ok: a gap of 8 clk7 truncates the byte, as expected");
    end else begin
      $display("FAIL: negative control did not detect truncation");
      neg_bad = 1;
    end
    errors = neg_before;

    if ((errors == 0) && (neg_bad == 0)) $display("DIVMMC-SD PASS");
    else                                $display("DIVMMC-SD FAILED: %0d errors", errors);
    $finish;
  end

  // watchdog: 400k clk7 ~ 114 ms of model time
  initial begin
    repeat (400000) @(negedge clk7);
    $display("FAIL: timeout");
    $finish;
  end

endmodule

`default_nettype wire
