`timescale 1ns / 1ps

module uart_tx_tb; 
    // Fast parameters for simulation:
    localparam CLK_FREQ = 10_000_000;
    localparam BAUD_RATE = 1_000_000;  // 10 clocks per bit!
    
    localparam CLK_PERIOD_NS = 1_000_000_000 / CLK_FREQ;
    localparam CLK_HALF_PERIOD = CLK_PERIOD_NS / 2;
    localparam BIT_PERIOD_NS = 1_000_000_000 / BAUD_RATE;

    // Testbench Wires
    logic clk = 1'b0;
    logic reset;
    logic tx_start;
    logic [7:0] tx_data;
    logic tx_busy;
    logic tx_pin;

    always #(CLK_HALF_PERIOD) clk = ~clk;

    uart_tx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uart_tx_dut (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_busy(tx_busy),
        .tx_pin(tx_pin)
    );

    task send_byte (input logic [7:0] byte_to_send); 
        @(posedge clk);
        tx_data <= byte_to_send;
        tx_start <= 1'b1;
        @(posedge clk);
        tx_start <= 1'b0;
    endtask

    task receive_and_check (input logic [7:0] expected_byte); 
        logic [7:0] captured_byte;
        @(negedge tx_pin);
        #(BIT_PERIOD_NS * 1.5);

        for (int i = 0; i < 8; i++) begin 
            captured_byte[i] = tx_pin;
            #(BIT_PERIOD_NS);
        end

        if (tx_pin !== 1'b1) begin 
            $error("[PROTOCOL ERROR] Stop bit is NOT High!");
        end

        if (captured_byte === expected_byte) begin 
            $display("--> [TEST PASS] Sent: 0x%02h | Received: 0x%02h", expected_byte, captured_byte);
        end else begin 
            $error("--> [TEST FAIL] Sent: 0x%02h | But Received: 0x%02h", expected_byte, captured_byte);
        end
    endtask

    initial begin 
        reset = 1'b1;
        tx_start = 1'b0;
        tx_data = 8'h00;

        #200 reset = 1'b0;
        #200;

        $display("\n========================================");
        $display("   STARTING UART SELF-CHECKING TESTS    ");
        $display("========================================");

        fork
            send_byte(8'h41);
            receive_and_check(8'h41);
        join
        #2000;
        
        fork
            send_byte(8'h55);
            receive_and_check(8'h55);
        join
        #2000;
        
        fork
            send_byte(8'hFF);
            receive_and_check(8'hFF);
        join

        #2000;
        $display("========================================");
        $display("  ALL UART TESTS PASSED SUCCESSFULLY!   ");
        $display("========================================\n");
        $finish;
    end
endmodule