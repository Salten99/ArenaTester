"""Gorgon staff: a shaft twined by two serpents whose heads rear out left and right, a gold gorgoneion disc on top. Grip at the origin, up +Z."""
import math, sys
import bpy
from mathutils import Vector
sys.path.insert(0, r"C:\Users\samue\Desktop\GodsGame\tools\blender")
from lowpoly import Builder, hexc, export_glb, vertex_color_material, tri_count  # noqa: E402

OUT = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)


def strip(b, outer, inner, t_out, t_in, color, color_edge=None):
    """A flat blade/limb between two point rows in XZ, thick t_in at the inner row, t_out at the outer."""
    bm = b.bm
    rows = [[bm.verts.new((p[0], s * t, p[1])) for p in pts] for pts, t in ((outer, t_out), (inner, t_in)) for s in (-1, 1)]
    of, ob, inf, inb = rows
    for i in range(len(outer) - 1):
        for quad, c in (((of[i], of[i + 1], inf[i + 1], inf[i]), color), ((ob[i + 1], ob[i], inb[i], inb[i + 1]), color),
                        ((of[i + 1], of[i], ob[i], ob[i + 1]), color_edge or color), ((inf[i], inf[i + 1], inb[i + 1], inb[i]), color)):
            b.paint(bm.faces.new(quad), c)
    for a, c2 in ((0, -1), (-1, 0)):
        b.paint(bm.faces.new((of[a], inf[a], inb[a], ob[a]) if a == 0 else (inf[a], of[a], ob[a], inb[a])), color)


def finish(b, name):
    o = b.to_object(name, vertex_color_material())
    print(name, "tris", tri_count(o))
    export_glb([o], OUT)

WOOD, GOLD, GOLD_D, GREEN, GREEN_D, GLOW, RED = (hexc("2e2a1c"), hexc("e0b84a"), hexc("8a6a24"), hexc("3f8a3a"),
                                                  hexc("1f4a22"), hexc("d8ff6a"), hexc("a8322a"))
b = Builder(seed=7)
b.tube([(0, 0, -0.6), (0, 0, 0.62)], [0.026, 0.03], 6, WOOD)
b.cone((0, 0, -0.52), (0, 0, -0.62), 0.034, 6, GOLD)        # gold butt spike
for z in (-0.12, 0.12):
    b.ring((0, 0, z), 0.032, 0.008, GOLD, segs=6, sides=3)
for s in (-1, 1):   # two serpents spiralling up, out of phase
    pts, n = [], 9
    for i in range(n):
        a = s * 0.0 + i * 1.1 + (math.pi if s < 0 else 0)
        z = -0.42 + i * 0.105
        pts.append((math.cos(a) * 0.04, math.sin(a) * 0.04, z))
    head = Vector((s * 0.075, 0, 0.66))
    pts += [(s * 0.045, 0, 0.58), tuple(head)]
    b.tube(pts, [0.0] + [0.018] * (len(pts) - 2) + [0.02], 5, GREEN, color2=GREEN_D, stripe=2)
    b.chunk(head + Vector((s * 0.03, 0, 0.0)), (0.08, 0.05, 0.04), GREEN, sides=6, taper=0.6)
    b.chunk(head + Vector((s * 0.035, 0, 0.02)), (0.04, 0.055, 0.015), GREEN_D, sides=4)   # brow
    for y in (-0.024, 0.024):
        b.chunk(head + Vector((s * 0.03, y, 0.016)), (0.016, 0.012, 0.014), GLOW, sides=4)
    b.cone(head + Vector((s * 0.065, 0, -0.012)), head + Vector((s * 0.085, 0, -0.03)), 0.004, 3, RED)  # tongue
# gorgoneion: a round bronze disc facing the front, a grinning face with tusks and tongue, snake-curl locks round the rim
BRONZE, BRONZE_D, TUSK = hexc("b8863a"), hexc("6e4a1e"), hexc("e8e0c8")
c = Vector((0, 0, 0.7))
b.loft([(c + Vector((0, 0.015, 0)), 0.075, 0.075), (c + Vector((0, -0.015, 0)), 0.075, 0.075), (c + Vector((0, -0.028, 0)), 0.055, 0.055)],
       BRONZE, u=(1, 0, 0), v=(0, 0, 1), sides=12)
b.box(c + Vector((0, -0.032, 0.018)), (0.06, 0.01, 0.014), BRONZE_D)               # heavy brow
for x in (-0.02, 0.02):
    b.chunk(c + Vector((x, -0.036, 0.004)), (0.016, 0.01, 0.012), GLOW, sides=4)
b.box(c + Vector((0, -0.033, -0.026)), (0.05, 0.01, 0.016), BRONZE_D)              # grinning mouth
b.box(c + Vector((0, -0.04, -0.036)), (0.014, 0.012, 0.026), RED)                  # tongue out
for x in (-0.02, 0.02):
    b.cone(c + Vector((x, -0.038, -0.02)), c + Vector((x * 1.2, -0.04, -0.045)), 0.006, 3, TUSK)
for k in range(10):   # snake curls round the rim
    a = k * math.tau / 10 + 0.3
    p0 = c + Vector((math.cos(a) * 0.072, -0.01, math.sin(a) * 0.072))
    b.tube([p0, p0 + Vector((math.cos(a) * 0.025, -0.005, math.sin(a) * 0.025)),
            p0 + Vector((math.cos(a + 0.5) * 0.03, -0.01, math.sin(a + 0.5) * 0.03))], [0.01, 0.008, 0.0], 4, GREEN if k % 2 else GREEN_D)
b.cone(c + Vector((0, 0, 0.075)), (0, 0, 0.78), 0.016, 4, GOLD)
finish(b, "gear_skull_staff")
