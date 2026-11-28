# The Register File in a 5-Stage Pipeline: Why `reg_write_wb` Drives the Write Port (Not `reg_write_id`)

> **Reference:** *Computer Organization and Design: RISC-V Edition* by Patterson & Hennessy (Chapter 4, Section 4.5 "Pipelined Datapath and Control", Figures 4.41–4.51).

---

## 1. The Core Question
In `cpu_top.sv`, the `instruction_decoder` physically resides in the **ID (Instruction Decode)** stage and outputs a signal called `Regwrite` (or `reg_write_id`). 

Yet, when wiring the `register_file`:
- **Read Ports (`rs1`, `rs2`)** are connected to the **ID stage** (`rs1_id`, `rs2_id`).
- **Write Port (`rd`, `write_data`, `reg_write`)** is connected to the **WB stage** (`rd_wb`, `write_data_wb`, `reg_write_wb`).

Why is the Register File write port driven by the WB stage instead of the ID stage?

---

## 2. The Multi-Instruction Reality of Pipelining

In a single-cycle processor, only one instruction exists in the entire machine at any given time.

In a **5-stage pipelined processor**, up to **5 different instructions are executing simultaneously** across different stages of the hardware in the exact same clock cycle:

```
Clock Cycle 5 Snapshot:

┌─────────────────┬─────────────────┬─────────────────┬─────────────────┬─────────────────┐
│     STAGE 1     │     STAGE 2     │     STAGE 3     │     STAGE 4     │     STAGE 5     │
│       IF        │       ID        │       EX        │       MEM       │       WB        │
├─────────────────┼─────────────────┼─────────────────┼─────────────────┼─────────────────┤
│    Instr 5      │    Instr 4      │    Instr 3      │    Instr 2      │    Instr 1      │
│ (Just fetched)  │ beq x4, x5, tgt │  sll x8, x9, x1 │  lw x7, 0(x10)  │ add x1, x2, x3  │
└─────────────────┴─────────────────┴─────────────────┴─────────────────┴─────────────────┘
```

Look closely at **Instr 4** and **Instr 1** in Cycle 5:

1. **In the WB Stage (Instr 1: `add x1, x2, x3`):**
   - The ALU completed adding `x2 + x3` back in Stage 3.
   - It passed through Stage 4 (MEM).
   - In Stage 5 (WB), the final sum is ready on `write_data_wb`.
   - Its destination is `rd_wb = x1`.
   - Its write-enable is **`reg_write_wb = 1'b1`**.
   - **Goal:** Write the computed sum into register `x1` on the upcoming rising clock edge!

2. **In the ID Stage (Instr 4: `beq x4, x5, target`):**
   - The `instruction_decoder` reads the opcode of `beq`.
   - A branch never writes to a destination register.
   - Therefore, the decoder outputs **`reg_write_id = 1'b0`**.

---

## 3. The Catastrophic Bug: What If You Used `reg_write_id`?

If you wired the Register File's write enable to the ID stage (`reg_write_id`):

```systemverilog
// FATAL PIPELINE BUG:
register_file rf_inst (
    .clk(clk),
    .reg_write(reg_write_id),   // <--- BUG! Driven by beq in ID!
    .rd(rd_wb),
    .write_data(write_data_wb),
    ...
);
```

### What happens on the next clock tick:
- The Register File looks at `.reg_write` and sees `0` (because `beq` in ID does not write registers).
- The Register File **aborts the write**!
- The result of `add x1, x2, x3` (which took 4 clock cycles to compute and travel through the pipeline) is **permanently destroyed and lost**!

### Scenario B: Destination Corruption
If the instruction in ID was another register-writing instruction (e.g., `sub x9, x10, x11`), and you mistakenly used `rd_id`:
- The Register File would take the `add` result (`write_data_wb`) and write it into **`x9`** instead of **`x1`**, corrupting software variables completely!

---

## 4. The Conveyor Belt: How Control Signals Travel

When `add x1, x2, x3` was decoded in **Cycle 2**, the instruction decoder determined:
> *"This instruction will eventually write into a register once its result is ready."*

Because the math has not been computed yet, that `reg_write = 1` decision is placed on the **pipeline conveyor belt**:

$$\text{reg\_write\_id} \xrightarrow{\text{pipe\_id\_ex}} \text{reg\_write\_ex} \xrightarrow{\text{pipe\_ex\_mem}} \text{reg\_write\_mem} \xrightarrow{\text{pipe\_mem\_wb}} \text{reg\_write\_wb}$$

Each pipeline register delays the control signal by exactly 1 clock cycle, keeping it synchronized with the instruction it belongs to.

When the instruction's data finally reaches the Write-Back stage, its own `reg_write_wb` arrives alongside it to authorize the register file write.

---

## 5. The Dual Identity of the Register File

The `register_file` module physically contains two completely independent functions operating at the same time:

| Function | Operating Stage | Timing Nature | Connected Signals |
| :--- | :--- | :--- | :--- |
| **Reading Operands** | **ID Stage** | **Combinational (unclocked):** Operands are read out continuously based on current `rs1` and `rs2`. | `rs1_id`, `rs2_id` $\rightarrow$ `read_data1_id`, `read_data2_id` |
| **Writing Results** | **WB Stage** | **Synchronous (`@(posedge clk)`):** Data is latched into destination register `rd` on clock edge. | `rd_wb`, `write_data_wb`, `reg_write_wb` |

```
                       REGISTER FILE
               ┌───────────────────────────┐
  rs1_id ─────►│ Read Port 1 (ID Stage)    │──────► read_data1_id
  rs2_id ─────►│ Read Port 2 (ID Stage)    │──────► read_data2_id
               ├───────────────────────────┤
  rd_wb  ─────►│                           │
write_data_wb ─►│ Write Port (WB Stage)     │
reg_write_wb ──►│   [Clocked on @posedge]  │
    clk  ─────►│                           │
               └───────────────────────────┘
```

---

## 6. Where `write_data_wb` Comes From

The `pipe_mem_wb` register outputs the raw candidates:
- `alu_result_wb` (arithmetic/logic result)
- `load_data_wb` (data read from RAM)
- `pc_plus4_wb` (link address for JAL/JALR)
- `result_src_wb` (2-bit control signal)

In Stage 5 (WB), the Writeback Multiplexer (`result_mux`) uses `result_src_wb` to select among these candidates. The output of that multiplexer is **`write_data_wb`**, which loops back to the Register File write port in Stage 2!
