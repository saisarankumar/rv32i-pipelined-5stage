module cpu_top (
    input logic clk,
    input logic reset,

    input logic [4:0] gpio_in,
    // External hardware board pins
    output logic [15:0] led,
    output logic [31:0] seg7_digits,
    output logic uart_tx_pin
); 
    // ===============================================================================
    // STAGE 1: INSTRUCTION FETCH (IF)
    // ===============================================================================
    logic stall_pc;
    logic stall_if_id;
    logic flush_if_id;
    logic flush_id_ex;

    logic [31:0] instr_if, pc_if, pc_plus4_if, next_pc_if;

    assign pc_plus4_if = pc_if + 32'd4;

    pc pc_inst (
        .clk(clk),
        .reset(reset),
        .stall(stall_pc),                       // Will connect to Hazard Unit later
        .next_pc(next_pc_if),
        .current_pc(pc_if)
    );

    instruction_memory imem_inst (
        .address(pc_if),
        .instruction(instr_if)
    );

    // ===============================================================================
    // PIPELINE REGISTER 1: IF -> ID
    // ===============================================================================
    logic [31:0] instr_id, pc_id, pc_plus4_id;

    pipe_if_id if_id_reg (
        .clk(clk),
        .reset(reset),
        .flush(flush_if_id),                       // Will connect to Branch Unit later
        .stall(stall_if_id),                       // Will connect to Hazard Unit later
        .instr_if(instr_if),
        .pc_if(pc_if),
        .pc_plus4_if(pc_plus4_if),
        .instr_id(instr_id),
        .pc_id(pc_id),
        .pc_plus4_id(pc_plus4_id)
    );

    // ===============================================================================
    // STAGE 2: INSTRUCTION DECODE (ID)
    // ===============================================================================
    logic [6:0] opcode_id;
    logic [4:0] rd_id;
    logic [2:0] funct3_id;
    logic [4:0] rs1_id;
    logic [4:0] rs2_id;
    logic [6:0] funct7_id;

    assign opcode_id = instr_id[6:0];
    assign rd_id     = instr_id[11:7];
    assign funct3_id = instr_id[14:12];
    assign rs1_id    = instr_id[19:15];
    assign rs2_id    = instr_id[24:20];
    assign funct7_id = instr_id[31:25];

    logic reg_write_id, alu_src_a_id, alu_src_b_id, mem_read_id, mem_write_id, branch_id, jump_id, is_jalr_id;
    logic [1:0] result_src_id;
    logic [2:0] imm_sel_id;

    instruction_decoder id_inst (
        .opcode(opcode_id),
        .Regwrite(reg_write_id),
        .ALUSrcA(alu_src_a_id),
        .ALUSrcB(alu_src_b_id),
        .MemRead(mem_read_id),
        .MemWrite(mem_write_id),
        .ResultSrc(result_src_id),
        .Branch(branch_id),
        .Jump(jump_id),
        .ImmSel(imm_sel_id),
        .is_jalr(is_jalr_id)
    );

    logic [3:0] alu_ctrl_id;

    alu_decoder ad_inst (
        .opcode(opcode_id),
        .funct3(funct3_id),
        .funct7(funct7_id),
        .alu_ctrl(alu_ctrl_id)
    );

    logic [31:0] imm_id;

    imm_gen immg_inst (
        .instr(instr_id),
        .imm_sel(imm_sel_id),
        .imm(imm_id)
    );

    logic [31:0] read_data1_id, read_data2_id;

    logic reg_write_wb;
    logic [4:0] rd_wb;
    logic [31:0] write_data_wb;

    register_file rf_inst (
        .clk(clk),
        
        // Read ports (from ID stage)
        .rs1(rs1_id),
        .rs2(rs2_id),
        .read_data1(read_data1_id),
        .read_data2(read_data2_id),

        // Write Ports (from WB stage)
        .reg_write(reg_write_wb),
        .rd(rd_wb),
        .write_data(write_data_wb)
    );

    // ===============================================================================
    // PIPELINE REGISTER 2: ID -> EX
    // ===============================================================================
    logic [31:0] pc_ex, pc_plus4_ex, read_data1_ex, read_data2_ex, imm_ex;
    logic [4:0] rs1_ex, rs2_ex, rd_ex;
    logic [2:0] funct3_ex;
    logic reg_write_ex, alu_src_a_ex, alu_src_b_ex, mem_read_ex, mem_write_ex;
    logic [1:0] result_src_ex;
    logic branch_ex, jump_ex, is_jalr_ex;
    logic [3:0] alu_ctrl_ex;

    pipe_id_ex id_ex_reg (
        .clk(clk),
        .reset(reset),
        .flush(flush_id_ex),                       // Will connect to Branch Unit later

        // Data signals
        .pc_id(pc_id),
        .pc_plus4_id(pc_plus4_id),
        .read_data1_id(read_data1_id),
        .read_data2_id(read_data2_id),
        .imm_id(imm_id),

        .rs1_id(rs1_id),
        .rs2_id(rs2_id),
        .rd_id(rd_id),

        .funct3_id(funct3_id),

        // Control signals
        .reg_write_id(reg_write_id),
        .alu_src_a_id(alu_src_a_id),
        .alu_src_b_id(alu_src_b_id),
        .mem_read_id(mem_read_id),
        .mem_write_id(mem_write_id),
        .result_src_id(result_src_id),
        .branch_id(branch_id),
        .jump_id(jump_id),
        .is_jalr_id(is_jalr_id),
        .alu_ctrl_id(alu_ctrl_id),

        // Output signals
        .pc_ex(pc_ex),
        .pc_plus4_ex(pc_plus4_ex),
        .read_data1_ex(read_data1_ex),
        .read_data2_ex(read_data2_ex),
        .imm_ex(imm_ex),

        .rs1_ex(rs1_ex),
        .rs2_ex(rs2_ex),
        .rd_ex(rd_ex),

        .funct3_ex(funct3_ex),

        .reg_write_ex(reg_write_ex),
        .alu_src_a_ex(alu_src_a_ex),
        .alu_src_b_ex(alu_src_b_ex),
        .mem_read_ex(mem_read_ex),
        .mem_write_ex(mem_write_ex),
        .result_src_ex(result_src_ex),
        .branch_ex(branch_ex),
        .jump_ex(jump_ex),
        .is_jalr_ex(is_jalr_ex),
        .alu_ctrl_ex(alu_ctrl_ex)
    );

    // ===============================================================================
    // STAGE 3: EXECUTE (EX)
    // ===============================================================================
    logic [1:0] forward_a, forward_b;
    logic [31:0] forward_a_data, forward_b_data;

    logic [31:0] alu_result_mem;
    logic [4:0] rd_mem;
    logic reg_write_mem;

    forwarding_unit forwarding_unit_inst (
        .rs1_ex(rs1_ex), 
        .rs2_ex(rs2_ex),
        .rd_mem(rd_mem), 
        .reg_write_mem(reg_write_mem),
        .rd_wb(rd_wb), 
        .reg_write_wb(reg_write_wb),
        .forward_a(forward_a), 
        .forward_b(forward_b)
    );

    always_comb begin
        case (forward_a) 
            2'b01: forward_a_data = alu_result_mem;
            2'b10: forward_a_data = write_data_wb;
            default: forward_a_data = read_data1_ex;
        endcase

        case (forward_b) 
            2'b01: forward_b_data = alu_result_mem;
            2'b10: forward_b_data = write_data_wb;
            default: forward_b_data = read_data2_ex;
        endcase
    end

    logic [31:0] alu_a_ex, alu_b_ex;

    assign alu_a_ex = alu_src_a_ex ? pc_ex   : forward_a_data;
    assign alu_b_ex = alu_src_b_ex ? imm_ex  : forward_b_data;

    logic [31:0] alu_result_ex;
    logic zero_ex;

    alu alu_inst (
        .A(alu_a_ex),
        .B(alu_b_ex),
        .alu_ctrl(alu_ctrl_ex),
        .result(alu_result_ex),
        .zero(zero_ex)
    );

    logic branch_taken_ex;

    branch_cond bc_inst (
        .funct3(funct3_ex),
        .zero(zero_ex),
        .alu_lsb(alu_result_ex[0]),
        .branch_taken(branch_taken_ex)
    );

    logic [31:0] pc_imm_sum_ex;
    assign pc_imm_sum_ex = pc_ex + imm_ex;          // For branches and JAL

    logic [31:0] jalr_target_ex;
    assign jalr_target_ex = {alu_result_ex[31:1], 1'b0};

    logic pc_src_ex;

    pc_mux pc_mux_inst (
        .pc_plus4(pc_plus4_if),             // *** The CPU should fetch the next instruction in sequence ***
        .pc_imm_sum(pc_imm_sum_ex),
        .jalr_target(jalr_target_ex),
        .Branch(branch_ex),
        .Jump(jump_ex),
        .is_jalr(is_jalr_ex),
        .branch_taken(branch_taken_ex),
        .next_pc(next_pc_if),
        .pc_src(pc_src_ex)
    );

    hazard_unit hazard_unit_inst (
        .rs1_id(rs1_id),
        .rs2_id(rs2_id),
        .rd_ex(rd_ex),
        .mem_read_ex(mem_read_ex),
        .pc_src_ex(pc_src_ex),

        .stall_pc(stall_pc),
        .stall_if_id(stall_if_id),
        .flush_if_id(flush_if_id),
        .flush_id_ex(flush_id_ex)
    );

    logic [31:0] ex_result;

    always_comb begin 
        case (result_src_ex) 
            2'b10: ex_result = imm_ex;
            2'b11: ex_result = pc_plus4_ex;
            default: ex_result = alu_result_ex;
        endcase
    end
    
    // ===============================================================================
    // PIPELINE REGISTER 3: EX -> MEM
    // ===============================================================================
    logic [31:0] read_data2_mem, pc_plus4_mem;
    logic [2:0] funct3_mem;
    logic [1:0] result_src_mem;
    logic mem_read_mem, mem_write_mem;

    pipe_ex_mem ex_mem_reg (
        .clk(clk),
        .reset(reset),

        // Data signals
        .alu_result_ex(ex_result),
        .read_data2_ex(forward_b_data),
        .rd_ex(rd_ex),
        .pc_plus4_ex(pc_plus4_ex),
        .funct3_ex(funct3_ex),

        // Control signals
        .mem_read_ex(mem_read_ex),
        .mem_write_ex(mem_write_ex),
        .reg_write_ex(reg_write_ex),
        .result_src_ex(result_src_ex),

        // Output signals
        .alu_result_mem(alu_result_mem),
        .read_data2_mem(read_data2_mem),
        .rd_mem(rd_mem),
        .pc_plus4_mem(pc_plus4_mem),
        .funct3_mem(funct3_mem),

        .mem_read_mem(mem_read_mem),
        .mem_write_mem(mem_write_mem),
        .reg_write_mem(reg_write_mem),
        .result_src_mem(result_src_mem)
    );

    // ===============================================================================
    // STAGE 4: MEMORY ACCESS (MEM)
    // ===============================================================================
    logic [31:0] bus_addr_mem;
    assign bus_addr_mem = alu_result_mem;

    logic [31:0] bus_wdata_mem;
    logic [3:0] be_mem;

    store_unit store_unit_inst (
        .rs2_data(read_data2_mem),
        .addr(bus_addr_mem),
        .funct3(funct3_mem),
        .bus_wdata(bus_wdata_mem),
        .be(be_mem)
    );

    logic [31:0] ram_rdata_mem, mmio_rdata_mem;
    logic        ram_we_mem, mmio_we_mem;
    logic [31:0] bus_rdata_mem;

    address_decoder addr_decoder_inst (
        .addr(bus_addr_mem),
        .mem_write(mem_write_mem),
        .mem_read(mem_read_mem),
        .ram_rdata(ram_rdata_mem),
        .mmio_rdata(mmio_rdata_mem),
        .ram_we(ram_we_mem),
        .mmio_we(mmio_we_mem),
        .bus_rdata(bus_rdata_mem)
    );

    data_memory dmem_inst (
        .clk(clk),
        .addr(bus_addr_mem),
        .wdata(bus_wdata_mem),
        .be(be_mem),
        .we(ram_we_mem),
        .rdata(ram_rdata_mem)
    );

    // MMIO Controller & UART
    logic       uart_tx_busy;
    logic [7:0] uart_tx_data;
    logic       uart_tx_start;

    uart_tx #(
        .CLK_FREQ(12_500_000),
        .BAUD_RATE(115_200)
    ) uart_inst (
        .clk(clk),
        .reset(reset),
        .tx_start(uart_tx_start),
        .tx_data(uart_tx_data),
        .tx_busy(uart_tx_busy),
        .tx_pin(uart_tx_pin)
    );

    mmio_controller mmio_inst (
        .clk(clk),
        .reset(reset),
        .addr(bus_addr_mem),
        .wdata(bus_wdata_mem),
        .we(mmio_we_mem),
        .be(be_mem),
        .rdata(mmio_rdata_mem),
        .gpio_in(gpio_in),
        .led(led),
        .seg7_digits(seg7_digits),
        .uart_tx_busy(uart_tx_busy),
        .uart_tx_data(uart_tx_data),
        .uart_tx_start(uart_tx_start)
    );

    // Load path: size/sign extension
    logic [31:0] load_data_mem;

    load_align_unit lalign_inst (
        .bus_rdata(bus_rdata_mem),
        .addr_lsb(bus_addr_mem[1:0]),
        .funct3(funct3_mem),
        .load_data(load_data_mem)
    );

    // ===============================================================================
    // PIPELINE REGISTER 4: MEM -> WB
    // ===============================================================================
    logic [31:0] alu_result_wb, load_data_wb, pc_plus4_wb;
    logic [1:0]  result_src_wb;

    pipe_mem_wb mem_wb_reg (
        .clk(clk),
        .reset(reset),

        // Data signals
        .alu_result_mem(alu_result_mem),
        .load_data_mem(load_data_mem),
        .pc_plus4_mem(pc_plus4_mem),
        .rd_mem(rd_mem),

        // Control signals
        .reg_write_mem(reg_write_mem),
        .result_src_mem(result_src_mem),

        // Output signals
        .alu_result_wb(alu_result_wb),
        .load_data_wb(load_data_wb),
        .pc_plus4_wb(pc_plus4_wb),
        .rd_wb(rd_wb),
        .reg_write_wb(reg_write_wb),
        .result_src_wb(result_src_wb)
    );

    // ===============================================================================
    // STAGE 5: WRITE-BACK (WB)
    // ===============================================================================
    always_comb begin
        case (result_src_wb)
            2'b00:   write_data_wb = alu_result_wb;
            2'b01:   write_data_wb = load_data_wb;
            2'b10:   write_data_wb = alu_result_wb; // LUI computed through ALU
            2'b11:   write_data_wb = pc_plus4_wb;
            default: write_data_wb = alu_result_wb;
        endcase
    end

endmodule