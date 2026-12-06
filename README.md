# Parameterized Vector Dot-Product Accelerator

A cycle-sequenced signed multiply-accumulate (MAC) engine in SystemVerilog. The design accepts two unpacked input vectors, computes one product per active clock, and returns a fixed-width signed result with sticky overflow reporting and optional saturating arithmetic.

## Architecture

- **Datapath:** signed DATA_WIDTH × DATA_WIDTH multiplication, explicit sign extension, ACC_WIDTH accumulator.
- **Controller:** accepts start only while idle; ignores starts during execution; asserts busy during the operation and pulses done for one cycle after the final term.
- **Arithmetic:** two's-complement overflow detection on every accumulation step. saturate=0 wraps to ACC_WIDTH; saturate=1 clamps at the overflowing step.
- **Latency:** one command-acceptance edge followed by exactly VECTOR_LEN accumulation edges. One result per command; no pipelining.
- **Reset:** active-low asynchronous reset clears control, result and status. Reset during an operation aborts it.

## Repository map

- rtl/vector_dot_product.sv — synthesizable parameterized RTL.
- tb/tb_vector_dot_product.sv — self-checking regression for directed overflow, saturation, reset-abort, busy-start and randomized vectors.
- scripts/reference_model.py — independent fixed-width Python model.
- scripts/sanity_check.py — repository/feature integrity checks.
- docs/ — interface contract, verification plan and result status.

## Run locally

Install Icarus Verilog and Python 3.10+, then run:

    make test

Or run the independent model and RTL test separately:

    python3 scripts/reference_model.py
    make sim

GitHub Actions runs the Python checks and the Icarus RTL test on pushes and pull requests.

## Parameters and constraints

| Parameter | Default | Contract |
|---|---:|---|
| DATA_WIDTH | 16 | Signed input width, at least 1 |
| VECTOR_LEN | 8 | Element-pair count, at least 1 |
| ACC_WIDTH | 2*DATA_WIDTH+$clog2(VECTOR_LEN)+1 | At least 2*DATA_WIDTH |

The default accumulator is conservatively sized for the complete vector sum. The testbench deliberately uses a narrower 16-bit accumulator and 8-bit inputs to exercise wrap and saturation.

## Scope and limitations

This is a **single-lane sequential MAC**, not a multi-lane high-throughput accelerator. Operands are supplied as unpacked ports; there is no DMA, AXI interface, coefficient SRAM, streaming ready/valid protocol, clock gating or software register map. No synthesis, timing, area, power, FPGA-board or ASIC PPA result is claimed. Functional simulation is not formal proof.
