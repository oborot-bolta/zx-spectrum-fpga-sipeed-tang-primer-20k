module m #(parameter Q = 1); parameter P = 1; wire x; endmodule
module t; m i(); defparam i.P = 2; defparam i.Q = 3; endmodule
