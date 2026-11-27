module result_mux (
    input  logic [31:0] alu_result,
    input  logic [31:0] load_data,      // from load_align_unit
    input  logic [31:0] imm,            // from imm_gen
    input  logic [31:0] pc_plus_4,
    input  logic [1:0]  ResultSrc,
    output logic [31:0] write_data
);
    always_comb begin
        case (ResultSrc)
            2'b00:   write_data = alu_result;
            2'b01:   write_data = load_data;
            2'b10:   write_data = imm;
            2'b11:   write_data = pc_plus_4;
            default: write_data = alu_result;
        endcase
    end
endmodule