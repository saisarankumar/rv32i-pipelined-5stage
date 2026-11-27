module branch_cond (
    input  logic [2:0]  funct3,
    input  logic        zero,       // from alu.sv, valid when op=SUB
    input  logic        alu_lsb,    // alu result[0], valid when op=SLT/SLTU
    output logic        branch_taken
);
    always_comb begin
        case (funct3)
            3'b000:  branch_taken =  zero;      // BEQ:  rs1 == rs2
            3'b001:  branch_taken = ~zero;      // BNE:  rs1 != rs2
            3'b100:  branch_taken =  alu_lsb;   // BLT:  rs1 <  rs2 (signed)
            3'b101:  branch_taken = ~alu_lsb;   // BGE:  rs1 >= rs2 (signed)
            3'b110:  branch_taken =  alu_lsb;   // BLTU: rs1 <  rs2 (unsigned)
            3'b111:  branch_taken = ~alu_lsb;   // BGEU: rs1 >= rs2 (unsigned)
            default: branch_taken = 1'b0;
        endcase
    end
endmodule