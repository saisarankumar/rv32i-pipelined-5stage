module alu (
    input  logic [31:0] A,
    input  logic [31:0] B,
    input  logic [3:0] alu_ctrl,
    output logic [31:0] result,
    output logic        zero
);
    wire [4:0] shamt = B[4:0];

    always_comb begin
        case (alu_ctrl)
            4'b0000: result = A + B;                 // ADD
            4'b0001: result = A - B;                 // SUB
            4'b0010: result = A & B;                 // AND
            4'b0011: result = A | B;                 // OR
            4'b0100: result = A ^ B;                 // XOR
            4'b0101: result = A << shamt;           // SLL (Shift Left Logical)
            4'b0110: result = A >> shamt;           // SRL (Shift Right Logical)
            4'b0111: result = $signed(A) >>> shamt;  // SRA (Shift Right Arithmetic)
            4'b1000: result = ($signed(A) < $signed(B)) ? 32'd1 : 32'd0; // SLT
            4'b1001: result = (A < B) ? 32'd1 : 32'd0;                   // SLTU
            default: result = 32'b0;
        endcase     
    end

    assign zero = (result == 32'b0);

endmodule