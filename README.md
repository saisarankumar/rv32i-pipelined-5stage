# RV32I Single-Cycle RISC-V Processor

An independent hardware design and verification of a 32-bit RISC-V (**RV32I Base Integer ISA**) single-cycle processor implemented in synthesizable **SystemVerilog (IEEE 1800-2012)**.

![RV32I Processor Architecture](docs/cpu_datapath.svg)

---

## Architecture Overview

* **Complete Single-Cycle Datapath:** All instructions (Fetch, Decode, Execute, Memory, Writeback) complete within a single clock cycle.
* **Full RV32I User-Level ISA:** Supports R-type (ALU math), I-type (ALU immediates, loads, JALR), S-type (stores), B-type (branches), U-type (`LUI`, `AUIPC`), and J-type (`JAL`).
* **4-Bank Byte-Addressable Memory:** Implements 4 parallel 8-bit memory banks with independent byte enables (`be[3:0]`) for sub-word memory accesses (`lb`, `lbu`, `lh`, `lhu`, `lw`, `sb`, `sh`, `sw`).
* **Hardware Branch & Jump Logic:** Supports all 6 RV32I branch conditions (`BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`) and both PC-relative (`JAL`) and register-indirect (`JALR`) jumps.
* **Synchronous State vs. Combinational Cloud:** Strictly partitions synchronous state (PC, Register File, RAM) on `always_ff @(posedge clk)` from pure combinational logic (`always_comb`, `unique case`), eliminating unwanted latches.

---

## Repository Structure

```text
├── rtl/                # Synthesizable SystemVerilog modules and pre-assembled hex files
├── tb/                 # Testbenches (cpu_top_tb.sv, alu_tb.sv, branch_cond_tb.sv)
├── programs/           # Bare-metal C environment (main.c, crt0.s, linker.ld, Makefile)
├── scripts/            # Build and simulation automation (run_cpu.bat, run_cpu.sh, files.f)
├── docs/               # Architecture diagrams (cpu_datapath.svg, processor_schematic.tex)
├── assembly codes/     # Sample RISC-V assembly programs
├── constraints/        # FPGA pinout and timing constraints (Common_xdc_file.xdc)
├── important stuff/    # Architectural specifications and design notes
├── HOW_TO_RUN.md       # Complete guide on running C programs, hex files, and RARS
└── Makefile            # Top-level Makefile for simulation and waveform viewing
```

---

## Quickstart

### Run on Windows
```cmd
scripts\run_cpu.bat
```

### Run on Linux / WSL / macOS
```bash
make sim
```

👉 **For complete instructions on running custom C programs and generating hex files using RARS, see [HOW_TO_RUN.md](HOW_TO_RUN.md).**

---

## Module Inventory

| Module | Source | Description |
| :--- | :--- | :--- |
| **`cpu_top`** | [`rtl/cpu_top.sv`](rtl/cpu_top.sv) | Top-level CPU wrapper and inter-stage datapath bus routing |
| **`pc`** | [`rtl/pc.sv`](rtl/pc.sv) | 32-bit Program Counter with active-high synchronous reset |
| **`instruction_memory`** | [`rtl/instruction_memory.sv`](rtl/instruction_memory.sv) | 4096 $\times$ 32-bit asynchronous instruction ROM |
| **`instruction_decoder`** | [`rtl/instruction_decoder.sv`](rtl/instruction_decoder.sv) | Main control unit (`RegWrite`, `ALUSrc`, `Branch`, `Jump`, etc.) |
| **`imm_gen`** | [`rtl/imm_gen.sv`](rtl/imm_gen.sv) | Immediate generator supporting I, S, B, U, and J formats |
| **`register_file`** | [`rtl/register_file.sv`](rtl/register_file.sv) | 32 $\times$ 32-bit dual async read ports, single sync write port (`x0 == 0`) |
| **`alu_decoder`** | [`rtl/alu_decoder.sv`](rtl/alu_decoder.sv) | Decodes `opcode`, `funct3`, and `funct7` into 4-bit `alu_ctrl` |
| **`alu`** | [`rtl/alu.sv`](rtl/alu.sv) | 32-bit ALU supporting 10 arithmetic, logic, and comparison operations |
| **`branch_cond`** | [`rtl/branch_cond.sv`](rtl/branch_cond.sv) | Evaluates condition flags for all 6 branch instructions |
| **`pc_target_adder`** | [`rtl/pc_target_adder.sv`](rtl/pc_target_adder.sv) | Computes PC-relative target addresses ($\text{PC} + \text{imm}$) |
| **`pc_mux`** | [`rtl/pc_mux.sv`](rtl/pc_mux.sv) | Multiplexer selecting `next_pc` between `PC+4`, `pc_imm_sum`, and `jalr_target` |
| **`store_unit`** | [`rtl/store_unit.sv`](rtl/store_unit.sv) | Shifts store data into targeted byte lanes and generates byte enables (`be[3:0]`) |
| **`data_memory`** | [`rtl/data_memory.sv`](rtl/data_memory.sv) | 4-bank byte-addressable RAM (synchronous byte-write, continuous read) |
| **`load_align`** | [`rtl/load_align.sv`](rtl/load_align.sv) | Extracts targeted byte or halfword and sign/zero-extends to 32 bits |
| **`result_mux`** | [`rtl/result_mux.sv`](rtl/result_mux.sv) | 4-way multiplexer driving register writeback data |
