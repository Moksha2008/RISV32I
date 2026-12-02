module control_unit(
    input  [6:0] opcode,
    input  [2:0] funct3,
    input        funct7_5,
    output reg   reg_write,
    output reg   alu_src,     // 0: rs2, 1: immediate
    output reg   mem_write,
    output reg   mem_to_reg,
    output reg   branch,
    output reg   is_lui,
    output reg [2:0] alu_ctrl
);
    localparam ADD = 3'b000, SUB = 3'b001, AND_ = 3'b010, OR_ = 3'b011;

    always @(*) begin
        // defaults
        reg_write  = 0; alu_src = 0; mem_write = 0;
        mem_to_reg = 0; branch  = 0; is_lui    = 0;
        alu_ctrl   = ADD;

        case (opcode)
            7'b0110011: begin               // R-type
                reg_write = 1;
                case (funct3)
                    3'b000:  alu_ctrl = funct7_5 ? SUB : ADD;
                    3'b111:  alu_ctrl = AND_;
                    3'b110:  alu_ctrl = OR_;
                    default: alu_ctrl = ADD;
                endcase
            end
            7'b0010011: begin               // I-type ALU (addi, andi, ori)
                reg_write = 1;
                alu_src   = 1;
                case (funct3)
                    3'b111:  alu_ctrl = AND_;
                    3'b110:  alu_ctrl = OR_;
                    default: alu_ctrl = ADD;
                endcase
            end
            7'b0000011: begin               // lw
                reg_write  = 1;
                alu_src    = 1;
                mem_to_reg = 1;
            end
            7'b0100011: begin               // sw
                alu_src   = 1;
                mem_write = 1;
            end
            7'b1100011: begin               // beq / bne
                branch   = 1;
                alu_ctrl = SUB;
            end
            7'b0110111: begin               // lui
                reg_write = 1;
                is_lui    = 1;
            end
            default: ;
        endcase
    end
endmodule
