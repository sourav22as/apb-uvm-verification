# APB RAM UVM Verification

UVM testbench for an APB slave RAM with 32-bit data and PSTRB byte enables.
Written in SystemVerilog and simulated on QuestaSim 10.7c.

> The base testbench was provided to me. I extended it. See [What I added](#what-i-added).

## DUT

`apb_ram` is a 64 x 32-bit RAM with an APB slave FSM (idle, setup, access, transfer).

- Byte-selective writes using PSTRB
- PSLVERR for out-of-range addresses
- Configurable wait states

## Testbench architecture

```
apb_test
 └── apb_env
      ├── apb_master_agent
      │    ├── sequencer ──(TLM)──> driver ──> apb_if ──> apb_ram (DUT)
      │    ├── monitor  <── apb_if
      │    └── coverage monitor <── monitor
      └── apb_scoreboard
           ├── <── driver   (writes: update ref_mem, byte-wise per PSTRB)
           └── <── monitor  (reads: compare against ref_mem)
```

| Component | Role |
|---|---|
| Sequence item | One APB transfer: address, write data, read data, strobe, direction |
| Driver | Drives the APB setup and access phases, waits for PREADY |
| Monitor | Passively captures completed transfers |
| Scoreboard | `ref_mem` golden model, checks every read |
| Coverage monitor | Functional coverage, sampled on every transfer |
| `apb_if` | Signals, modport, clocking block and SVA assertions |

## What I added

- PSTRB byte-enable support across the DUT, interface, sequence item, driver, scoreboard and coverage
- SVA assertions in `apb_if.sv`
- Tests: `apb_test_pstrb`, `apb_test_pstrb_verify`, `apb_test_multiple_write`, `apb_test_reset`
- PSTRB coverpoint and an address x direction cross
- Fix for the 32-bit overflow in the data-range bin bounds (all bins collapsed to `{[0:0]}`)

## Tests

| Test | What it does |
|---|---|
| `apb_test` | Random mixed reads and writes |
| `apb_test_wr` | Write-only traffic |
| `apb_test_rd` | Read-only traffic |
| `apb_test_raw` | Write then read back the same address |
| `apb_test_error` | Out-of-range addresses, checks PSLVERR |
| `apb_test_pstrb` | Random strobe patterns |
| `apb_test_pstrb_verify` | Full-word write, partial-strobe write, read back. Checks untouched bytes are retained |
| `apb_test_multiple_write` | <one-line description> |
| `apb_test_reset` | Pulses reset during a running write/read sequence |

## Assertions

Concurrent SVA assertions in `apb_if.sv` check APB protocol rules on every clock edge:

- PENABLE follows PSEL
- PSEL stays high until PREADY
- PADDR and PWDATA stay stable during a transfer
- PSLVERR is returned for out-of-range addresses
- PSTRB is never zero on a write

## Functional coverage

| Coverpoint | Bins |
|---|---|
| ADDRESS | 64, one per RAM address |
| WDATA / RDATA | 4 value ranges each |
| APB_TRANS | read, write |
| PSTRB | all bytes, upper half, lower half, each single byte |
| ADDRESS x APB_TRANS | every address read and written |

Result: **<your number>%** functional coverage, merged across all tests.

## How to run

Requirements: QuestaSim (tested on 10.7c). The `make` flow needs `make` and bash (Linux or WSL).

```
make compile                      # compile DUT and testbench with coverage
./run apb_test_pstrb_verify       # run one test in batch mode
./run regression                  # run every test in testfile, merge coverage, write reports
./run gui apb_test_wr             # run one test in the QuestaSim GUI
./run waves apb_test_wr           # view waveforms from a previous run
./run cov                         # open merged coverage in QuestaSim
```

`make run` does not compile. Run `make compile` first.

On Windows, after compiling: `.\run.bat <test_name>`

Logs, waveforms and coverage reports are written to `logs/` and `wlfs/`.

## Repo structure

```
DUT/        apb_ram.sv
TB/         UVM testbench (package, interface, agent, env, scoreboard, coverage, tests)
docs/       architecture and coverage slides, coverage screenshot
makefile    compile, run, regression, coverage merge
run         shell wrapper around make
run.bat     Windows wrapper
testfile    list of tests used by the regression
waves.do    waveform helper for QuestaSim
```
