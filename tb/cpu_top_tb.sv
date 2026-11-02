`timescale 1ns / 1ps

module cpu_top_tb;
    logic clk, reset;
    cpu_top cpu_top_dut (
        .clk(clk),
        .reset(reset)
    );
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;

        // load the hand-assembled program into instruction memory
        // (hierarchical path into cpu_top -> instruction_memory's array)
        $readmemh("rtl/hex files/test_program4.hex", cpu_top_dut.imem_inst.mem);

        #12 reset = 0;   // release reset after a couple clock edges
        #500;          // let ~8 instructions execute (plenty of margin)

        // check final register values (hierarchical path into register_file)
        $display("x2  = %0d (expect 4096)", cpu_top_dut.rf_inst.registers[2]);
        $display("x4  = %0d (expect -5)", $signed(cpu_top_dut.rf_inst.registers[4]));
        $display("x5  = %0d (expect 251)", cpu_top_dut.rf_inst.registers[5]);
        $display("x7  = %0d (expect -300)", $signed(cpu_top_dut.rf_inst.registers[7]));
        $display("x8  = %0d (expect 65236)", cpu_top_dut.rf_inst.registers[8]);
        $display("x9  = %0d (expect 1)", cpu_top_dut.rf_inst.registers[9]);
        $display("x13 = %h (note only)", cpu_top_dut.rf_inst.registers[13]);
        $display("x14 = %h (note only)", cpu_top_dut.rf_inst.registers[14]);
        $display("x15 = %0d (expect 55)", cpu_top_dut.rf_inst.registers[15]);

        $finish;
    end

    initial begin
        $dumpfile("sim/cpu_top/cpu_top_waves.vcd");
        $dumpvars(0, cpu_top_tb);
    end
endmodule