module debouncer #(
    parameter int CLK_FREQ = 100_000_000,
    parameter int DEBOUNCE_MS = 10,
    parameter int WAIT_CYCLES = (CLK_FREQ / 1000) * DEBOUNCE_MS
)(
    input logic clk,
    input logic button_in,      // Raw, noisy input pin
    output logic button_out     // Clean, debounced output
);
    logic sync_0;
    logic sync_1;

    always_ff @(posedge clk) begin 
        sync_0 <= button_in;
        sync_1 <= sync_0;
    end

    logic [$clog2(WAIT_CYCLES)-1:0] counter = '0;

    initial begin 
        sync_0 = 1'b0;
        sync_1 = 1'b0;
        button_out = 1'b0;
        counter = '0;
    end

    always_ff @(posedge clk) begin 
        if (sync_1 == button_out) begin 
            counter <= 1'b0;
        end else begin 
            if (counter < (WAIT_CYCLES - 1)) begin 
                counter <= counter + 1'b1;
            end else if (counter == (WAIT_CYCLES - 1)) begin 
                button_out <= sync_1;
                counter <= '0;
            end
        end
    end
endmodule