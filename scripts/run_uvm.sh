#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p results
seed="${SEED:-20261218}"
log="results/uvm_${seed}.log"
case "${1:-}" in
  questa)
    : "${UVM_HOME:?Set UVM_HOME to the installed Accellera UVM 1.2 root}"
    if [ ! -d work ]; then vlib work; fi
    vlog -sv +define+UVM_NO_DPI "+incdir+${UVM_HOME}/src" "${UVM_HOME}/src/uvm_pkg.sv" -f tb/files.f
    vsim -c -sv_seed "$seed" top -do 'run -all; quit -f' | tee "$log"
    ;;
  vcs)
    vcs -sverilog -ntb_opts uvm-1.2 -f tb/files.f -top top -o simv
    ./simv "+ntb_random_seed=$seed" | tee "$log"
    ;;
  xrun)
    xrun -64bit -uvm -sv -f tb/files.f -top top -svseed "$seed" | tee "$log"
    ;;
  *) echo "Usage: $0 {questa|vcs|xrun}"; exit 2;;
esac
# Reject incomplete runs and UVM reports with errors/fatals.
grep -Eq 'Observed 318 completed transactions' "$log"
grep -Eq 'UVM_ERROR[[:space:]]*:[[:space:]]*0([[:space:]]|$)' "$log"
grep -Eq 'UVM_FATAL[[:space:]]*:[[:space:]]*0([[:space:]]|$)' "$log"
if grep -Eqi 'PENABLE without PSEL|Setup must be followed by stable access|Controls changed during stall|Transfer must leave access phase|Read strobe nonzero|Error outside completion|Global simulation timeout' "$log"; then
  echo "Protocol or timeout failure"; exit 1
fi
echo "UVM regression pass criteria satisfied for seed $seed"
