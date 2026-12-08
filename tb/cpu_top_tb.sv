`timescale 1ns / 1ps

module cpu_top_tb;
    logic clk, reset;
    logic [15:0] led;
    logic [31:0] seg7_digits;
    logic        uart_tx_pin;
    string hex_file;

    cpu_top cpu_top_dut (
        .clk(clk),
        .reset(reset),
        .gpio_in(5'b0),
        .led(led),
        .seg7_digits(seg7_digits),
        .uart_tx_pin(uart_tx_pin)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;

        // 1. Dynamic HEX loading from command-line argument +HEX=...
        if ($value$plusargs("HEX=%s", hex_file)) begin
            $display("[TB] Loading program: %s", hex_file);
            $readmemh(hex_file, cpu_top_dut.imem_inst.mem);
        end else begin
            $display("[TB] No +HEX specified. Using default: rtl/hex files/test_program4.hex");
            $readmemh("rtl/hex files/test_program4.hex", cpu_top_dut.imem_inst.mem);
        end

        // 2. Reset sequence
        #12 reset = 0;   // release reset after a couple clock edges
        #1200000;        // let instructions and UART transmit execute (1.2 ms)

        // 3. Automated Register Dump: Displays all active registers!
        $display("\n================ Final Non-Zero Registers ================");
        for (int i = 1; i < 32; i++) begin
            if (cpu_top_dut.rf_inst.registers[i] !== 32'b0 && 
                cpu_top_dut.rf_inst.registers[i] !== 32'bx) begin
                $display("x%-2d = %0d (0x%08h)", 
                         i, 
                         $signed(cpu_top_dut.rf_inst.registers[i]), 
                         cpu_top_dut.rf_inst.registers[i]);
            end
        end
        $display("=========================================================");
        $display("LED Outputs: 0x%04h (%016b)", led, led);
        $display("7-Seg Data:  0x%08h\n", seg7_digits);

        $finish;
    end

    initial begin
        $dumpfile("sim/cpu_top/cpu_top_waves.vcd");
        $dumpvars(0, cpu_top_tb);
    end
endmodule