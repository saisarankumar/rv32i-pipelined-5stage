# How to Run Programs on the RV32I Processor

This guide explains how to install the required simulation tools, run existing test programs, compile and run custom C programs, and generate custom `.hex` files from assembly using **RARS**.

---

## 0. Prerequisites & Tool Installation

### Required Tools (For Hardware Simulation)
To compile and simulate the SystemVerilog hardware modules:
* **Icarus Verilog (`iverilog`)**: Compiles SystemVerilog and executes simulation.
* **GTKWave (`gtkwave`)**: Waveform viewer for inspecting signals and timing.

#### On Ubuntu / WSL2 / Debian (Recommended)
```bash
sudo apt update
sudo apt install -y iverilog gtkwave build-essential
```

#### On Windows
1. Download the pre-built Icarus Verilog + GTKWave installer from [bleyer.org/icarus](https://bleyer.org/icarus/).
2. During installation, make sure to check **"Add executable folder(s) to user PATH"**.  
*(Alternatively via Chocolatey: `choco install iverilog gtkwave`)*

#### On macOS
```bash
brew install icarus-verilog gtkwave
```

### Optional Tools
* **(Optional) RISC-V GCC Toolchain (`gcc-riscv64-unknown-elf`):** Only needed if you want to compile bare-metal C code into `.hex` files from scratch. If you are just running the pre-assembled `.hex` files in `rtl/hex files/`, you do **not** need GCC.
  ```bash
  # Inside Ubuntu / WSL2:
  sudo apt install -y gcc-riscv64-unknown-elf binutils-riscv64-unknown-elf
  ```
* **(Optional) FPGA & EDA Tools (Vivado / Quartus / ModelSim):** If you are synthesizing the design for an FPGA board or using an EDA suite, you do not need Icarus Verilog. Directly import the SystemVerilog files in `rtl/` and `constraints/Common_xdc_file.xdc`.

---

## 1. File Placement Guide (Where to Put Your Files)

Use this quick-reference table to know where each file belongs:

| File Type | Recommended Directory | How to Use / Run |
|---|---|---|
| **Custom `.hex` machine code** | `programs/` or `rtl/hex files/` | Run directly: `scripts\run_cpu.bat "path/to/file.hex"` (Windows) or `bash scripts/run_cpu.sh "path/to/file.hex"` (Linux/WSL) |
| **C source code (`.c`)** | `programs/main.c` | Edit `programs/main.c`, then run `make` inside `programs/` |
| **Assembly code (`.asm`)** | `assembly codes/` | Open in RARS, assemble, and dump as `.hex` (see Section 4) |
| **Hardware modules (`.sv`)** | `rtl/` | Automatically picked up by `scripts/files.f` during compilation |
| **FPGA Pin Constraints (`.xdc`)** | `constraints/` | Import `Common_xdc_file.xdc` into Xilinx Vivado for synthesis & bitstream generation |

---

## 2. Quickstart: Running Existing Hex Programs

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

## 3. Compiling and Running Custom C Programs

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

## 4. Generating Custom Hex Files from Assembly Using RARS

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

## 5. Viewing Waveforms

After running any simulation, an execution waveform is generated at `sim/cpu_top/cpu_top_waves.vcd`.

To inspect every wire, register, and clock cycle:
```bash
gtkwave sim/cpu_top/cpu_top_waves.vcd
# Or on Linux:
make wave
```
