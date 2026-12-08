module mmio_controller (
    input  logic        clk,
    input  logic        reset,

    // Bus interface from CPU / address_decoder
    input  logic [31:0] addr,           // Address from alu_result
    input  logic [31:0] wdata,          // bus_wdata from store_unit
    input  logic        we,             // from address_decoder.mmio_we
    input  logic [3:0]  be,             // byte enables from store_unit
    output logic [31:0] rdata,          // read data back into address_decoder.mmio_rdata

    input  logic [4:0] gpio_in,

    // External outputs
    output logic [15:0] led,
    output logic [31:0] seg7_digits,

    // Interface to UART TX module
    input  logic        uart_tx_busy,   // 1 if UART is currently transmitting
    output logic [7:0]  uart_tx_data,   // Byte character to transmit
    output logic        uart_tx_start   // 1-cycle trigger pulse
);

    logic [4:0] gpio_sync_0;
    logic [4:0] gpio_sync_1;

    always_ff @(posedge clk) begin // Even though we had debouncers in the fpga_top, it does work on different (high) frequency.
        if (reset) begin           // So, to pass it clean, we need a synchroniser here too.
            gpio_sync_0 <= 5'b0;
            gpio_sync_1 <= 5'b0;
        end else begin 
            gpio_sync_0 <= gpio_in;
            gpio_sync_1 <= gpio_sync_0;
        end
    end

    // WRITE PATH
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            led <= 16'h0000;
            seg7_digits <= 32'h0000_0000;
            uart_tx_data <= 8'h00;
            uart_tx_start <= 1'b0;
        end else begin 
            uart_tx_start <= 1'b0;

            if (we) begin 
                case (addr) 
                    32'h8000_0000: led <= wdata[15:0];
                    32'h8000_0010: seg7_digits <= wdata;
                    32'h8000_0020: begin 
                        uart_tx_data <= wdata[7:0];
                        uart_tx_start <= 1'b1;
                    end
                    default: ;
                endcase
            end
        end
    end

    // READ PATH
    always_comb begin
        case (addr) 
            32'h8000_0000: rdata = {16'h0000, led};
            32'h8000_0010: rdata = seg7_digits;
            32'h8000_0020: rdata = {31'h0, uart_tx_busy};
            32'h8000_0030: rdata = {27'h0, gpio_sync_1};
            default:       rdata = 32'h0000_0000;
        endcase
    end

endmodule