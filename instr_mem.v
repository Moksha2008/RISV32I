module instr_mem(
    input  [31:0] pc,
    output reg [31:0] instr
);
    always @(*) begin
        case (pc[7:2])
            6'd0:    instr = 32'h000012B7;  // lui  x5, 1
            6'd1:    instr = 32'h0002A503;  // lw   x10, 0(x5)
            6'd2:    instr = 32'h00000593;  // addi x11, x0, 0
            6'd3:    instr = 32'h00050863;  // beq  x10, x0, +16
            6'd4:    instr = 32'h00A585B3;  // add  x11, x11, x10
            6'd5:    instr = 32'hFFF50513;  // addi x10, x10, -1
            6'd6:    instr = 32'hFE051CE3;  // bne  x10, x0, -8
            6'd7:    instr = 32'h00B2A223;  // sw   x11, 4(x5)
            6'd8:    instr = 32'hFE0002E3;  // beq  x0, x0, -28
            default: instr = 32'h00000013;  // nop (addi x0,x0,0)
        endcase
    end
endmodule
