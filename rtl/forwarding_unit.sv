module forwarding_unit (
    input logic [4:0] rs1_ex,                   // Source register 1 needed by the instruction currently in EX
    input logic [4:0] rs2_ex,                   // Source register 2 needed by the instruction currently in EX
    input logic [4:0] rd_mem,                   // Destination register of the instruction currently in MEM
    input logic reg_write_mem,                  // Does the instruction in MEM write to a register?
    input logic [4:0] rd_wb,                    // Destination register of the instruction currentlu in WB
    input logic reg_write_wb,                   // Does the instruction in WB write to a register?

    /*
        2-bit forward codes:
        --> 2'b00 : No forwarding (use original register value)
        --> 2'b01 : Forward from MEM stage (the result computed 1 cycle ago)
        --> 2'b10 : Forward from WB stage (the result computed 2 cycles ago)
    */

    output logic [1:0] forward_a,               // evaluates rs1_ex
    output logic [1:0] forward_b                // evaluates rs2_ex
); 
    always_comb begin 
        forward_a = 2'b00;
        forward_b = 2'b00;
        
        // Operand A
        if (reg_write_mem && (rd_mem != 5'b0) && (rd_mem == rs1_ex)) begin 
            forward_a = 2'b01;
        end else if (reg_write_wb && (rd_wb != 5'b0) && (rd_wb == rs1_ex)) begin 
            forward_a = 2'b10;
        end

        // Operand B
        if (reg_write_mem && (rd_mem != 5'b0) && (rd_mem == rs2_ex)) begin 
            forward_b = 2'b01;
        end else if (reg_write_wb && (rd_wb != 5'b0) && (rd_wb == rs2_ex)) begin 
            forward_b = 2'b10;
        end
    end
endmodule