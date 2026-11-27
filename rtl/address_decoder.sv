module address_decoder (
    // Control Signals from CPU
    input logic [31:0] addr,        // Address from alu_result
    input logic mem_write,          // CPU MemWrite Signal
    input logic mem_read,           // CPU MemRead Signal

    // Target Data
    input logic [31:0] ram_rdata,   // From data_memory.sv
    input logic [31:0] mmio_rdata,  // From mmio_controller.sv (peripherals)

    // Gated write enables
    output logic ram_we,            // Write enable for RAM
    output logic mmio_we,           // Write enable for MMIO peripherals

    // Selected read data back into CPU (to load_align_unit)
    output logic [31:0] bus_rdata
);

    logic is_ram;
    logic is_mmio;

    assign is_ram  = (addr >= 32'h0000_0000) && (addr <= 32'h0000_3FFF);
    assign is_mmio = (addr >= 32'h8000_0000) && (addr <= 32'h8000_00FF);

    assign ram_we  = mem_write & is_ram;
    assign mmio_we = mem_write & is_mmio;

    assign bus_rdata = mem_read ? (is_ram ? ram_rdata : (is_mmio ? mmio_rdata : 32'h0)) : 32'h0;

endmodule