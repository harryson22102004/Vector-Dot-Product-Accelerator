#!/usr/bin/env python3
"""Fast repository integrity checks; these do not replace HDL simulation."""
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
rtl = (ROOT / "rtl/vector_dot_product.sv").read_text()
tb = (ROOT / "tb/tb_vector_dot_product.sv").read_text()
checks = {
    "parameterized signed datapath": "parameter int DATA_WIDTH" in rtl and "parameter int VECTOR_LEN" in rtl,
    "full-width signed product": "2*DATA_WIDTH-1:0" in rtl and "product_ext = product" in rtl,
    "signed overflow detection": "overflow_now" in rtl and "accum_sum[ACC_WIDTH-1]" in rtl,
    "optional saturation": "selected_sum" in rtl and "saturate" in rtl,
    "one-cycle done pulse": "done <= 1'b0" in rtl and "done <= 1'b1" in rtl,
    "busy command rejection": "start && !busy" in rtl,
    "overflow directed tests": "run_case(1, 0)" in tb and "run_case(2, 1)" in tb,
    "reset-abort test": "asynchronous reset did not clear" in tb,
    "busy-start test": "if (busy) start = 1'b1" in tb,
}
for label, passed in checks.items():
    print(f"{'PASS' if passed else 'FAIL'}: {label}")
if not all(checks.values()):
    sys.exit(1)
subprocess.run([sys.executable, str(ROOT / "scripts/reference_model.py")], check=True)
print(f"PASS: {len(checks)} structural checks; Python model regression passed")
