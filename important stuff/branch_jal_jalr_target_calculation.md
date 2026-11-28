# Target Address Calculation: Why Branches/JAL Use a Dedicated Adder while JALR Uses the Main ALU

> **Reference:** *Computer Organization and Design: RISC-V Edition* by Patterson & Hennessy (Chapter 4: "The Processor", Sections 4.4 & 4.5, Figures 4.17, 4.21, and 4.51).

---

## 1. The Core Architectural Mystery

In the RISC-V datapath:
- **Branch instructions (`beq`, `bne`, `blt`, etc.)** and **`jal`** calculate their target address using a **dedicated branch target adder** (`PC + imm`).
- **`jalr`**, on the other hand, calculates its target address using the **main ALU** (`rs1 + imm`).

Why doesn't the main ALU compute all target addresses? Why is there a dedicated adder for `PC + imm`?

---

## 2. Structural Hazards: Why Branches Demand Two Arithmetic Units

Consider what must happen when a branch instruction (e.g., `beq x1, x2, loop_target`) executes in the **Execute (EX)** stage.

The CPU must perform **two distinct arithmetic operations simultaneously** in the exact same clock cycle ($T_{clk}$):

$$\text{Operation 1 (Condition Evaluation): } \text{zero} = (x_1 - x_2 == 0)$$

$$\text{Operation 2 (Target Address Calculation): } \text{target} = \text{PC} + \text{imm}$$

### The Hardware Bottleneck
A standard ALU contains a **single physical 32-bit adder/subtractor circuit**. It has two operand inputs ($A$ and $B$) and produces one result.

- If the ALU is busy subtracting $x_1 - x_2$ to evaluate whether the branch is taken, **it physically cannot add $\text{PC} + \text{imm}$ at the same time**.
- If we did not have a dedicated branch adder, evaluating a branch would take **two full clock cycles** in the Execute stage, stalling the pipeline and degrading CPI (Cycles Per Instruction).

Therefore, hardware architects add a dedicated hardware unit: the **PC Target Adder** (`pc_target_adder`):

```
                     ┌───────────────────────┐
      PC ───────────►│   PC Target Adder     │──────► Branch / JAL Target (PC + imm)
     imm ───────────►│     (Dedicated)       │
                     └───────────────────────┘

                     ┌───────────────────────┐
     rs1 ───────────►│       Main ALU        │──────► Condition Check / Arithmetic
     rs2 ───────────►│ (Busy subtracting     │        (zero flag, alu_lsb)
                     │     rs1 - rs2)        │
                     └───────────────────────┘
```

---

## 3. Why `jal` Reuses the Branch Target Adder

The `jal` (Jump and Link) instruction performs an unconditional jump:

$$\text{Target}_{\text{jal}} = \text{PC} + \text{imm}$$

Notice:
1. The mathematical operation ($\text{PC} + \text{imm}$) is **identical** to the branch target equation.
2. The dedicated `pc_target_adder` is already physically present on the chip for branches.
3. Therefore, `jal` simply feeds its immediate operand into the existing `pc_target_adder`. Zero additional hardware is required!

---

## 4. Why `jalr` Reuses the Main ALU

The `jalr` (Jump and Link Register) instruction calculates its target relative to a register:

$$\text{Target}_{\text{jalr}} = (\text{rs1} + \text{imm}) \ \& \ \sim 32\text{'d1}$$

Why can't `jalr` use the `pc_target_adder`?
- The dedicated branch adder's inputs are physically wired to **`PC`** and **`imm`**. It has no physical wiring or multiplexer to read from the register file (`rs1`).

Why CAN `jalr` use the main ALU?
1. **ALU Inputs are already wired:** The main ALU's operand inputs are already connected to:
   - Operand A = `rs1` (or `read_data1`)
   - Operand B = `imm` (via `ALUSrcB = 1`)
2. **The ALU is completely free:** Unlike a branch, `jalr` is an unconditional jump. It does not perform any condition check ($rs_1 == rs_2$).
3. **Hardware Reuse:** Instead of adding extra multiplexers to the `pc_target_adder` to route `rs1`, the CPU tells the main ALU to perform an `ADD` operation:
   $$\text{alu\_result} = \text{read\_data1} + \text{imm}$$
4. **LSB Clearing:** Per the RISC-V Unprivileged ISA specification, the least significant bit of the JALR target is forced to zero:
   $$\text{jalr\_target} = \{\text{alu\_result}[31:1], 1\text{'b0}\}$$

---

## 5. Architectural Comparison Summary

| Instruction | Target Address Equation | Unit Used | Why That Unit? |
| :--- | :--- | :--- | :--- |
| **Branch (`beq`, `bne`, etc.)** | $\text{PC} + \text{imm}$ | **Dedicated Branch Adder** | Main ALU is 100% occupied subtracting $rs_1 - rs_2$ to evaluate the branch condition. |
| **`jal`** | $\text{PC} + \text{imm}$ | **Dedicated Branch Adder** | Identical equation ($\text{PC} + \text{imm}$); reuses the branch adder for zero extra silicon area. |
| **`jalr`** | $(rs_1 + \text{imm}) \ \& \ \sim 1$ | **Main ALU** | Register-relative math ($rs_1 + \text{imm}$). ALU is idle (no condition check), so it performs the addition directly. |
