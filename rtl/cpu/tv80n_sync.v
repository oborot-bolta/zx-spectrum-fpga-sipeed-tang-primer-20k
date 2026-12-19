// ============================================================================
// tv80n_sync.v -- single-clock adapter around the vendored TV80 core
//
// Ported line-for-line from nechet's z80_chip.v (lines 120-230).  The core
// in rtl/cpu/tv80/ is unmodified (hutch31/tv80, tv80n style with `cen`);
// this adapter follows it except:
//   * posedge clk          ->  clk_sys with cen = "CLK has just risen"
//   * negedge clk          ->  clk_sys when "CLK has just fallen"
//   * /INT /NMI /WAIT /BUSRQ /RESET are synchronised and then only allowed to
//     change on CLK's falling edge, so they are steady at the rising edge
//     where the core samples them.  A real Z80 has its own input latches;
//     this is their equivalent.
//
// Here `clk` is ula.v's clk7 (3.5025 MHz, phase-locked to hc by
// construction), so clk_s1/clk_s2 add two video_clk of latency -- well
// inside the ~3.6-video_clk hc step.
// ============================================================================

module tv80n_sync #(parameter Mode = 0, parameter T2Write = 0, parameter IOWait = 1) (
    input  wire        clk_sys,
    input  wire        clk,
    input  wire        reset_n, wait_n, int_n, nmi_n, busrq_n,
    input  wire [7:0]  di,
    output wire        m1_n,
    output reg         mreq_n = 1'b1,
    output reg         iorq_n = 1'b1,
    output reg         rd_n   = 1'b1,
    output reg         wr_n   = 1'b1,
    output wire        rfsh_n, halt_n, busak_n,
    output wire [15:0] A,
    output wire [7:0]  dout,
    output wire        opcode_accept,
    output wire        nmi_sampled_n,
    output wire        tstate2);   // core tstate[2]: CPU data phase, for the
                                   // RAM read-port mux in zx_mem (see
                                   // doc/ARCHITECTURE.md, "Single read port")

  // CLK edges.  clk7 comes out of ce_7mn-gated registers, but it still feeds
  // a wide fanout; synchronise it first and derive the edges from the
  // synchronised copies only, so every flip-flop sees the same edge.
  reg clk_s1 = 1'b0, clk_s2 = 1'b0, clk_d = 1'b0;
  reg rise = 1'b0, fall = 1'b0;
  always @(posedge clk_sys) begin
    clk_s1 <= clk;
    clk_s2 <= clk_s1;
    clk_d  <= clk_s2;
    rise   <=  clk_s2 & ~clk_d;      // registered: one clean enable for all
    fall   <= ~clk_s2 &  clk_d;
  end

  // Control inputs: two-stage synchroniser, then held from one CLK fall to
  // the next.  Power-up value is reset asserted (0), so the TV80 core starts
  // from PC=0 in simulation as well as after a real GSR.
  reg [4:0] in_s1 = 5'b00000, in_s2 = 5'b00000, in_q = 5'b00000;
  always @(posedge clk_sys) begin
    in_s1 <= {reset_n, wait_n, int_n, nmi_n, busrq_n};
    in_s2 <= in_s1;
    if (fall) in_q <= in_s2;
  end
  wire reset_q = in_q[4], wait_q = in_q[3], int_q = in_q[2],
       nmi_q = in_q[1], busrq_q = in_q[0];

  reg        nxt_mreq_n, nxt_iorq_n, nxt_rd_n, nxt_wr_n;
  wire       intcycle_n, no_read, write, iorq;
  reg  [7:0] di_reg = 8'h00;
  wire [6:0] mcycle, tstate;

  assign tstate2 = tstate[2];
  // Register reset qualification before crossing to the UART clock domain.
  reg nmi_monitor_n = 1'b1;
  always @(posedge clk_sys) nmi_monitor_n <= !reset_q || nmi_q;
  assign nmi_sampled_n = nmi_monitor_n;
  assign opcode_accept = reset_q && rise && mcycle[0] && tstate2 && wait_q && !mreq_n && !rd_n;

  tv80_core #(Mode, IOWait) i_tv80_core (
     .cen (rise),
     .m1_n (m1_n), .iorq (iorq), .no_read (no_read), .write (write),
     .rfsh_n (rfsh_n), .halt_n (halt_n),
     .wait_n (wait_q), .int_n (int_q), .nmi_n (nmi_q),
     .reset_n (reset_q), .busrq_n (busrq_q), .busak_n (busak_n),
     .clk (clk_sys),
     .IntE (), .stop (),
     .A (A), .dinst (di), .di (di_reg), .dout (dout),
     .mc (mcycle), .ts (tstate), .intcycle_n (intcycle_n));

  always @* begin
    nxt_mreq_n = 1; nxt_rd_n = 1; nxt_iorq_n = 1; nxt_wr_n = 1;
    if (mcycle[0]) begin
      if (tstate[1] || tstate[2]) begin
        nxt_rd_n   = ~intcycle_n;
        nxt_mreq_n = ~intcycle_n;
        nxt_iorq_n = intcycle_n;
      end
    end else begin
      if ((tstate[1] || tstate[2]) && !no_read && !write) begin
        nxt_rd_n   = 1'b0;
        nxt_iorq_n = ~iorq;
        nxt_mreq_n = iorq;
      end
      if (T2Write == 0) begin
        // A real Z80 asserts /MREQ for a memory write at the falling edge in
        // T1, and /WR a clock later in T2.  tv80n asserts both in T2, half a
        // clock late for /MREQ.  Our ULA window opens on hc 4..7 of every
        // T-cycle, so a late /MREQ could land mid-window and miss the
        // contention latch -- keep the real-Z80 timing.
        if ((tstate[1] || tstate[2]) && write && !iorq)
          nxt_mreq_n = 1'b0;
        if (tstate[2] && write) begin
          nxt_wr_n   = 1'b0;
          nxt_iorq_n = ~iorq;
          nxt_mreq_n = iorq;
        end
      end else begin
        if ((tstate[1] || (tstate[2] && !wait_q)) && write) begin
          nxt_wr_n   = 1'b0;
          nxt_iorq_n = ~iorq;
          nxt_mreq_n = iorq;
        end
      end
    end
  end

  always @(posedge clk_sys) if (fall) begin       // was: negedge clk
    if (!reset_q) begin
      rd_n <= 1'b1; wr_n <= 1'b1; iorq_n <= 1'b1; mreq_n <= 1'b1;
    end else begin
      rd_n <= nxt_rd_n; wr_n <= nxt_wr_n; iorq_n <= nxt_iorq_n; mreq_n <= nxt_mreq_n;
    end
  end

  always @(posedge clk_sys) if (rise) begin       // was: posedge clk
    if (!reset_q)                     di_reg <= 8'h00;
    else if (tstate[2] && wait_q)     di_reg <= di;
  end

endmodule
