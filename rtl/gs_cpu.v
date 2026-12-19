`default_nettype none
// GS bus adapter for the project's TV80. One clock domain, one request per
// memory T2. Page zero is a preloaded read-only 32 KiB DDR region.
module gs_cpu #(parameter integer CLK_HZ=25200000, IRQ_HZ=37480)(
    input wire clk, rst_n,
    input wire host_wr, host_rd, host_a3,
    input wire [7:0] host_din,
    output wire [7:0] host_dout,
    output wire req, wr,
    output wire [20:0] addr,
    output wire [7:0] wdata,
    input wire [7:0] rdata,
    input wire stall,
    output reg signed [14:0] left, right
);
    wire [6:0] mc, ts;
    wire [15:0] a;
    wire io, no_read, write, intcycle_n;
    reg [5:0] page;
    reg [7:0] command, incoming, outgoing, operand, data_rd;
    reg cmd_pending, data_pending, int_n;
    // I/O strobes last more than one clock: act only on the first cycle.
    reg host_wr_d, host_rd_d;
    wire wr_stb = host_wr && !host_wr_d;
    wire rd_stb = host_rd && !host_rd_d;
    reg [31:0] phase;
    reg signed [7:0] sample [0:3];
    reg signed [6:0] volume [0:3];
    wire [7:0] status = {data_pending,6'h3f,cmd_pending};
    assign host_dout = host_a3 ? status : data_rd;
    wire [5:0] selected = a[15] ? page : {5'b0,a[14]};
    assign addr = {selected,&a[15:14],a[13:0]};
    wire t2 = rst_n && ts[2];
    wire ack = t2 && mc[0] && !intcycle_n;
    wire io_cycle = t2 && !mc[0] && io && (write || !no_read);
    wire fetch = t2 && mc[0] && intcycle_n;
    wire read_mem = fetch || (t2 && !mc[0] && !io && !write && !no_read);
    // Page 0 is the 32 KiB ROM.  A write with selected==0 must be dropped;
    // selected==1 ($4000-$7FFF) is the FIRST 16 KiB of RAM page 1, which the
    // BIOS itself writes (tb_gs_cpu: the page probe stores 2 there, i.e. at
    // image offset $8000).  The donor split those two cases between an
    // internal dpram and MEM_WR; this design has only the DDR window, so the
    // ROM must be protected by selected==0 alone -- NOT by selected[5:1],
    // which would also block the legitimate page-1 writes.
    assign wr = t2 && !mc[0] && !io && write && |selected;
    assign req = read_mem || wr;
    wire [7:0] di = read_mem ? rdata :
                    io_cycle && !write && a[3:0]==1 ? command :
                    io_cycle && !write && a[3:0]==2 ? incoming :
                    io_cycle && !write && a[3:0]==4 ? status : 8'hff;
    tv80_core #(.Mode(0),.IOWait(1)) cpu(
        .clk(clk),.cen(!stall),.reset_n(rst_n),.wait_n(1'b1),.int_n(int_n),
        .nmi_n(1'b1),.busrq_n(1'b1),.dinst(di),.di(operand),.dout(wdata),
        .A(a),.mc(mc),.ts(ts),.iorq(io),.no_read(no_read),.write(write),
        .intcycle_n(intcycle_n));

    integer i;
    always @(posedge clk) begin
        if (!rst_n) begin
            phase<=0; int_n<=1; operand<=0; page<=0;
            command<=0; incoming<=0; outgoing<=0; cmd_pending<=0; data_pending<=0;
            left<=0; right<=0;
            for (i=0;i<4;i=i+1) begin sample[i]<=0; volume[i]<=0; end
        end else begin
            if (phase >= CLK_HZ-IRQ_HZ) begin
                phase<=phase-(CLK_HZ-IRQ_HZ); int_n<=0;
            end else phase<=phase+IRQ_HZ;
            if (ack) int_n<=1;
            if (t2 && !stall) operand<=di;
            if (read_mem && !stall && a[15:13]==3) sample[a[9:8]]<=rdata ^ 8'h80;
            left<=sample[0]*volume[0]+sample[1]*volume[1];
            right<=sample[2]*volume[2]+sample[3]*volume[3];
            if (rd_stb && !host_a3) begin
                // Capture at the first read strobe: the ZX samples the bus a
                // cycle later, so a byte the GS CPU posts meanwhile must not
                // replace this one.
                data_rd<=outgoing;
                data_pending<=0;
            end
            if (io_cycle) begin
                case (a[3:0])
                    0: if (write) page<=wdata[5:0];
                    2: if (!write) data_pending<=0;
                    3: if (write) begin outgoing<=wdata; data_pending<=1; end
                    5: cmd_pending<=0;
                    6,7,8,9: if (write) volume[a[3:0]-6]<={1'b0,wdata[5:0]};
                    10: data_pending<=~page[0];
                    11: cmd_pending<=volume[3][5];
                endcase
            end
            // A new host write must survive a simultaneous GS acknowledgement.
            host_wr_d<=host_wr; host_rd_d<=host_rd;
            if (wr_stb && host_a3) begin command<=host_din; cmd_pending<=1; end
            if (wr_stb && !host_a3) begin incoming<=host_din; data_pending<=1; end
        end
    end
endmodule
`default_nettype wire
