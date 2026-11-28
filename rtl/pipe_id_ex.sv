module pipe_id_ex (
    input logic clk,
    input logic reset,
    input logic flush,

    // Data signals
    input logic [31:0] pc_id,
    input logic [31:0] pc_plus4_id,     // Needed in WB so jal/jalr can save the return address into rd
    input logic [31:0] read_data1_id,   // Operand A for the ALU in EX
    input logic [31:0] read_data2_id,   // Operand B for the ALU in EX, and write data for RAM in MEM
    input logic [31:0] imm_id,

    // Register indices (for Forwarding & Writeback)
    input logic [4:0] rs1_id,           // Needed in EX by the FORWARDING UNIT to detect data hazards!
    input logic [4:0] rs2_id,           // Needed in EX by the FORWARDING UNIT to detect data hazards!
    input logic [4:0] rd_id,            // Needed in WB so the Register File knows which register to write back into!

    // Instruction fields
    input logic [2:0] funct3_id, /* funct7 is not passed because it is not being used like funct3 for conditional flagging 
                                    (required for EX stage), load alignment and for storing specified bytes (for MEM stage) */

    // Control signals (Other unspecified signals are passed through to EX/MEM but not used in EX stage)
    input logic reg_write_id,               // *** Write-Back control (passes through to EX/MEM and MEM/WB) ***
    input logic alu_src_a_id,               // Used in EX stage (0 = rs1, 1 = PC)
    input logic alu_src_b_id,               // Used in EX stage (0 = rs2, 1 = imm)
    input logic mem_read_id,
    input logic mem_write_id,
    input logic [1:0] result_src_id,        // *** Write-Back control (passes through to EX/MEM and MEM/WB) ***
    input logic branch_id,
    input logic jump_id,

    input logic is_jalr_id,
    input logic [3:0] alu_ctrl_id,          // Used in EX stage (from alu_decoder)

    // Outputs to EX stage
    output logic [31:0] pc_ex,
    output logic [31:0] pc_plus4_ex,
    output logic [31:0] read_data1_ex,
    output logic [31:0] read_data2_ex,
    output logic [31:0] imm_ex,

    output logic [4:0] rs1_ex,
    output logic [4:0] rs2_ex,
    output logic [4:0] rd_ex,

    output logic [2:0] funct3_ex,

    output logic reg_write_ex,
    output logic alu_src_a_ex,
    output logic alu_src_b_ex,
    output logic mem_read_ex,
    output logic mem_write_ex,
    output logic [1:0] result_src_ex,
    output logic branch_ex,
    output logic jump_ex,

    output logic is_jalr_ex,
    output logic [3:0] alu_ctrl_ex
); 
    always_ff @(posedge clk) begin 
        if (reset || flush) begin 
            pc_ex         <= '0;
            pc_plus4_ex   <= '0;
            read_data1_ex <= '0;
            read_data2_ex <= '0;
            imm_ex        <= '0;
            rs1_ex        <= '0;
            rs2_ex        <= '0;
            rd_ex         <= '0;
            funct3_ex     <= '0;
            alu_src_a_ex  <= '0;
            alu_src_b_ex  <= '0;
            alu_ctrl_ex   <= '0;
            mem_read_ex   <= '0;
            mem_write_ex  <= '0;
            branch_ex     <= '0;
            jump_ex       <= '0;
            is_jalr_ex    <= '0;
            reg_write_ex  <= '0;
            result_src_ex <= '0;
        end else begin 
            pc_ex         <= pc_id;
            pc_plus4_ex   <= pc_plus4_id;
            read_data1_ex <= read_data1_id;
            read_data2_ex <= read_data2_id;
            imm_ex        <= imm_id;
            rs1_ex        <= rs1_id;
            rs2_ex        <= rs2_id;
            rd_ex         <= rd_id;
            funct3_ex     <= funct3_id;
            alu_src_a_ex  <= alu_src_a_id;
            alu_src_b_ex  <= alu_src_b_id;
            alu_ctrl_ex   <= alu_ctrl_id;
            mem_read_ex   <= mem_read_id;
            mem_write_ex  <= mem_write_id;
            branch_ex     <= branch_id;
            jump_ex       <= jump_id;
            is_jalr_ex    <= is_jalr_id;
            reg_write_ex  <= reg_write_id;
            result_src_ex <= result_src_id;
        end
    end
endmodule