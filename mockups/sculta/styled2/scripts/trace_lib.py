# Trace a reference picture into Sculta points (flat silhouette parts).
# Shared helpers for the *_trace.py scripts.
# Threshold the picture, keep one weapon, rotate so its long axis is vertical
# (tip up, butt down, rotation only, no mirroring), scale to the model's length, simplify the outline.
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
from skimage import measure

def silhouette(path, thr, bright_bg):
    gray = np.asarray(Image.open(path).convert('L')).astype(float)
    m = gray > thr if bright_bg else gray < thr
    m = ndi.binary_opening(m, iterations=1)
    return gray, ndi.binary_fill_holes(m)

def pick(m, how):
    lab, n = ndi.label(m)
    sizes = ndi.sum(m, lab, range(1, n + 1))
    big = [i + 1 for i in range(n) if sizes[i] > 2000]
    if how == 'top':
        means = [np.nonzero(lab == i)[0].mean() for i in big]
        k = big[int(np.argmin(means))]
    elif how == 'big':
        k = int(np.argmax(sizes)) + 1
    else:
        return m
    return lab == k

def frame(m, tip):
    rows, cols = np.nonzero(m)
    P = np.stack([cols, -rows], 1).astype(float)  # y up
    c = P.mean(0)
    w, v = np.linalg.eigh(np.cov((P - c).T))
    d = v[:, np.argmax(w)]
    if tip == 'top':
        i = rows.argmin()
        T = np.array([cols[i], -rows[i]], float)
    else:
        T = np.array([tip[1], -tip[0]], float)
    if np.dot(d, T - c) < 0:
        d = -d
    th = np.pi / 2 - np.arctan2(d[1], d[0])
    R = np.array([[np.cos(th), -np.sin(th)], [np.sin(th), np.cos(th)]])
    return c, R, d

def to_m(rc, c, R, smin, k, z0):
    P = np.stack([rc[:, 1], -rc[:, 0]], 1).astype(float)
    Q = (P - c) @ R.T
    return np.stack([k * Q[:, 0], z0 + k * (Q[:, 1] - smin)], 1)

def trace(path, thr, bright_bg, pick_how, tip, z0, z1, z_cut=None):
    gray, m = silhouette(path, thr, bright_bg)
    m = pick(m, pick_how)
    c, R, d = frame(m, tip)
    rows, cols = np.nonzero(m)
    S = (np.stack([cols, -rows], 1) - c) @ d
    smin, smax = S.min(), S.max()
    k = (z1 - z0) / (smax - smin)
    cut_s = smin if z_cut is None else smin + (z_cut - z0) / k
    gr, gc = np.mgrid[0:m.shape[0], 0:m.shape[1]]
    Sg = ((np.stack([gc.ravel(), -gr.ravel()], 1) - c) @ d).reshape(m.shape)
    region = m & (Sg >= cut_s)
    region = ndi.binary_fill_holes(pick(region, 'big'))
    cnt = max(measure.find_contours(np.pad(region, 1).astype(float), 0.5), key=len) - 1
    poly = measure.approximate_polygon(cnt, tolerance=1.2)
    if np.allclose(poly[0], poly[-1]):
        poly = poly[:-1]
    pts = to_m(poly, c, R, smin, k, z0)
    ctx = dict(gray=gray, m=m, c=c, R=R, d=d, smin=smin, k=k, z0=z0, cut_s=cut_s)
    return pts, ctx

def fmt(pts):
    return '[' + ', '.join('(%.4f, %.4f)' % (x, z) for x, z in pts) + ']'
