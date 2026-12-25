"""Compare sin/cos outputs (cordic_sweep.txt) with exact values.
Usage: python check_cordic.py [full_scale]   (default 4096)"""
import math, sys

FS = int(sys.argv[1]) if len(sys.argv) > 1 else 4096
rows = [tuple(map(int, l.split())) for l in open("cordic_sweep.txt") if l.strip()]

err_s, err_c, rel_s = [], [], []
for k, s, c in rows:
    th = math.radians(k * 90 / 256)          # 256 codes = 90 degrees
    es = abs(s - FS * math.sin(th))
    ec = abs(c - FS * math.cos(th))
    err_s.append((es, k))
    err_c.append((ec, k))
    if k > 0:                                # sin(0) = 0, so no relative error there
        rel_s.append((100 * es / (FS * math.sin(th)), k))

e = [v for v, _ in err_s + err_c]
print(f"Angles tested     : {len(rows)}")
print(f"Max error         : {max(e):.2f} LSB ({100*max(e)/FS:.3f}% of full scale)")
print(f"Mean error        : {sum(e)/len(e):.2f} LSB")
print(f"RMS error         : {(sum(v*v for v in e)/len(e))**0.5:.2f} LSB")
print(f"Within 1 LSB      : {100*sum(v <= 1 for v in e)/len(e):.1f}% of outputs")
print(f"Within 2 LSB      : {100*sum(v <= 2 for v in e)/len(e):.1f}% of outputs")
ws, wc, wr = max(err_s), max(err_c), max(rel_s)
print(f"Worst sin error at: {ws[1]*90/256:.1f} deg | worst cos error at: {wc[1]*90/256:.1f} deg")
print(f"Largest sin error relative to its true value: {wr[0]:.2f}% at {wr[1]*90/256:.2f} deg")
