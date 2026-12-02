.global _start
.text

_start:
    # Test 1: Back-to-Back ALU Forwarding (MEM / WB -> EX)
    li   x1, 10
    li   x2, 20
    add  x3, x1, x2             # x1 fron WB, x2 from MEM
    sub  x4, x3, x1             # x3 from MEM

    # Test 2: Mixed Forwarding (MEM -> EX on rs1, WB -> EX on rs2)
    li   x5, 50
    li   x6, 12
    add  x7, x6, x5             # x6 from MEM, x5 from WB

    # Test 3: 3-Cycle-Apart Register File Bypass (WB -> ID)
    li   x8, 77
    nop
    nop
    addi x9, x8, 3              # x8 in WB while addi in ID

    # Test 4: Register x0 Forwarding Guard
    addi x0, x1, 99             # Computes 10 + 99 = 109, targets x0!
    add  x10, x0, x1            # x10 = 0 + 10 = 10 (must NOT forward 109!)

    # Test 5: Load-Use Stalls (rs1 and rs2) + Store
    li   x12, 0x100
    sw   x3, 0(x12)
    lw   x11, 0(x12)
    addi x13, x11, 5            # Load-Use Stall on rs1!
    lw   x14, 0(x12)
    add  x15, x1, x14           # Load-Use Stall on rs2!

    # Test 6: Control Hazard Flushes (Branch Taken, Untaken, JALR)
    beq  x1, x1, target1        # 10 == 10 -> TAKEN! Must flush next 2!
    addi x16, x0, 999           # Poison 1 (must stay 0)
    addi x17, x0, 999           # Poison 2 (must stay 0)

target1:
    beq  x1, x2, target1        # 10 != 20 -> UNTAKEN! Must NOT flush!
    addi x18, x0, 42

    la   x19, target2           # Tests AUIPC + ADDI!
    jalr x20, 0(x19)            # JALR! Must flush next 2, save PC+4 in x20
    addi x21, x0, 999           # Poison 3 (must stay 0)
    addi x22, x0, 999           # Poison 4 (must stay 0)

target2:
    li   x23, 0x80000000        # LEDs MMIO base
    sw   x15, 0(x23)            # Display 40 (0x0028) on LEDs!

halt:
    j    halt