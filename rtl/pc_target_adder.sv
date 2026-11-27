module pc_target_adder (
    input  logic [31:0] pc,
    input  logic [31:0] imm,
    output logic [31:0] pc_imm_sum   // used for branch target AND JAL target
);
    assign pc_imm_sum = pc + imm;
endmodule