#!/usr/bin/env bash
set -e

# Always run from repository root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${ROOT_DIR}"

mkdir -p sim/cpu_top
echo "Compiling cpu_top..."
iverilog -g2012 -f scripts/files.f -o sim/cpu_top/cpu_top_sim

echo "Running simulation..."
if [ -z "$1" ]; then
    vvp sim/cpu_top/cpu_top_sim
else
    vvp sim/cpu_top/cpu_top_sim +HEX="$1"
fi
echo "Done!"
