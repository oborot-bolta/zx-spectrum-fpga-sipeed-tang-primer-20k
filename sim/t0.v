module t0; initial begin $display("hello %0t", $time); #10 $display("bye"); $finish; end endmodule
