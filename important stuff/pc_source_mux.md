                    ┌─────────────┐
   pc_plus4 ────────►             │
                    │             │
   pc_imm_sum ──────►  next_pc    ├──► pc.sv (next_pc input)
   (branch/JAL)      │   MUX      │
                    │             │
   jalr_target ─────►             │
   (alu.result       │             │
    with LSB=0)      └──────┬──────┘
                             │
                      PCSrc select logic