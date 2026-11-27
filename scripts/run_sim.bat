@echo off
set MODULE=alu

:: Create target simulation directory if it doesn't exist
if not exist "sim\%MODULE%" mkdir "sim\%MODULE%"

:: 1. Compile SystemVerilog RTL and Testbench
echo Compiling %MODULE%...
iverilog -g2012 -o sim/%MODULE%/%MODULE%_sim rtl/%MODULE%.sv tb/%MODULE%_tb.sv
if %errorlevel% neq 0 (
    echo [ERROR] Compilation failed!
    exit /b %errorlevel%
)

:: 2. Execute simulation with native FST trace engine
echo Running simulation...
vvp sim/%MODULE%/%MODULE%_sim -fst

:: 3. Launch Native GTKWave
echo Opening waveforms in Native GTKWave...
gtkwave sim/%MODULE%/%MODULE%_waves.fst

echo Done!