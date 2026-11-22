"""Shared bits for the arena prop builders: a part list -> one whole mesh, or one object per broken piece."""
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, r"C:\Users\samue\Desktop\GodsGame\tools\blender")
from lowpoly import Builder, export_glb, hexc, shade, tri_count, vertex_color_material  # noqa: E402,F401


def out_path():
    return os.path.abspath(sys.argv[sys.argv.index("--") + 1])


def is_broken():
    return os.path.splitext(out_path())[0].endswith("_broken")


def export(stem, pieces, seed=1):
    """pieces: list of functions b -> None. Whole: all in one mesh named stem. Broken: stem_piece<i>,
    each with its origin at its own centre (the game turns each into a rigid body there)."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mat = vertex_color_material()
    objs = []
    if not is_broken():
        b = Builder(seed=seed, jitter=0.04)
        for p in pieces:
            p(b)
        objs.append(b.to_object(stem, mat))
    else:
        for i, p in enumerate(pieces):
            b = Builder(seed=seed + i, jitter=0.04)
            p(b)
            o = b.to_object(f"{stem}_piece{i}", mat)
            c = sum((v.co for v in o.data.vertices), Vector()) / len(o.data.vertices)
            for v in o.data.vertices:
                v.co -= c
            o.location = c
            objs.append(o)
    pts = [o.location + v.co for o in objs for v in o.data.vertices]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    print("bounds", [round(x, 3) for x in lo], [round(x, 3) for x in hi], "pieces", len(objs),
          "tris", sum(tri_count(o) for o in objs))
    export_glb(objs, out_path())
