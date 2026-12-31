# APB4 Protocol Verification using UVM

M.E. VLSI Design second-semester UVM coursework (March 2024): SystemVerilog/UVM verification of an eight-register APB4 peripheral, covering read/write transactions, wait states, byte strobes and invalid addresses. Includes a separate non-UVM HDL smoke test and a deterministic Python reference-vector generator.

**Verification rerun (19 December 2026):** RTL smoke regression passed; class-based UVM regression passed with Verilator 5.055 and Accellera UVM 2020.3.1 (seed 42): 318 transactions; 100.00% defined functional coverage, zero UVM errors and zero UVM fatals. See [verified UVM results and CI log](results/uvm-pass-2026-12-19.md) and [RTL smoke evidence](results/rtl-smoke-2026-12-19.md). Functional coverage is limited to the defined covergroups, not exhaustive proof or code coverage.

## Architecture

```mermaid
flowchart LR
  S[Sequence] --> Q[Sequencer]
  Q --> D[Driver]
  D --> I[APB interface]
  I <--> RTL[Register-bank DUT]
  I --> M[Monitor]
  M --> SB[Scoreboard / reference memory]
  M --> C[Functional coverage]
  I --> A[Protocol assertions]
```

## Features

- Eight 32-bit registers, 8-bit byte addressing, selective writes via PSTRB.
- Zero to three wait cycles, error response for invalid or unaligned addresses.
- UVM sequence, driver, monitor, active/passive agent, scoreboard, coverage and assertions.
- Directed and randomized read/write transactions with readback.
- Separate 1108-vector smoke bench including consecutive transactions without idle gaps.
- Initial reset checks, bounded timeouts and repeatable seed.

## File layout

| File | Purpose |
|---|---|
| rtl/apb_regbank.sv | Synthesizable peripheral |
| tb/apb_if.sv | Bus signals and protocol assertions |
| tb/apb_pkg.sv | UVM transaction, sequence, components and test |
| tb/top.sv | Clock/reset, interface, DUT and UVM startup |
| tb/files.f | Compilation order |
| smoke/tb_smoke.sv | Non-UVM self-checking vector-driven bench |
| scripts/generate_vectors.py | Deterministic vector generator and reference-model check |
| scripts/run_smoke.sh | Icarus Verilog smoke runner |
| scripts/run_uvm.sh | Questa / VCS / Xcelium UVM runner |
| docs/verification-plan.md | DUT contract, test matrix, limitations |
| docs/learning-guide.md | Hands-on exercises and interview preparation |
| results/reference_summary.csv | Actual Python vector distribution (not RTL coverage) |
| tests/vectors.txt | Expected responses for smoke test |

## Reproduce

On Windows use WSL or Git Bash with the necessary tools installed. All commands run from the repository root.

### Python reference model (standard library only)

```sh
python3 scripts/generate_vectors.py
```

### HDL smoke test (free Icarus Verilog)

```sh
bash scripts/run_smoke.sh
```

Expected on a successful real simulation: `SMOKE PASS, 1108 transactions`. Open `results/smoke.vcd` in GTKWave. Generated simulator outputs are ignored by Git; save selected evidence intentionally.

### Full UVM regression

Requires a SystemVerilog simulator supporting UVM 1.2, constrained randomization, covergroups and concurrent assertions. A simulator supporting plain SystemVerilog alone is not sufficient.

```sh
# Questa with a local UVM 1.2 source installation
export UVM_HOME=/path/to/uvm-1.2
SEED=20261218 bash scripts/run_uvm.sh questa
# Or VCS / Xcelium with UVM support
SEED=20261218 bash scripts/run_uvm.sh vcs
SEED=20261218 bash scripts/run_uvm.sh xrun
```

Runner syntax assumes typical simulator installations; adapt to installed version and licenses. For limited free access, use an online UVM-capable simulator only if allowed by its terms and account requirements. Do not redistribute proprietary tools or UVM libraries.

## Results and limitations

GitHub Actions revalidation passed both the RTL smoke test and class-based UVM regression; see the linked results above. Review the verification plan and scope for test limitations.

## References

- [Arm AMBA APB Protocol Specification (IHI 0024)](https://documentation-service.arm.com/static/63fe2c1356ea36189d4e79f3)
- [Accellera UVM 1.2 User Guide](https://www.accellera.org/images/downloads/standards/uvm/uvm_users_guide_1.2.pdf)


## Additional RTL corner regression (19 December 2026)
Extra directed RTL regression passes reset asserted during a stalled write, reset readback of all eight registers, and byte-strobe write/read after recovery (12 completed transfers).
[Actual passing GitHub Actions run](https://github.com/Lakshana3/APB-UVM-Verification/actions/runs/50462814616). Tested commit `22c414bf4ac80b6db9f4e9c6a47e5beda9a70227`. The prior class-based UVM design/testbench source is unchanged.

## Expanded UVM functional coverage (31 December 2026)
Both seeds completed 679 scoreboard-observed bus transfers; all 20 address-class × direction, 128 register × strobe mask, 8 wait × direction and 2 response bins were covered. Both seeds (42 and 20261231) passed with 100.00% defined functional coverage, all required explicit bins hit, zero UVM errors and zero UVM fatals. See the [verified coverage report](results/functional-coverage-2026-12-31.md), [coverage plan](docs/verification-plan.md) and [actual CI run](https://github.com/Lakshana3/APB-UVM-Verification/actions/runs/52920474707). Coverage is scoped to the defined functional model; it is not RTL code coverage or exhaustive proof.

## RTL code coverage (31 December 2026)
Targeted protection-attribute and reset-readback tests closed all seven baseline toggle gaps. Both seeds now report **100.00% line/basic-block (15/15), branch (13/13), and directional toggle coverage (690/690)**, plus 100% defined functional coverage; 719 completed transactions and two observed reset assertions per seed, zero UVM errors/fatals. PPROT remains ignored by the DUT; verification does not claim protection enforcement. See [baseline and closure report](results/rtl-code-coverage-2026-12-31.md) and [actual closure CI run](https://github.com/Lakshana3/APB-UVM-Verification/actions/runs/52922357379).
