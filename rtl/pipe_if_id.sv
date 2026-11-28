module pipe_if_id (
    input logic clk,
    input logic reset,
    input logic stall,
    input logic flush,

    // Inputs from IF stage
    input logic [31:0] instr_if,
    input logic [31:0] pc_if,
    input logic [31:0] pc_plus4_if,

    // Outputs to ID stage
    output logic [31:0] instr_id,
    output logic [31:0] pc_id,
    output logic [31:0] pc_plus4_id
); 
    always_ff @(posedge clk) begin 
        if (reset) begin 
            // On hardware reset, clear everything and insert a safe NOP
            pc_id <= 32'h0;
            pc_plus4_id <= 32'h0;
            instr_id <= 32'h0000_0013; 
        end else if (flush) begin 
            // On branch flush, wipe the mispredicted instruction and insert NOP
            pc_id <= 32'h0;
            pc_plus4_id <= 32'h0;
            instr_id <= 32'h0000_0013; // NOP
        end else if (stall) begin 
            // On stall (e.g. Load-Use hazard): freeze current values!
            // (Doing nothing keeps the current Q value of the flip-flops)            
        end else begin 
            // Normal operation: latch the fetched instruction and advance!
            pc_id       <= pc_if;
            pc_plus4_id <= pc_plus4_if;
            instr_id    <= instr_if;
        end
    end
endmodule