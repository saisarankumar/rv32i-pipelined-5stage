@echo off
setlocal
:: Always run from repository root
set "SCRIPT_DIR=%~dp0"
cd /d "%SCRIPT_DIR%.."

set MODULE=cpu_top

if not exist "sim\%MODULE%" mkdir "sim\%MODULE%"

echo Compiling %MODULE%...
iverilog -g2012 -f scripts\files.f -o sim/%MODULE%/%MODULE%_sim
if %errorlevel% neq 0 (
    echo [ERROR] Compilation failed!
    exit /b %errorlevel%
)

echo Running simulation...
if "%~1"=="" (
    vvp sim/%MODULE%/%MODULE%_sim
) else (
    vvp sim/%MODULE%/%MODULE%_sim +HEX="%~1"
)

echo Done!
