| Instruction | Opcode    | `funct3` |
| ----------- | --------- | -------- |
| JAL         | `1101111` | —        |
| JALR        | `1100111` | `000`    |
| LUI         | `0110111` | —        |
| AUIPC       | `0010111` | —        |

1. Future-Proofing (Leaving Room to Grow) =======> MAIN REASON
------------------------------------------------------
By forcing JALR to use only one specific combination of funct3 (000), the designers intentionally left the other 7 combinations (001 through 111) completely empty.

This means that under the JALR opcode space, there are 7 blank slots waiting to be used. If computer scientists in the future want to invent new types of register-based jumps, they don't need to steal a brand-new opcode. They can just use the existing JALR opcode and change the funct3 bits.

In fact, this is exactly what happened:
-> The Base Space: JALR uses funct3 = 000.
-> The "Zicfilss" Security Extension: A modern RISC-V security update uses funct3 = 100 under that exact same opcode to create  
   a special security jump instruction (SSPUSH).

2. Standardizing the Hardware Decoder
------------------------------------------------------
Inside a computer chip, the instruction decoder is a physical maze of logic gates. To keep this maze as small and fast as possible, hardware designers love consistency.

In RISC-V, every single I-type instruction has a funct3 field in bits 14:12.

-> Instead of making a special exception where the wires for bits 14:12 are ignored only when a JALR opcode appears, the 
   designers kept the wires exactly the same.
-> The hardware always routes bits 14:12 to the control unit, and the control unit simply expects to see 000 for a standard 
   jump. This uniform design makes the physical chip easier to build and debug.

3. Clear Assembly Error Checking
------------------------------------------------------
When you write assembly code, software tools (called assemblers) translate your text into binary numbers. Having a fixed funct3 value for JALR gives the assembler an easy way to check for errors. If the assembler processes a JALR instruction but notices that bits 14:12 are something other than 000 (and not a valid extension), it knows the code is corrupted or invalid and can stop it before it ever runs on a real chip.