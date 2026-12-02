# RV32I 5-Stage Pipelined RISC-V Processor

An independent hardware design and verification of a 32-bit RISC-V (**RV32I Base Integer ISA**) **5-stage pipelined processor** with full hazard resolution, Memory-Mapped I/O (MMIO), and UART serial output, implemented in synthesizable **SystemVerilog (IEEE 1800-2012)**.

![RV32I 5-Stage Pipelined Processor Architecture](docs/pipelined_datapath.svg)

---

## Architecture Overview

* **Classic 5-Stage Synchronous Pipeline:** Partitions execution across **IF (Fetch) $\rightarrow$ ID (Decode) $\rightarrow$ EX (Execute) $\rightarrow$ MEM (Memory) $\rightarrow$ WB (Write-Back)** separated by four synchronous boundary registers (`pipe_if_id`, `pipe_id_ex`, `pipe_ex_mem`, `pipe_mem_wb`).
* **Full Data Hazard Resolution (Forwarding + Bypass):**
  * `forwarding_unit` resolves RAW hazards with zero cycle penalty via **MEM $\rightarrow$ EX** and **WB $\rightarrow$ EX** bypass paths on both ALU operands (including `LUI` immediate forwarding and `x0` protection).
  * `register_file` includes an internal combinational **WB $\rightarrow$ ID** bypass to handle 3-cycle-apart dependencies on a single `posedge clk`.
* **Load-Use Stalls & Control Hazard Flushes:**
  * `hazard_unit` detects Load-Use dependencies (`lw` followed immediately by a consumer), stalls `pc` and `pipe_if_id` for 1 cycle, and injects a bubble into `pipe_id_ex`.
  * Resolves branches and jumps (`BEQ`/`BNE`/`BLT`/`BGE`/`BLTU`/`BGEU`, `JAL`, `JALR`) in EX and flushes mispredicted instructions in `pipe_if_id` and `pipe_id_ex`.
* **Full RV32I User-Level ISA & Byte-Addressable Memory:** Supports R, I, S, B, U (`LUI`, `AUIPC`), and J (`JAL`) formats with a 4-bank byte-addressable RAM (`be[3:0]`), store/load lane alignment, and MMIO peripherals (LEDs and 115,200 baud `uart_tx`).

---

## Repository Structure

```text
├── rtl/                # Synthesizable SystemVerilog modules (core, pipeline regs, hazards, MMIO, UART)
├── tb/                 # Self-checking & top-level testbenches (cpu_top_tb.sv, alu_tb.sv, etc.)
├── programs/           # Bare-metal RV32I assembly & C environment (lab_demo.s, hazard_test.s, Makefile)
├── constraints/        # Xilinx Artix-7 FPGA pin constraints (board.xdc)
├── scripts/            # Build and simulation scripts (files.f, run_cpu.bat, run_cpu.sh)
├── important stuff/    # Architecture notes (forwarding, x0 hazard, WB->ID, pipeline stages)
├── HOW_TO_RUN.md       # Guide for compiling C/assembly programs and running simulations
└── Makefile            # Top-level Makefile for Icarus Verilog simulation and GTKWave
```

---

## Quickstart

### Compile & Simulate (Icarus Verilog)
Using the top-level `Makefile` or `scripts/files.f`:

```bash
# Compile and run default program
make sim

# Run the Phase 2 hazard stress test (forwarding, stalls, x0 guard, branch/JALR flushes)
make sim HEX=programs/hazard_test.hex

# Run the FPGA lab demo (UART "RV32I OK!" + Fibonacci(7) = 13 on LEDs)
make sim HEX=program.hex
```

Or directly on Windows PowerShell:
```powershell
iverilog -g2012 -f scripts/files.f -o sim/cpu_top_sim
vvp sim/cpu_top_sim +HEX=programs/hazard_test.hex
```

👉 **For instructions on assembling custom `.s` / `.c` programs, see [HOW_TO_RUN.md](HOW_TO_RUN.md).**

---

## Module Inventory

