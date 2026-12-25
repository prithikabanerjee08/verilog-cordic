"""Plot the error of both CORDIC cores and save it as error_plot.png.
Needs cordic_sweep.txt and hyper_sweep.txt in the same folder."""
import math
import matplotlib.pyplot as plt

def read(name):
    return [tuple(map(int, l.split())) for l in open(name) if l.strip()]

circ = read("cordic_sweep.txt")
hyper = [r for r in read("hyper_sweep.txt") if r[3] == 1]
rad = math.pi / 512                          # one input code in radians

deg = [r[0] * 90 / 256 for r in circ]
sin_err = [r[1] - 4096 * math.sin(r[0] * rad) for r in circ]
cos_err = [r[2] - 4096 * math.cos(r[0] * rad) for r in circ]

t = [r[0] * rad for r in hyper]
sinh_err = [r[1] - 2048 * math.sinh(r[0] * rad) for r in hyper]
cosh_err = [r[2] - 2048 * math.cosh(r[0] * rad) for r in hyper]

fig, (a, b) = plt.subplots(2, 1, figsize=(9, 7.5))
panels = [(a, deg, sin_err, cos_err, "sin", "cos",
           "sin/cos: 1 LSB = 1/4096", "Angle (degrees)"),
          (b, t, sinh_err, cosh_err, "sinh", "cosh",
           "sinh/cosh: 1 LSB = 1/2048", "Input (radians)")]
for ax, xs, e1, e2, n1, n2, title, xlabel in panels:
    ax.axhline(0, color="#898781", linewidth=1)
    for limit in (-1, 1):
        ax.axhline(limit, color="#898781", linewidth=1, linestyle="--")
    ax.scatter(xs, e1, s=26, marker="o", color="#2a78d6", edgecolors="white", linewidths=0.6, label=n1)
    ax.scatter(xs, e2, s=28, marker="^", color="#eb6834", edgecolors="white", linewidths=0.6, label=n2)
    ax.set_ylim(-1.3, 1.3)
    ax.set_title(title, loc="left", fontweight="bold")
    ax.set_xlabel(xlabel)
    ax.set_ylabel("Error (LSB)")
    ax.grid(axis="y", color="#e1e0d9", linewidth=0.6)
    ax.set_axisbelow(True)
    ax.spines[["top", "right"]].set_visible(False)
    ax.legend(loc="lower right", bbox_to_anchor=(1, 1), ncol=2, frameon=False)

fig.tight_layout()
fig.savefig("error_plot.png", dpi=150)
print("Saved error_plot.png")