# RISC-V CPU Project — Chat Checkpoint

## 1. Project Goal

Build a small **RV32I RISC-V processor in SystemVerilog** from scratch.

Target workflow:

    ISA understanding
        ↓
    Microarchitecture
        ↓
    SystemVerilog RTL
        ↓
    Simulation
        ↓
    Synthesis
        ↓
    FPGA implementation
        ↓
    Run real RISC-V programs / compiled C

Target FPGA:

- EDGE Artix-7 board
- FPGA: `xc7a35tftg256-1`
- Vivado available in lab
- Home development using VS Code + Icarus Verilog/Verilator

Repository structure:

    chip-design/
    ├── rtl/
    ├── tb/
    ├── constraints/
    └── README.md

The `.sv` RTL is the source of truth. Vivado project files should not be treated as source code.

---

## 2. Learning Objective

The purpose is NOT simply to copy an existing RISC-V core.

For every RTL block, understand:

1. What the logic does.
2. What hardware the RTL synthesizes into.
3. How the block connects to the rest of the CPU.
4. How to simulate it.
5. Eventually how it behaves on the real FPGA.

Examples:

    always_ff
        → flip-flops / registers

    assign y = a & b
        → AND gates

    case(...)
        → combinational selection / mux-like logic

The project should gradually move toward professional RTL concepts:
- clean synchronous design
- synthesis
- timing
- verification
- assertions/coverage later
- pipelining later

Do not jump to ASIC physical-design tools yet.

---

## 3. Planned Project Roadmap

### Phase 1 — Combinational RTL

- MUX
- Decoder
- Encoder
- Comparator
- Adder/subtractor
- ALU

### Phase 2 — Sequential RTL

- DFF
- Registers
- Counters
- Shift registers
- Register file
- Synchronous RAM
- FIFO

### Phase 3 — FPGA deployment

First small hardware experiment:

    switches → ALU → LEDs / 7-segment

Learn:
- synthesis
- implementation
- bitstream
- FPGA programming
- XDC constraints
- clock
- reset
- I/O standards
- timing
- resource utilization
- warnings

### Phase 4 — UART

Eventually:

    FPGA → "Hello from FPGA!"

Then:

    Laptop → "add 10 20"
    FPGA → "30"

This teaches:
- baud-rate generation
- clock division
- FSMs
- serialization
- deserialization
- synchronization

### Phase 5 — RV32I CPU

Build a single-cycle processor first.

Ultimately support the **full RV32I base integer ISA**, not merely a toy subset.

### Phase 6 — Run compiled C

Eventually:

    C
     ↓
    RISC-V compiler
     ↓
    machine code
     ↓
    instruction memory
     ↓
    CPU
     ↓
    peripherals

### Phase 7 — Stretch goal

5-stage pipeline:

    IF → ID → EX → MEM → WB

Then learn:
- data hazards
- forwarding
- stalls
- control hazards

---

# 4. Current CPU Architecture

Current conceptual datapath:

                    ┌──────────────┐
    PC ────────────→│ Instruction  │
                    │    Memory    │
                    └──────┬───────┘
                           │ instruction
                           ↓
                    ┌──────────────┐
                    │   Control    │
                    │    Unit      │
                    └──────────────┘

    instruction
         │
         ├────────→ Register File
         │             │
         │             ├── rs1
         │             └── rs2
         │
         ├────────→ Immediate Generator
         │
         └────────→ ALU Decoder

    Register File + Immediate
             ↓
            ALU
             ↓
       Data Memory
             ↓
        Write-back
             ↓
        Register File

Main blocks:

- PC
- Instruction memory
- Register file
- Immediate generator
- Main control unit
- ALU decoder
- ALU
- Data memory
- Write-back mux
- Branch/jump logic

---

# 5. Completed Blocks

## ALU

Module interface:

    module alu (
        input  logic [31:0] A,
        input  logic [31:0] B,
        input  logic [3:0]  alu_ctrl,
        output logic [31:0] result,
        output logic        zero
    );

Control codes:

    0000 ADD
    0001 SUB
    0010 AND
    0011 OR
    0100 XOR
    0101 SLL
    0110 SRL
    0111 SRA
    1000 SLT
    1001 SLTU

Operations use:

    A << B[4:0]
    A >> B[4:0]
    $signed(A) >>> B[4:0]

