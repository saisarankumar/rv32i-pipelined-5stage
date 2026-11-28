# The Forwarding Unit & Data Hazard Bypassing

> **Primary Reference:** 
> * *Computer Organization and Design: RISC-V Edition* (Patterson & Hennessy), **Section 4.7 (Data Hazards and Forwarding, Pages 304–318)**
> * *Section 4.8 (Data Hazards and Stalls, Pages 318–330)*

---

## 1. The Core Problem: Read-After-Write (RAW) Hazard

In a 5-stage pipelined processor (**IF $\rightarrow$ ID $\rightarrow$ EX $\rightarrow$ MEM $\rightarrow$ WB**), up to 5 instructions execute simultaneously. 

Consider two back-to-back instructions:
```assembly
add  x1, x2, x3       # Instruction 1: Calculates x1 = x2 + x3
sub  x4, x1, x5       # Instruction 2: Wants to read x1! (x4 = x1 - x5)
```

Look at the clock cycle execution timeline:

```
Cycle:               1      2      3      4      5
─────────────────────────────────────────────────────
add x1, x2, x3:     [IF]   [ID]   [EX]   [MEM]  [WB]  <-- Writes x1 to RegFile HERE!
sub x4, x1, x5:            [IF]   [ID]   [EX]         <-- Reads x1 from RegFile HERE!
```

### The Collision:
* At **Cycle 3**, `sub` is in the **Decode (ID)** stage, reading register `x1` from the Register File.
* But `add` is only in the **Execute (EX)** stage! It will not write its result into the Register File until **Cycle 5 (WB)**!
* If `sub` reads from the Register File at Cycle 3, it reads **stale, obsolete data**. This is called a **Read-After-Write (RAW) Data Hazard**.

---

## 2. The Slow Way vs. The Genius Way

### Approach A: The Slow Way (Stalling / Bubbles)
The hardware could freeze `sub` for **2 clock cycles** until `add` finishes writing to the Register File in Cycle 5.
* **The Problem:** Wasting 2 cycles on almost every calculation degrades processor performance by $\approx 30\%\text{ to }40\%$.

### Approach B: The Genius Way (Forwarding / Bypassing)
Ask the fundamental question: **When is the answer of `add` actually born?**
* The ALU computes $x1 = x2 + x3$ at the end of **Cycle 3 (EX stage)**!
* In **Cycle 4**, that fresh answer is sitting right inside the **`EX/MEM` pipeline register**.
* In **Cycle 4**, `sub` has moved into the **EX stage**, about to perform its subtraction.

**The Solution:** Do not wait for $x1$ to travel all the way through Memory and the Register File! 
We build a **hardware shortcut wire** that routes the result directly from the `EX/MEM` register back into the ALU input of `sub`!

---

## 3. Hardware Architecture: The Bypass Multiplexers

To make forwarding possible, we place **3-to-1 Multiplexers** right in front of the ALU inputs:

```
                       ┌────────────────────────────────────────┐
                       │ EX/MEM Forwarding Wire (Cycle 4)       │
                       │                                        │
                       │ ┌──────────────────────────────────────┼──┐
                       │ │ MEM/WB Forwarding Wire (Cycle 5)     │  │
                       ▼ ▼                                      ▼  ▼
                     [MUX A]                                  [MUX B]
                        │                                        │
                 Forwarded ALU_A                          Forwarded ALU_B
                        │                                        │
                        └──────────────►[  ALU  ]◄───────────────┘
```

The **Forwarding Unit** generates two 2-bit control signals: **`ForwardA`** and **`ForwardB`**:

| Forward Code | Selected Operand Source |
| :---: | :--- |
| **`2'b00`** | **Register File output** (Normal path: no hazard detected). |
| **`2'b10`** | **Forward from `EX/MEM`** (Previous instruction just computed the value in EX!). |
| **`2'b01`** | **Forward from `MEM/WB`** (Instruction from 2 cycles ago just finished memory!). |

---

## 4. The Forwarding Unit Logic Equations

The Forwarding Unit is a combinational block in the EX stage that constantly compares register indices:

### Hazard Condition 1: Forward from `EX/MEM` (1-Cycle Distance)
If the instruction in the MEM stage is writing to a register (`RegWrite_MEM`), the destination is not `x0` (`rd_MEM != 0`), and its destination matches the current source register:

```systemverilog
// Forward to Operand A:
if (RegWrite_MEM && (rd_MEM != 5'd0) && (rd_MEM == rs1_EX)) begin
    ForwardA = 2'b10;
end

// Forward to Operand B:
if (RegWrite_MEM && (rd_MEM != 5'd0) && (rd_MEM == rs2_EX)) begin
    ForwardB = 2'b10;
end
```

### Hazard Condition 2: Forward from `MEM/WB` (2-Cycle Distance)
If the instruction in the WB stage is writing to a register (`RegWrite_WB`), destination is not `x0`, its destination matches, AND it is **not already forwarded by `EX/MEM`** (the most recent instruction always wins!):

```systemverilog
// Forward to Operand A:
if (RegWrite_WB && (rd_WB != 5'd0) && (rd_WB == rs1_EX) && 
    !(RegWrite_MEM && (rd_MEM != 5'd0) && (rd_MEM == rs1_EX))) begin
    ForwardA = 2'b01;
end

// Forward to Operand B:
if (RegWrite_WB && (rd_WB != 5'd0) && (rd_WB == rs2_EX) && 
    !(RegWrite_MEM && (rd_MEM != 5'd0) && (rd_MEM == rs2_EX))) begin
    ForwardB = 2'b01;
end
```

### Why the `rd != 0` check is Mandatory:
In RISC-V, register **`x0` is hardwired to constant `0`**. Any instruction that writes to `x0` (e.g. `addi x0, x0, 0`) has its write discarded. If we didn't check `rd != 0`, every NOP instruction would accidentally forward garbage zeros into active registers!

---

## 5. The One Hazard Forwarding CANNOT Solve: The Load-Use Hazard!

There is **one special case** where forwarding alone is physically impossible without a 1-cycle stall:

```assembly
lw   x1, 0(x2)        # Instruction 1: Loads data from RAM into x1
add  x3, x1, x4        # Instruction 2: Immediately uses x1!
```

Look at the physical timing:
* `lw` doesn't read data from RAM until the **end of the MEM stage (Cycle 4)**.
* `add` needs `x1` at the **beginning of the EX stage (Cycle 4)**!
* To forward data from the end of Cycle 4 to the beginning of Cycle 4 would require **traveling backwards in time**!

### The Solution for Load-Use:
The **Hazard Detection Unit** detects this specific collision, **stalls the CPU for exactly 1 clock cycle**, and then forwards the RAM data directly into the ALU on Cycle 5!

---

## 6. Key Takeaways

1. **Why `pipe_id_ex` must pass `rs1` and `rs2`:** Without `rs1_ex` and `rs2_ex`, the Forwarding Unit cannot compare `rd_mem == rs1_ex` and is blind to data hazards.
2. **Why `rd` travels through all registers:** The luggage tag `rd` must reach the WB stage so the Register File writes the final value to the correct destination register.
3. **Performance Impact:** Forwarding eliminates **over 90% of pipeline stalls**, allowing the processor to maintain an $IPC \approx 1.0$ at high clock frequencies.
