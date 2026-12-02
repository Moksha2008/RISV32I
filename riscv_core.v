module riscv_core(
    input         clk,
    input         rst,
    // instruction memory interface
    output [31:0] pc,
    input  [31:0] instr,
    // data memory interface
    output        mem_we,
    output [31:0] mem_addr,
    output [31:0] mem_wdata,
    input  [31:0] mem_rdata
);
    reg [31:0] pc_r;
    assign pc = pc_r;

    // instruction fields
    wire [6:0] opcode   = instr[6:0];
    wire [4:0] rd       = instr[11:7];
    wire [2:0] funct3   = instr[14:12];
    wire [4:0] rs1      = instr[19:15];
    wire [4:0] rs2      = instr[24:20];
    wire       funct7_5 = instr[30];

    // control signals
    wire       reg_write, alu_src, mem_write, mem_to_reg, branch, is_lui;
    wire [2:0] alu_ctrl;

    control_unit cu(
        .opcode(opcode), .funct3(funct3), .funct7_5(funct7_5),
        .reg_write(reg_write), .alu_src(alu_src), .mem_write(mem_write),
        .mem_to_reg(mem_to_reg), .branch(branch), .is_lui(is_lui),
        .alu_ctrl(alu_ctrl)
    );

    // immediate
    wire [31:0] imm;
    imm_gen ig(.instr(instr), .imm(imm));

    // register file
    wire [31:0] rd1, rd2, alu_result, wb_data;
    wire        zero;

    assign wb_data = is_lui     ? imm :
                     mem_to_reg ? mem_rdata : alu_result;

    reg_file rf(
        .clk(clk), .we(reg_write),
        .rs1(rs1), .rs2(rs2), .rd(rd), .wd(wb_data),
        .rd1(rd1), .rd2(rd2)
    );

    // ALU
    wire [31:0] alu_b = alu_src ? imm : rd2;
    alu alu_i(.a(rd1), .b(alu_b), .alu_ctrl(alu_ctrl),
              .result(alu_result), .zero(zero));

    // branch decision: beq (funct3=000) uses zero, bne (funct3=001) uses !zero
    wire take_branch = branch & (funct3[0] ? ~zero : zero);

    // next PC
    always @(posedge clk) begin
        if (rst) pc_r <= 32'd0;
        else     pc_r <= take_branch ? (pc_r + imm) : (pc_r + 32'd4);
    end

    // data memory connections
    assign mem_we    = mem_write;
    assign mem_addr  = alu_result;
    assign mem_wdata = rd2;
endmodule