Comparisons:
- SLT = signed
- SLTU = unsigned

The ALU has already been tested with a simple testbench.

---

## Register File

Current implementation:

    module register_file (
        input  logic        clk,
        input  logic        reg_write,
        input  logic [4:0]  rs1,
        input  logic [4:0]  rs2,
        input  logic [4:0]  rd,
        input  logic [31:0] write_data,
        output logic [31:0] read_data1,
        output logic [31:0] read_data2
    );

        logic [31:0] registers [0:31];

        assign read_data1 = (rs1 == 0) ? 32'b0 : registers[rs1];
        assign read_data2 = (rs2 == 0) ? 32'b0 : registers[rs2];

        always_ff @(posedge clk) begin
            if (reg_write && (rd != 0))
                registers[rd] <= write_data;
        end

    endmodule

Meaning:

    32 registers × 32 bits
    2 combinational read ports
    1 synchronous write port

x0 is hardwired to zero.

---

## Immediate Generator

Current implementation:

    module imm_gen (
        input  logic [31:0] instr,
        input  logic [2:0]  imm_sel,
        output logic [31:0] imm
    );

        always_comb begin
            case (imm_sel)
                3'b000:
                    imm = {{20{instr[31]}},
                           instr[31:20]}; // I

                3'b001:
                    imm = {{20{instr[31]}},
                           instr[31:25],
                           instr[11:7]}; // S

                3'b010:
                    imm = {{19{instr[31]}},
                           instr[31],
                           instr[7],
                           instr[30:25],
                           instr[11:8],
                           1'b0}; // B

                3'b011:
                    imm = {instr[31:12], 12'b0}; // U

                3'b100:
                    imm = {{11{instr[31]}},
                           instr[31],
                           instr[19:12],
                           instr[20],
                           instr[30:21],
                           1'b0}; // J

                default:
                    imm = 32'b0;
            endcase
        end

    endmodule

ImmSel:

    000 → I-type
    001 → S-type
    010 → B-type
    011 → U-type
    100 → J-type

Important concept:

RISC-V has R/I/S/U formats plus B/J immediate variants.

Normal immediates are sign-extended.

B and J immediates have scattered instruction bits and an implicit zero LSB.

No need to memorize the scattered encoding mechanically; use the ISA reference when needed.

---

# 6. RISC-V Opcode Reference

Main opcode classes:

    R-type / OP          0110011
    OP-IMM               0010011
    LOAD                 0000011
    STORE                0100011
    BRANCH               1100011
    JAL                  1101111
    JALR                 1100111
    LUI                  0110111
    AUIPC                0010111

Full RV32I also includes:

    MISC-MEM / FENCE     0001111
    SYSTEM               1110011

Loads/stores contain several instructions under the same opcode, distinguished by funct3.

For example:

    LOAD:
        LB
        LH
        LW
        LBU
        LHU

    STORE:
        SB
        SH
        SW

RV32I has 40 unique base instructions.

---

# 7. Main Control Unit

Current module:

    module control_unit (
        input logic [6:0] opcode,

        output logic Regwrite,
        output logic ALUSrc,
        output logic MemRead,
        output logic MemWrite,
        output logic MemToReg,
        output logic Branch,
        output logic Jump,
        output logic [2:0] ImmSel
    );

Current decoder recognizes:

    R-type
    OP-IMM
    LOAD
    STORE
    BRANCH
    JAL
    JALR
    LUI
    AUIPC

Current logic:

    R-type:
        Regwrite = 1
        ALUSrc   = 0
        MemRead  = 0
        MemWrite = 0
        MemToReg = 0
        Branch   = 0
        Jump     = 0

    OP-IMM:
        Regwrite = 1
        ALUSrc   = 1
        MemRead  = 0
        MemWrite = 0
        MemToReg = 0
        Branch   = 0
        Jump     = 0
        ImmSel   = I

    LOAD:
        Regwrite = 1
        ALUSrc   = 1
        MemRead  = 1
        MemWrite  = 0
        MemToReg = 1
        Branch   = 0
        Jump     = 0
        ImmSel   = I

    STORE:
        Regwrite = 0
        ALUSrc   = 1
        MemRead  = 0
        MemWrite = 1
        MemToReg = 0
        Branch   = 0
        Jump     = 0
        ImmSel   = S

    BRANCH:
        Regwrite = 0
        ALUSrc   = 0
        MemRead  = 0
        MemWrite = 0
        MemToReg = 0
        Branch   = 1
        Jump     = 0
        ImmSel   = B

    JAL:
        Regwrite = 1
        MemRead  = 0
        MemWrite = 0
        MemToReg = 0
        Branch   = 0
        Jump     = 1
        ImmSel   = J

    JALR:
        Regwrite = 1
        ALUSrc   = 1
        MemRead  = 0
        MemWrite = 0
        MemToReg = 0
        Branch   = 0
        Jump     = 1
        ImmSel   = I

    LUI:
        Regwrite = 1
        MemRead  = 0
        MemWrite = 0
        MemToReg = 0
        Branch   = 0
        Jump     = 0
        ImmSel   = U

    AUIPC:
        Regwrite = 1
        MemRead  = 0
        MemWrite = 0
        MemToReg = 0
        Branch   = 0
        Jump     = 0
        ImmSel   = U

IMPORTANT:
The current control unit should be improved by assigning default values to ALL outputs at the beginning of `always_comb`. This prevents inferred latches.

Example pattern:

    always_comb begin
        Regwrite = 1'b0;
        ALUSrc   = 1'b0;
        MemRead  = 1'b0;
        MemWrite = 1'b0;
        MemToReg = 1'b0;
        Branch   = 1'b0;
        Jump     = 1'b0;
        ImmSel   = 3'b000;

        case (opcode)
            ...
        endcase
    end

LUI/AUIPC will require special datapath handling later:
- LUI: rd = immediate
- AUIPC: rd = PC + immediate

Do not redesign these prematurely; handle them during datapath construction.

---

# 8. Current Exact Position

We have just finished writing the first version of the `control_unit`.

The assistant reviewed it and identified:
1. Add default assignments at the start of `always_comb`.
2. LUI/AUIPC need special datapath consideration later.
3. Current decoder is not yet the complete RV32I decoder, but that is intentional for now.

## NEXT STEP

Build the **ALU Decoder**.

Architecture:

                 instruction
                     │
             ┌───────┴────────┐
             │                │
          opcode         funct3/funct7
             │                │
             ↓                ↓
        Main Decoder     ALU Decoder
             │                │
             │             ALUCtrl
             │                │
             └───────────────→ ALU

The ALU decoder determines the exact ALU operation from:
- opcode
- funct3
- funct7

The user prefers to implement the code themselves.

Therefore:
- Explain the concept first.
- Give one example case when asked.
- Do NOT dump the complete ALU decoder unless explicitly requested.

---

# 9. Important Mentoring Preferences

The user prefers:

- concise responses
- one small step at a time
- explanations before code
- examples rather than complete solutions
- understanding the hardware behind RTL
- no unnecessary beginner material
- no huge code dumps unless explicitly requested

If the user says something like:

> "Give me one example and I'll do the rest"

give exactly one useful example.

If they are stuck, reveal only the next necessary piece.

---

# 10. Long-Term Direction

The CPU should eventually become a small SoC:

    ┌───────────────────────────────┐
    │          RV32I CPU            │
    │                               │
    │ PC → IMEM → Decode → ALU      │
    │              ↓        ↓       │
    │          RegFile     DMEM     │
    │              ↓        ↓       │
    │             Writeback         │
    └──────────────┬────────────────┘
                   │
              Bus / memory map
                   │
       ┌───────────┼───────────┐
       ↓           ↓           ↓
      RAM         UART        GPIO
                               │
                         LEDs / 7-seg

Later peripherals:
- UART
- GPIO
- timer
- 7-segment controller

Eventually run compiled C.

Do not add random hardware merely to consume FPGA resources. Every block should teach something useful or contribute to the final SoC.

---

# 11. Key Conceptual Principle

The project is intended to answer this question:

> "How does an instruction in the RISC-V ISA become actual hardware behavior through SystemVerilog RTL?"

For example:

    ADD x5, x6, x7

should eventually be understood as:

    instruction bits
          ↓
    opcode/funct decoding
          ↓
    register-file reads
          ↓
    ALU control = ADD
          ↓
    ALU performs A + B
          ↓
    result routed to write-back
          ↓
    x5 updated on clock edge

That connection between ISA → microarchitecture → RTL → synthesized hardware is the central learning objective of the project.