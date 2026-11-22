"""Builds the Stone Slab spell's shapes (fist, hammer, dolphin, bull), all carved stone, about 4 m tall.

    blender -b -P tools/blender/make_slab_shapes.py [-- preview.png]

Designed by the modeler council (2026-11-21): each part is a primitive roughed up with noise, the parts are
fused by a voxel remesh and decimated into chisel facets, then a loose rubble ring is added where it breaks
out of the ground. Origin on the ground, front toward the player (Blender -Y, glTF +Z).
Writes game/models/own/slab_<shape>.glb; with a path, also renders the four side by side there.
"""
import math
import os
import random
import sys

import bpy
import bmesh
from mathutils import Vector, noise

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
OUT = os.path.join(ROOT, "game", "models", "own")
TRIS = 4000


def _new(op, loc, rot=(0, 0, 0), scale=(1, 1, 1), **kw):
    op(location=loc, rotation=[math.radians(a) for a in rot], **kw)
    o = bpy.context.active_object
    o.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    return o


def box(size, loc, rot=(0, 0, 0)):
    return _new(bpy.ops.mesh.primitive_cube_add, loc, rot, size, size=1.0)


def cyl(r, h, loc, rot=(0, 0, 0), sides=8, top=None):
    return _new(bpy.ops.mesh.primitive_cone_add, loc, rot, vertices=sides, radius1=r,
                radius2=r if top is None else top, depth=h)


def ball(r, loc, scale=(1, 1, 1)):
    return _new(bpy.ops.mesh.primitive_ico_sphere_add, loc, (0, 0, 0), [r * s for s in scale], subdivisions=2, radius=1.0)


def rough(o, strength=0.05, size=1.2, cuts=1):
    """Noise along the normals: carved, uneven stone instead of clean primitives."""
    bm = bmesh.new()
    bm.from_mesh(o.data)
    if cuts:
        bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cuts, use_grid_fill=True)
    bm.normal_update()
    seed = Vector((random.random(), random.random(), random.random())) * 50
    for v in bm.verts:
        v.co += v.normal * noise.noise((o.matrix_world @ v.co) * size + seed) * strength
    bm.to_mesh(o.data)
    bm.free()
    return o


def fuse(parts, voxel):
    """One solid block: voxel remesh fuses the parts like one carving, decimate leaves chisel facets."""
    bpy.ops.object.select_all(action="DESELECT")
    for p in parts:
        p.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    o = bpy.context.active_object
    o.data.remesh_voxel_size = voxel
    bpy.ops.object.voxel_remesh()
    o.data.calc_loop_triangles()
    m = o.modifiers.new("facets", "DECIMATE")
    m.ratio = min(1.0, TRIS / len(o.data.loop_triangles))
    bpy.ops.object.modifier_apply(modifier=m.name)
    return o


def rubble(radius, n):
    """Broken ground: a ragged ring of chunks, some tilted up like heaved slabs."""
    parts = []
    for i in range(n):
        a = i / n * math.tau + random.uniform(-0.25, 0.25)
        r = radius * random.uniform(0.8, 1.3)
        s = random.uniform(0.15, 0.42)
        if i % 3 == 0:  # a heaved slab, tipped up toward the middle
            o = box((s * 1.2, s * 0.8, s * 0.3), (r * math.cos(a), r * math.sin(a), s * 0.2),
                    (random.uniform(20, 45), 0, math.degrees(a) + 90))
        else:
            o = ball(s, (r * math.cos(a), r * math.sin(a), s * 0.1), (1, random.uniform(0.6, 1.2), random.uniform(0.5, 0.9)))
        o.rotation_euler.z = random.uniform(0, math.tau)
        bpy.ops.object.transform_apply(rotation=True)
        rough(o, s * 0.25, 2.5, 0)
        parts.append(o)
    return parts


def arc_chain(points, radii, squash=(1, 1, 1)):
    """Overlapping balls along a path: a smooth tapering body (dolphin, horns) once fused."""
    return [ball(r, p, squash) for p, r in zip(points, radii)]


def fist():
    parts = [rough(cyl(0.62, 2.0, (0, 0, 0.7), top=0.72), 0.06),  # forearm out of the ground
             rough(cyl(0.8, 0.25, (0, 0, 1.75)), 0.04),  # wrist cuff
             rough(box((1.55, 1.0, 1.15), (0, 0.1, 2.45)), 0.04)]  # back of the hand
    for i, x in enumerate((-0.57, -0.19, 0.19, 0.57)):
        lift = 0.1 if i in (1, 2) else 0.0  # the middle knuckles stand proud, so the row arcs
        parts += [box((0.33, 0.85, 0.42), (x, -0.25, 3.15 + lift)),  # first bone, along the top
                  ball(0.22, (x, -0.62, 3.2 + lift)),  # the knuckle
                  box((0.33, 0.4, 0.75), (x, -0.75, 2.75 + lift * 0.5)),  # curled down the front
                  box((0.31, 0.55, 0.3), (x, -0.5, 2.35))]  # fingertips tucked into the palm
    parts += [box((0.42, 0.45, 0.9), (0.95, -0.35, 2.4), (0, 15, 0)),  # thumb root on the side
              box((0.9, 0.42, 0.36), (0.45, -1.02, 2.5), (0, -12, 6))]  # thumb across the fingers
    return fuse(parts, 0.04)


