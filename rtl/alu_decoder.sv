module alu_decoder (
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,

    output logic [3:0] alu_ctrl
);

    // Opcodes
    localparam logic [6:0] OP_RTYPE  = 7'b0110011;
    localparam logic [6:0] OP_ITYPE  = 7'b0010011;
    localparam logic [6:0] OP_LOAD   = 7'b0000011;
    localparam logic [6:0] OP_STORE  = 7'b0100011;
    localparam logic [6:0] OP_BRANCH = 7'b1100011;
    localparam logic [6:0] OP_JAL    = 7'b1101111;
    localparam logic [6:0] OP_JALR   = 7'b1100111;
    localparam logic [6:0] OP_LUI    = 7'b0110111;
    localparam logic [6:0] OP_AUIPC  = 7'b0010111;

    // ALU control codes
    localparam logic [3:0] ALU_ADD  = 4'b0000;
    localparam logic [3:0] ALU_SUB  = 4'b0001;
    localparam logic [3:0] ALU_AND  = 4'b0010;
    localparam logic [3:0] ALU_OR   = 4'b0011;
    localparam logic [3:0] ALU_XOR  = 4'b0100;
    localparam logic [3:0] ALU_SLL  = 4'b0101;
    localparam logic [3:0] ALU_SRL  = 4'b0110;
    localparam logic [3:0] ALU_SRA  = 4'b0111;
    localparam logic [3:0] ALU_SLT  = 4'b1000;
    localparam logic [3:0] ALU_SLTU = 4'b1001;

    always_comb begin
        alu_ctrl = ALU_ADD; // default (avoids inferred latch)

        case (opcode)

            // R-type: ADD/SUB/SLL/SLT/SLTU/XOR/SRL/SRA/OR/AND
            OP_RTYPE: begin
                case (funct3)
                    3'b000:  alu_ctrl = (funct7 == 7'b0100000) ? ALU_SUB : ALU_ADD;
                    3'b001:  alu_ctrl = ALU_SLL;
                    3'b010:  alu_ctrl = ALU_SLT;
                    3'b011:  alu_ctrl = ALU_SLTU;
                    3'b100:  alu_ctrl = ALU_XOR;
                    3'b101:  alu_ctrl = (funct7 == 7'b0100000) ? ALU_SRA : ALU_SRL;
                    3'b110:  alu_ctrl = ALU_OR;
                    3'b111:  alu_ctrl = ALU_AND;
                    default: alu_ctrl = ALU_ADD;
                endcase
            end

            // I-type ALU ops: ADDI/SLTI/SLTIU/XORI/ORI/ANDI/SLLI/SRLI/SRAI
            OP_ITYPE: begin
                case (funct3)
                    3'b000:  alu_ctrl = ALU_ADD;   // ADDI (funct7 not used - it's imm bits)
                    3'b010:  alu_ctrl = ALU_SLT;   // SLTI
                    3'b011:  alu_ctrl = ALU_SLTU;  // SLTIU
                    3'b100:  alu_ctrl = ALU_XOR;   // XORI
                    3'b110:  alu_ctrl = ALU_OR;    // ORI
                    3'b111:  alu_ctrl = ALU_AND;   // ANDI
                    3'b001:  alu_ctrl = ALU_SLL;   // SLLI (funct7 = 0000000)
                    3'b101:  alu_ctrl = (funct7 == 7'b0100000) ? ALU_SRA : ALU_SRL; // SRAI/SRLI
                    default: alu_ctrl = ALU_ADD;
                endcase
            end

            // Loads/Stores: always address calc -> ADD
            OP_LOAD, OP_STORE: alu_ctrl = ALU_ADD;

            // Branches: use SUB for equality-style compares, SLT/SLTU for LT-style
            OP_BRANCH: begin
                case (funct3)
                    3'b000:  alu_ctrl = ALU_SUB;  // BEQ
                    3'b001:  alu_ctrl = ALU_SUB;  // BNE
                    3'b100:  alu_ctrl = ALU_SLT;  // BLT
                    3'b101:  alu_ctrl = ALU_SLT;  // BGE
                    3'b110:  alu_ctrl = ALU_SLTU; // BLTU
                    3'b111:  alu_ctrl = ALU_SLTU; // BGEU
                    default: alu_ctrl = ALU_SUB;
                endcase
            end

            // JAL/JALR/LUI/AUIPC: address/pass-through calc -> ADD
            OP_JAL, OP_JALR, OP_LUI, OP_AUIPC: alu_ctrl = ALU_ADD;

            default: alu_ctrl = ALU_ADD;
        endcase
    end

endmodule