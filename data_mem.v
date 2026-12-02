module data_mem(
    input         clk,
    input         we,
    input  [31:0] addr,
    input  [31:0] wdata,
    output [31:0] rdata,
    input  [7:0]  sw,        // memory-mapped input  @ 0x1000
    output reg [15:0] led    // memory-mapped output @ 0x1004
);
    reg [31:0] ram [0:63];
    wire io = addr[12];      // addresses 0x1000+ are I/O

    initial led = 16'd0;

    always @(posedge clk) begin
        if (we) begin
            if (io) led <= wdata[15:0];
            else    ram[addr[7:2]] <= wdata;
        end
    end

    assign rdata = io ? {24'd0, sw} : ram[addr[7:2]];
endmodule
