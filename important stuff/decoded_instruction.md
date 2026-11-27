Bit:      31 ......... 25 | 24 ... 20   | 19 ... 15   | 14 ... 12   | 11 ....... 7  | 6 ......... 0
R-type:   [    funct7   ] | [   rs2   ] | [   rs1   ] | [ funct3  ] | [    rd     ] | [   opcode  ]
I-type:   [     immediate[11:0]       ] | [   rs1   ] | [ funct3  ] | [    rd     ] | [   opcode  ]
S-type:   [imm[11:5]    ] | [   rs2   ] | [   rs1   ] | [ funct3  ] | [imm[4:0]   ] | [   opcode  ]
B-type:   [imm[12|10:5] ] | [   rs2   ] | [   rs1   ] | [ funct3  ] | [imm[4:1|11]] | [   opcode  ]
U-type:   [               immediate[31:12]                        ] | [    rd     ] | [   opcode  ]
J-type:   [           imm[20 | 10:1 | 11 | 19:12]                 ] | [    rd     ] | [   opcode  ]

----------------------------------------------------------------------------------------------------

opcode ──► main_decoder ──► ALUOp (2 bits)  ──┐
                                              ├──► alu_decoder ──► alu_ctrl
funct3/funct7 ────────────────────────────────┘

--------------------------------------------------------------
|   Main decoder is just other name of instruction decoder   |
--------------------------------------------------------------