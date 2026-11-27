module uart_tx #(
    parameter CLK_FREQ = 100_000_000,
    parameter BAUD_RATE = 115_200
)(
    input logic clk,
    input logic reset,

    // Handshake from mmio_controller
    input logic        tx_start,
    input logic [7:0]  tx_data,
    output logic       tx_busy,

    output logic tx_pin
);

    localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    typedef enum logic [1:0] {
        STATE_IDLE  = 2'b00,
        STATE_START = 2'b01,
        STATE_DATA  = 2'b10,
        STATE_STOP  = 2'b11
    } state_t;

    state_t state;
    logic [$clog2(CLKS_PER_BIT)-1:0] baud_counter;
    logic [2:0] bit_idx;
    logic [7:0] data_reg;

    assign tx_busy = (state != STATE_IDLE);

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin 
            state           <= STATE_IDLE;
            baud_counter    <= '0;
            bit_idx         <= 3'b000;
            data_reg        <= 8'h00;
            tx_pin          <= 1'b1;
        end else begin 
            case (state) 
                STATE_IDLE: begin 
                    if (tx_start) begin 
                        baud_counter <= '0;
                        bit_idx      <= '0;
                        data_reg     <= tx_data;
                        state        <= STATE_START;
                    end else begin
                        tx_pin       <= 1'b1;
                        baud_counter <= 1'b0;
                        bit_idx      <= 1'b0;
                    end
                end
                STATE_START: begin 
                    tx_pin <= 1'b0;
                    if (baud_counter < CLKS_PER_BIT - 1) begin 
                        baud_counter <= baud_counter + 1;
                    end else begin 
                        baud_counter <= '0;
                        bit_idx <= 3'b000;
                        state <= STATE_DATA;
                    end
                end
                STATE_DATA: begin 
                    tx_pin <= data_reg[bit_idx];
                    if (baud_counter < CLKS_PER_BIT - 1) begin 
                        baud_counter <= baud_counter + 1;
                    end else begin 
                        baud_counter <= '0;
                        if (bit_idx < 3'd7) begin 
                            bit_idx <= bit_idx + 1;
                        end else begin 
                            state <= STATE_STOP;
                        end
                    end
                end
                STATE_STOP: begin 
                    tx_pin <= 1'b1;
                    if (baud_counter < CLKS_PER_BIT - 1) begin 
                        baud_counter <= baud_counter + 1;
                    end else begin 
                        baud_counter <= '0;
                        state <= STATE_IDLE;
                    end
                end
            endcase
        end
    end

endmodule