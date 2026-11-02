# RV32I Single-Cycle RISC-V Processor

An independent design and verification of a 32-bit RISC-V (**RV32I Base Integer ISA**) single-cycle processor written in synthesizable **SystemVerilog (IEEE 1800-2012)**.

![RV32I Processor Architecture](docs/cpu_datapath.svg)

---

## Highlights

* **Architecture:** Complete single-cycle RV32I user-level datapath (Fetch, Decode, Execute, Memory, Writeback executed within one clock cycle).
* **Instruction Coverage:** Supports all base R-type, I-type (ALU, Load, JALR), S-type (Store), B-type (Branch), U-type (`LUI`, `AUIPC`), and J-type (`JAL`) instructions.
* **4-Bank Byte-Addressable Memory:** Implements a realistic 4-bank memory architecture with individual byte enables (`be[3:0]`) supporting sub-word memory access (`lb`, `lbu`, `lh`, `lhu`, `lw`, `sb`, `sh`, `sw`) without corrupting neighboring bytes.
* **Full Branch & Jump Support:** Evaluates all 6 RV32I conditional branch operations (`BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`) and both PC-relative (`JAL`) and register-indirect (`JALR`) control transfers with LSB alignment.
* **Modern SystemVerilog RTL:** Uses strict sequential (`always_ff`) and combinational (`always_comb`, `unique case`) modeling practices to guarantee predictable synthesis and prevent accidental latches.
* **Verification:** Simulated and verified using **Icarus Verilog (`iverilog`)**, **`vvp`**, and **GTKWave**.

---

## Datapath Organization

The processor is partitioned into clean, modular blocks connected by explicit datapath buses and control signals:

```
[IF Stage]      PC -> Instruction Memory (4096 x 32) -> PC + 4
                     |
[ID Stage]      Field Extraction -> Instruction Decoder -> Register File (32 x 32)
                                 -> Immediate Generator (I, S, B, U, J)
                                 -> ALU Decoder
                     |
[EX Stage]      Operand Muxes -> 32-bit ALU (10 Operations)
                              -> Branch Condition Unit (Zero & LSB evaluation)
                              -> PC Target Adder (PC + Imm)
                              -> JALR Target Calculation ((rs1 + Imm) & ~1)
                     |
[MEM Stage]     Store Unit (Byte lane shifting & Byte Enables) -> 4-Bank Data Memory
                -> Load Alignment Unit (Sign / Zero Extension)
                     |
[WB Stage]      Result Mux (ALU / Memory / Imm / PC+4) -> Register File Writeback
                PC Mux (PC+4 / Branch Target / JALR Target) -> PC Next State
```

---

## RTL Module Inventory

| Module | File | Purpose |
| :--- | :--- | :--- |
| **`cpu_top`** | [`rtl/cpu_top.sv`](rtl/cpu_top.sv) | Top-level processor integration and inter-stage bus wiring |
| **`pc`** | [`rtl/pc.sv`](rtl/pc.sv) | 32-bit synchronous Program Counter with active-high synchronous reset |
| **`instruction_memory`** | [`rtl/instruction_memory.sv`](rtl/instruction_memory.sv) | Asynchronous word-indexed ROM (4096 $\times$ 32-bit) |
| **`instruction_decoder`** | [`rtl/instruction_decoder.sv`](rtl/instruction_decoder.sv) | Generates main control signals (`RegWrite`, `ALUSrc`, `Branch`, `Jump`, etc.) |
| **`imm_gen`** | [`rtl/imm_gen.sv`](rtl/imm_gen.sv) | Slices and sign-extends 32-bit immediates for I, S, B, U, and J formats |
| **`register_file`** | [`rtl/register_file.sv`](rtl/register_file.sv) | 32 $\times$ 32-bit dual asynchronous read ports, single synchronous write port (`x0 == 0`) |
| **`alu_decoder`** | [`rtl/alu_decoder.sv`](rtl/alu_decoder.sv) | Decodes `opcode`, `funct3`, and `funct7` into 4-bit `alu_ctrl` |
| **`alu`** | [`rtl/alu.sv`](rtl/alu.sv) | 32-bit core arithmetic and logic unit (ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU) |
| **`branch_cond`** | [`rtl/branch_cond.sv`](rtl/branch_cond.sv) | Evaluates condition flags for all 6 branch types |
| **`pc_target_adder`** | [`rtl/pc_target_adder.sv`](rtl/pc_target_adder.sv) | Calculates PC-relative branch and `JAL` targets ($\text{PC} + \text{imm}$) |
| **`pc_mux`** | [`rtl/pc_mux.sv`](rtl/pc_mux.sv) | Evaluates mutual-exclusivity to select `next_pc` between `PC+4`, `pc_imm_sum`, and `jalr_target` |
| **`store_unit`** | [`rtl/store_unit.sv`](rtl/store_unit.sv) | Shifts store data into destination byte lanes and generates 4-bit byte enables (`be[3:0]`) |
| **`data_memory`** | [`rtl/data_memory.sv`](rtl/data_memory.sv) | 4-bank byte-addressable RAM (4096 words, synchronous byte write, continuous read) |
| **`load_align`** | [`rtl/load_align.sv`](rtl/load_align.sv) | Extracts targeted byte or halfword and sign/zero-extends to 32 bits |
| **`result_mux`** | [`rtl/result_mux.sv`](rtl/result_mux.sv) | Selects final register writeback data from ALU result, RAM data, immediate, or `PC+4` |

---

## Architectural State & Timing

In this single-cycle processor, **only three state elements are clocked** on `@(posedge clk)`:
1. **`pc`**: Synchronously updates to `next_pc`.
2. **`register_file`**: Synchronously latches `write_data` into register `rd` when `RegWrite` is asserted.
3. **`data_memory`**: Synchronously updates targeted byte banks when `MemWrite` and `be[i]` are asserted.

All other logic—instruction fetch, decoding, ALU computation, address calculations, memory reads, and multiplexer routing—ripples combinationally within the same clock period.

---

## Simulation & Verification

The design is verified using directed assembly programs assembled into hexadecimal machine code.

### Prerequisites
* [Icarus Verilog (`iverilog`)](http://iverilog.icarus.com/) (v10.0+)
* [GTKWave](http://gtkwave.sourceforge.net/) (for waveform viewing)

### Running Simulation

#### Option 1: Using Makefile (Linux / WSL / macOS)
```bash
# Compile and run testbench
make

# Open waveform in GTKWave
make wave
```

#### Option 2: Using Windows Batch Script
```cmd
run_cpu.bat
```

The simulation will load the test program into memory, run through execution cycles, report register values to the console, and generate a `.vcd` file in `sim/cpu_top/cpu_top_waves.vcd`.

---

## Roadmap

- [x] Complete RV32I base single-cycle datapath and control unit.
- [x] Sub-word memory alignment and 4-bank byte enables.
- [x] Comprehensive directed testbench validation.
- [ ] Upgrade to a 5-stage pipelined microarchitecture (`IF`, `ID`, `EX`, `MEM`, `WB`).
- [ ] Implement data hazard forwarding unit and load-use stall logic.
- [ ] Branch prediction and control hazard pipeline flushing.
- [ ] FPGA synthesis and board bring-up on Xilinx Artix-7.
