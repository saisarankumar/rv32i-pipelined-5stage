module cpu_top (
    input  logic        clk,
    input  logic        reset,

    // External hardware board pins
    output logic [15:0] led,
    output logic [31:0] seg7_digits,
    output logic uart_tx_pin
);

    // ---------------- Instruction fetch ----------------
    logic [31:0] current_pc, next_pc, pc_plus4;
    logic [31:0] instruction;

    pc pc_inst (
        .clk(clk), .reset(reset),
        .next_pc(next_pc),
        .current_pc(current_pc)
    );

    assign pc_plus4 = current_pc + 32'd4;

    instruction_memory imem_inst (
        .address(current_pc),
        .instruction(instruction)
    );

    // ---------------- Instruction field extraction ----------------
    logic [6:0] opcode;
    logic [4:0] rs1, rs2, rd;
    logic [2:0] funct3;
    logic [6:0] funct7;

    assign opcode = instruction[6:0];
    assign rd     = instruction[11:7];
    assign funct3 = instruction[14:12];
    assign rs1    = instruction[19:15];
    assign rs2    = instruction[24:20];
    assign funct7 = instruction[31:25];

    logic is_jalr;
    assign is_jalr = (opcode == 7'b1100111);

    // ---------------- Main decoder ----------------
    logic Regwrite, ALUSrc, ALUSrcA, MemRead, MemWrite, Branch, Jump;
    logic [1:0] ResultSrc;
    logic [2:0] ImmSel;

    instruction_decoder idec_inst (
        .opcode(opcode),
        .Regwrite(Regwrite), .ALUSrc(ALUSrc), .ALUSrcA(ALUSrcA),
        .MemRead(MemRead), .MemWrite(MemWrite), .ResultSrc(ResultSrc),
        .Branch(Branch), .Jump(Jump), .ImmSel(ImmSel)
    );

    // ---------------- Immediate generator ----------------
    logic [31:0] imm;
    imm_gen immgen_inst (
        .instr(instruction), .imm_sel(ImmSel), .imm(imm)
    );

    // ---------------- Register file ----------------
    logic [31:0] read_data1, read_data2, write_data;
    register_file rf_inst (
        .clk(clk), .reg_write(Regwrite),
        .rs1(rs1), .rs2(rs2), .rd(rd),
        .write_data(write_data),
        .read_data1(read_data1), .read_data2(read_data2)
    );

    // ---------------- ALU operands: A select (rs1 vs PC) + B select (rs2 vs imm) ----
    // Both operand muxes live here as plain datapath wiring, not inside a module:
    // `alu` stays a pure arithmetic unit (so alu_tb can drive it with plain A/B),
    // and the Stage-5 forwarding muxes will sit on exactly these two signals.
    logic [31:0] alu_a, alu_b;
    assign alu_a = ALUSrcA ? current_pc : read_data1;   // ALUSrcA=1 only for AUIPC (Does the ALU need to do math starting from a register or from the current PC?)
    assign alu_b = ALUSrc  ? imm       : read_data2;    // ALUSrc=1 for I-type/load/store/branch/LUI/AUIPC (Does the ALU need to do math with a second register or a constant immediate?)

    // ---------------- ALU control + ALU ----------------
    logic [3:0] alu_ctrl;
    alu_decoder adec_inst (
        .opcode(opcode), .funct3(funct3), .funct7(funct7),
        .alu_ctrl(alu_ctrl)
    );

    logic [31:0] alu_result;
    logic zero;
    alu alu_inst (
        .A(alu_a), .B(alu_b), .alu_ctrl(alu_ctrl),
        .result(alu_result), .zero(zero)
    );

    // ---------------- Branch condition ----------------
    logic branch_taken;
    branch_cond bcond_inst (
        .funct3(funct3), .zero(zero), .alu_lsb(alu_result[0]),
        .branch_taken(branch_taken)
    );

    // ---------------- PC-relative target + JALR target ----------------
    logic [31:0] pc_imm_sum, jalr_target;
    pc_target_adder pcadd_inst (
        .pc(current_pc), .imm(imm), .pc_imm_sum(pc_imm_sum)
    );

    assign jalr_target = {alu_result[31:1], 1'b0};   // clear LSB per spec

    pc_mux pcmux_inst (
        .pc_plus4(pc_plus4), .pc_imm_sum(pc_imm_sum), .jalr_target(jalr_target),
        .Branch(Branch), .Jump(Jump), .is_jalr(is_jalr),
        .branch_taken(branch_taken),
        .next_pc(next_pc)
    );

    // ---------------- System Bus: Address and Write Data ----------------
    logic [31:0] bus_addr;
    logic [31:0] bus_wdata;
    logic [3:0]  be;

    assign bus_addr = alu_result;

    // ---------------- Store path: byte enables + data lane alignment ----------------
    store_unit store_inst (
        .rs2_data(read_data2), .addr(bus_addr), .funct3(funct3),
        .bus_wdata(bus_wdata), .be(be)
    );

    // ---------------- Address decoder & Interconnect ----------------
    logic        ram_we;
    logic        mmio_we;
    logic [31:0] ram_rdata;
    logic [31:0] mmio_rdata;
    logic [31:0] bus_rdata;

    address_decoder dec_inst (
        .addr(bus_addr),
        .mem_write(MemWrite),
        .mem_read(MemRead),
        .ram_rdata(ram_rdata),
        .mmio_rdata(mmio_rdata),
        .ram_we(ram_we),
        .mmio_we(mmio_we),
        .bus_rdata(bus_rdata)
    );

    // ---------------- Data memory (RAM) ----------------
    data_memory dmem_inst (
        .clk(clk), .addr(bus_addr), .wdata(bus_wdata),
        .be(be), .we(ram_we), .rdata(ram_rdata)
    );

    // ---------------- MMIO Controller (Peripherals) ----------------
    // UART signals along with its module
    logic       uart_tx_busy;
    logic [7:0] uart_tx_data;
    logic       uart_tx_start;

    uart_tx #(
        .CLK_FREQ(100_000_000),
        .BAUD_RATE(115_200)
    ) uart_inst (
        .clk(clk),
        .reset(reset),
        .tx_busy(uart_tx_busy),
        .tx_data(uart_tx_data),
        .tx_start(uart_tx_start),
        .tx_pin(uart_tx_pin)
    );

    mmio_controller mmio_inst (
        .clk(clk),
        .reset(reset),
        .addr(bus_addr),
        .wdata(bus_wdata),
        .we(mmio_we),
        .be(be),
        .rdata(mmio_rdata),
        .led(led),
        .seg7_digits(seg7_digits),
        .uart_tx_busy(uart_tx_busy),
        .uart_tx_data(uart_tx_data),
        .uart_tx_start(uart_tx_start)
    );

    // ---------------- Load path: size/sign handling ----------------
    logic [31:0] load_data;
    load_align_unit lalign_inst (
        .bus_rdata(bus_rdata), .addr_lsb(bus_addr[1:0]), .funct3(funct3),
        .load_data(load_data)
    );

    // ---------------- Writeback mux ----------------
    result_mux rmux_inst (
        .alu_result(alu_result), .load_data(load_data),
        .imm(imm), .pc_plus_4(pc_plus4),
        .ResultSrc(ResultSrc), .write_data(write_data)
    );

endmodule