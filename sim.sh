#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
iverilog -g2012 -s tb_alu32 -o build/tb rtl/alu32.v tb/tb_alu32.sv
vvp build/tb | tee build/test.log
python3 scripts/wave.py
