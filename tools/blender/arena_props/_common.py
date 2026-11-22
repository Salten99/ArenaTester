"""Shared by the breakable target props: builds with Pantheon Valley's make_props helpers,
exports <out>.glb and the lined-up <out>_broken.glb (same mesh, cut by make_props.shatter)."""
import os
import sys

sys.path.insert(0, r"C:\Users\samue\Desktop\GodsGame\tools\blender")
import bpy  # noqa: E402
from make_props import shatter  # noqa: E402
from lowpoly import Builder, export_glb, hexc, tri_count, vertex_color_material  # noqa: E402,F401

WOOD, WOOD_DARK, WOOD_LIGHT = hexc("8a5a34"), hexc("5e3d24"), hexc("b07a48")
BRONZE, BRONZE_DARK = hexc("b9853a"), hexc("7a5426")
ROPE, HAY, HAY_DARK = hexc("8a6a3a"), hexc("e8c860"), hexc("c9a440")
TERRACOTTA, BLACK_FIG = hexc("c4643a"), hexc("2a2420")
CLOTH, LINEN = hexc("a8452e"), hexc("d8cba8")
TWINE, SACK = hexc("3a2a14"), hexc("b89a6a")


def build(name, fn, pieces, seed, cut=False):
    """cut: plane-cut the mesh (a prop that is one solid lump); else group its loose parts."""
    out = sys.argv[sys.argv.index("--") + 1]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mat = vertex_color_material("LowPoly")
    b = Builder(seed=seed, jitter=0.05)
    fn(b)
    o = b.to_object(name, mat)
    export_glb([o], out)
    broken = (not cut and split_islands(o, pieces, mat)) or shatter(o, pieces, seed + 2, mat)
    export_glb(broken, os.path.splitext(out)[0] + "_broken.glb")
    print(f"  {name}: {tri_count(o)} tris, broken {len(broken)} pieces, {sum(tri_count(p) for p in broken)} tris")


def amphora(b, x, y, z, h, body=TERRACOTTA):
    """Terracotta amphora, black band round the belly only (black-figure)."""
    k = h / 0.2
    rings = [(0.0, 0.015), (0.15, 0.045), (0.38, 0.055), (0.52, 0.053), (0.78, 0.025), (1.0, 0.03)]
    b.loft([((x, y, z + h * t), r * k, r * k) for t, r in rings], body, sides=7,
           row_colors=[body, body, BLACK_FIG, body, body])


def split_islands(o, pieces, mat):
    """Broken version without new cuts: the model's loose parts grouped by position into
    `pieces` chunks (keeps the triangle count). None if it has too few loose parts."""
    import bmesh
    from mathutils import Matrix, Vector
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bm.faces.ensure_lookup_table()
    seen, islands = set(), []
    for f in bm.faces:
        if f.index in seen:
            continue
        stack, isl = [f], []
        seen.add(f.index)
        while stack:
            g = stack.pop()
            isl.append(g.index)
            for e in g.edges:
                for h in e.link_faces:
                    if h.index not in seen:
                        seen.add(h.index)
                        stack.append(h)
        islands.append(isl)
    if len(islands) < pieces:
        bm.free()
        return None
    cen = [sum((bm.faces[i].calc_center_median() for i in isl), Vector()) / len(isl) for isl in islands]
    seeds = [cen[i * len(cen) // pieces] for i in range(pieces)]
    for _ in range(8):  # small k-means on island centres
        grp = [min(range(pieces), key=lambda j: (c - seeds[j]).length) for c in cen]
        for j in range(pieces):
            m = [c for c, g in zip(cen, grp) if g == j]
            if m:
                seeds[j] = sum(m, Vector()) / len(m)
    out = []
    for j in range(pieces):
        keep = {i for isl, g in zip(islands, grp) if g == j for i in isl}
        if not keep:
            continue
        c = bm.copy()
        c.faces.ensure_lookup_table()
        bmesh.ops.delete(c, geom=[f for f in c.faces if f.index not in keep], context="FACES")
        lo = Vector([min(v.co[i] for v in c.verts) for i in range(3)])
        hi = Vector([max(v.co[i] for v in c.verts) for i in range(3)])
        mid = (lo + hi) / 2
        c.transform(Matrix.Translation(-mid))
        me = bpy.data.meshes.new(f"{o.name}_piece{len(out)}")
        c.to_mesh(me)
        c.free()
        attr = me.color_attributes.get("Color")
        if attr is not None:
            me.color_attributes.active_color = attr
            me.color_attributes.render_color_index = me.color_attributes.find("Color")
        me.materials.append(mat)
        p = bpy.data.objects.new(me.name, me)
        p.location = mid
        bpy.context.scene.collection.objects.link(p)
        out.append(p)
    bm.free()
    return out
