module instruction_decoder (
    input logic [6:0] opcode,

    output logic Regwrite,
    output logic ALUSrcA,
    output logic ALUSrcB,      // NEW: 0 = rs1, 1 = PC  (for AUIPC)
    output logic MemRead,
    output logic MemWrite,
    output logic [1:0] ResultSrc,  // CHANGED from MemToReg (1 bit) -> 2 bits
                                    // 00=ALU result, 01=Mem data, 10=imm, 11=PC+4
    output logic Branch,
    output logic Jump,
    output logic [2:0] ImmSel,
    output logic is_jalr
);

    always_comb begin
        Regwrite  = 1'b0;
        ALUSrcA   = 1'b0;
        ALUSrcB   = 1'b0;
        MemRead   = 1'b0;
        MemWrite  = 1'b0;
        ResultSrc = 2'b00;
        Branch    = 1'b0;
        Jump      = 1'b0;
        ImmSel    = 3'b000;
        is_jalr   = 1'b0;

        case (opcode)
            7'b0110011: begin // R-type
                Regwrite  = 1'b1;
                ALUSrcB    = 1'b0;
                ResultSrc = 2'b00;   // ALU result
            end

            7'b0010011: begin // I-type ALU
                Regwrite  = 1'b1;
                ALUSrcB    = 1'b1;
                ResultSrc = 2'b00;   // ALU result
                ImmSel    = 3'b000;
            end

            7'b0000011: begin // Load
                Regwrite  = 1'b1;
                ALUSrcB   = 1'b1;
                MemRead   = 1'b1;
                ResultSrc = 2'b01;   // Mem data
                ImmSel    = 3'b000;
            end

            7'b0100011: begin // Store
                ALUSrcB   = 1'b1;
                MemWrite  = 1'b1;
                ImmSel    = 3'b001;
            end

            7'b1100011: begin // Branch
                Branch    = 1'b1;
                ImmSel    = 3'b010;
            end

            7'b1101111: begin // JAL
                Regwrite  = 1'b1;
                Jump      = 1'b1;
                ResultSrc = 2'b11;   // PC+4
                ImmSel    = 3'b100;
            end

            7'b1100111: begin // JALR
                Regwrite  = 1'b1;
                ALUSrcB   = 1'b1;
                Jump      = 1'b1;
                ResultSrc = 2'b11;   // PC+4
                ImmSel    = 3'b000;
                is_jalr   = 1'b1;
            end

            7'b0110111: begin // LUI
                Regwrite  = 1'b1;
                ResultSrc = 2'b10;   // imm directly
                ImmSel    = 3'b011;
            end

            7'b0010111: begin // AUIPC
                Regwrite  = 1'b1;
                ALUSrcA   = 1'b1;    // ADD THIS — select imm, not rs2
                ALUSrcB   = 1'b1;    // PC instead of rs1
                ResultSrc = 2'b00;   // ALU result (PC+imm)
                ImmSel    = 3'b011;
            end
        endcase
    end

endmodule

// Actually, ALU Decoder is part of this too with funct3 as parameter.
// We just created another module to avoid clumsiness. Like
// 7'b1100011:
//      .....
//      case (funct3):
//          3'b000: ...
//          3'b001: ...
//          ...
//      ..... (This is how the instruction decoder looks)