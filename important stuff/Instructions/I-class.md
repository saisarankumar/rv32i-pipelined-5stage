| Instruction | `funct3` | `funct7`  |
| ----------- | -------- | --------- |
| ADDI        | `000`    | —         |
| SLTI        | `010`    | —         |
| SLTIU       | `011`    | —         |
| XORI        | `100`    | —         |
| ORI         | `110`    | —         |
| ANDI        | `111`    | —         |
| SLLI        | `001`    | `0000000` |
| SRLI        | `101`    | `0000000` |
| SRAI        | `101`    | `0100000` |

opcode = 0010011

    In general, We do not need funct7 and rs2, which instead are replaced by a constant required for immediate processes. Because
second register is not required for this class. But, we can see that there are funct7 for shift operations above. It's 
because only 5 bits (2^5 = 32) are enough to shift the 32 bits. The extra 7 bits are called funct7 field of I-class even
though they aren't actually. funct7 is sub-opcode for any class (since funct3 can't manage everything by itself).