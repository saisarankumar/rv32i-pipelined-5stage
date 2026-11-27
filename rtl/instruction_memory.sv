module instruction_memory (
    input logic [31:0] address,
    output logic [31:0] instruction
);

    logic [31:0] mem [0:4095]; // 4096 x 32 bits = 131072 bits = 16384 bytes = (16384 / 4) instructions = 4096

    initial begin 
        $readmemh("program.hex", mem);
    end

    always_comb begin
        instruction = mem[address[13:2]];
    end

endmodule