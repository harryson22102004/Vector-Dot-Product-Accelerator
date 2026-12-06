# Vector Dot-Product Accelerator — RTL Design and Verification

A parameterized signed MAC datapath computing a vector dot product over a sequenced, single-lane engine.

## Implemented
- Parameterized data width, vector length and accumulator width.
- Signed multiply-accumulate sequencing with one product per cycle.
- Signed overflow detection and optional saturation control.
- Directed SystemVerilog smoke test against a reference sum.
- Independent Python fixed-width arithmetic model with deterministic randomized cases.
- Structural checks and CI workflow.

## Layout
- `rtl/vector_dot_product.sv` — MAC datapath and controller.
- `tb/tb_vector_dot_product.sv` — directed RTL testbench.
- `scripts/reference_model.py` — independent integer model.
- `scripts/sanity_check.py` — structural checker.
- `docs/` — specification, verification plan and status.

## Run
```sh
python3 scripts/sanity_check.py
python3 scripts/reference_model.py
make sim
```
Install Icarus Verilog for `make sim`. Concurrent SVA properties are guarded by `ENABLE_SVA`.

## Architectural honesty
This is a single-lane sequential MAC engine, not a highly parallel production accelerator. It does not yet implement a streaming ready/valid input interface, register map, multiple parallel MAC lanes or a complete UVM environment. No RTL simulation, synthesis, timing, area, power or PPA numbers are claimed.
