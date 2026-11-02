@echo off
set MODULE=cpu_top

:: Create target simulation directory if it doesn't exist
if not exist "sim\%MODULE%" mkdir "sim\%MODULE%"

:: 1. Compile SystemVerilog RTL and Testbench using files.f
echo Compiling %MODULE%...
iverilog -g2012 -f files.f -o sim/%MODULE%/%MODULE%_sim
if %errorlevel% neq 0 (
    echo [ERROR] Compilation failed!
    exit /b %errorlevel%
)

:: 2. Execute simulation
echo Running simulation...
vvp sim/%MODULE%/%MODULE%_sim

echo Done!
