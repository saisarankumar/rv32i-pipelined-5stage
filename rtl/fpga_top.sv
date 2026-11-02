module fpga_top (
    input  logic        clk,
    input  logic        reset,
    output logic [15:0] led
);
    cpu_top cpu_inst (
        .clk(clk),
        .reset(reset)
    );

    assign led = cpu_inst.rf_inst.registers[10][15:0];
endmodule