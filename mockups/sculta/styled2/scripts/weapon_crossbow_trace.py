# Traces the wooden stock silhouette in style_ref/crossbow_ref3.jpg: wood mask, long axis, top/bottom outline per bin.
# Output: side outline in Sculta XY (x along the stock, 0 = front/grip end, -0.7 = butt; y = height).
import sys
import numpy as np
from PIL import Image

IMG = sys.argv[1] if len(sys.argv) > 1 else "style_ref/crossbow_ref3.jpg"
LEN = 0.70
img = np.asarray(Image.open(IMG).convert("RGB")).astype(float)
R, G, B = img[..., 0], img[..., 1], img[..., 2]
mask = (R > G + 18) & (R > B + 35) & (R > 60)
ys, xs = np.nonzero(mask)
pts = np.stack([xs, ys], 1).astype(float)
c = pts.mean(0)
w, v = np.linalg.eigh(np.cov((pts - c).T))
axis = v[:, np.argmax(w)]
perp = np.array([-axis[1], axis[0]])
t = (pts - c) @ axis
s = (pts - c) @ perp
# butt is the taller end (wide at the top right): the end with larger perpendicular spread is the butt
lo, hi = t.min(), t.max()
q = (hi - lo) * 0.1
if s[t > hi - q].std() < s[t < lo + q].std():
    axis, perp = -axis, -perp
    t, s = -t, -s
lo, hi = t.min(), t.max()
k = LEN / (hi - lo)
N = 16
top, bot = [], []
for i in range(N + 1):
    a = lo + (hi - lo) * i / N
    sel = (t >= a) & (t < a + (hi - lo) / N + 1e-9)
    if sel.any():
        x = -LEN + (a - lo) * k  # butt at -LEN, front at 0
        top.append((round(x, 3), round(s[sel].max() * k, 3)))
        bot.append((round(x, 3), round(s[sel].min() * k, 3)))
# centre the height so the stock's middle sits at y = 0
mid = (max(p[1] for p in top) + min(p[1] for p in bot)) / 2
print("top", [(x, round(y - mid, 3)) for x, y in top])
print("bot", [(x, round(y - mid, 3)) for x, y in bot])
