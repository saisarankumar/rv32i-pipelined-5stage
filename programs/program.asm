
program.elf:     file format elf32-littleriscv


Disassembly of section .text:

00000000 <_start>:
   0:	00004137          	lui	x2,0x4
   4:	ffc10113          	addi	x2,x2,-4 # 3ffc <_end+0x3f7c>
   8:	070000ef          	jal	78 <main>
   c:	00050793          	mv	x15,x10

00000010 <hang>:
  10:	0000006f          	j	10 <hang>

00000014 <multiply>:
  14:	00050713          	mv	x14,x10
  18:	00000513          	li	x10,0
  1c:	02b05263          	blez	x11,40 <multiply+0x2c>
  20:	0015f793          	andi	x15,x11,1
  24:	40f007b3          	neg	x15,x15
  28:	00e7f7b3          	and	x15,x15,x14
  2c:	4015d593          	srai	x11,x11,0x1
  30:	00f50533          	add	x10,x10,x15
  34:	00171713          	slli	x14,x14,0x1
  38:	fe0594e3          	bnez	x11,20 <multiply+0xc>
  3c:	00008067          	ret
  40:	00008067          	ret

00000044 <fib>:
  44:	00050613          	mv	x12,x10
  48:	02a05463          	blez	x10,70 <fib+0x2c>
  4c:	00000713          	li	x14,0
  50:	00100793          	li	x15,1
  54:	00000693          	li	x13,0
  58:	00078513          	mv	x10,x15
  5c:	00170713          	addi	x14,x14,1
  60:	00d787b3          	add	x15,x15,x13
  64:	00050693          	mv	x13,x10
  68:	fee618e3          	bne	x12,x14,58 <fib+0x14>
  6c:	00008067          	ret
  70:	00000513          	li	x10,0
  74:	00008067          	ret

00000078 <main>:
  78:	08200513          	li	x10,130
  7c:	00008067          	ret
