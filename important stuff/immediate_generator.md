| Format     | Instructions                                                                         | Immediate construction        |
| ---------- | ------------------------------------------------------------------------------------ | ----------------------------- |
| **I-type** | `ADDI`, `ANDI`, `ORI`, `XORI`, `SLTI`, `SLTIU`, `SLLI`, `SRLI`, `SRAI`, `LW`, `JALR` | `instr[31:20]`                |
| **S-type** | `SW`                                                                                 | `instr[31:25] + instr[11:7]`  |
| **B-type** | `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`                                           | scattered bits + implicit `0` |
| **U-type** | `LUI`, `AUIPC`                                                                       | `instr[31:12] + 12'b0`        |
| **J-type** | `JAL`                                                                                | scattered bits + implicit `0` |
