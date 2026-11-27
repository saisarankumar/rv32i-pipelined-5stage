module data_memory #(
    parameter DEPTH = 4096
)(
    input logic clk,
    input logic [31:0] addr,        // full byte address
    input logic [31:0] wdata,       // write data (full word)
    input logic [3:0] be,           // byte enables: be[i] -> byte lane i
    input logic we,                 // from address_decoder
    output logic [31:0] rdata       // read data (full word)
);

    logic [7:0] bank0 [0:DEPTH-1];
    logic [7:0] bank1 [0:DEPTH-1];
    logic [7:0] bank2 [0:DEPTH-1];
    logic [7:0] bank3 [0:DEPTH-1];

    localparam ADDR_BITS = $clog2(DEPTH);
    wire [ADDR_BITS-1:0] word_index = addr[ADDR_BITS+1 : 2]; // addr / 4

    always_ff @(posedge clk) begin
        if (we) begin
            if (be[0]) bank0[word_index] <= wdata[7:0];
            if (be[1]) bank1[word_index] <= wdata[15:8];
            if (be[2]) bank2[word_index] <= wdata[23:16];
            if (be[3]) bank3[word_index] <= wdata[31:24];
        end
    end
    
    assign rdata = {bank3[word_index], bank2[word_index], bank1[word_index], bank0[word_index]};

endmodule