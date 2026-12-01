module register_file (
    input logic clk,
    input logic reg_write,

    input logic [4:0] rs1,
    input logic [4:0] rs2,
    input logic [4:0] rd,

    input logic [31:0] write_data,

    output logic [31:0] read_data1,
    output logic [31:0] read_data2    
);

    logic [31:0] registers [0:31];

    assign read_data1 = (rs1 == 0) ? 32'b0 : ((reg_write & (rd == rs1)) ? write_data : registers[rs1]);
    assign read_data2 = (rs2 == 0) ? 32'b0 : ((reg_write & (rd == rs2)) ? write_data : registers[rs2]);

    always_ff @(posedge clk) begin
        if (reg_write && (rd != 0))
            registers[rd] <= write_data;
    end

endmodule