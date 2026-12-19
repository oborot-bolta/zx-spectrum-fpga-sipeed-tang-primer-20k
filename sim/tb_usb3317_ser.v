`timescale 1ns/1ps
`default_nettype none
//============================================================================
// tb_usb3317_ser.v -- unit test for the serial-mode bring-up FSM.
//
//   phy_stub (ULPI register model + serial entry)
//      |
//   usb3317_ser
//
// Two instances run in parallel:
//   * default FUNC_CTL = 0x46 -> register 0x04 is written 0x46
//   * FUNC_CTL = 0x45 (FS Host) -> register 0x04 is written 0x45
//
// Checks (both):
//   1. the three register writes go out in order: 0A<-06, 04<-FC, 07<-09
//   2. STP is a single-cycle pulse after each data byte
//   3. after DIR is asserted the FSM reaches S_SER and drives DATA[2:0]
//      as tx_enable / tx_data / tx_se0 (Table 6-6)
//============================================================================

module usb3317_ser_case #(
    parameter [7:0] EXP_FC = 8'h46,
    parameter       USE_FC = 1'b0
) (
    input  wire        clk,
    output reg         done,
    output reg  [31:0] errors
);

    reg rst_n = 1'b0;

    // ------------------------------------------------------------ PHY stub
    wire [7:0] bus;
    wire       dir, nxt, stp;
    wire       oe_all;

    reg  [7:0] regs [0:63];
    integer    wn;                        // writes seen
    reg  [5:0] addr_q [0:7];
    reg  [7:0] data_q [0:7];

    reg        dir_r, nxt_r;
    reg  [1:0] ps;
    reg  [5:0] qa;
    reg        ser_pend;                  // 0x07 write seen: PHY will enter serial
    reg  [2:0] sc;                        // entry delay counter

    assign dir = dir_r;
    assign nxt = nxt_r;
    assign bus = oe_all ? bus_o : 8'bz;

    wire [7:0] bus_o;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            dir_r <= 1'b0;
            nxt_r <= 1'b0;
            ps    <= 2'd0;
            qa    <= 6'd0;
            wn    <= 0;
            ser_pend <= 1'b0;
            sc    <= 3'd0;
        end else begin
            case (ps)
            2'd0: if (oe_all && !stp && (bus[7:6] == 2'b10)) begin
                qa <= bus[5:0];
                nxt_r <= 1'b1;
                ps <= 2'd1;
            end
            2'd1: ps <= 2'd2;                 // link puts the data byte out here
            2'd2: begin
                if (oe_all && !stp) begin
                    regs[qa] <= bus;
                    if (wn < 8) begin
                        addr_q[wn] <= qa;
                        data_q[wn] <= bus;
                    end
                    wn <= wn + 1;
                    // Interface Control bit0 = serial mode: the PHY acts on the
                    // write and starts driving DIR a few clocks later, without
                    // needing the link to release the bus first.
                    if (qa == 6'h07 && bus[0]) ser_pend <= 1'b1;
                end
                nxt_r <= 1'b0;
                ps <= 2'd3;
            end
            2'd3: begin
                if (ser_pend) begin
                    if (sc == 3'd3) begin
                        dir_r <= 1'b1;
                        ps    <= 2'd0;
                    end else begin
                        sc <= sc + 3'd1;       // stay here until DIR is driven
                    end
                end else begin
                    ps <= 2'd0;
                end
            end
            default: ps <= 2'd0;
            endcase
        end
    end

    // ---------------------------------------------------------------- DUT
    wire [2:0] ser_o;
    wire       ser_oe, stp_o;
    wire [3:0] st, err;
    wire       ser_active;
    wire [7:0] nxt_cnt;
    wire       rx_dp, rx_dm, rx_rcv, phy_irq;

    reg  tx_en, tx_data, tx_dm;

    // USE_FC=0: plain default instance (FUNC_CTL not overridden at all)
    generate
    if (USE_FC) begin : g_fc
        usb3317_ser #(.FUNC_CTL(EXP_FC)) u_dut (
            .clk         (clk),
            .rst_n       (rst_n),
            .dir_i       (dir),
            .nxt_i       (nxt),
            .data_i      (bus),
            .data_o      (bus_o),
            .data_oe_all (oe_all),
            .ser_o       (ser_o),
            .ser_oe      (ser_oe),
            .stp_o       (stp),
            .tx_en       (tx_en),
            .tx_data     (tx_data),
            .tx_dm       (tx_dm),
            .rx_dp       (rx_dp),
            .rx_dm       (rx_dm),
            .rx_rcv      (rx_rcv),
            .phy_irq     (phy_irq),
            .st          (st),
            .err         (err),
            .ser_active  (ser_active),
            .nxt_cnt     (nxt_cnt)
        );
    end else begin : g_def
        usb3317_ser u_dut (
            .clk         (clk),
            .rst_n       (rst_n),
            .dir_i       (dir),
            .nxt_i       (nxt),
            .data_i      (bus),
            .data_o      (bus_o),
            .data_oe_all (oe_all),
            .ser_o       (ser_o),
            .ser_oe      (ser_oe),
            .stp_o       (stp),
            .tx_en       (tx_en),
            .tx_data     (tx_data),
            .tx_dm       (tx_dm),
            .rx_dp       (rx_dp),
            .rx_dm       (rx_dm),
            .rx_rcv      (rx_rcv),
            .phy_irq     (phy_irq),
            .st          (st),
            .err         (err),
            .ser_active  (ser_active),
            .nxt_cnt     (nxt_cnt)
        );
    end
    endgenerate

    // ------------------------------------------------------------- checks
    task check_reg;
        input integer i;
        input [5:0]   a;
        input [7:0]   d;
        begin
            if ((wn <= i) || (addr_q[i] !== a) || (data_q[i] !== d)) begin
                $display("FAIL [FC=%02x] write %0d: got addr=%02h data=%02h, want %02h<-%02h",
                         EXP_FC, i, addr_q[i], data_q[i], a, d);
                errors = errors + 1;
            end
        end
    endtask

    // count STP pulses
    integer stp_pulses = 0;
    reg stp_d = 1'b0;
    always @(posedge clk) begin
        stp_d <= stp;
        if (stp && !stp_d) stp_pulses = stp_pulses + 1;
    end

    initial begin
        done = 1'b0;
        errors = 0;
        tx_en = 1'b0; tx_data = 1'b0; tx_dm = 1'b0;
        repeat (4) @(posedge clk);
        rst_n <= 1'b1;

        // 100 us wait + three transactions
        wait (ser_active === 1'b1);
        repeat (4) @(posedge clk);

        check_reg(0, 6'h0A, 8'h06);
        check_reg(1, 6'h04, EXP_FC);
        check_reg(2, 6'h07, 8'h09);

        if (wn != 3) begin
            $display("FAIL [FC=%02x]: %0d register writes, want 3", EXP_FC, wn);
            errors = errors + 1;
        end
        if (stp_pulses != 3) begin
            $display("FAIL [FC=%02x]: %0d STP pulses, want 3", EXP_FC, stp_pulses);
            errors = errors + 1;
        end
        if (st !== 4'd6) begin
            $display("FAIL [FC=%02x]: FSM state %0d, want 6 (S_SER)", EXP_FC, st);
            errors = errors + 1;
        end
        if (!ser_oe) begin
            $display("FAIL [FC=%02x]: DATA[2:0] not driven in serial mode", EXP_FC);
            errors = errors + 1;
        end

        // Table 6-6 mapping: [0] tx_enable, [1] tx_data, [2] tx_se0
        tx_en = 1'b0;
        repeat (2) @(posedge clk);
        if (ser_o !== 3'b000) begin
            $display("FAIL [FC=%02x] idle: ser_o=%b, want 000", EXP_FC, ser_o);
            errors = errors + 1;
        end

        tx_en = 1'b1; tx_data = 1'b1; tx_dm = 1'b0;   // J
        repeat (2) @(posedge clk);
        if (ser_o !== 3'b011) begin
            $display("FAIL [FC=%02x] J: ser_o=%b, want 011", EXP_FC, ser_o);
            errors = errors + 1;
        end

        tx_en = 1'b1; tx_data = 1'b0; tx_dm = 1'b1;   // K
        repeat (2) @(posedge clk);
        if (ser_o !== 3'b001) begin
            $display("FAIL [FC=%02x] K: ser_o=%b, want 001", EXP_FC, ser_o);
            errors = errors + 1;
        end

        tx_en = 1'b1; tx_data = 1'b0; tx_dm = 1'b0;   // SE0
        repeat (2) @(posedge clk);
        if (ser_o !== 3'b101) begin
            $display("FAIL [FC=%02x] SE0: ser_o=%b, want 101", EXP_FC, ser_o);
            errors = errors + 1;
        end

        // STP must stay low in serial mode
        if (stp !== 1'b0) begin
            $display("FAIL [FC=%02x]: STP high in serial mode", EXP_FC);
            errors = errors + 1;
        end
        if (err !== 4'd0) begin
            $display("FAIL [FC=%02x]: %0d init errors", EXP_FC, err);
            errors = errors + 1;
        end

        $display("case FC=%02x: writes 0A=%02x 04=%02x 07=%02x, st=%0d, err=%0d, errors=%0d",
                 EXP_FC, data_q[0], data_q[1], data_q[2], st, err, errors);
        done = 1'b1;
    end

endmodule

module tb_usb3317_ser;

    reg clk = 1'b0;
    always #8.333 clk = ~clk;             // 60 MHz

    wire done_default, done_fs;
    wire [31:0] err_default, err_fs;

    // default: FUNC_CTL parameter NOT overridden, must write 0x46
    usb3317_ser_case #(.EXP_FC(8'h46), .USE_FC(1'b0)) u_def (
        .clk(clk), .done(done_default), .errors(err_default)
    );
    // explicit FS Host override
    usb3317_ser_case #(.EXP_FC(8'h45), .USE_FC(1'b1)) u_fs (
        .clk(clk), .done(done_fs), .errors(err_fs)
    );

    initial begin
        wait (done_default === 1'b1 && done_fs === 1'b1);
        repeat (2) @(posedge clk);
        if (err_default == 0 && err_fs == 0) begin
            $display("TEST PASS (default FUNC_CTL=46 and FUNC_CTL=45)");
        end else begin
            $display("TEST FAIL: default=%0d fs=%0d errors",
                     err_default, err_fs);
        end
        $finish;
    end

    initial begin
        #5000000;
        $display("TEST FAIL: timeout");
        $finish;
    end

endmodule

`default_nettype wire
