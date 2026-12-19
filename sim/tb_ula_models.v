`timescale 1ns/1ps

module tb_ula_models;
    reg clk = 0;
    reg rst_n = 0;
    reg [1:0] model = 0;
    reg [2:0] ram_page = 0;
    reg [15:0] addr = 0;
    reg nIORQ = 1;
    wire [8:0] hc, vc;
    wire [4:0] flash;
    wire [12:0] off_b;
    wire clk7, nINT, wait_n;

    always #5 clk = ~clk;

    ula #(.MULTI(1)) dut (
        .clk(clk), .rst_n(rst_n), .ce_7mn(1'b1),
        .model(model), .ram_page(ram_page),
        .addr(addr), .nMREQ(1'b1), .nIORQ(nIORQ), .nWR(1'b1),
        .io_wr(1'b0), .din(8'd0), .vq8(8'd0),
        .hc_dbg(hc), .vc_dbg(vc), .flash(flash), .off_b(off_b),
        .clk7(clk7), .nINT(nINT), .wait_n(wait_n)
    );

    task check_model;
        input [1:0] id;
        input integer width, height, int_x, int_y, pulse;
        integer frame, y, x;
        reg expected_int;
        begin
            rst_n = 0;
            model = id;
            @(negedge clk);
            rst_n = 1;
            // Check two frames to catch interrupt counter re-arm errors.
            for (frame = 0; frame < 2; frame = frame + 1)
                for (y = 0; y < height; y = y + 1)
                    for (x = 0; x < width; x = x + 1) begin
                        if (hc !== x[8:0] || vc !== y[8:0] ||
                            flash !== frame[4:0] || clk7 !== x[0])
                            $fatal(1, "model %d expected frame %d (%d,%d), got %d (%d,%d) clk7=%b",
                                   id, frame, x, y, flash, hc, vc, clk7);
                        expected_int = (y == int_y && x >= int_x && x < int_x + pulse);
                        if (nINT !== ~expected_int)
                            $fatal(1, "model %d (%d,%d) nINT=%b", id, x, y, nINT);

                        // Present addresses before T2; probe active wait slots.
                        if (y == 0) begin
                            case (x)
                                0:  begin addr = 16'h4000; nIORQ = 1; end
                                4:  begin
                                    if (wait_n !== (id == 2)) $fatal(1, "model %d fixed RAM", id);
                                    addr = 16'hC000;
                                    ram_page = 3'd6;
                                end
                                6:  begin
                                    if (wait_n !== 1'b1) $fatal(1, "model %d even page", id);
                                    ram_page = 3'd7;
                                end
                                8:  begin
                                    if (wait_n !== (id != 1)) $fatal(1, "model %d odd page", id);
                                    addr = 16'h00FE;
                                    nIORQ = 0;
                                end
                                10: begin
                                    if (wait_n !== (id == 2)) $fatal(1, "model %d I/O", id);
                                    if (off_b !== 13'h1800) $fatal(1, "model %d attribute", id);
                                    nIORQ = 1;
                                end
                                12: if (off_b !== 13'd1) $fatal(1, "model %d bitmap", id);
                            endcase
                        end
                        @(negedge clk);
                    end
            if (hc !== 0 || vc !== 0 || flash !== 2)
                $fatal(1, "model %d second frame wrap", id);
        end
    endtask

    initial begin
        check_model(0, 448, 312,   4, 248, 64);
        check_model(1, 456, 311,   8, 248, 72);
        check_model(2, 448, 320, 326, 239, 64);
        $display("PASS tb_ula_models");
        $finish;
    end
endmodule
