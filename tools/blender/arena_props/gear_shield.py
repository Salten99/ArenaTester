"""Bronze hoplon for the left hand (set_offhand on handslot.l). Origin at the arm (back), face toward -Y (Godot +Z), radius 0.31 like the old gen shield and the skeleton hoplite's built-in one."""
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

BRONZE, BRONZE_L, RIM, BLACK, LEATHER = hexc("c8963a"), hexc("e0b060"), hexc("5a3a1e"), hexc("1a1a1a"), hexc("4a2e1a")
b = Builder(seed=11, jitter=0.03)
Y = lambda y: Vector((0, y, 0))
# the dished bowl of polished bronze, bulging to the front (a hoplon has no boss)
b.loft([(Y(0.012), 0.29, 0.29), (Y(-0.02), 0.3, 0.3), (Y(-0.07), 0.26, 0.26), (Y(-0.105), 0.16, 0.16), (Y(-0.118), 0.0, 0.0)],
       BRONZE, u=(1, 0, 0), v=(0, 0, 1), sides=14, row_colors=[BRONZE, BRONZE, BRONZE_L, BRONZE_L])
b.ring(Y(-0.01), 0.3, 0.03, RIM, axis=(0, 1, 0), segs=14, sides=5)       # one rolled rim
for k in range(4):   # rivets
    a = k * math.pi / 2 + math.pi / 4
    b.chunk(Vector((math.cos(a) * 0.255, -0.06, math.sin(a) * 0.255)), (0.025, 0.02, 0.025), RIM, sides=4)
# episema: a black bull head painted on the face
b.box((0, -0.115, -0.01), (0.075, 0.012, 0.13), BLACK, taper=(1.0, 0.7))
b.box((0, -0.114, -0.07), (0.075, 0.012, 0.04), BLACK)  # broad muzzle
for s_ in (-1, 1):
    b.tube([(s_ * 0.03, -0.112, 0.05), (s_ * 0.1, -0.104, 0.07), (s_ * 0.13, -0.096, 0.15), (s_ * 0.1, -0.098, 0.2)], [0.02, 0.016, 0.01, 0.0], 4, BLACK, flat=0.5)
    b.box((s_ * 0.055, -0.11, 0.02), (0.05, 0.01, 0.02), BLACK, rot=(0, -s_ * 0.4, 0))
# arm band (porpax) and hand grip (antilabe) on the back
b.box((0, 0.025, 0), (0.07, 0.03, 0.12), LEATHER)
b.box((0.2, 0.02, 0), (0.025, 0.02, 0.1), LEATHER)
finish(b, "gear_shield")
