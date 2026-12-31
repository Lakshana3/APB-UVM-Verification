# RTL code coverage — 31 December 2026

**Measured PASS after targeted closure** on both seeds 42 and 20261231.

- Simulator: Verilator 5.055 devel rev v5.054-720-gcc0cb5ce7 (mod), Accellera UVM 2020.3.1.
- Baseline: [run 52921915958](https://github.com/Lakshana3/APB-UVM-Verification/actions/runs/52921915958), tested commit `69136cbb0823555ea17d73eb4a751f2dc4d370d6`, [raw artifact](https://github.com/Lakshana3/APB-UVM-Verification/actions/runs/52921915958/artifacts/18311124126).
- Closure: [run 52922357379](https://github.com/Lakshana3/APB-UVM-Verification/actions/runs/52922357379), tested commit `b857b9b24af9b22bb9c2429a8f608726e47adeb8`, [raw artifact with per-point CSV, annotated RTL, databases and logs](https://github.com/Lakshana3/APB-UVM-Verification/actions/runs/52922357379/artifacts/18312221535).
- Artifact digest (closure): `sha256:d4fc216a1e32aec615705f8eec6f25534772aae7358304575a64bdb7a5a2be2b`; raw artifacts expire 14 January 2027.
- No changes to DUT RTL or historical results.

## Baseline measured results

### Coverage summary

Verilator instrumented line/basic-block, branch outcome and directional toggle points.
Hit threshold: at least one event. All recorded RTL points remain in denominators.

| Database | Line/basic block | Branch | Toggle |
|---|---:|---:|---:|
| coverage-42.dat | 15/15 (100.00%) | 13/13 (100.00%) | 683/690 (98.99%) |
| coverage-20261231.dat | 15/15 (100.00%) | 13/13 (100.00%) | 683/690 (98.99%) |
| Merged | 15/15 (100.00%) | 13/13 (100.00%) | 683/690 (98.99%) |

| RTL source (merged) | Line/basic block | Branch | Toggle |
|---|---:|---:|---:|
| rtl/apb_regbank.sv | 15/15 (100.00%) | 13/13 (100.00%) | 683/690 (98.99%) |

## Unhit points (merged)

| File | Line | Column | Type | Comment | Hierarchy |
|---|---:|---:|---|---|---|
| rtl/apb_regbank.sv | 5 | 21 | toggle | PRESETn:1->0 | top.dut |
| rtl/apb_regbank.sv | 9 | 21 | toggle | PPROT[0]:0->1 | top.dut |
| rtl/apb_regbank.sv | 9 | 21 | toggle | PPROT[0]:1->0 | top.dut |
| rtl/apb_regbank.sv | 9 | 21 | toggle | PPROT[1]:0->1 | top.dut |
| rtl/apb_regbank.sv | 9 | 21 | toggle | PPROT[1]:1->0 | top.dut |
| rtl/apb_regbank.sv | 9 | 21 | toggle | PPROT[2]:0->1 | top.dut |
| rtl/apb_regbank.sv | 9 | 21 | toggle | PPROT[2]:1->0 | top.dut |

No inferred statement/condition/MC/DC or code-coverage waiver is claimed.
Counts include reset/startup activity; parameters are those instantiated by the testbench.

## Targeted closure

The seven missed directional toggles were all controllable inputs: PRESETn falling edge and both transitions on PPROT[2:0]. The UVM driver now directs the eight PPROT values through legal reads/writes, the monitor publishes protection attributes, and an explicit 16-bin protection-direction cross is checked. The DUT is specified to ignore PPROT; the scoreboard checks correct data, wait length and response rather than claiming protection enforcement. A testbench-controlled reset is reasserted after populating and reading all eight registers, and the monitor informs the scoreboard to clear its reference model. The subsequent eight reads verify the reset state. The preexisting mid-stall reset RTL corner test is untouched.

## Final measured results

### Coverage summary

Verilator instrumented line/basic-block, branch outcome and directional toggle points.
Hit threshold: at least one event. All recorded RTL points remain in denominators.

| Database | Line/basic block | Branch | Toggle |
|---|---:|---:|---:|
| coverage-42.dat | 15/15 (100.00%) | 13/13 (100.00%) | 690/690 (100.00%) |
| coverage-20261231.dat | 15/15 (100.00%) | 13/13 (100.00%) | 690/690 (100.00%) |
| Merged | 15/15 (100.00%) | 13/13 (100.00%) | 690/690 (100.00%) |

| RTL source (merged) | Line/basic block | Branch | Toggle |
|---|---:|---:|---:|
| rtl/apb_regbank.sv | 15/15 (100.00%) | 13/13 (100.00%) | 690/690 (100.00%) |

## Unhit points (merged)

| File | Line | Column | Type | Comment | Hierarchy |
|---|---:|---:|---|---|---|
| None | | | | | |

No inferred statement/condition/MC/DC or code-coverage waiver is claimed.
Counts include reset/startup activity; parameters are those instantiated by the testbench.

Both seeds completed 719 transactions with 2 observed reset assertions, all native functional covergroups at 100.00%, original 158 explicit coverage bins plus 16/16 protection-direction bins, 0 UVM errors and 0 UVM fatals. Native coverage tool confirms 15/15 line/basic-block, 13/13 branch and 690/690 directional toggle points. Two UVM-library configuration warnings per seed (NO_DPI_USED, NO_VISIT_CHECK).

No coverage point was waived or removed. This is Verilator instrumented code-point coverage for the instantiated educational register bank, not independent statement/condition/MC/DC coverage, protection enforcement, or formal proof.
