`timescale 1ns/1ps
`default_nettype none
//============================================================================
// ulpi_phy.v -- packet-level ULPI PHY + low/full-speed device model.
//
// Models enough of the USB3317 to exercise ulpi_link / usb_sie / usb_host:
//   * register writes (FunctionControl 0x04, OTGControl 0x0A)
//   * RxCmd linestate: OpMode=01 -> SE0 (bus reset), else J (01) = FS idle,
//     K (10) = LS idle; an RxCmd is emitted whenever the linestate changes
//   * TX packets: PID byte (TXCMD 0x40|pid) + payload, terminated by STP
//   * token CRC5 and data CRC16 are checked; a bad CRC drops the packet
//   * EP0: SETUP/OUT -> ACK, IN -> zero-length DATA1 (status stage);
//     SET_ADDRESS / SET_CONFIGURATION are applied
//   * EP1: interrupt IN returns a queued 8-byte boot report, the host ACK
//     flips the data toggle and pops it, NAK when nothing is queued
//
// Byte-level only: NRZI, bit stuffing and the FS preamble are not modelled,
// so this validates protocol and handshake logic, not electrical behaviour.
//============================================================================

module ulpi_phy #(
    parameter LS = 1'b1
) (
    input  wire        clk,
    input  wire        rst_n,
    inout  wire [7:0]  data,
    output reg         dir,
    output reg         nxt,
    input  wire        stp,

    input  wire        rep_push,
    input  wire [63:0] rep_in,
    output reg  [3:0]  events      // [0] crc error, [1] report sent,
                                   // [2] setup seen, [3] reserved
);

    // ---------------------------------------------------------------- bus
    reg [7:0] dout;
    reg       oe;
    assign data = oe ? dout : 8'bzzzzzzzz;
    wire       link_drv = (data !== 8'bzzzzzzzz);

    // ---------------------------------------------------------------- CRC
    function [4:0] crc5fn;
        input [10:0] d;
        integer i;
        reg [4:0] c;
        begin
            c = 5'h1F;
            for (i = 0; i < 11; i = i + 1)
                c = (c[0] ^ d[i]) ? ((c >> 1) ^ 5'h14) : (c >> 1);
            crc5fn = ~c;
        end
    endfunction

    function [15:0] crc16fn;
        input [63:0] d;
        input [4:0]  len;
        integer i, b;
        reg [15:0] c;
        reg [7:0]  by;
        begin
            c = 16'hFFFF;
            for (i = 0; i < 8; i = i + 1) begin
                if (i < len) begin
                    by = d[8*i +: 8];
                    for (b = 0; b < 8; b = b + 1)
                        c = (c[0] ^ by[b]) ? ((c >> 1) ^ 16'hA001) : (c >> 1);
                end
            end
            crc16fn = ~c;
        end
    endfunction

    // ---------------------------------------------------------------- state
    localparam [2:0] M_IDLE = 3'd0, M_PKT = 3'd1, M_REGW = 3'd2, M_REGRD = 3'd3, M_REGRH = 3'd4;

    reg [2:0]  m;
    reg [7:0]  pkt [0:15];
    reg [4:0]  plen;
    reg [7:0]  reg_addr_q;

    reg [7:0]  r_fc, r_otg;
    reg [7:0]  dev_addr, new_addr;
    reg        addr_pend, configured;
    reg        ep_tog, await_ack, rep_avail;
    reg [63:0] rep;

    reg        tok_vld;
    reg [7:0]  tok_addr;
    reg [3:0]  tok_ep, tok_pid;

    reg        snd, snd_nxt;
    reg [4:0]  si, sndn;
    reg [7:0]  sq [0:12];

    // Linestate follows the actual ULPI programming: SE0 while the PHY drives
    // a bus reset, otherwise J/K only when the 15k D+/D- pull-downs are on
    // (OTGControl bits 1:2).  With the pull-downs off the lines float -> SE0.
    // Non-driving (OpMode=01) is the "charger detect" trick the datasheet
    // recommends: the PHY's own drivers and pull-ups are off, so only the
    // device's 1.5k pull-up decides which line reads high.
    wire      pd_on = r_otg[1] | r_otg[2];
    wire [1:0] lst = (r_fc[4:3] == 2'b01) ? (LS ? 2'b10 : 2'b01) :
                     (r_fc[4:3] == 2'b10) ? 2'b00 :
                     (pd_on ? (LS ? 2'b10 : 2'b01) : 2'b00);
    reg  [1:0] lst_d;
    reg  [2:0] rc_dly;
    reg        alive;

    // ---------------------------------------------------------------- regs
    // Value returned for a ULPI register read.  Only the handful of registers
    // this core touches are modelled; the rest read back as zero.
    function [7:0] reg_rdata;
        input [5:0] a;
        begin
            case (a)
            6'h00:   reg_rdata = 8'h24;                 // Vendor ID low
            6'h01:   reg_rdata = 8'h04;
            6'h02:   reg_rdata = 8'h24;                 // Product ID low
            6'h03:   reg_rdata = 8'h00;
            6'h04:   reg_rdata = r_fc;                  // FuncControl
            6'h08:   reg_rdata = 8'h00;                 // USB3317 InterfaceControl
            6'h0A:   reg_rdata = r_otg;                 // OTGControl (USB3317)
            6'h0C:   reg_rdata = {6'b000000, lst};      // Linestate
            6'h15:   reg_rdata = (lst == 2'b01) ? 8'h01 :
                                 (lst == 2'b10) ? 8'h02 : 8'h00;  // Debug: D+/D-
            default: reg_rdata = 8'h00;
            endcase
        end
    endfunction

    task start_send;
        input [4:0] n;
        input       with_nxt;
        begin
            sndn    <= n;
            snd     <= 1'b1;
            snd_nxt <= with_nxt;
            si      <= 5'd0;
            dir     <= 1'b1;
            oe      <= 1'b1;
            dout    <= 8'h00;
            if (!with_nxt) nxt <= 1'b0;   // RxCmd: NXT must be low on the byte
        end
    endtask

    task proc_packet;
        reg [10:0] fld;
        reg [4:0]  crc;
        reg [3:0]  p;
        reg [15:0] dcrc;
        reg [15:0] zc;
        reg [3:0]  ep;
        begin
            p  = pkt[0][3:0];
            if (plen == 5'd11) $display("DATADBG %02x %02x %02x | %02x %02x %02x %02x %02x %02x %02x %02x %02x %02x %02x", pkt[0],pkt[1],pkt[2],pkt[3],pkt[4],pkt[5],pkt[6],pkt[7],pkt[8],pkt[9],pkt[10],pkt[11],pkt[12],pkt[13]);
            ep = {pkt[2][2:0], pkt[1][7]};
            case (p)
            // ------------------------------------------------ tokens
            4'hD, 4'h1, 4'h9, 4'h5: begin
                if (p == 4'h5) fld = {pkt[2][2:0], pkt[1]};
                else           fld = {pkt[2][2:0], pkt[1][7], pkt[1][6:0]};
                crc = crc5fn(fld);
                if (crc != pkt[2][7:3]) begin
                    events[0] <= 1'b1;
                end else if (p == 4'hD || p == 4'h1) begin
                    tok_vld  <= 1'b1;
                    tok_addr <= pkt[1][6:0];
                    tok_ep   <= ep;
                    tok_pid  <= p;
                end else if (p == 4'h9 && pkt[1][6:0] == dev_addr) begin
                    if (ep == 4'd0) begin
                        // EP0 IN: zero-length DATA1 status stage
                        zc = crc16fn(64'd0, 5'd0);
                        sq[0] <= 8'h4B;
                        sq[1] <= zc[7:0];
                        sq[2] <= zc[15:8];
                        start_send(5'd3, 1'b1);
                        if (addr_pend) begin
                            dev_addr  <= new_addr;
                            addr_pend <= 1'b0;
                        end
                    end else if (ep == 4'd1 && rep_avail && !await_ack) begin
                        // EP1 IN: 8-byte boot report
                        zc = crc16fn(rep, 5'd8);
                        sq[0]  <= ep_tog ? 8'h4B : 8'hC3;
                        sq[1]  <= rep[7:0];    sq[2]  <= rep[15:8];
                        sq[3]  <= rep[23:16];  sq[4]  <= rep[31:24];
                        sq[5]  <= rep[39:32];  sq[6]  <= rep[47:40];
                        sq[7]  <= rep[55:48];  sq[8]  <= rep[63:56];
                        sq[9]  <= zc[7:0];
                        sq[10] <= zc[15:8];
                        start_send(5'd11, 1'b1);
                        await_ack  <= 1'b1;
                        events[1]  <= ~events[1];
                    end else begin
                        sq[0] <= 8'h5A;                 // NAK
                        start_send(5'd1, 1'b1);
                    end
                end
            end
            // ------------------------------------------------ data
            4'h3, 4'hB: begin
                if (plen >= 5'd3) begin
                    dcrc = crc16fn({pkt[8], pkt[7], pkt[6], pkt[5], pkt[4],
                                    pkt[3], pkt[2], pkt[1]}, plen - 5'd3);
                    if (dcrc[7:0] != pkt[plen-2] || dcrc[15:8] != pkt[plen-1]) begin
                        events[0] <= 1'b1;
                    end else if (tok_vld && tok_addr == dev_addr && tok_ep == 4'd0) begin
                        sq[0] <= 8'hD2;                 // ACK
                        start_send(5'd1, 1'b1);
                        if (tok_pid == 4'hD && plen >= 5'd11) begin
                            events[2] <= ~events[2];
                            case (pkt[2])               // bRequest
                            8'h05: begin                // SET_ADDRESS
                                new_addr  <= pkt[3];
                                addr_pend <= 1'b1;
                            end
                            8'h09: configured <= 1'b1;  // SET_CONFIGURATION
                            default: ;
                            endcase
                        end
                    end
                end
                tok_vld <= 1'b0;
            end
            // ------------------------------------------------ handshake
            4'h2: begin
                if (await_ack) begin
                    ep_tog    <= ~ep_tog;
                    rep_avail <= 1'b0;
                    await_ack <= 1'b0;
                end
            end
            default: ;
            endcase
        end
    endtask

    // ---------------------------------------------------------------- one always block
    always @(posedge clk) begin
        if (!rst_n) begin
            m <= M_IDLE; dir <= 1'b0; nxt <= 1'b1; oe <= 1'b0; dout <= 8'h00;
            r_fc <= 8'h00; r_otg <= 8'h00;
            dev_addr <= 7'd0; new_addr <= 8'd0; addr_pend <= 1'b0;
            configured <= 1'b0; ep_tog <= 1'b0; await_ack <= 1'b0;
            rep_avail <= 1'b0; rep <= 64'd0;
            plen <= 5'd0; snd <= 1'b0; snd_nxt <= 1'b1; si <= 5'd0; sndn <= 5'd0;
            tok_vld <= 1'b0; tok_addr <= 7'd0; tok_ep <= 4'd0; tok_pid <= 4'd0;
            lst_d <= 2'b11; rc_dly <= 3'd0; events <= 4'b0000;
        end else begin
            if (rep_push) begin
                rep       <= rep_in;
                rep_avail <= 1'b1;
            end

            if (lst != lst_d) begin
                lst_d  <= lst;
                rc_dly <= 3'd4;
            end else if (rc_dly != 3'd0) begin
                rc_dly <= rc_dly - 3'd1;
            end

            if (snd) begin
                nxt  <= snd_nxt;
                dout <= (si < sndn) ? sq[si] : 8'h00;
                si   <= si + 5'd1;
                if (si == sndn) begin          // dir high for n+1 cycles
                    dir <= 1'b0;
                    oe  <= 1'b0;
                    snd <= 1'b0;
                end
            end else if (rc_dly == 3'd1 && m == M_IDLE) begin
                sq[0] <= {2'b00, 2'b00, 2'b00, lst};    // RxCmd
                start_send(5'd1, 1'b0);
                rc_dly <= 3'd0;
            end else begin
                nxt <= 1'b1;
                dir <= 1'b0;

                case (m)
                M_IDLE: begin
                    if (link_drv && data[7:6] == 2'b10) begin
                        reg_addr_q <= data[5:0];          // register write
                        m <= M_REGW;
                    end else if (link_drv && data[7:6] == 2'b11) begin
                        reg_addr_q <= data[5:0];          // register read
                        // Real ULPI: DIR goes high in the cycle right after the
                        // command was taken (bus turnaround, data not valid yet)
                        // and the register value is on the bus one cycle later.
                        dir <= 1'b1;
                        oe  <= 1'b1;
                        m   <= M_REGRD;
                    end else if (link_drv && data[7:6] != 2'b00) begin
                        pkt[0] <= data;                   // TX command
                        plen   <= 5'd1;
                        m      <= M_PKT;
                    end
                end

                // Register read, second cycle: the value is on the bus now and
                // DIR drops afterwards (two DIR-high cycles in total).
                M_REGRD: begin
                    dout <= reg_rdata(reg_addr_q);   // value on the bus now
                    m    <= M_REGRH;
                end

                M_REGRH: begin                      // release the bus
                    dir <= 1'b0;
                    oe  <= 1'b0;
                    m   <= M_IDLE;
                end

                M_REGW: begin
                    case (reg_addr_q)
                     6'h04: r_fc  <= data;
                    6'h08: ;                            // InterfaceControl
                    6'h09: ;                            // InterfaceControlSet
                    6'h0A: r_otg <= data;            // USB3317 OTGControl
                    6'h0B: r_otg <= r_otg | data;    // USB3317 set
                    6'h0C: r_otg <= r_otg & ~data;   // OTGControlClear
                    default: ;
                    endcase
                    m <= M_IDLE;
                end

                M_PKT: begin
                    if (stp) begin
                        proc_packet;
                        m <= M_IDLE;
                    end else if (link_drv && plen != 5'd15) begin
                        pkt[plen] <= data;
                        plen      <= plen + 5'd1;
                    end
                end
                default: m <= M_IDLE;
                endcase
            end
        end
    end

endmodule

`default_nettype wire
