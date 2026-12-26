# Finite state machine collection

**CircuitSage25 · Day 1 · Project 05/50** · [ECE-Engineering-Portfolio](https://github.com/CircuitSage25/ECE-Engineering-Portfolio)

Compare the sampling behavior of overlapping 101 detectors and verify two controllers with independent reference models.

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

## Verification and measured results

The bench exercises 30 alternating bits, three successive five-unit coins and every eight-bit stream with reset between streams. A software-style three-bit history checks matches. A modulo-ten schedule checks both lamps and a separate cash balance checks credit and sale pulses. Coverage must include all 12 reachable credit and coin code pairs.

```text
PASS 2339 cycles | 206 matches | 528 sales | 5 change | 12 credit/coin pairs
```

The first two 101 matches are sampled at 35 and 55 ns. The run detected 206 matches, 528 sales and five change events. No simultaneous greens occurred.

![Simulation waveform and Icarus run log](results/simulation.png)

The screenshot captures a selected interval from the Icarus VCD and the full-run console summary. The horizontal scale is simulation time. Bus values are hexadecimal. X denotes an unknown value before initialization.

| Check | Evidence |
|---|---|
| Icarus Verilog 12.0, self-checking RTL | [Run log](results/rtl.log) |
| Verilator 5.032, lint and independent RTL execution | [Run log](results/verilator.log) |
| Yosys 0.52, generic synthesis and structural checks | [Cell breakdown](results/synthesis.txt) |
| Icarus replay of the synthesized netlist | [Run log](results/netlist.log) |

As a negative control, [three deliberately faulty variants](results/faults.txt) each compiled and then triggered a testbench failure. Run `python3 scripts/faults.py` to repeat this check in temporary directories. The failures in that log are expected.

Each clean execution runs the same assertions and must produce the same summary. The [versioned summary](results/summary.txt) records all three runs. Generic cell statistics can include scope metadata. They do not measure device utilization, area, power or timing.

## Reproduce on Linux

Use Python 3.10+, GNU Make, a C++ compiler and Verilator 5 with timing support. On Ubuntu 24.04 or Debian 13, from the repository root, run

```sh
sudo apt-get update
sudo apt-get install -y make g++ python3 iverilog verilator yosys gtkwave
make sim                  # Icarus and VCD
make verify               # both simulators, synthesis, gate replay and docs
gtkwave build/trace.vcd   # optional graphical inspection
```

For a fresh screenshot, install Playwright in a Python virtual environment, run `python -m playwright install chromium` and use `make capture`. The script uses system Chromium if available. It refreshes the files under `results/`.

[RTL](rtl/design.v) contains the hardware. [Testbench](tb/bench.sv) holds the reference checks. [Scripts](scripts/) automate builds, documentation checks and trace rendering. Local outputs including `netlist.vcd` stay under ignored `build/`.

## Limits and next experiment

The junction illustrates sequencing with ideal ticks. It has no fault monitor, pedestrian mode or safety certification. Payment inputs are already synchronized. No board test was performed.

Prove eventual service and mutual exclusion formally, then implement configurable phase durations.

## Interview questions

Which suffix survives a match? Why does the Mealy waveform change before the corresponding Moore output?

## References and license

[Icarus documentation](https://steveicarus.github.io/iverilog/) · [Verilator guide](https://verilator.org/guide/latest/) · [Yosys documentation](https://yosyshq.readthedocs.io/projects/yosys/en/latest/) · [MIT](LICENSE)

Related project · [Verilog-Digital-Logic-Library](https://github.com/CircuitSage25/Verilog-Digital-Logic-Library)
