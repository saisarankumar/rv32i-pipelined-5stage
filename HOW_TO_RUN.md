# How to Run Programs on the RV32I Processor

This guide explains how to run existing test programs, compile and run custom C programs, and generate custom `.hex` files from assembly using **RARS**.

---

## 1. Quickstart: Running Existing Hex Programs

The processor includes pre-assembled test programs in `rtl/hex files/`.

### On Windows
```cmd
# Run default test program (test_program4.hex)
scripts\run_cpu.bat

# Run any specific hex file
scripts\run_cpu.bat "rtl/hex files/test_program.hex"
scripts\run_cpu.bat "rtl/hex files/test_program2.hex"
scripts\run_cpu.bat "programs/program.hex"
```

### On Linux / WSL / macOS
```bash
# Using Makefile
make sim HEX="rtl/hex files/test_program.hex"

# Or using the shell script
bash scripts/run_cpu.sh "rtl/hex files/test_program.hex"
```

---

## 2. Compiling and Running Custom C Programs

The `programs/` folder contains a bare-metal C environment configured for this RV32I core.

### Step 1: Write your C code
Edit `programs/main.c`. Write standard C functions, loops, and logic.

### Step 2: Compile to `.hex` (Inside Linux / WSL)
```bash
cd programs
make
```
This automatically:
1. Compiles with `riscv64-unknown-elf-gcc -march=rv32i -mabi=ilp32 -O2 -nostdlib`
2. Links with `programs/crt0.s` (sets stack pointer) and `programs/linker.ld`
3. Converts the binary to `program.hex` using `programs/bin2hex.py`
4. Generates a disassembly listing in `program.asm`

### Step 3: Run the compiled C code on the processor
```bash
cd ..
bash scripts/run_cpu.sh "programs/program.hex"
# Or on Windows:
scripts\run_cpu.bat "programs/program.hex"
```

The return value of your C `main()` function will be printed in register **`x10` (`a0`)** and **`x15`**.

---

## 3. Generating Custom Hex Files from Assembly Using RARS

If you write custom RISC-V assembly code, you can convert it into `.hex` files using **[RARS (RISC-V Assembler and Runtime Simulator)](https://github.com/TheThirdOne/rars)**:

1. **Open RARS:** Run `java -jar rars.jar`
2. **Open your Assembly File:** `File` $\rightarrow$ `Open` $\rightarrow$ select your `.asm` file (e.g. from `assembly codes/`).
3. **Assemble the Code:** Press **F3** (or click `Run` $\rightarrow$ `Assemble`).
4. **Dump Hex Memory:**
   * Click `File` $\rightarrow$ `Dump Memory...`
   * **Memory Segment:** Select `.text`
   * **Dump Format:** Select **`Hexadecimal Text`**
   * Click `Dump To File...` and save it as `my_program.hex`.
5. **Run on your Processor:**
   ```cmd
   scripts\run_cpu.bat "my_program.hex"
   ```

---

## 4. Viewing Waveforms

After running any simulation, an execution waveform is generated at `sim/cpu_top/cpu_top_waves.vcd`.

To inspect every wire, register, and clock cycle:
```bash
gtkwave sim/cpu_top/cpu_top_waves.vcd
# Or on Linux:
make wave
```
