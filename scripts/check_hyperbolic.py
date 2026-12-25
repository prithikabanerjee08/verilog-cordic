"""Compare sinh/cosh outputs (hyper_sweep.txt) with exact values.
Only inputs marked in_range = 1 are counted."""
import math

FS = 2048                                   # 2048 = 1.0
rows = [tuple(map(int, l.split())) for l in open("hyper_sweep.txt") if l.strip()]
valid = [r for r in rows if r[3] == 1]

err_s, err_c = [], []
for k, s, c, _ in valid:
    t = k * (math.pi / 2) / 256             # 256 codes = 1.5708 rad
    err_s.append((abs(s - FS * math.sinh(t)), k))
    err_c.append((abs(c - FS * math.cosh(t)), k))

e = [v for v, _ in err_s + err_c]
print(f"Valid inputs      : codes {valid[0][0]} to {valid[-1][0]} ({len(valid)} of {len(rows)})")
print(f"Max error         : {max(e):.2f} LSB ({100*max(e)/FS:.3f}% of 1.0)")
print(f"Mean error        : {sum(e)/len(e):.2f} LSB")
print(f"RMS error         : {(sum(v*v for v in e)/len(e))**0.5:.2f} LSB")
print(f"Within 1 LSB      : {100*sum(v <= 1 for v in e)/len(e):.1f}% of outputs")
print(f"Within 2 LSB      : {100*sum(v <= 2 for v in e)/len(e):.1f}% of outputs")
print(f"Worst sinh at code: {max(err_s)[1]} | worst cosh at code: {max(err_c)[1]}")