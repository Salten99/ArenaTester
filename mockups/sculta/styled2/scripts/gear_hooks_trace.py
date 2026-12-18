# Traces style_ref/hooks_ref.jpg (upper sword) into styled2/scripts/gear_hooks.sculta.
# Blade and crescent guard come from the silhouette above the black grip; the grip and spike pommel are measured from the dark wrap.
import sys, os
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from trace_lib import trace, fmt
from PIL import Image
from scipy import ndimage as ndi
REF = 'C:/Users/samue/Desktop/ArenaGame/mockups/sculta/style_ref/hooks_ref.jpg'
OUT = 'C:/Users/samue/Desktop/ArenaGame/mockups/sculta/styled2/scripts/gear_hooks.sculta'
Z0, Z1 = -0.17, 0.498  # pommel spike tip to hook top, the round-2 length
pts, ctx = trace(REF, thr=245, bright_bg=False, pick_how='top', tip='top', z0=Z0, z1=Z1, z_cut=-0.042)
gray, m, c, R, d, smin, k = ctx['gray'], ctx['m'], ctx['c'], ctx['R'], ctx['d'], ctx['smin'], ctx['k']
rows, cols = np.nonzero(m)
S = (np.stack([cols, -rows], 1) - c) @ d
# dark wrap: the black part of the picture inside the silhouette
dark = ndi.binary_fill_holes((gray < 90) & m)
lab, n = ndi.label(dark)
sz = ndi.sum(dark, lab, range(1, n + 1))
dark = lab == (int(np.argmax(sz)) + 1)
dr, dc = np.nonzero(dark)
DS = (np.stack([dc, -dr], 1) - c) @ d
Q = (np.stack([dc, -dr], 1) - c) @ R.T
gs_lo, gs_hi = DS.min(), DS.max()
zlo = Z0 + k * (gs_lo - smin)
zhi = Z0 + k * (gs_hi - smin)
# half width of the wrap at its bottom and top quarter
bins = np.linspace(gs_lo, gs_hi, 5)
hw = []
for a, b in zip(bins[:-1], bins[1:]):
    sel = (DS >= a) & (DS <= b)
    hw.append(k * (Q[sel, 0].max() - Q[sel, 0].min()) / 2 if sel.any() else 0.02)
r_lo, r_hi = hw[0], hw[-1]
blade_pts = pts
print('k', round(k, 5), 'zlo', round(zlo, 3), 'zhi', round(zhi, 3), 'r', round(r_lo, 4), round(r_hi, 4), 'blade pts', len(blade_pts), 'total', len(pts))
text = f'''def steel(m) = m | flat() | mat("steel", color=(0.86, 0.88, 0.90), metallic=0.6, roughness=0.35)
def iron(m) = m | flat() | mat("iron", color=(0.20, 0.20, 0.22), metallic=0.7, roughness=0.5)
def black(m) = m | flat() | mat("black_wrap", color=(0.08, 0.08, 0.09), roughness=0.9)
# blade and crescent guard: traced from style_ref/hooks_ref.jpg (points are (width, length) in metres)
blade = steel(extrude2d({fmt(blade_pts)}, -0.005, 0.005) | rot(90, 0, 0))
# black wrapped grip, measured from the picture
grip = black(cone({r_lo:.4f}, {r_hi:.4f}, {zhi - zlo:.4f}, segs=6) | rot(0, 0, 30) | align_z0({zlo:.4f}))
# spike pommel below the grip
pommel = iron(cone({r_lo:.4f}, 0.003, {zlo - Z0:.4f}, segs=6) | rot(180, 0, 0) | align_z0({Z0:.4f}))
'''
open(OUT, 'w').write(text)
print('wrote', OUT)