def hammer():
    parts = [rough(cyl(0.24, 3.2, (0, 0, 1.0), top=0.2), 0.03)]  # haft
    parts += [cyl(0.29, 0.12, (0, 0, z)) for z in (0.7, 1.1, 1.5)]  # grip rings
    parts += [cyl(0.32, 0.35, (0, 0, 2.5), top=0.4),  # collar under the head
              rough(box((1.8, 0.85, 0.85), (0, 0, 3.05)), 0.03)]  # head
    for s in (-1, 1):
        parts += [box((0.22, 1.05, 1.05), (s * 0.62, 0, 3.05)),  # iron bands
                  rough(cyl(0.6, 0.4, (s * 1.05, 0, 3.05), (0, 90 * s, 0), sides=4, top=0.68), 0.02)]  # flared striking faces
    parts.append(cyl(0.3, 0.55, (0, 0, 3.7), sides=4, top=0.02))  # top spike
    o = fuse(parts, 0.045)
    o.rotation_euler = (math.radians(-8), 0, math.radians(15))  # driven up at a tilt, face turned to you
    bpy.ops.object.transform_apply(rotation=True)
    return o


def dolphin():
    n = 40  # the spine: rises from the buried tail and arcs forward, nose up
    pts, radii = [], []
    for i in range(n):
        t = i / (n - 1)
        pts.append(Vector((0, 0.7 - 1.6 * t ** 2.2, 0.1 + 3.4 * t)))  # straight up from the tail, curling forward
        radii.append(0.12 + 0.42 * math.sin(math.pi * min(1.0, 0.08 + t * 0.97)) ** 0.7)
    parts = arc_chain(pts, radii, (0.8, 1, 1))
    tip, before = pts[-1], pts[-2]
    d = (tip - before).normalized()
    beak = cyl(0.17, 0.75, tip + d * 0.35, top=0.1, sides=8)
    beak.rotation_euler = d.to_track_quat("Z", "Y").to_euler()
    parts += [beak, ball(0.3, tip + Vector((0, 0.18, -0.15)))]  # beak, melon on the brow
    parts.append(_new(bpy.ops.mesh.primitive_cone_add, (0, 0.95, 1.9), (-70, 0, 0), (0.25, 1, 1),
                      vertices=4, radius1=0.5, radius2=0.02, depth=0.9))  # dorsal fin, swept down the back
    for s in (-1, 1):
        parts.append(box((0.8, 0.3, 0.08), (s * 0.55, -0.25, 2.4), (35, s * 25, s * 25)))  # pectoral fins
        parts.append(box((0.9, 0.5, 0.1), (s * 0.5, 0.75, 0.12), (0, 0, s * -25)))  # tail flukes, notch between
    for p in parts:
        rough(p, 0.02, 1.5, 0)
    return fuse(parts, 0.05)


def bull():
    parts = [rough(cyl(0.95, 2.2, (0, 0.25, 0.7), (-12, 0, 0), top=0.7), 0.08),  # neck and shoulders heaving up
             rough(ball(0.75, (0, 0.55, 1.4), (1.15, 0.9, 0.8)), 0.06),  # shoulder hump
             rough(box((1.15, 1.2, 1.0), (0, -0.15, 2.3), (-25, 0, 0)), 0.05),  # skull, tossed up
             rough(box((0.8, 0.8, 0.6), (0, -0.85, 2.75), (-35, 0, 0)), 0.04),  # muzzle
             box((1.25, 0.35, 0.3), (0, -0.55, 2.95), (-25, 0, 0))]  # heavy brow
    for s in (-1, 1):
        pts, radii = [], []
        for i in range(30):  # out sideways, then sweeping up: wider than the head
            t = i / 29
            pts.append(Vector((s * (0.5 + 1.25 * math.sin(t * 1.4)), -0.3 - 0.25 * t, 2.95 + 1.1 * t * t)))
            radii.append(0.27 * (1 - t) + 0.04)
        parts += arc_chain(pts, radii)
        parts.append(box((0.45, 0.15, 0.25), (s * 0.7, 0.0, 2.55), (0, s * 25, 0)))  # ears under the horns
        parts.append(ball(0.08, (s * 0.2, -1.25, 2.85)))  # nostrils
    return fuse(parts, 0.045)


def build(name, make, rubble_r):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    random.seed(name)
    body = make()
    for p in rubble(rubble_r, 12):
        p.select_set(True)
    body.select_set(True)
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.join()
    o = bpy.context.active_object
    for p in o.data.polygons:
        p.use_smooth = False
    me = o.data
    me.calc_loop_triangles()
    top = max((o.matrix_world @ v.co).z for v in me.vertices)
    print(f"slab_{name}: {len(me.loop_triangles)} tris, {top:.2f} m tall")
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, f"slab_{name}.glb"), export_format="GLB",
                              export_apply=True, export_yup=True, export_materials="NONE")


def preview(path):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for i, name in enumerate(SHAPES):
        bpy.ops.import_scene.gltf(filepath=os.path.join(OUT, f"slab_{name}.glb"))
        for o in bpy.context.selected_objects:
            o.location.x += i * 4.5
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    bpy.context.scene.collection.objects.link(cam)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = 19
    d = Vector((-1, -0.7, 0.3)).normalized()
    cam.location = Vector((6.75, 0, 2)) + d * 30
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    sc = bpy.context.scene
    sc.camera = cam
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "STUDIO"
    sc.display.shading.show_cavity = True
    sc.render.resolution_x, sc.render.resolution_y = 1800, 700
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)


SHAPES = {"fist": (fist, 1.1), "hammer": (hammer, 0.9), "dolphin": (dolphin, 1.2), "bull": (bull, 1.4)}

if __name__ == "__main__":
    for name, (make, r) in SHAPES.items():
        build(name, make, r)
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if args:
        preview(args[0])
