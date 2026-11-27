module load_align_unit (
    input  logic [31:0] bus_rdata,
    input  logic [1:0]  addr_lsb,
    input  logic [2:0]  funct3,

    output logic [31:0] load_data
);

    logic [7:0]  sel_byte;
    logic [15:0] sel_half;

    always_comb begin
        case (addr_lsb)
            2'b00: sel_byte = bus_rdata[7:0];
            2'b01: sel_byte = bus_rdata[15:8];
            2'b10: sel_byte = bus_rdata[23:16];
            2'b11: sel_byte = bus_rdata[31:24];
        endcase
    end

    always_comb begin
        case (addr_lsb[1])
            1'b0: sel_half = bus_rdata[15:0];
            1'b1: sel_half = bus_rdata[31:16];
        endcase
    end

    always_comb begin
        case (funct3)
            3'b000:  load_data = {{24{sel_byte[7]}},  sel_byte};   // lb  (sign-extend)
            3'b001:  load_data = {{16{sel_half[15]}}, sel_half};   // lh  (sign-extend)
            3'b010:  load_data = bus_rdata;                         // lw
            3'b100:  load_data = {24'b0, sel_byte};                // lbu (zero-extend)
            3'b101:  load_data = {16'b0, sel_half};                // lhu (zero-extend)
            default: load_data = bus_rdata;
        endcase
    end

endmodule