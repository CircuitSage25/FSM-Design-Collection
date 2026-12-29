# Verilog finite state machines

[![Verilog RTL](assets/verilog.svg)](rtl/design.v) [![RTL and gate-level regression](https://github.com/CircuitSage25/FSM-Design-Collection/actions/workflows/verify.yml/badge.svg?branch=main)](https://github.com/CircuitSage25/FSM-Design-Collection/actions/workflows/verify.yml)

Explore overlapping sequence detection, traffic light sequencing and vending machine payments with three controllers on a shared clock.

[**Verilog RTL**](rtl/design.v) · [SystemVerilog testbench](tb/bench.sv) · [Required](#simulation-results-required) · [Observed](#simulation-results-observed) · [Run logs](results/summary.txt)

## 2,339 clock cycles checked

The stream `10101` should produce two matches. A detector that drops the final 1 after its first match misses the second.

## Simulation Results (Required)

The annotated reference below pairs the test requirements with the original simulation output.

The stream `10101` must yield two overlapping matches. The Mealy output leads the Moore output at each match.

![Annotated reference for Sequence, traffic and payment control](results/simulation.png)

## Simulation Results (Observed)

Native GTKWave 3.3.121 capture from the Icarus Verilog simulation. Marker times are in nanoseconds and bus values are hexadecimal.

**37 ns** · After the first matching edge at 35 ns, `moore=1` and `mealy=0`. The next matching edge is at 55 ns.

![GTKWave capture of Sequence, traffic and payment control](results/gtkwave.png)

<details>
<summary>Reopen this waveform in GTKWave</summary>

After installing the project dependencies and GTKWave, run `make verify` from the repository root. Open the generated trace with the saved signal layout and marker.

```sh
gtkwave -6 -r results/gtkwave.rc build/trace.vcd results/gtkwave.gtkw
```

</details>

## Architecture and operating rules

```mermaid
flowchart LR
  I[Serial input] --> M[Mealy prefix states]
  I --> Q[Moore match states]
  T[Phase timer] --> J[Junction states]
  J --> L[Two lamp banks]
  C[Coin code] --> A[Credit accumulator]
  A --> V[Vend and change]
```

The three blocks in `controllers` share a rising-edge clock and synchronous active-high reset.

- **Detector** — A Mealy output uses the prefix state and current input. Sample it immediately before the edge. The Moore output uses the matched state after that edge. Retaining the last 1 lets 10101 match twice. Reset masks the Mealy output immediately.
- **Junction** — Red, amber and green are 100, 010 and 001. Starting at all red, the north/south road gets three green ticks and one amber tick. One all-red tick precedes the same sequence for east/west. The ten-tick schedule repeats.
- **Vending** — Price is 15 units. Codes 0, 1 and 2 insert 0, 5 and 10 units. Code 3 is ignored. Credit is in multiples of five. A sale clears credit and pulses vend for one cycle. A total of 20 also pulses change for a five-unit return.

## How the testbench works

The bench exercises 30 alternating bits, three successive five-unit coins and every eight-bit stream with reset between streams. A software-style three-bit history checks matches. A modulo-ten schedule checks both lamps and a separate cash balance checks credit and sale pulses. Coverage must include all 12 reachable credit and coin code pairs.

```text
PASS 2339 cycles | 206 matches | 528 sales | 5 change | 12 credit/coin pairs
```

| Check | Recorded output |
|---|---|
| RTL simulation | [Icarus 12.0](results/rtl.log) · [Verilator 5.032](results/verilator.log) |
| Generic synthesis | [Yosys 0.52 cell counts](results/synthesis.txt) |
| Netlist simulation | [Icarus replay](results/netlist.log) |

**Fault injection** · The bench detected a missed overlap, a shortened green phase and a missing change pulse. The [fault log](results/faults.txt) shows the expected failures from these temporary copies. The unmodified design passed all three simulation runs.

## Run the tests

From the repository root on Linux, use `make sim` for an Icarus trace or `make verify` for the full regression, including fault injection. Open `build/trace.vcd` or `build/netlist.vcd` in GTKWave.

<details>
<summary><strong>Install dependencies and reproduce the annotated reference</strong></summary>

Use Python 3.10+, GNU Make, a C++ compiler and Verilator 5 with timing support. On Ubuntu 24.04 or Debian 13, from the repository root, run

```sh
sudo apt-get update
sudo apt-get install -y make g++ python3 iverilog verilator yosys gtkwave
make sim                  # Icarus and VCD
make verify               # both simulators, synthesis, netlist, faults and docs
gtkwave -6 -r results/gtkwave.rc build/trace.vcd results/gtkwave.gtkw
```

For a fresh annotated reference, install Playwright in a Python virtual environment, run `python -m playwright install chromium` and use `make capture`. The script uses system Chromium if available. It leaves the GTKWave capture unchanged.

[RTL](rtl/design.v) contains the hardware. [Testbench](tb/bench.sv) holds the reference checks. [Scripts](scripts/) automate builds, documentation checks and trace rendering. Local outputs including `netlist.vcd` stay under ignored `build/`.

GitHub language statistics cover the Verilog implementation. The SystemVerilog testbench and Python automation are included in the repository and excluded from the language breakdown.

</details>

## Limits and next experiment

The junction illustrates sequencing with ideal ticks. It has no fault monitor, pedestrian mode or safety certification. Payment inputs are already synchronized. The tests use simulation only.

Prove eventual service and mutual exclusion formally, then implement configurable phase durations. Generic cell counts can include scope metadata and do not establish physical area, power or timing.

## RTL and netlist comparison

`make verify` [compares the traces](scripts/compare.py) of all 7 monitored outputs from the first reset edge at 5 ns. It checks settled values and transition times, including X and Z bits, and reports the first difference. See `build/comparison.txt` for the interval checked. This covers the simulated inputs with zero gate delays.

## Interview questions

Which suffix survives a match? Why does the Mealy waveform change before the corresponding Moore output?

## References and license

[Icarus documentation](https://steveicarus.github.io/iverilog/) · [Verilator guide](https://verilator.org/guide/latest/) · [Yosys documentation](https://yosyshq.readthedocs.io/projects/yosys/en/latest/) · [MIT](LICENSE)

[Portfolio](https://github.com/CircuitSage25/ECE-Engineering-Portfolio) · [Digital logic results](https://github.com/CircuitSage25/ECE-Engineering-Portfolio/blob/main/DIGITAL_LOGIC_RESULTS.md) · [Verilog-Sequential-Circuits](https://github.com/CircuitSage25/Verilog-Sequential-Circuits)
