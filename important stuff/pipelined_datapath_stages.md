# Complete 5-Stage Pipelined RV32I Datapath & Control Architecture

> **Reference:** *Computer Organization and Design: RISC-V Edition* by Patterson & Hennessy (Chapter 4, Section 4.5 "Pipelined Datapath and Control", Figures 4.41–4.51); *Static Timing Analysis for Nanometer Designs* by J. Bhasker & R. Chadha (Chapter 1, Section 1.2).

---

## 1. High-Level Pipeline Stage Flowchart

The diagram below shows the 5 physical execution stages, the 4 synchronous register boundaries that isolate them, and the two major feedback loops (**Branch Redirection** and **Write-Back**).

```mermaid
flowchart TD
    subgraph S1 ["STAGE 1: INSTRUCTION FETCH (IF)"]
        PC["Program Counter (pc)"]
        ADD4["Sequential Adder (PC + 4)"]
        IMEM["Instruction Memory (BRAM)"]
    end

    REG1["== PIPELINE REGISTER 1: IF / ID (pipe_if_id) =="]

    subgraph S2 ["STAGE 2: INSTRUCTION DECODE (ID)"]
        UNPACK["Field Unpacker (opcode, rd, funct3, rs1, rs2, funct7)"]
        IDEC["Instruction Decoder (instruction_decoder)"]
        ADEC["ALU Decoder (alu_decoder)"]
        IMM["Immediate Generator (imm_gen)"]
        RF["Register File (register_file - Read Ports)"]
    end

    REG2["== PIPELINE REGISTER 2: ID / EX (pipe_id_ex) =="]

    subgraph S3 ["STAGE 3: EXECUTE (EX)"]
        MUXA["ALU Operand A MUX (pc vs rs1)"]
        MUXB["ALU Operand B MUX (imm vs rs2)"]
        ALU["Arithmetic Logic Unit (alu)"]
        BCOND["Branch Condition Unit (branch_cond)"]
        BTGT["PC Target Adder (PC + imm)"]
        JALRTGT["JALR Target Unit (ALU result with LSB=0)"]
        PCMUX["PC Next/Redirect MUX (pc_mux)"]
    end

    REG3["== PIPELINE REGISTER 3: EX / MEM (pipe_ex_mem) =="]

    subgraph S4 ["STAGE 4: MEMORY ACCESS (MEM)"]
        STORE["Store Alignment Unit (store_unit)"]
        ADDRDEC["Address Decoder (address_decoder)"]
        DMEM["Data Memory RAM (data_memory)"]
        MMIO["MMIO Controller (mmio_controller)"]
        UART["UART Transmitter (uart_tx: 115,200 baud)"]
        LOAD["Load Alignment Unit (load_align_unit)"]
    end

    REG4["== PIPELINE REGISTER 4: MEM / WB (pipe_mem_wb) =="]

    subgraph S5 ["STAGE 5: WRITE-BACK (WB)"]
        RESMUX["Write-Back Result MUX (ALU vs Mem vs PC+4)"]
    end

    %% Sequential Flow
    PC --> ADD4
    PC --> IMEM
    IMEM --> REG1
    ADD4 --> REG1

    REG1 --> UNPACK
    UNPACK --> IDEC
    UNPACK --> ADEC
    UNPACK --> IMM
    UNPACK --> RF

    IDEC --> REG2
    ADEC --> REG2
    IMM --> REG2
    RF --> REG2

    REG2 --> MUXA
    REG2 --> MUXB
    MUXA --> ALU
    MUXB --> ALU
    ALU --> BCOND
    REG2 --> BTGT
    ALU --> JALRTGT
    BCOND --> PCMUX
    BTGT --> PCMUX
    JALRTGT --> PCMUX

    ALU --> REG3
    REG2 --> REG3

    REG3 --> STORE
    REG3 --> ADDRDEC
    ADDRDEC --> DMEM
    ADDRDEC --> MMIO
    MMIO --> UART
    ADDRDEC --> LOAD

    REG3 --> REG4
    LOAD --> REG4

    REG4 --> RESMUX

    %% Feedback Paths
    PCMUX -.->|"PC Redirection (Branch Taken / Jump)"| PC
    RESMUX -.->|"Write-Back Data & rd (Loopback to RF Write Port)"| RF

    classDef stage fill:#f8f9fa,stroke:#343a40,stroke-width:2px;
    classDef reg fill:#003366,stroke:#002244,stroke-width:2px,color:#ffffff;
    class S1,S2,S3,S4,S5 stage;
    class REG1,REG2,REG3,REG4 reg;
```

---

## 2. Detailed Breakdown by Stage

### Stage 1: Instruction Fetch (IF)
- **Role:** Retrieve the 32-bit instruction from memory and compute the default sequential address for the next cycle.
- **Hardware Units:**
  - `pc.sv`: Holds the 32-bit address `pc_if`. Supports synchronous active-high `reset` and hardware `stall`.
  - Sequential Adder: Computes `pc_plus4_if = pc_if + 32'd4`.
  - `instruction_memory.sv`: 16 KB single-cycle BRAM preloaded via `initial $readmemh("program.hex", mem)`.
