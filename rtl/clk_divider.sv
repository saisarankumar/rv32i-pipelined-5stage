module clk_divider #(
    parameter int INPUT_FREQ = 100_000_000,
    parameter int OUTPUT_FREQ = 10_000_000
)(
    input logic clk_in,
    output logic clk_out
); 
    localparam int DIVISOR = INPUT_FREQ / OUTPUT_FREQ;
    localparam int TOGGLE_CYCLES = DIVISOR / 2;
    localparam int WIDTH = $clog2(TOGGLE_CYCLES);

    logic [WIDTH-1:0] counter = '0;
    initial clk_out = 1'b0;

    always_ff @(posedge clk_in) begin 
        if (counter == (TOGGLE_CYCLES - 1)) begin 
            counter <= '0;
            clk_out <= ~clk_out;
        end else begin 
            counter <= counter + 1'b1;
        end
    end
endmodule