| Module | Source | Description |
| :--- | :--- | :--- |
| **`cpu_top`** | [`rtl/cpu_top.sv`](rtl/cpu_top.sv) | 5-stage pipelined CPU top-level integrating datapath, hazards, and MMIO |
| **`pipe_if_id`** | [`rtl/pipe_if_id.sv`](rtl/pipe_if_id.sv) | IF $\rightarrow$ ID pipeline register with synchronous `reset`, `stall`, and `flush` (NOP) |
| **`pipe_id_ex`** | [`rtl/pipe_id_ex.sv`](rtl/pipe_id_ex.sv) | ID $\rightarrow$ EX pipeline register with synchronous `reset` and `flush` |
| **`pipe_ex_mem`** | [`rtl/pipe_ex_mem.sv`](rtl/pipe_ex_mem.sv) | EX $\rightarrow$ MEM pipeline register latching ALU/LUI results, store data, and control |
| **`pipe_mem_wb`** | [`rtl/pipe_mem_wb.sv`](rtl/pipe_mem_wb.sv) | MEM $\rightarrow$ WB pipeline register latching RAM/ALU results and writeback control |
| **`forwarding_unit`** | [`rtl/forwarding_unit.sv`](rtl/forwarding_unit.sv) | Combinational RAW hazard detector driving 3-to-1 ALU bypass MUXes (`MEM`/`WB` $\rightarrow$ `EX`) |
| **`hazard_unit`** | [`rtl/hazard_unit.sv`](rtl/hazard_unit.sv) | Load-Use stall generator (`stall_pc`, `stall_if_id`, `flush_id_ex`) and branch/jump flusher |
| **`pc`** | [`rtl/pc.sv`](rtl/pc.sv) | 32-bit Program Counter with synchronous `reset` and hardware `stall` |
| **`instruction_memory`** | [`rtl/instruction_memory.sv`](rtl/instruction_memory.sv) | 4096 $\times$ 32-bit instruction memory preloaded via `$readmemh("program.hex", mem)` |
| **`instruction_decoder`** | [`rtl/instruction_decoder.sv`](rtl/instruction_decoder.sv) | Main control decoder (`Regwrite`, `ALUSrcA/B`, `MemRead/Write`, `Branch`, `Jump`, `is_jalr`) |
| **`imm_gen`** | [`rtl/imm_gen.sv`](rtl/imm_gen.sv) | Immediate generator supporting I, S, B, U, and J formats |
| **`register_file`** | [`rtl/register_file.sv`](rtl/register_file.sv) | 32 $\times$ 32-bit register file with internal `WB` $\rightarrow$ `ID` combinational bypass (`x0 == 0`) |
| **`alu_decoder`** | [`rtl/alu_decoder.sv`](rtl/alu_decoder.sv) | Decodes `opcode`, `funct3`, and `funct7` into 4-bit `alu_ctrl` |
| **`alu`** | [`rtl/alu.sv`](rtl/alu.sv) | 32-bit ALU supporting 10 arithmetic, logic, and comparison operations |
| **`branch_cond`** | [`rtl/branch_cond.sv`](rtl/branch_cond.sv) | Evaluates condition flags for all 6 RV32I branch instructions |
| **`pc_mux`** | [`rtl/pc_mux.sv`](rtl/pc_mux.sv) | Selects `next_pc` (`PC+4`, `pc_imm_sum`, `jalr_target`) and outputs `pc_src` flush trigger |
| **`store_unit`** | [`rtl/store_unit.sv`](rtl/store_unit.sv) | Aligns store data to target byte lanes and generates byte enables (`be[3:0]`) |
| **`address_decoder`** | [`rtl/address_decoder.sv`](rtl/address_decoder.sv) | Decodes bus addresses between Data RAM (`0x0000_0000`–`0x3FFF`) and MMIO (`0x8000_xxxx`) |
| **`data_memory`** | [`rtl/data_memory.sv`](rtl/data_memory.sv) | 4-bank byte-addressable RAM (synchronous byte-write, continuous read) |
| **`load_align`** | [`rtl/load_align.sv`](rtl/load_align.sv) | Extracts targeted byte/halfword and sign/zero-extends to 32 bits |
| **`mmio_controller`** | [`rtl/mmio_controller.sv`](rtl/mmio_controller.sv) | Memory-mapped peripheral controller for LEDs, 7-segment display, and UART |
| **`uart_tx`** | [`rtl/uart_tx.sv`](rtl/uart_tx.sv) | 4-state Moore FSM UART transmitter (115,200 baud @ 100 MHz) |
| **`fpga_top`** | [`rtl/fpga_top.sv`](rtl/fpga_top.sv) | FPGA top-level wrapper with `clk_divider` and `debouncer` for `xc7a35tftg256-1` |
