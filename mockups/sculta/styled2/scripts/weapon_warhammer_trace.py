# Traces style_ref/club_ref.jpg: silhouette mask, principal axis, half-width profile along the axis.
import sys
import numpy as np
from PIL import Image

IMG = sys.argv[1] if len(sys.argv) > 1 else "style_ref/warhammer_ref.jpg"
LEN = 0.68  # target length (butt to head top)
img = np.asarray(Image.open(IMG).convert("RGB")).astype(float)
bg = np.median(np.concatenate([img[:8].reshape(-1, 3), img[-8:].reshape(-1, 3)]), axis=0)
diff = np.sqrt(((img - bg) ** 2).sum(axis=2))
mask = diff > 60

ys, xs = np.nonzero(mask)
pts = np.stack([xs, ys], 1).astype(float)
c = pts.mean(0)
w, v = np.linalg.eigh(np.cov((pts - c).T))
axis = v[:, np.argmax(w)]
perp = np.array([-axis[1], axis[0]])
t = (pts - c) @ axis
s = (pts - c) @ perp
# knob is the thin end: compare widths near both ends
lo, hi = t.min(), t.max()
def width_at(a, b):
    sel = (t >= a) & (t < b)
    return (s[sel].max() - s[sel].min()) if sel.any() else 0
if width_at(lo, lo + 0.1 * (hi - lo)) > width_at(hi - 0.1 * (hi - lo), hi):
    axis, perp = -axis, -perp
    t, s = -t, -s
    lo, hi = t.min(), t.max()
px_len = hi - lo
k = LEN / px_len
print("axis", np.round(axis, 3), "px_len", round(px_len, 1), "scale m/px", round(k, 5))
N = 40
for i in range(N + 1):
    a = lo + (hi - lo) * i / N
    sel = (t >= a) & (t < a + (hi - lo) / N)
    if sel.any():
        half = (s[sel].max() - s[sel].min()) / 2 * k
        z = -0.2 + (a - lo) * k
        print(f"z={z:+.3f} r={half:.4f}")
# Head outline: for each across-head (s) bin, the along-axis extent (z) of the head pixels.
head = t >= (lo + (hi - lo) * 0.70)
sh = s[head]; th = t[head]
print("head across-s bins (x_m, z_bottom, z_top):")
M = 24
smin, smax = sh.min(), sh.max()
for i in range(M + 1):
    a = smin + (smax - smin) * i / M
    sel = (sh >= a) & (sh < a + (smax - smin) / M)
    if sel.any():
        zb = -0.2 + (th[sel].min() - lo) * k
        zt = -0.2 + (th[sel].max() - lo) * k
        print(f"x={(a - smin) * k + 0.0:+.3f} zb={zb:+.3f} zt={zt:+.3f}")
