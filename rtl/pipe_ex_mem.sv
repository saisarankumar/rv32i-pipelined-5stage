module pipe_ex_mem (
    input logic clk,
    input logic reset,

    /*
        alu_src_a_ex, alu_src_b_ex, alu_ctrl_ex: The ALU already finished its math! Done.        
        rs1_ex, rs2_ex: The Forwarding Unit and ALU already consumed the registers. Done.        
        imm_ex: The immediate operand was already consumed by the ALU or branch target adder. Done.        
        branch_ex, jump_ex, is_jalr_ex: The branch outcome was evaluated in EX, and redirected the PC back in the IF stage. Done.        
        pc_ex: Branch target was already computed. Done.
    */

    // A. Data signals
    input logic [31:0] alu_result_ex,
    input logic [31:0] read_data2_ex,
    input logic [4:0] rd_ex,
    input logic [31:0] pc_plus4_ex,
    input logic [2:0] funct3_ex,

    // B. Control Signals
    input logic mem_read_ex,            // Consumed in MEM
    input logic mem_write_ex,           // Consumed in MEM
    input logic reg_write_ex,           // Passed to WB
    input logic [1:0] result_src_ex,    // Passed to WB

    // Output signals
    output logic [31:0] alu_result_mem,
    output logic [31:0] read_data2_mem,
    output logic [4:0] rd_mem,
    output logic [31:0] pc_plus4_mem,
    output logic [2:0] funct3_mem,
    output logic mem_read_mem,
    output logic mem_write_mem,
    output logic reg_write_mem,
    output logic [1:0] result_src_mem
); 
    always_ff @(posedge clk) begin 
        if (reset) begin 
            alu_result_mem <= '0;
            read_data2_mem <= '0;
            rd_mem         <= '0;
            pc_plus4_mem   <= '0;
            funct3_mem     <= '0;
            mem_read_mem   <= 1'b0;
            mem_write_mem  <= 1'b0;
            reg_write_mem  <= 1'b0;
            result_src_mem <= '0;
        end else begin 
            alu_result_mem <= alu_result_ex;
            read_data2_mem <= read_data2_ex;
            rd_mem         <= rd_ex;
            pc_plus4_mem   <= pc_plus4_ex;
            funct3_mem     <= funct3_ex;
            mem_read_mem   <= mem_read_ex;
            mem_write_mem  <= mem_write_ex;
            reg_write_mem  <= reg_write_ex;
            result_src_mem <= result_src_ex;
        end
    end
endmodule