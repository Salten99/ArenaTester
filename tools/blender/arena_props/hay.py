"""Hay bale: a tied bale standing on end, well-bevelled corners, two dark twine bands lying
flush, a ring of small straw tufts along the top edge."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _common import HAY, HAY_DARK, TWINE, build  # noqa: E402


def hay(b):
    b.chunk((0, 0, 0.09), (0.112, 0.112, 0.18), HAY, sides=12, bevel=0.14)  # 12 sides: a rounded bale
    for z in (0.05, 0.13):
        b.loft([((0, 0, z - 0.005), 0.0575, 0.0575), ((0, 0, z + 0.005), 0.0575, 0.0575)], TWINE, sides=12)
    for i in range(12):
        a = i * math.tau / 12 + 0.2
        x, y = math.cos(a) * 0.04, math.sin(a) * 0.04
        b.cone((x, y, 0.168), (x * 1.35, y * 1.35, 0.183 + (i % 3) * 0.003), 0.008, 3,
               HAY_DARK if i % 2 else HAY)


build("hay", hay, 5, 5, cut=True)
