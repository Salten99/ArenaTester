# Traces a reference picture (white background) into Sculta text.
# usage: python -I <name>_trace.py  -> writes styled2/scripts/<name>.sculta
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
from skimage import measure

STYLE = 'C:/Users/samue/Desktop/ArenaGame/mockups/sculta/style_ref/'
OUT = 'C:/Users/samue/Desktop/ArenaGame/mockups/sculta/styled2/scripts/'
CFG = {
    'weapon_twin_khopesh': dict(ref='khopesh_ref.jpg', z0=-0.122, z1=0.628),
    'weapon_trident': dict(ref='trident_ref.jpg', z0=-0.70, z1=1.38),
    'weapon_battle_axe': dict(ref='battle_axe_ref.jpg', z0=-0.25, z1=0.84),
}
name = sys.argv[1]
cfg = CFG[name]

im = np.asarray(Image.open(STYLE + cfg['ref']).convert('RGB')).astype(int)
mask = (255 - im.min(axis=2)) > 60
mask = ndimage.binary_fill_holes(ndimage.binary_closing(mask, iterations=2))
lab, n = ndimage.label(mask)
big = np.argmax(ndimage.sum(mask, lab, range(1, n + 1))) + 1
mask = lab == big
rows = np.where(mask.any(axis=1))[0]
ytop, ybot = int(rows[0]), int(rows[-1])
H = ybot - ytop
s = (cfg['z1'] - cfg['z0']) / H  # metres per pixel


def span(y):
    xs = np.where(mask[y])[0]
    return xs[0], xs[-1]


centres = [(span(y)[0] + span(y)[1]) / 2 for y in range(ybot - int(0.2 * H), ybot + 1) if mask[y].any()]
xref = float(np.median(centres))


def wz(py):
    return cfg['z0'] + (ybot - py) * s


def wx(px):
    return (px - xref) * s


def hw(y):
    l, r = span(y)
    return (r - l) / 2 * s


def poly_from(sub, y_off):
    c = max(measure.find_contours(np.pad(sub, 1).astype(float), 0.5), key=len)
    c = measure.approximate_polygon(c, tolerance=1.2)
    pts = [(round(wx(p[1] - 1), 4), round(wz(p[0] - 1 + y_off), 4)) for p in c]
    if pts[0] == pts[-1]:
        pts = pts[:-1]
    return pts


def fmt(pts):
    return '[' + ', '.join(f'({x:.4f}, {z:.4f})' for x, z in pts) + ']'


def revolve_pts(y_a, y_b, step=10, minr=0.006):
    # bottom-up (r, z) half-width profile for revolve
    pts = []
    for y in range(y_b, y_a - 1, -step):
        if mask[y].any():
            pts.append((round(max(hw(y), minr), 4), round(wz(y), 4)))
    return pts


def fmtr(pts):
    return '[' + ', '.join(f'({r:.4f}, {z:.4f})' for r, z in pts) + ']'


out = []
if name == 'weapon_twin_khopesh':
    out.append('def bronze(m) = m | flat() | mat("bronze", color=(0.72, 0.42, 0.22), metallic=0.8, roughness=0.3)')
    out.append('def bronze_light(m) = m | flat() | mat("bronze_light", color=(0.85, 0.56, 0.32), metallic=0.8, roughness=0.3)')
    out.append('# whole side-view outline traced from khopesh_ref.jpg (grip, collar, pommel, neck, sickle)')
    # outline split by rows (measured from khopesh_ref.jpg): pommel flare, grip, ring collar, blade
    out.append('def leather(m) = m | flat() | mat("handle_leather", color=(0.16, 0.09, 0.05), roughness=0.9)')
    out.append('def wrap_band(m) = m | flat() | mat("handle_band", color=(0.24, 0.14, 0.08), roughness=0.9)')
    out.append(f'body = bronze(extrude2d({fmt(poly_from(mask[ytop:ybot - 133], ytop))}, -0.011, 0.011) | rot(90, 0, 0))')
    out.append(f'collar = bronze(extrude2d({fmt(poly_from(mask[ybot - 134:ybot - 110], ybot - 134))}, -0.011, 0.011) | rot(90, 0, 0))')
    out.append(f'pommel = bronze(extrude2d({fmt(poly_from(mask[ybot - 45:ybot + 1], ybot - 45))}, -0.011, 0.011) | rot(90, 0, 0))')
    gp = revolve_pts(ybot - 110, ybot - 46)
    out.append(f'grip = leather(revolve({fmtr(gp)}, segs=8))')
    gr = sum(r for r, _ in gp) / len(gp)
    bands = []
    for f in [0.2, 0.5, 0.8]:
        zc = cfg['z0'] + (ybot - (ybot - 110 + f * 64)) * s
        bands.append(f'cyl({gr + 0.004:.4f}, 0.008, segs=8) | align_z0({zc - 0.004:.4f})')
    out.append('wraps = wrap_band(union([' + ', '.join(bands) + ']))')
    # fluting: thin ridge down the middle of the blade, from the picture's run centres
    L, R = [], []
    for y in range(ytop, ybot + 1):
        if not mask[y].any():
            continue
        if wz(y) < 0.30 or (y - ytop) % 5:
            continue
        l, r = span(y)
        mid, half = (l + r) / 2, (r - l) / 2
        L.append((round(wx(mid - 0.12 * half), 4), round(wz(y), 4)))
        R.append((round(wx(mid + 0.12 * half), 4), round(wz(y), 4)))
    out.append(f'fluting = bronze_light(extrude2d({fmt(L + R[::-1])}, -0.016, 0.016) | rot(90, 0, 0))')
