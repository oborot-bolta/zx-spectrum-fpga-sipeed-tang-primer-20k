`timescale 1ns/1ps
// Inject bytes at the UKP boundary; exercise the real host decoder and NMI CDC.
module tb_f12;
    reg usb=0, cpu=0, rst_n=0, ready=0, strobe=0;
    reg [7:0] data=0;
    reg [1:0] typ=1;
    reg usb_rst_n=0;
    integer pulses=0;
    always #41.667 usb = ~usb;
    always #142.75 cpu = ~cpu;
    zx_top dut(.clk_27(1'b0), .rst_n(rst_n), .btn_nmi(1'b1));
    always @(negedge dut.nmi_n_cpu) if (rst_n) pulses=pulses+1;

    task send_byte;
        input [7:0] value;
        begin
            data=value; strobe=1;
            @(negedge usb); strobe=0;
            repeat(63) @(negedge usb);
        end
    endtask
    task packet;
        input [7:0] a,b;
        input integer expected;
        begin
            @(negedge usb); ready=1;
            send_byte(0); send_byte(0); send_byte(a); send_byte(b);
            repeat(4) send_byte(0);
            ready=0;
            repeat(20) @(negedge cpu);
            if (pulses !== expected || dut.nmi_n_cpu !== 1'b1)
                $fatal(1,"keys=%h,%h expected %0d NMI, got %0d",a,b,expected,pulses);
        end
    endtask
    initial begin
        force dut.clk7=cpu;
        force dut.usb_clk12=usb;
        force dut.usb12_rst_n=usb_rst_n;
        force dut.ddr_ready=1'b1;
        force dut.g_usb_ls.u_hidhost.typ=typ;
        force dut.g_usb_ls.u_hidhost.data_rdy=ready;
        force dut.g_usb_ls.u_hidhost.data_strobe=strobe;
        force dut.g_usb_ls.u_hidhost.ukpdat=data;
        repeat(5) @(negedge cpu); rst_n=1;
        @(negedge usb); usb_rst_n=1;
        packet(0,0,0);
        packet('h45,0,1);
        packet('h04,'h45,1); // held F12 shifts right: transient gap between bytes
        packet('h04,'h45,1);
        packet('h45,0,1);
        packet(0,0,1);
        packet(0,'h45,2);
        typ=0; repeat(10) @(negedge cpu);
        if (dut.f12_ff !== 0) $fatal(1,"F12 stuck after disconnect");
        typ=2; packet(0,0,2); // mouse report, stale keyboard registers
        typ=1; packet('h45,0,3);
        @(negedge usb); usb_rst_n=0; // keep typ and stale key slots
        force dut.hid_report=1'b1; // report must not publish while reset is active
        repeat(2) @(negedge usb);
        if (dut.f12_usb !== 0) $fatal(1,"report overrode USB reset");
        release dut.hid_report;
        repeat(10) @(negedge cpu);
        if (dut.f12_usb !== 0 || dut.f12_ff !== 0) $fatal(1,"USB reset ignored");
        @(negedge usb); usb_rst_n=1;
        repeat(10) @(negedge cpu);
        if (pulses !== 3 || dut.f12_usb !== 0) $fatal(1,"stale F12 after reset");
        packet('h45,0,4);
        $display("PASS tb_f12"); $finish;
    end
    initial #1000000 $fatal(1,"timeout");
endmodule
