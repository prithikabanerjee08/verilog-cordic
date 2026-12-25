# CORDIC sin/cos and sinh/cosh in Verilog

Two iterative CORDIC cores and a small library of 9 arithmetic modules, written in Verilog and checked against Python.

## Results

| | sin/cos | sinh/cosh |
|---|---|---|
| Output value for 1.0 | 4096 | 2048 |
| Latency | 15 cycles | 17 cycles |
| Maximum error | 1.00 LSB (0.024%) | 0.79 LSB (0.039%) |
| RMS error | 0.39 LSB | 0.30 LSB |
| Outputs within 1 LSB | 100% | 100% |
| Inputs tested | all 256 | all 183 valid inputs |
| LUTs (iCE40, Yosys 0.72) | 427 | 402 |
| Flip-flops | 84 | 85 |

Accuracy comes from simulation and area from synthesis. The design has not been run on an FPGA board, and its maximum clock frequency has not been measured.

![Error of every tested output](docs/error_plot.png)

## How the cores work

- **Shift-and-add only:** each core reuses one stage for 14 iterations, with no multipliers.
- **Number format:** x, y and z are 18-bit signed registers. x and y keep guard bits, and z has 8 fraction bits.
- **Output:** results are rounded, then limited to 0 to 4095. cos(0) gives 4095, because 4096 does not fit in 12 bits.
- **done:** high for one clock cycle when the result is ready.
- **sinh/cosh:** starts at i = 1 and repeats iterations 4 and 13. `in_range` goes low for inputs above code 182 (about 1.117 rad), which cannot converge.

## Using a core

1. Set `angle_in`. 256 represents 90 degrees (1.5708 rad).
2. Hold `reset` high for one clock edge, then release it.
3. Read the outputs when `done` goes high. They hold until the next result.

## Module library

| Module | Built from |
|---|---|
| `full_adder` | gates |
| `adder_4bit` | `full_adder` |
| `twos_complement` | `adder_4bit` |
| `subtractor` | `twos_complement`, `adder_4bit` |
| `comparator_unsigned`, `comparator_signed` | `subtractor` |
| `counter_register_clk` | `adder_4bit` |
| `lookup_table` | case statement |
| `prime_comparator` | `lookup_table`, `comparator_unsigned`, `adder_4bit` |

The library does not use the `+` operator. The subtractor and comparators are tested for all 256 input pairs.

## Run the tests

You need Icarus Verilog and Python 3.

```
python scripts/run_all.py
```

For the error plot, also install matplotlib, then run:

```
python scripts/plot_errors.py
```

For the area numbers, with Yosys installed:

```
yosys -p "read_verilog rtl/cordic/cordic_sin_cos.v; proc -norom; synth_ice40 -top cordic_sin_cos; check; stat"
```

## Folders

| Folder | Contents |
|---|---|
| `rtl/library` | the 9 library modules |
| `rtl/cordic` | the two CORDIC cores |
| `tb` | testbenches |
| `scripts` | Python checks, plot and test runner |
| `docs` | report and error plot |

An AI assistant was used for code review, debugging and parts of the upgrade.