elif name == 'weapon_trident':
    shaft_hw = float(np.median([hw(y) for y in range(ybot - int(0.5 * H), ybot - int(0.12 * H)) if mask[y].any()]))
    head_end = max(y for y in range(ytop, ytop + int(0.4 * H)) if mask[y].any() and hw(y) > 1.4 * shaft_hw)
    b_start = min(y for y in range(ybot - int(0.15 * H), ybot) if mask[y].any() and hw(y) > 1.4 * shaft_hw)
    gem_y = max(range(ytop, head_end + 1), key=lambda y: hw(y) if mask[y].any() else 0)
    dark = (im[..., 0] < 140) & (im[..., 0] - im[..., 2] > 10) & (im.sum(axis=2) < 400) & mask
    bands, cur = [], []
    for y in range(head_end + 1, b_start):
        l, r = span(y)
        frac = dark[y, l:r + 1].mean() if r > l else 0
        if frac > 0.3:
            cur.append(y)
        elif cur:
            bands.append((cur[0], cur[-1])); cur = []
    if cur:
        bands.append((cur[0], cur[-1]))
    out.append('def gold(m) = m | flat() | mat("gold", color=(0.85, 0.66, 0.25), metallic=0.8, roughness=0.3)')
    out.append('def leather(m) = m | flat() | mat("handle_leather", color=(0.16, 0.09, 0.05), roughness=0.9)')
    out.append('def wrap_band(m) = m | flat() | mat("handle_band", color=(0.24, 0.14, 0.08), roughness=0.9)')
    out.append('def gem(m) = m | flat() | mat("gem_dark", color=(0.10, 0.18, 0.35), metallic=0.3, roughness=0.3)')
    out.append('# head (prongs, barbs, crossbar) traced from trident_ref.jpg')
    out.append(f'head = gold(extrude2d({fmt(poly_from(mask[ytop:head_end + 1], ytop))}, -0.02, 0.02) | rot(90, 0, 0))')
    out.append(f'gem_stone = gem(union([cone(0.03, 0.0, 0.03, segs=4) | move(0, 0, 0.015), cone(0.0, 0.03, 0.03, segs=4) | move(0, 0, -0.015)]) | rot(0, 0, 45) | move(0, -0.03, {wz(gem_y):.4f}))')
    out.append(f'shaft = gold(revolve({fmtr(revolve_pts(head_end + 1, b_start - 1))}, segs=8))')
    wraps = []
    for a, b in bands:
        za, zb = wz(b), wz(a)
        wraps.append(f'cyl({shaft_hw + 0.006:.4f}, {zb - za:.4f}, segs=8) | align_z0({za:.4f})')
    if wraps:
        out.append('wrap = leather(union([' + ', '.join(wraps) + ']))')
    out.append(f'butt = gold(extrude2d({fmt(poly_from(mask[b_start:ybot + 1], b_start))}, -0.012, 0.012) | rot(90, 0, 0))')
elif name == 'weapon_battle_axe':
    haft_hw = float(np.median([hw(y) for y in range(ytop + int(0.5 * H), ybot - int(0.12 * H)) if mask[y].any()]))
    head_end = max(y for y in range(ytop, ytop + int(0.5 * H)) if mask[y].any() and hw(y) > 1.8 * haft_hw)
    HH = head_end - ytop
    out.append('def steel(m) = m | flat() | mat("steel", color=(0.86, 0.88, 0.90), metallic=0.6, roughness=0.35)')
    out.append('def grey(m) = m | flat() | mat("grey_metal", color=(0.55, 0.57, 0.60), metallic=0.7, roughness=0.45)')
    out.append('def wood_dark(m) = m | flat() | mat("wood_dark", color=(0.28, 0.17, 0.10), roughness=0.8)')
    out.append('def iron(m) = m | flat() | mat("iron", color=(0.20, 0.20, 0.22), metallic=0.7, roughness=0.5)')
    out.append('# double-bit head traced from battle_axe_ref.jpg (crescents, hub)')
    out.append(f'blades = steel(extrude2d({fmt(poly_from(mask[ytop:head_end + 1], ytop))}, -0.016, 0.016) | rot(90, 0, 0))')
    out.append(f'rivets = grey(union([cyl(0.03, 0.04, segs=8, axis=y, at=(0, {d}, {wz(ytop + f * HH):.4f})) for d in [-0.05, 0.05] for f in [0.40, 0.56]]))')
    out.append(f'haft = wood_dark(revolve({fmtr(revolve_pts(head_end + 1, ybot - int(0.1 * H)))}, segs=8))')
    out.append(f'knob = iron(revolve({fmtr(revolve_pts(ybot - int(0.1 * H), ybot))}, segs=8))')

path = OUT + name + '.sculta'
open(path, 'w').write('\n'.join(out) + '\n')
print('wrote', path, 'scale', round(s, 5), 'xref', round(xref, 1), 'ytop', ytop, 'ybot', ybot)
