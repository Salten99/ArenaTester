"""Twin khopesh (one of the pair; the game mirrors the second into the left hand). Grip at the origin, blade up +Z, hook toward +X."""
import math, sys
import bpy
from mathutils import Vector
sys.path.insert(0, r"C:\Users\samue\Desktop\GodsGame\tools\blender")
from lowpoly import Builder, hexc, export_glb, vertex_color_material, tri_count  # noqa: E402

OUT = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)


def strip(b, outer, inner, t_out, t_in, color, color_edge=None, color_spine=None):
    """A flat blade/limb between two point rows in XZ, thick t_in at the inner row, t_out at the outer."""
    bm = b.bm
    rows = [[bm.verts.new((p[0], s * t, p[1])) for p in pts] for pts, t in ((outer, t_out), (inner, t_in)) for s in (-1, 1)]
    of, ob, inf, inb = rows
    for i in range(len(outer) - 1):
        for quad, c in (((of[i], of[i + 1], inf[i + 1], inf[i]), color), ((ob[i + 1], ob[i], inb[i], inb[i + 1]), color),
                        ((of[i + 1], of[i], ob[i], ob[i + 1]), color_edge or color), ((inf[i], inf[i + 1], inb[i + 1], inb[i]), color_spine or color)):
            b.paint(bm.faces.new(quad), c)
    for a, c2 in ((0, -1), (-1, 0)):
        b.paint(bm.faces.new((of[a], inf[a], inb[a], ob[a]) if a == 0 else (inf[a], of[a], ob[a], inb[a])), color)


def finish(b, name):
    o = b.to_object(name, vertex_color_material())
    print(name, "tris", tri_count(o))
    export_glb([o], OUT)

BRONZE, BRONZE_D, GOLD = hexc("b07830"), hexc("6e4a1e"), hexc("e0b84a")
EDGE, LEATHER, LAPIS = hexc("f0d080"), hexc("4a2e1a"), hexc("2a4a9a")
b = Builder(seed=3)
# grip: leather-wrapped, gold bands, a lapis pommel
b.tube([(0, 0, -0.08), (0, 0, 0.08)], [0.024, 0.026], 6, LEATHER)
for z in (-0.04, 0.0, 0.04):
    b.ring((0, 0, z), 0.026, 0.006, GOLD, segs=6, sides=3)
b.chunk((0, 0, -0.09), (0.04, 0.04, 0.03), LAPIS, sides=6)
b.box((0, 0, 0.09), (0.07, 0.04, 0.02), GOLD)
# the neck straight up, then the sickle sweeping out to a hooked point
outer = [(-0.016, 0.10), (-0.018, 0.28), (-0.005, 0.35), (0.04, 0.42), (0.1, 0.46), (0.16, 0.468), (0.2, 0.44), (0.208, 0.39)]
inner = [(0.016, 0.10), (0.018, 0.28), (0.035, 0.33), (0.07, 0.38), (0.11, 0.41), (0.15, 0.42), (0.18, 0.405), (0.19, 0.38)]
strip(b, outer, inner, 0.003, 0.011, BRONZE, EDGE, hexc("7a5428"))
b.box((0, 0, 0.16), (0.036, 0.03, 0.05), BRONZE_D)   # the thick bronze neck reinforcement
finish(b, "dwarf_weapon_twin_khopesh")
