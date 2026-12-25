"""Compile and run every test in the project.
Run from the project folder:  python scripts/run_all.py"""
import glob, os, subprocess, sys

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
os.makedirs("results", exist_ok=True)

LIBRARY = sorted(glob.glob("rtl/library/*.v"))
CORDIC = sorted(glob.glob("rtl/cordic/*.v"))

# testbench, design files, text that must appear in its output
TESTS = [
    ("tb/library/twos_complement_testbench.v", LIBRARY, "PASS"),
    ("tb/library/compare_testbench.v", LIBRARY, "errors"),
    ("tb/library/counter_register_clk_testbench.v", LIBRARY, "PASS"),
    ("tb/library/prime_comparator_testbench.v", LIBRARY, "PASS"),
    ("tb/cordic/cordic_sin_cos_testbench.v", CORDIC, "PASS"),
    ("tb/cordic/cordic_done_testbench.v", CORDIC, "PASS"),
    ("tb/cordic/tb_cordic_sweep.v", CORDIC, "Sweep done"),
    ("tb/cordic/tb_hyper_sweep.v", CORDIC, "PASS"),
]

failed = 0
for tb, design, expected in TESTS:
    name = os.path.splitext(os.path.basename(tb))[0]
    out = f"results/{name}.out"
    build = subprocess.run(["iverilog", "-Wall", "-s", name, "-o", out, *design, tb],
                           capture_output=True, text=True)
    if build.returncode != 0 or build.stderr.strip():
        print(f"[FAIL] {name}: compile errors or warnings\n{build.stdout}{build.stderr}")
        failed += 1
        continue
    text = subprocess.run(["vvp", out], capture_output=True, text=True).stdout
    ok = expected in text and "FAIL" not in text
    failed += not ok
    print(f"[{'PASS' if ok else 'FAIL'}] {name}")
    if not ok:
        print(text)

for script in ("check_cordic.py", "check_hyperbolic.py"):
    print(f"\n=== {script} ===", flush=True)
    failed += subprocess.run([sys.executable, f"scripts/{script}"]).returncode != 0

print("\nALL TESTS PASSED" if failed == 0 else f"\n{failed} TEST(S) FAILED")
sys.exit(failed != 0)
