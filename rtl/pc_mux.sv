module pc_mux (
    input  logic [31:0] pc_plus4,
    input  logic [31:0] pc_imm_sum,   // branch/JAL target
    input  logic [31:0] jalr_target,  // alu.result with LSB forced 0
    input  logic        Branch,       // from instruction_decoder
    input  logic        Jump,         // from instruction_decoder
    input  logic        is_jalr,      // opcode == 7'b1100111
    input  logic        branch_taken, // from branch_cond
    output logic [31:0] next_pc,
    output logic pc_src
);
    assign pc_src = (Branch & branch_taken) | Jump;

    always_comb begin
        unique case (1'b1)
            (Jump & is_jalr)                 : next_pc = jalr_target;   // JALR
            ((Branch & branch_taken) | (Jump & ~is_jalr)) : next_pc = pc_imm_sum;    // branch taken or JAL
            default                          : next_pc = pc_plus4;
        endcase
    end
endmodule

// "unique" case: asserts that exactly one branch matches at runtime.
// Behaves like a normal case (first/only match drives output), but
// simulators/synthesis tools flag a warning if zero or >1 branches
// match simultaneously — catches violated mutual-exclusivity
// assumptions (e.g. Branch & Jump both 1) instead of silently
// prioritizing like a plain case/if-else would.