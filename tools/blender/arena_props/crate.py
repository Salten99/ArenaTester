"""Slatted crate with corner posts, rope handles and a painted mark (and its broken planks: crate_broken.py).
Base at the origin, Z up. Size kept from the old file: 0.172 square, 0.16 tall."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _props import export, hexc, is_broken  # noqa: E402

PINE = hexc("a0703c")
PINE2 = hexc("8a5c30")
POST = hexc("5e3c20")
ROPE = hexc("c8b078")
PAINT = hexc("c8553a")    # terracotta red, the painted mark
INSIDE = hexc("2a1c12")
HW, H, T = 0.086, 0.16, 0.01   # half width, height, board thickness
SLATS = 3


def side_rot(k):
    return (0, 0, k * math.pi / 2)


def slat(k, j, cut=1.0):
    """Slat j on side k (k=0: +x face). cut < 1 snaps it short with a splinter."""
    a = k * math.pi / 2
    n, t = (math.cos(a), math.sin(a)), (-math.sin(a), math.cos(a))
    h = (H - 0.012) / SLATS
    z = 0.006 + h * (j + 0.5)
    col = PAINT if (j == 1 and k in (0, 2)) else (PINE if (j + k) % 2 else PINE2)
    L = (2 * HW - 0.02) * cut
    off = (2 * HW - 0.02) * (1 - cut) / 2

    def f(b):
        c = (n[0] * (HW - T / 2) + t[0] * off, n[1] * (HW - T / 2) + t[1] * off, z)
        b.box(c, (T, L, h * 0.82), col, rot=side_rot(k))
        if cut < 1:
            e = (c[0] - t[0] * L / 2, c[1] - t[1] * L / 2, z)
            b.cone(e, (e[0] - t[0] * 0.025, e[1] - t[1] * 0.025, z + 0.004), h * 0.25, 3, PINE)
    return f


def post(k, top=1.0):
    def f(b):
        a = k * math.pi / 2 + math.pi / 4
        r = (HW - 0.008) * math.sqrt(2)
        b.box((r * math.cos(a), r * math.sin(a), H * top / 2), (0.017, 0.017, H * top), POST, rot=(0, 0, a))
    return f


def handle(k):
    def f(b):
        a = k * math.pi / 2
        n, t = (math.cos(a), math.sin(a)), (-math.sin(a), math.cos(a))
        pts = []
        for i in range(7):
            u = math.pi * i / 6
            s, d = math.cos(u) * 0.03, math.sin(u) * 0.009
            pts.append((n[0] * (HW + d) + t[0] * s, n[1] * (HW + d) + t[1] * s, H * 0.72 - math.sin(u) * 0.01))
        b.tube(pts, [0.004] * len(pts), 4, ROPE)
    return f


def top(half=None):
    def f(b):
        for i in range(4):
            if half is not None and i // 2 != half:
                continue
            y = -HW + 0.008 + (2 * HW - 0.016) * (i + 0.5) / 4
            b.box((0, y, H - T / 2), (2 * HW - 0.004, (2 * HW - 0.016) / 4 * 0.85, T), PINE if i % 2 else PINE2)
    return f


def inside(b):
    b.box((0, 0, H / 2), (2 * HW - 2 * T, 2 * HW - 2 * T, H - 0.004), INSIDE)


def bottom(b):
    b.box((0, 0, 0.004), (2 * HW - 0.01, 2 * HW - 0.01, 0.008), INSIDE)


def whole():
    return ([slat(k, j) for k in range(4) for j in range(SLATS)] + [post(k) for k in range(4)]
            + [handle(1), handle(3), top(), inside])


def group(*parts):
    return lambda b: [p(b) for p in parts]


def broken():
    """Each side splits into a post with its low slats and a loose snapped top slat; the lid in two halves."""
    out = []
    for k in range(4):
        low = [slat(k, 0), slat(k, 1, 0.6 if k % 2 else 1.0), post(k, 1.0 if k % 2 == 0 else 0.7)]
        if k in (1, 3):
            low.append(handle(k))
        out.append(group(*low))
        out.append(slat(k, 2, 0.55 + 0.1 * k))
    return out + [top(0), top(1), bottom]


export("crate", broken() if is_broken() else whole())
