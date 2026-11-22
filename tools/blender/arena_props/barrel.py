"""Oak barrel with bronze hoops (and its broken staves: barrel_broken.py). Base at the origin, Z up.
Size kept from the old file: 0.162 x 0.17 wide, 0.21 tall (the game rescales it anyway)."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _props import export, hexc, is_broken, shade  # noqa: E402

OAK = hexc("8a5a32")
OAK2 = hexc("7e5030")
END = hexc("b08455")      # sawn end grain, the one light wood
BRONZE = hexc("c08a2e")
DARK = hexc("2a1c12")
H, MID, R0, R1 = 0.21, 0.105, 0.069, 0.081   # height, belly height, radius at the ends and at the belly
N = 12                                        # staves


def r_at(z):
    return R0 + (R1 - R0) * (1 - abs(z - MID) / MID)


def stave(i, top=1.0):
    """Stave i as two tilted boards meeting at the belly; top < 1 snaps the upper board short with a splinter."""
    a = 2 * math.pi * i / N
    tilt = math.atan2(R1 - R0, MID)
    w = 2 * math.pi * R1 / N * 0.98
    col = OAK if i % 2 else OAK2

    def f(b):
        for z0, z1, s in ((0.0, MID, 1), (MID, MID + (H - MID) * top, -1)):
            zc = (z0 + z1) / 2
            r = r_at(zc) - 0.004
            b.box((r * math.cos(a), r * math.sin(a), zc), (0.008, w, z1 - z0 + 0.002), col, rot=(0, s * tilt, a))
        if top < 1:
            z = MID + (H - MID) * top
            r = r_at(z) - 0.004
            b.cone((r * math.cos(a), r * math.sin(a), z), (r * math.cos(a), r * math.sin(a), z + 0.03 * (1.2 - top)),
                   w * 0.2, 3, END)
    return f


def hoop(z, a0=0.0, a1=2 * math.pi, segs=12):
    def f(b):
        r = r_at(z) + 0.002
        k = max(2, round(segs * (a1 - a0) / (2 * math.pi)))
        pts = [(r * math.cos(a0 + (a1 - a0) * t / k), r * math.sin(a0 + (a1 - a0) * t / k), z) for t in range(k + 1)]
        b.tube(pts, [0.0045] * len(pts), 4, BRONZE, cap=a1 - a0 < 6.2)
    return f


def lid(b):
    b.cyl((0, 0, H - 0.014), (0, 0, H - 0.006), R0 - 0.004, R0 - 0.004, 12, END)
    b.cyl((0.03, 0.0, H - 0.006), (0.03, 0.0, H - 0.002), 0.008, 0.008, 6, DARK)   # bung


def base(b):
    b.cyl((0, 0, 0.003), (0, 0, 0.012), R0 - 0.004, R0 - 0.004, 12, shade(END, 0.7))


HOOPS = (0.022, 0.07, 0.14, 0.188)


def whole():
    return [stave(i) for i in range(N)] + [hoop(z) for z in HOOPS] + [lid, base]


def broken():
    """Six pairs of staves, each keeping its own arcs of the hoops; some snapped short."""
    tops = (1.0, 0.55, 0.8, 1.0, 0.45, 0.7)
    out = []
    for g in range(6):
        parts = [stave(2 * g, tops[g]), stave(2 * g + 1, tops[g] if g % 2 else 1.0)]
        a0, a1 = 2 * math.pi * (2 * g - 0.5) / N, 2 * math.pi * (2 * g + 1.5) / N
        parts += [hoop(z, a0, a1) for z in HOOPS if z < MID + (H - MID) * tops[g] - 0.01]
        out.append(lambda b, parts=parts: [p(b) for p in parts])
    return out + [lid, base]


export("barrel", broken() if is_broken() else whole())
