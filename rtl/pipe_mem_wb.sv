module pipe_mem_wb (
    input logic clk,
    input logic reset,

    /*
        mem_read_mem & mem_write_mem: The Data Memory has already performed the read or write in this clock cycle. Retired!      
        read_data2_mem: Written into memory (for store instructions). Retired!        
        funct3_mem: Already used by the load/store alignment unit to format byte/halfword/word access. Retired!
    */

    // 1. Data signals
    input logic [31:0] alu_result_mem,
    input logic [31:0] load_data_mem,
    input logic [31:0] pc_plus4_mem,
    input logic [4:0] rd_mem,

    // 2. Control signals
    input logic reg_write_mem,
    input logic [1:0] result_src_mem,

    // Output signals
    output logic [31:0] alu_result_wb,
    output logic [31:0] load_data_wb,
    output logic [31:0] pc_plus4_wb,
    output logic [4:0] rd_wb,
    output logic reg_write_wb,
    output logic [1:0] result_src_wb
); 
    always_ff @(posedge clk) begin 
        if (reset) begin 
            alu_result_wb <= '0;
            load_data_wb  <= '0;
            pc_plus4_wb   <= '0;
            rd_wb         <= '0;
            reg_write_wb  <= '0;
            result_src_wb <= '0;
        end else begin 
            alu_result_wb <= alu_result_mem;
            load_data_wb  <= load_data_mem;
            pc_plus4_wb   <= pc_plus4_mem;
            rd_wb         <= rd_mem;
            reg_write_wb  <= reg_write_mem;
            result_src_wb <= result_src_mem;
        end
    end
endmodule