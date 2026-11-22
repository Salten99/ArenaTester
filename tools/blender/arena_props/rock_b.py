"""Big rough granite boulder (thrown as "boulder"; also arena scenery). Fitted to the old file's box:
x -0.446..0.421, y -0.53..0.543, z -0.038..1.139 (base slightly sunk)."""
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _props import Builder, export_glb, hexc, out_path, shade, tri_count, vertex_color_material  # noqa: E402

GRANITE = hexc("7a746c")
SPECKS = (hexc("857a74"), hexc("6a6560"), hexc("7e7068"))   # pink feldspar, dark mica
LO, HI = Vector((-0.446, -0.53, -0.038)), Vector((0.421, 0.543, 1.139))

bpy.ops.wm.read_factory_settings(use_empty=True)
b = Builder(seed=7, jitter=0.06)
CRACK = hexc("3a3632")
spot = lambda f, n: CRACK if abs(n.x * 0.6 + n.z * 0.8 - 0.15) < 0.06 or abs(n.y * 0.8 - n.x * 0.6 + 0.2) < 0.05 else SPECKS[b.rng.randrange(3)] if b.rng.random() < 0.22 else None  # noqa: E731
b.blob((0, 0, 0.5), 0.5, GRANITE, scale=(0.85, 1.0, 1.05), rough=0.16, subdiv=3, shade_under=0.1, face_fn=spot)
b.blob((0.15, -0.2, 0.85), 0.3, shade(GRANITE, 0.95), rough=0.2, subdiv=2, face_fn=spot)   # lumpy shoulder
b.blob((-0.2, 0.25, 0.3), 0.32, shade(GRANITE, 0.9), rough=0.2, subdiv=2, shade_under=0.1, face_fn=spot)
o = b.to_object("rock_b", vertex_color_material())
lo = Vector([min(v.co[i] for v in o.data.vertices) for i in range(3)])
hi = Vector([max(v.co[i] for v in o.data.vertices) for i in range(3)])
for v in o.data.vertices:
    v.co = Vector([LO[i] + (v.co[i] - lo[i]) / (hi[i] - lo[i]) * (HI[i] - LO[i]) for i in range(3)])
print("tris", tri_count(o))
export_glb([o], out_path())
