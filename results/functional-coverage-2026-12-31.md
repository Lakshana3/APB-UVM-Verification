# Expanded functional coverage regression — 31 December 2026

- Tested source commit: `0a64e96f88a60187b125ce08e58dc89c6494855b`
- Branch: `verification/functional-coverage-closure`
- Simulator: Verilator 5.055 devel rev v5.054-720-gcc0cb5ce7 (mod)
- Accellera UVM 2020.3.1, commit `78c06547a2a0a29b3dc9dcafae62b75b2ff61544`
- Seeds: 42 and 20261231 (same executable)
- [GitHub Actions run 52920474707](https://github.com/Lakshana3/APB-UVM-Verification/actions/runs/52920474707) — PASS
- Archived workflow artifact: [uvm-regression-log](https://github.com/Lakshana3/APB-UVM-Verification/actions/runs/52920474707/artifacts/18309929764) (14-day retention; expires 14 January 2027).
- Artifact SHA256: `11582e80f3cd8190227dd711b07084a9f6ea07b4f92ac4c2c05d8f6795ebdfc5`

Both seeds completed 679 scoreboard-observed bus transfers; all 20 address-class × direction, 128 register × strobe mask, 8 wait × direction and 2 response bins were covered.

Both seeds reported 100.00% for the native functional covergroups and closed all explicit required bins, with zero UVM errors/fatals.

## Simulator transcript excerpts

### Seed 42

```text
UVM_INFO tb/apb_pkg.sv(236) @ 20455000: uvm_test_top.env.cov [COVERAGE] Functional coverage=100.00% register-mask coverage=100.00%
UVM_INFO tb/apb_pkg.sv(237) @ 20455000: uvm_test_top.env.cov [COVERAGE_CLOSURE] address_direction=20/20 register_strobe=128/128 wait_direction=8/8 responses=2/2
UVM_INFO tb/apb_pkg.sv(187) @ 20455000: uvm_test_top.env.sb [SCOREBOARD] Observed 679 completed transactions
UVM_WARNING :    2
UVM_ERROR :    0
UVM_FATAL :    0
```

### Seed 20261231

```text
UVM_INFO tb/apb_pkg.sv(236) @ 20515000: uvm_test_top.env.cov [COVERAGE] Functional coverage=100.00% register-mask coverage=100.00%
UVM_INFO tb/apb_pkg.sv(237) @ 20515000: uvm_test_top.env.cov [COVERAGE_CLOSURE] address_direction=20/20 register_strobe=128/128 wait_direction=8/8 responses=2/2
UVM_INFO tb/apb_pkg.sv(187) @ 20515000: uvm_test_top.env.sb [SCOREBOARD] Observed 679 completed transactions
UVM_WARNING :    2
UVM_ERROR :    0
UVM_FATAL :    0
```

Each seed reported two UVM-library warnings: NO_DPI_USED and NO_VISIT_CHECK (DPI/name checking disabled). They are not design verification errors.

The coverage percentages refer to the defined functional model; they do not establish exhaustive behavior, RTL code coverage, formal proof, or verification of configurations outside this UVM testbench. The original 19 December results are preserved.
