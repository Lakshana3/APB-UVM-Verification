# Verification plan

## DUT contract

32-bit data, 8-bit byte address, 8 aligned read/write words (0x00 through 0x1C). Reset clears all words. PSTRB selects four bytes; zero strobe is a no-op. PPROT is present but ignored. Each valid access stalls for (address / 4) mod 4 cycles. Invalid/unaligned requests complete with PSLVERR and do not modify any word. This is a DUT-specific policy, not a requirement of every APB peripheral.

## APB timing

| Phase | PSEL | PENABLE | PREADY | Meaning |
|---|---:|---:|---:|---|
| Idle | 0 | 0 | don't care | No request |
| Setup | 1 | 0 | ignored | Address and write controls valid |
| Access/stall | 1 | 1 | 0 | Hold controls |
| Access/complete | 1 | 1 | 1 | Sample data/error on rising clock |
| Next setup | 1 | 0 | ignored | Back-to-back transaction |

## Tests and evidence

| Requirement | Stimulus | Checker |
|---|---|---|
| Reset values | Read all 8 words immediately after reset | Scoreboard / vector expected data |
| Full write/read | Write then read each address | Reference model |
| Partial write | Baseline: all 16 masks at 0x0c; expanded: all 16 masks at every register with readback | Bit mask / byte-array prediction |
| Wait states | All valid addresses | Monitor count vs address-derived expectation |
| Error completion | Unaligned 0x01, out-of-range 0x20 and 0xff | Error flag and no state change |
| Back-to-back | Smoke bench holds PSEL while lowering PENABLE for new SETUP | Read data + wait checks |
| Random stress | 250 UVM random requests; 1040 independently generated smoke vectors | Scoreboard, assertions, functional coverage |
| Final memory audit | Read each word | Scoreboard |

Baseline UVM (19 December): 318 transactions expected; see expanded test count below. Smoke: 1108 vectors expected. A pass requires actual simulator execution, zero UVM errors/fatals, no protocol assertion failures, and correct scoreboard completion count. Record seed, simulator/version, coverage, transcript and waveform. Never substitute reference-model coverage for simulator-observed coverage.

## Not in scope

Multi-slave decode, APB5 user/wakeup signals, protection access enforcement, mid-transfer reset, faults/negative protocol injection, formal proofs, UVM RAL. These are suitable extension exercises.

## Expanded functional coverage closure (31 December 2026)

The original 318-transfer run reported on 19 December remains archived and unchanged.
The functional-coverage-only expansion recorded **679 completed bus transfers** per seed; the subsequent RTL code-coverage closure regression below expects 719.

| Requirement | Required unique bins | Directed stimulus |
|---|---:|---|
| Address class (each of 8 valid words, in-range unaligned, out-of-range) x read/write | 20 | Directed accesses to all classes |
| Each valid register x all 16 PSTRB masks | 128 | Baseline full write, inverted data with mask, readback |
| Wait count 0,1,2,3 x read/write | 8 | Access each aligned location in both directions |
| PSLVERR values | 2 | Valid/invalid accesses |

The monitor samples completed bus transactions. Native covergroups and explicit
bitmaps track the required crosses; the independent scoreboard checks error
response, wait counts and readback data. All legal words are audited after the
invalid requests before random writes can mask corruption. No coverage is
inferred from generated transactions.

CI builds once, runs seeds 42 and 20261231, checks exact transfer count,
native and explicit coverage closure, and retains separate logs/coverage
databases if generated. Holes are individually reported and fail regression.
Reset during a stalled transfer remains covered by the separate RTL corner test,
not this UVM coverage model. Protection enforcement, multi-slave decode and
RTL code coverage are not claimed. Results for this expanded regression must
come from actual simulation.

**Measured result:** both seeds achieved closure. See the [31 December regression evidence](../results/functional-coverage-2026-12-31.md).

## RTL code-coverage closure
The modern Verilator workflow collects RTL-only line/basic-block, branch and directional toggle points (minimum one hit), retaining all recorded design points in denominators, and compares point identities and merged counts across both seeds. The baseline missed seven input transitions. Targeted legal reads/writes with all eight PPROT values check the DUT's ignored-attribute contract and require all 16 PPROT × direction combinations. After known nonzero values are checked in all eight registers, reset is reasserted at idle and all eight zeroed registers are read back. The scoreboard requires 719 completions and two observed reset assertions. See [actual measured closure](../results/rtl-code-coverage-2026-12-31.md). The separate RTL stalled-transfer reset test remains unchanged.
