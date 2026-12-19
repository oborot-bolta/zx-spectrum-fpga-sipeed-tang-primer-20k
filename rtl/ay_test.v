// ============================================================================
//  ay_test.v -- hardware smoke test for the AY-3-8912 (compile-time only)
// ----------------------------------------------------------------------------
//  Programs all three channels with the same tone period at volume 15, then
//  alternates the period between 249 (439.6 Hz) and 124 (882.9 Hz) every
//  TST_HALF clocks.  The three channels stay in phase, so the mixer sees
//  +-6120 instead of the +-2040 of a single channel: the tone is 3x louder
//  and the pitch change is obvious.
//
//  Instantiated by zx_top only when AY_TEST = 1 (see the generate block
//  there); the normal build folds it away.
// ============================================================================
`default_nettype none

module ay_test #(
    parameter [24:0] TST_HALF = 25'd12_600_000     // 0.5 s at 25.2 MHz
) (
    input  wire       clk,
    input  wire       rst_n,
    output reg        adr,          // one-clk address strobe
    output reg        dat,          // one-clk data strobe
    output reg [7:0]  din
);

    localparam [7:0] TP_440 = 8'hF9;               // 249 -> 439.57 Hz
    localparam [7:0] TP_880 = 8'h7C;               // 124 -> 882.94 Hz

    reg [5:0]  step = 6'd1;
    reg [24:0] tmr  = 25'd0;
    reg        hi   = 1'b0;                        // 0: 440 Hz, 1: 880 Hz

    always @(posedge clk) begin
        adr <= 1'b0;
        dat <= 1'b0;
        if (!rst_n) begin
            step <= 6'd1;
            tmr  <= 25'd0;
            hi   <= 1'b0;
            din  <= 8'h00;
        end else begin
            case (step)
                // ---- initial program: R0..R5 = period, R7, R8..R10 = volume
                6'd1:  begin adr <= 1'b1; din <= 8'h00;    step <= 6'd2;  end
                6'd2:  begin dat <= 1'b1; din <= TP_440;   step <= 6'd3;  end
                6'd3:  begin adr <= 1'b1; din <= 8'h01;    step <= 6'd4;  end
                6'd4:  begin dat <= 1'b1; din <= 8'h00;    step <= 6'd5;  end
                6'd5:  begin adr <= 1'b1; din <= 8'h02;    step <= 6'd6;  end
                6'd6:  begin dat <= 1'b1; din <= TP_440;   step <= 6'd7;  end
                6'd7:  begin adr <= 1'b1; din <= 8'h03;    step <= 6'd8;  end
                6'd8:  begin dat <= 1'b1; din <= 8'h00;    step <= 6'd9;  end
                6'd9:  begin adr <= 1'b1; din <= 8'h04;    step <= 6'd10; end
                6'd10: begin dat <= 1'b1; din <= TP_440;   step <= 6'd11; end
                6'd11: begin adr <= 1'b1; din <= 8'h05;    step <= 6'd12; end
                6'd12: begin dat <= 1'b1; din <= 8'h00;    step <= 6'd13; end
                6'd13: begin adr <= 1'b1; din <= 8'h07;    step <= 6'd14; end
                6'd14: begin dat <= 1'b1; din <= 8'h38;    step <= 6'd15; end
                6'd15: begin adr <= 1'b1; din <= 8'h08;    step <= 6'd16; end
                6'd16: begin dat <= 1'b1; din <= 8'h0F;    step <= 6'd17; end
                6'd17: begin adr <= 1'b1; din <= 8'h09;    step <= 6'd18; end
                6'd18: begin dat <= 1'b1; din <= 8'h0F;    step <= 6'd19; end
                6'd19: begin adr <= 1'b1; din <= 8'h0A;    step <= 6'd20; end
                6'd20: begin dat <= 1'b1; din <= 8'h0F;    step <= 6'd21; end
                // ---- idle until the note period expires
                6'd21: begin
                           if (tmr == TST_HALF) begin
                               tmr  <= 25'd0;
                               hi   <= ~hi;
                               step <= 6'd22;
                           end else begin
                               tmr <= tmr + 25'd1;
                           end
                       end
                // ---- switch R0/R2/R4 to the other period (high bytes are 0)
                6'd22: begin adr <= 1'b1; din <= 8'h00;               step <= 6'd23; end
                6'd23: begin dat <= 1'b1; din <= hi ? TP_880 : TP_440; step <= 6'd24; end
                6'd24: begin adr <= 1'b1; din <= 8'h02;               step <= 6'd25; end
                6'd25: begin dat <= 1'b1; din <= hi ? TP_880 : TP_440; step <= 6'd26; end
                6'd26: begin adr <= 1'b1; din <= 8'h04;               step <= 6'd27; end
                6'd27: begin dat <= 1'b1; din <= hi ? TP_880 : TP_440; step <= 6'd21; end
                default: step <= 6'd21;
            endcase
        end
    end

endmodule

`default_nettype wire
