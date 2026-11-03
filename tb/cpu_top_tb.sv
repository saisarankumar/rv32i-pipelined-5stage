`timescale 1ns / 1ps

module cpu_top_tb;
    logic clk, reset;
    string hex_file;

    cpu_top cpu_top_dut (
        .clk(clk),
        .reset(reset)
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
        #3000;           // let instructions execute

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
        $display("=========================================================\n");

        $finish;
    end

    initial begin
        $dumpfile("sim/cpu_top/cpu_top_waves.vcd");
        $dumpvars(0, cpu_top_tb);
    end
endmodule