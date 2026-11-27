module pc (
    input logic clk,
    input logic reset,
    input logic [31:0] next_pc,

    output logic [31:0] current_pc
);

    always_ff @(posedge clk) begin
        current_pc <= (reset == 0) ? next_pc : 32'b0;
    end

endmodule