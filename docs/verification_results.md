# Verification results

## Automated checks included

- Deterministic Python fixed-width arithmetic regression over 10,000 generated vectors in both wrap and saturation modes.
- Structural checks for arithmetic, control, overflow and directed-test features.
- Self-checking SystemVerilog simulation using Icarus Verilog.
- GitHub Actions workflow for Python checks and RTL simulation on pushes and pull requests.

## Evidence policy

Do not report RTL simulation as passed until the latest GitHub Actions Icarus job is green. The Python reference model is an independent algorithmic check, not an RTL simulation. No formal equivalence, property coverage, synthesis, timing, area, power or PPA numbers are claimed.

## Reproduction

    python3 scripts/reference_model.py
    python3 scripts/sanity_check.py
    make sim

Record tool versions, commit SHA, simulator logs, seeds and warnings when reporting external results.
