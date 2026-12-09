"""Proposed flat-stack layout (sheets parallel to the flow, stacked in y), aligned vs staggered. Schematic only, mm.
Usage: python3 render_flat_stack_layout.py figures/flat_stack_layout_proposed.png
"""
import sys
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Ellipse, Rectangle, FancyArrow

N, PITCH, LEN, THK, SEAL = 3, 12.5, 10.5, 6.0, 2.0   # sticks per sheet, pitch, stick length (x), thickness (y), seal length (mm)
SPACING, NSHEET = 10.0, 3                            # centre-to-centre sheet spacing (provisional), sheets
H = NSHEET*SPACING                                   # slip walls half a spacing outside the outer sheets
X0, X1 = -25.0, 65.0

fig, axs = plt.subplots(2, 1, figsize=(10, 8), constrained_layout=True)
for a, stag, name in zip(axs, [False, True], ["Aligned", "Staggered: middle sheet shifted half a pitch (6.25 mm) along the flow"]):
    a.add_patch(Rectangle((X0, 0), X1-X0, H, fc="#eaf2fb", ec="none"))
    for j in range(NSHEET):
        yc = SPACING*(j+0.5); dx = PITCH/2 if (stag and j == 1) else 0.0
        for i in range(N):
            xc = dx + PITCH*(i+0.5)
            a.add_patch(Ellipse((xc, yc), LEN, THK, fc="#c9a46a", ec="k", lw=0.7))
            if i < N-1:
                a.add_patch(Rectangle((xc+PITCH/2-SEAL/2, yc-1), SEAL, 2, fc="0.25", ec="none"))
        a.text(dx+PITCH*N+3, yc, f"sheet {j+1}", va="center", fontsize=8)
    for y in [0, H]:
        a.plot([X0, X1], [y, y], "k", lw=2)
    a.text(X1-2, H+0.8, "slip wall", ha="right", fontsize=8); a.text(X1-2, -2.2, "slip wall", ha="right", fontsize=8)
    for y in [SPACING*k for k in range(NSHEET+1)][1:-1] + [2.0, H-2.0]:
        a.add_patch(FancyArrow(X0+2, y, 9, 0, width=0.25, head_width=1.6, head_length=2, color="tab:blue"))
    a.text(X0+1, H-5.5, "inlet\n0.20 m/s", fontsize=8, color="tab:blue")
    a.set_xlim(X0, X1); a.set_ylim(-4, H+3); a.set_aspect("equal")
    a.set_ylabel("y (mm)"); a.set_title(name, fontsize=10)
axs[-1].set_xlabel("x (mm), flow direction")
fig.suptitle("PROPOSED flat stack (schematic, provisional dimensions): sheets lie parallel to the flow, stacked in y\nAir flows in the gaps between them and can pass through the sticks\n"
             f"{N} sticks per sheet ({N*PITCH:g} mm), stick 10.5 mm long x 6 mm thick, 2 mm seals\nSheet spacing {SPACING:g} mm centre to centre "
             f"(clear gap {SPACING-THK:g} mm at stick centres); sticks run in z (out of the page)", fontsize=9)
fig.savefig(sys.argv[1], dpi=150)
