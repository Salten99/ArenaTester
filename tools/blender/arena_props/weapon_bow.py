"""Goblin bow: a crude recurve of horn and sinew with rag wraps. Grip at the origin, limbs along X, string on +Y."""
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

HORN, HORN_D, SINEW, RAG, RAG_D, STRING = hexc("c9b48a"), hexc("6b5a3e"), hexc("7a4a2a"), hexc("8a7a5a"), hexc("5a4a32"), hexc("d8d0b8")
b = Builder(seed=5)
for s in (-1, 1):
    pts = [(s * x, y, 0) for x, y in ((0.06, -0.03), (0.2, -0.01), (0.33, 0.04), (0.44, 0.11), (0.52, 0.19), (0.56, 0.2), (0.587, 0.17))]
    b.tube(pts, [0.03, 0.026, 0.022, 0.019, 0.016, 0.013, 0.0], 5, HORN, flat=0.7)
    b.tube([(s * x, y + 0.012, 0) for x, y in ((0.08, -0.03), (0.2, -0.0), (0.33, 0.05), (0.44, 0.12))], [0.018, 0.016, 0.014, 0.0], 4, SINEW)
    b.chunk((s * 0.53, 0.195, 0), (0.03, 0.03, 0.03), HORN_D, sides=5)   # dark horn tip nock
    b.ring((s * 0.26, 0.015, 0), 0.03, 0.008, RAG_D, axis=(1, 0.2 * s, 0), segs=6, sides=3)
    b.cyl((s * 0.545, 0.19, 0), (0, 0.18, 0), 0.004, 0.004, 3, STRING)
b.cyl((-0.08, -0.03, 0), (0.08, -0.03, 0), 0.036, 0.036, 6, RAG)        # rag-wrapped grip
b.box((0.03, -0.05, -0.03), (0.04, 0.02, 0.08), RAG_D, rot=(0, 0.4, 0))   # a loose rag end
finish(b, "bow_A_withString")
