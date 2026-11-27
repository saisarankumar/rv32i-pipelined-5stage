CC = riscv64-unknown-elf-gcc
OBJCOPY = riscv64-unknown-elf-objcopy
OBJDUMP = riscv64-unknown-elf-objdump
PYTHON = python3

CFLAGS = -march=rv32i -mabi=ilp32 -O2 -nostdlib -ffreestanding -Wall
LDFLAGS = -T linker.ld -nostdlib

TARGET = program

all: $(TARGET).hex disasm

$(TARGET).elf: lab_demo.s linker.ld
	$(CC) $(CFLAGS) $(LDFLAGS) lab_demo.s -o $(TARGET).elf
	
$(TARGET).bin: $(TARGET).elf
	$(OBJCOPY) -O binary $(TARGET).elf $(TARGET).bin

$(TARGET).hex: $(TARGET).bin
	$(PYTHON) bin2hex.py $(TARGET).bin $(TARGET).hex

disasm: $(TARGET).elf
	$(OBJDUMP) -d -M numeric $(TARGET).elf > $(TARGET).asm

clean:
	rm -f $(TARGET).elf $(TARGET).bin $(TARGET).hex $(TARGET).asm
