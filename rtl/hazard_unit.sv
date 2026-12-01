module hazard_unit (
    // From ID stage
    input logic [4:0] rs1_id,
    input logic [4:0] rs2_id,

    // From EX stage
    input logic [4:0] rd_ex,
    input logic mem_read_ex,                    // Is the instruction in EX stage a Load operation? (We need to stall the later instruction here)
    input logic pc_src_ex,                      // Did EX decide to take a branch or jump and redirect the PC? (We need to flush the IF and ID instructions)

    output logic stall_pc,
    output logic stall_if_id,
    output logic flush_if_id,
    output logic flush_id_ex
); 
    logic lw_stall;

    always_comb begin 
        lw_stall = 1'b0;

        if (mem_read_ex && (rd_ex != 5'd0) && ((rd_ex == rs1_id) || (rd_ex == rs2_id))) begin 
            lw_stall = 1'b1;
        end
    end

    assign stall_pc    = lw_stall;
    assign stall_if_id = lw_stall;
    assign flush_if_id = pc_src_ex;
    assign flush_id_ex = (pc_src_ex | lw_stall);
endmodule