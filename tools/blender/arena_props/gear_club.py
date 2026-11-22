"""Huge knotted tree-trunk club (troll, cyclops, frost giant, treekin champion): thin gnarled grip swelling
to a heavy knotty head, bronze bands, stones driven into the wood. Grip at the origin, head up +Z, as the old file."""
import sys
sys.path.insert(0, r"C:\Users\samue\Desktop\GodsGame\tools\blender")
import bpy
from lowpoly import Builder, hexc, shade, vertex_color_material, export_glb, tri_count

OUT = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
b = Builder(seed=7, jitter=0.04)

NAME = "gear_club"
import math
BARK, WOOD, DARKW, BRONZE, STONE, LEATHER = hexc("6a4a2e"), hexc("8a6440"), hexc("4a2c18"), hexc("b5823a"), hexc("9a9a9a"), hexc("3e2616")
zs = [-0.118, -0.06, 0.05, 0.18, 0.3, 0.42, 0.54, 0.64, 0.7, 0.716]
rs = [0.03, 0.042, 0.045, 0.058, 0.082, 0.11, 0.128, 0.12, 0.08, 0]
rings = [((0.006 * math.sin(i * 2.1), 0.006 * math.cos(i * 1.7), z), r, r * 0.92) for i, (z, r) in enumerate(zip(zs, rs))]
b.loft(rings, BARK, sides=7, jitter=0.06)
b.cyl((0, 0, -0.11), (0, 0, 0.13), 0.05, 0.052, 7, LEATHER)
# knots and broken-off branch stubs
for z, a, r, c in ((0.33, 0.4, 0.035, DARKW), (0.45, 2.6, 0.04, WOOD), (0.58, 4.4, 0.035, DARKW), (0.22, 3.8, 0.03, WOOD)):
    d = (math.cos(a), math.sin(a))
    rr = [x for zz, x in zip(zs, rs) if zz >= z][0] * 0.85
    b.cyl((d[0] * rr, d[1] * rr, z), (d[0] * (rr + 0.05), d[1] * (rr + 0.05), z + 0.035), r, r * 0.7, 5, c)
# bronze bands
for z, r in ((0.36, 0.1), (0.6, 0.131)):
    b.cyl((0, 0, z - 0.02), (0, 0, z + 0.02), r, r, 7, BRONZE)
# stones driven in near the top
for z, a in ((0.5, 1.2), (0.5, 3.3), (0.48, 5.4), (0.66, 0.2), (0.66, 2.3), (0.66, 4.4)):
    rr = 0.122 if z > 0.6 else 0.12
    b.chunk((math.cos(a) * rr, math.sin(a) * rr, z), (0.065, 0.065, 0.06), STONE, sides=5, rot=(0.3, a, 0.5))

o = b.to_object(NAME, vertex_color_material())
print("tris", tri_count(o))
export_glb([o], OUT)

