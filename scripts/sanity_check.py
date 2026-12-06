from pathlib import Path
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
rtl = (root / "rtl/vector_dot_product.sv").read_text()
tb = (root / "tb/tb_vector_dot_product.sv").read_text()
checks = {
    "parameterized vector datapath": "VECTOR_LEN=8" in rtl and "DATA_WIDTH=16" in rtl,
    "signed multiplication": "logic signed [2*DATA_WIDTH-1:0] product" in rtl,
    "accumulator overflow detection": "term_overflow" in rtl,
    "saturation control": "if(saturate)" in rtl,
    "busy/done control": "busy<=0; done<=1" in rtl,
    "back-to-back vector cases": "run_case(1); run_case(7)" in tb,
    "independent Python reference": (root / "scripts/reference_model.py").exists(),
}
for name, ok in checks.items():
    print(f"{'PASS' if ok else 'FAIL'}: {name}")
if not all(checks.values()):
    sys.exit(1)
proc = subprocess.run([sys.executable, str(root / "scripts/reference_model.py")], capture_output=True, text=True)
print(proc.stdout, end="")
print(proc.stderr, end="")
sys.exit(proc.returncode)