- **Boundary Output:** Latched into `pipe_if_id` (`pc_if`, `pc_plus4_if`, `instr_if`).

---

### Stage 2: Instruction Decode & Register Fetch (ID)
- **Role:** Deconstruct instruction bit-slices, decode control lines, generate immediate operands, and read source registers.
- **Hardware Units:**
  - Bit-slice continuous assignments: `opcode_id`, `rd_id`, `funct3_id`, `rs1_id`, `rs2_id`, `funct7_id`.
  - `instruction_decoder.sv`: Determines `Regwrite`, `ALUSrcA`, `ALUSrcB`, `MemRead`, `MemWrite`, `ResultSrc`, `Branch`, `Jump`, `ImmSel`, and `is_jalr`.
  - `alu_decoder.sv`: Translates `opcode`, `funct3`, and `funct7` into a 4-bit `alu_ctrl` code.
  - `imm_gen.sv`: Sign-extends I, S, B, U, and J immediate variants.
  - `register_file.sv`:
    - **Read Ports (ID stage):** Combinational unclocked reads from `rs1_id` and `rs2_id`.
    - **Write Port (WB stage):** Synchronous write on `@(posedge clk)` using `rd_wb`, `write_data_wb`, and `reg_write_wb`.
- **Boundary Output:** Latched into `pipe_id_ex`.

---

### Stage 3: Execute & Address Calculation (EX)
- **Role:** Perform 32-bit integer arithmetic/logic, evaluate branch condition flags, and calculate branch/jump target addresses.
- **Hardware Units:**
  - `alu_a_ex` MUX: Selects between `read_data1_ex` and `pc_ex` (`ALUSrcA`).
  - `alu_b_ex` MUX: Selects between `read_data2_ex` and `imm_ex` (`ALUSrcB`).
  - `alu.sv`: 32-bit arithmetic unit producing `alu_result_ex` and `zero_ex`.
  - `branch_cond.sv`: Evaluates EQ, NE, LT, GE, LTU, GEU to output `branch_taken_ex`.
  - `pc_imm_sum_ex`: Dedicated adder computing `pc_ex + imm_ex` for branches and `jal`.
  - `jalr_target_ex`: Clears LSB of ALU result (`{alu_result_ex[31:1], 1'b0}`).
  - `pc_mux.sv`: Selects next PC redirect target and routes it back to Stage 1.
- **Boundary Output:** Latched into `pipe_ex_mem`.

---

### Stage 4: Memory Access (MEM)
- **Role:** Read from or write to Data RAM or Memory-Mapped I/O peripherals.
- **Hardware Units:**
  - `store_unit.sv`: Computes byte enable mask (`be_mem[3:0]`) and aligns `rs2_data` to target byte/halfword lanes.
  - `address_decoder.sv`: Decodes `bus_addr_mem` to separate RAM access (`ram_we_mem`) from peripheral access (`mmio_we_mem`).
  - `data_memory.sv`: 16 KB single-cycle BRAM.
  - `mmio_controller.sv`: Maps board peripherals (16 LEDs, 7-segment display, UART TX status/data registers).
  - `uart_tx.sv`: Hardware UART transmitter running at 115,200 baud on 100 MHz clock.
  - `load_align_unit.sv`: Selects target byte/halfword from bus data and performs sign or zero extension based on `funct3_mem`.
- **Boundary Output:** Latched into `pipe_mem_wb`.

---

### Stage 5: Write-Back (WB)
- **Role:** Select the final instruction result and commit it to the Register File.
- **Hardware Units:**
  - Result Multiplexer:
    - `2'b00` $\rightarrow$ `alu_result_wb` (arithmetic / logic / LUI)
    - `2'b01` $\rightarrow$ `load_data_wb` (memory loads: LB, LH, LW, LBU, LHU)
    - `2'b11` $\rightarrow$ `pc_plus4_wb` (link address for JAL / JALR)
  - Output `write_data_wb` loops all the way back across the chip to the `register_file` write data input in Stage 2.

---

## 3. Feedback Loop Timing Summary

| Feedback Loop | From Stage | To Stage | Signal(s) | Electrical Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **PC Redirection** | **EX (Stage 3)** | **IF (Stage 1)** | `next_pc_if` | Overrides sequential PC fetch when a branch is taken or jump executes. |
| **Architectural Write-Back** | **WB (Stage 5)** | **ID (Stage 2)** | `write_data_wb`, `rd_wb`, `reg_write_wb` | Writes instruction result into destination register `x0–x31` on rising clock edge. |
| **Forwarding (Upcoming Step 2.4)** | **MEM & WB** | **EX (Stage 3)** | `forward_a`, `forward_b` | Bypasses uncommitted results directly to ALU inputs to eliminate RAW data hazards! |
