"""Two-wheeled Greek ox cart: plank bed with rails, spoked wheels on one axle, a long draught
pole to the front (-Y) ending in a yoke bar, a sack and amphora riding in the bed."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mathutils import Vector  # noqa: E402
from _common import BRONZE, SACK, TWINE, amphora, WOOD, WOOD_DARK, WOOD_LIGHT, build  # noqa: E402
X, Y, Z = Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))


def cart(b):
    b.box((0, 0.02, 0.32), (0.36, 0.56, 0.05), WOOD)  # bed
    for s in (1, -1):
        b.box((s * 0.17, 0.02, 0.41), (0.025, 0.56, 0.03), WOOD_DARK)  # side rail
        for y in (-0.22, 0.02, 0.26):
            b.box((s * 0.17, y, 0.375), (0.025, 0.025, 0.08), WOOD_DARK)  # rail posts
    b.box((0, 0.295, 0.375), (0.36, 0.025, 0.1), WOOD_DARK)  # tailboard
    b.box((0, 0.02, 0.2), (0.48, 0.03, 0.03), WOOD_DARK, rot=None)  # axle
    for s in (1, -1):
        c = Vector((s * 0.22, 0.02, 0.2))
        b.ring(c, 0.18, 0.022, WOOD_DARK, axis=X, segs=12, sides=4)  # felloe
        b.loft([(c + X * s * 0.03, 0.045, 0.045), (c - X * s * 0.03, 0.045, 0.045)], BRONZE, u=Y, v=Z, sides=6)
        for k in range(4):  # 4 spokes = 8 arms, the Greek look
            import math
            a = k * math.pi / 4
            d = (Y * math.cos(a) + Z * math.sin(a)) * 0.17
            b.seg(c - d, c + d, 0.012, 0.012, WOOD, sides=4)
    b.seg((0, 0.0, 0.3), (0, -0.6, 0.27), 0.022, 0.018, WOOD_DARK, sides=6)  # draught pole
    b.box((0, -0.59, 0.28), (0.4, 0.03, 0.03), WOOD_LIGHT)  # yoke
    b.chunk((0.06, 0.12, 0.395), (0.13, 0.15, 0.09), SACK, sides=7, bevel=0.35)  # grain sack
    b.seg((0.06, 0.2, 0.39), (0.06, 0.225, 0.4), 0.018, 0.012, TWINE, sides=5)  # tied neck
    amphora(b, -0.07, -0.12, 0.345, 0.15)

build("cart", cart, 8, 12)
