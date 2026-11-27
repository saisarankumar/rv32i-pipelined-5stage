
program.elf:     file format elf32-littleriscv


Disassembly of section .text:

00000000 <_start>:
   0:	80000437          	lui	x8,0x80000
   4:	800004b7          	lui	x9,0x80000
   8:	02048493          	addi	x9,x9,32 # 80000020 <_end+0x7fffff80>
   c:	000052b7          	lui	x5,0x5
  10:	5aa28293          	addi	x5,x5,1450 # 55aa <_end+0x550a>
  14:	00542023          	sw	x5,0(x8) # 80000000 <_end+0x7fffff60>
  18:	32335937          	lui	x18,0x32335
  1c:	65290913          	addi	x18,x18,1618 # 32335652 <_end+0x323355b2>
  20:	02c000ef          	jal	4c <send_word>
  24:	4b4f2937          	lui	x18,0x4b4f2
  28:	04990913          	addi	x18,x18,73 # 4b4f2049 <_end+0x4b4f1fa9>
  2c:	020000ef          	jal	4c <send_word>
  30:	000a1937          	lui	x18,0xa1
  34:	d2190913          	addi	x18,x18,-735 # a0d21 <_end+0xa0c81>
  38:	014000ef          	jal	4c <send_word>
  3c:	00700513          	li	x10,7
  40:	038000ef          	jal	78 <fib>
  44:	00a42023          	sw	x10,0(x8)

00000048 <halt>:
  48:	0000006f          	j	48 <halt>

0000004c <send_word>:
  4c:	00400f13          	li	x30,4

00000050 <send_byte_loop>:
  50:	0ff97593          	zext.b	x11,x18
  54:	02058063          	beqz	x11,74 <send_word_done>

00000058 <wait_tx>:
  58:	0004a303          	lw	x6,0(x9)
  5c:	00137313          	andi	x6,x6,1
  60:	fe031ce3          	bnez	x6,58 <wait_tx>
  64:	00b4a023          	sw	x11,0(x9)
  68:	00895913          	srli	x18,x18,0x8
  6c:	ffff0f13          	addi	x30,x30,-1
  70:	fe0f10e3          	bnez	x30,50 <send_byte_loop>

00000074 <send_word_done>:
  74:	00008067          	ret

00000078 <fib>:
  78:	00000393          	li	x7,0
  7c:	00100e13          	li	x28,1

00000080 <fib_loop>:
  80:	00050c63          	beqz	x10,98 <fib_done>
  84:	01c38eb3          	add	x29,x7,x28
  88:	000e0393          	mv	x7,x28
  8c:	000e8e13          	mv	x28,x29
  90:	fff50513          	addi	x10,x10,-1
  94:	fedff06f          	j	80 <fib_loop>

00000098 <fib_done>:
  98:	00038513          	mv	x10,x7
  9c:	00008067          	ret
