`timescale 1ns/1ps
module tb_hid_rom;
    reg clk=0;
    reg [13:0] addr;
    wire [3:0] data;
    reg [3:0] image[0:535];
    integer i;
    usb_hid_host_rom dut(clk,addr,data);
    initial begin
        $readmemh("usb_hid_host_rom.hex",image);
        for(i=0;i<536;i=i+1) begin
            addr=i; #5 clk=1; #1 addr=(i+1)%536; #4;
            if (^image[i]===1'bx || data!==image[i]) $fatal(1,"FAIL HID ROM address %d",i);
            clk=0;
        end
        $display("HID-ROM PASS 536 words"); $finish;
    end
endmodule
