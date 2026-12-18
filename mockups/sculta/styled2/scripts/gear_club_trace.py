# Traces style_ref/club_ref.jpg: silhouette mask, principal axis, half-width profile along the axis.
import sys
import numpy as np
from PIL import Image

IMG = sys.argv[1] if len(sys.argv) > 1 else "style_ref/club_ref.jpg"
LEN = 0.82  # target length in metres (knob end to head top)
img = np.asarray(Image.open(IMG).convert("RGB")).astype(float)
bg = np.median(np.concatenate([img[:8].reshape(-1, 3), img[-8:].reshape(-1, 3)]), axis=0)
diff = np.sqrt(((img - bg) ** 2).sum(axis=2))
mask = diff > 45
mask[-60:, :] = mask[-60:, :] & False  # drop the cast shadow strip at the bottom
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
        z = -0.12 + (a - lo) * k
        print(f"z={z:+.3f} r={half:.4f}")
