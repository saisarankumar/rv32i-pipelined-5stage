| Instruction | RegWrite | ALUSrc | ALUCtrl       | MemRead | MemWrite | MemToReg | Branch | Jump | ImmSel |
| ----------- | -------: | -----: | ------------- | ------: | -------: | -------: | -----: | ---: | ------ |
| R-type      |        1 |      0 | funct3/funct7 |       0 |        0 |        0 |      0 |    0 | —      |
| `ADDI`      |        1 |      1 | ADD           |       0 |        0 |        0 |      0 |    0 | I      |
| `ANDI`      |        1 |      1 | AND           |       0 |        0 |        0 |      0 |    0 | I      |
| `ORI`       |        1 |      1 | OR            |       0 |        0 |        0 |      0 |    0 | I      |
| `XORI`      |        1 |      1 | XOR           |       0 |        0 |        0 |      0 |    0 | I      |
| `SLTI`      |        1 |      1 | SLT           |       0 |        0 |        0 |      0 |    0 | I      |
| `SLTIU`     |        1 |      1 | SLTU          |       0 |        0 |        0 |      0 |    0 | I      |
| `SLLI`      |        1 |      1 | SLL           |       0 |        0 |        0 |      0 |    0 | I      |
| `SRLI`      |        1 |      1 | SRL           |       0 |        0 |        0 |      0 |    0 | I      |
| `SRAI`      |        1 |      1 | SRA           |       0 |        0 |        0 |      0 |    0 | I      |
| `LW`        |        1 |      1 | ADD           |       1 |        0 |        1 |      0 |    0 | I      |
| `SW`        |        0 |      1 | ADD           |       0 |        1 |        0 |      0 |    0 | S      |
| `BEQ`       |        0 |      0 | SUB           |       0 |        0 |        0 |      1 |    0 | B      | -----|
| `BNE`       |        0 |      0 | SUB           |       0 |        0 |        0 |      1 |    0 | B      | -----|
| `BLT`       |        0 |      0 | SLT           |       0 |        0 |        0 |      1 |    0 | B      | -----|---> Branches
| `BGE`       |        0 |      0 | SLT           |       0 |        0 |        0 |      1 |    0 | B      | -----|
| `BLTU`      |        0 |      0 | SLTU          |       0 |        0 |        0 |      1 |    0 | B      | -----|
| `BGEU`      |        0 |      0 | SLTU          |       0 |        0 |        0 |      1 |    0 | B      | -----|
| `JAL`       |        1 |      — | —             |       0 |        0 |        0 |      0 |    1 | J      |
| `JALR`      |        1 |      1 | ADD           |       0 |        0 |        0 |      0 |    1 | I      |
| `LUI`       |        1 |      — | —             |       0 |        0 |        0 |      0 |    0 | U      |
| `AUIPC`     |        1 |      — | ADD           |       0 |        0 |        0 |      0 |    0 | U      |

opcode division (consider line numbers): 3, 4-12, 13, 14, 15-20, 21, 22, 23, 24

Relevant(New) Information for Loads & Stores:
---------------------------------------------------------
| funct3 | Load (opcode 0000011)  | Store (opcode 0100011)    | R/I-type ALU (opcode 0110011/0010011)  |
| ------ | ---------------------- | ------------------------  | -------------------------------------- |
| 000    | LB  (sign-ext byte)    | SB                        | ADD / SUB (funct7 distinguishes)       |
| 001    | LH  (sign-ext half)    | SH                        | SLL                                    |
| 010    | LW                     | SW                        | SLT                                    |
| 011    | —                      | —                         | SLTU                                   |
| 100    | LBU (zero-ext byte)    | —                         | XOR                                    |
| 101    | LHU (zero-ext half)    | —                         | SRL / SRA (funct7 distinguishes)       |
| 110    | —                      | —                         | OR                                     |
| 111    | —                      | —                         | AND                                    |

Pending: Branch_cond, pc_target_adder, pc_mux (from claude)
