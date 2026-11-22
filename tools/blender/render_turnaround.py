"""Renders a model for review: front, 3/4 and side in the idle pose, a running pose (to catch parts that
stretch or float in motion) and a head close-up. A model without a skeleton (a prop, a weapon) gets the
same five angles unposed: panel 4 is a low 3/4 and panel 5 a close-up of its top. Used by tools/build_monster.py.

    blender -b -P tools/blender/render_turnaround.py -- <model.glb> <output prefix>
Writes <prefix>_0.png .. <prefix>_4.png.
"""
import math
import os
import sys

import bpy
from mathutils import Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
ANIMS = os.path.join(ROOT, "game", "models", "kaykit", "animations")


def pose(rig, file, clip, frame):
    if rig is None:  # a prop or weapon: no skeleton to pose
        return
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(ANIMS, file))
    for o in set(bpy.data.objects) - before:
        bpy.data.objects.remove(o, do_unlink=True)
    act = next((a for a in bpy.data.actions if a.name.startswith(clip)), None)
    if act is None:
        return
    ad = rig.animation_data_create()
    ad.action = act
    if getattr(act, "slots", None):
        ad.action_slot = act.slots[0]
    bpy.context.scene.frame_set(frame)


def shoot(cam, target, angle_deg, tilt, scale, path):
    r = math.radians(angle_deg)
    d = Vector((math.sin(r), -math.cos(r), tilt)).normalized()
    cam.location = target + d * 10
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    cam.data.ortho_scale = scale
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def main():
    glb, out = sys.argv[sys.argv.index("--") + 1:][:2]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=glb)
    rig = next((o for o in bpy.data.objects if o.type == "ARMATURE"), None)
    sc = bpy.context.scene
    engines = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
    sc.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in engines else "BLENDER_EEVEE_NEXT"
    sc.render.resolution_x, sc.render.resolution_y = 700, 900
    w = bpy.data.worlds.new("w")
    w.color = (0.55, 0.55, 0.58)
    sc.world = w
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    sun.data.energy = 3.5
    sun.rotation_euler = (0.8, 0.2, 0.6)
    sc.collection.objects.link(sun)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    cam.data.type = "ORTHO"
    sc.collection.objects.link(cam)
    sc.camera = cam
    pose(rig, "Rig_Medium_General.glb", "Idle_A", 10)
    meshes = [o for o in bpy.data.objects if o.type == "MESH"]
    pts = [o.matrix_world @ Vector(c) for o in meshes for c in o.bound_box]
    lo = Vector([min(p[i] for p in pts) for i in range(3)])
    hi = Vector([max(p[i] for p in pts) for i in range(3)])
    h = hi.z - lo.z
    mid = (lo + hi) / 2
    for i, a in enumerate((0, -45, -90)):
        shoot(cam, mid, a, 0.15, h * 1.2, f"{out}_{i}.png")
    pose(rig, "Rig_Medium_MovementBasic.glb", "Running_A", 6)
    shoot(cam, mid, -60, 0.15, h * 1.2, f"{out}_3.png")
    pose(rig, "Rig_Medium_General.glb", "Idle_A", 10)
    shoot(cam, Vector((mid.x, mid.y, hi.z - h * 0.17)), -35, 0.1, h * 0.42, f"{out}_4.png")


main()
