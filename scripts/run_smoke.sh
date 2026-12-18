#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p results build
python3 scripts/generate_vectors.py
iverilog -g2012 -s tb_smoke -o build/smoke rtl/apb_regbank.sv smoke/tb_smoke.sv
vvp build/smoke | tee results/smoke.log
grep -q 'SMOKE PASS, 1108 transactions' results/smoke.log
