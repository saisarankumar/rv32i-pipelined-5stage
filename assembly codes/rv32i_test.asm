.globl _start

.text
_start:
    # -------------------------------------------------------------
    # Test 1: Register initialization & immediate arithmetic
    # -------------------------------------------------------------
    addi x1, x0, 5        # x1 = loop counter / limit (N = 5)
    addi x2, x0, 0        # x2 = accumulator / sum (sum = 0)
    addi x3, x0, 1        # x3 = iterator (i = 1)
    addi x4, x0, 1        # x4 = step increment

loop:
    # -------------------------------------------------------------
    # Test 2: R-type addition & branching
    # -------------------------------------------------------------
    add  x2, x2, x3       # sum = sum + i
    add  x3, x3, x4       # i = i + 1
    blt  x3, x1, loop     # if i < 5, repeat
    beq  x3, x1, loop     # include i = 5 (sum should be 15 / 0x0F)

    # -------------------------------------------------------------
    # Test 3: Data Memory Store and Load
    # -------------------------------------------------------------
    # Store the accumulated result (15) into RAM address offset 0x40
    addi x5, x0, 0x40     # base address
    sw   x2, 0(x5)        # RAM[0x40] = 15 (0x0000000F)

    # Load the value back into another register to verify sw & lw
    lw   x6, 0(x5)        # x6 should equal 15

    # -------------------------------------------------------------
    # Test 4: R-type subtraction & Jump resolution
    # -------------------------------------------------------------
    sub  x7, x6, x2       # x7 = x6 - x2 (15 - 15 = 0)
    bne  x7, x0, fail     # If x7 != 0, memory read/write or sub failed

    # Test JAL
    jal  x8, pass         # Jump to pass label, write return address to x8

fail:
    # If a check fails, processor ends up here
    addi x10, x0, 0x1F     # Error code: 31 (fits in 12-bit immediate)
fail_loop:
    beq  x0, x0, fail_loop

pass:
    # SUCCESS: x10 will contain 0x2A (42)
    addi x10, x0, 0x2A     # Success code: 42 (fits in 12-bit immediate)
pass_loop:
    beq  x0, x0, pass_loop