# Blender: measures and renders .glb models for the Sculta mockup (mockups/sculta).
# blender -b -P render_glbs.py -- OUT_DIR SIZES_JSON file1.glb file2.glb ...
# A name ending in _broken renders its pieces pulled apart, so the break shows.
# Sizes are glTF axes (Y up), metres: min and max of the model's box around its origin.
import bpy, sys, json, math
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:]
out_dir, sizes_path, files = args[0], args[1], args[2:]
sizes = {}

for path in files:
    name = path.replace("\\", "/").split("/")[-1][:-4]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    if not meshes:
        continue
    def box(objs):
        pts = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
        return Vector([min(p[i] for p in pts) for i in range(3)]), Vector([max(p[i] for p in pts) for i in range(3)])
    lo, hi = box(meshes)
    # Blender is Z up; glTF is Y up with -Y(blender) = +Z(gltf)
    sizes[name] = {"min": [round(lo.x, 3), round(lo.z, 3), round(-hi.y, 3)],
                   "max": [round(hi.x, 3), round(hi.z, 3), round(-lo.y, 3)],
                   "pieces": len(meshes)}
    if name.endswith("_broken") and len(meshes) > 1:
        mid = (lo + hi) / 2
        for o in meshes:
            a, b = box([o])
            d = (a + b) / 2 - mid
            d.z *= 0.3
            o.location += d * 0.6
        lo, hi = box(meshes)
    mid, size = (lo + hi) / 2, max((hi - lo).length, 0.05)
    sc = bpy.context.scene
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    sc.collection.objects.link(cam)
    cam.data.lens = 50
    d = Vector((0.75, -1.0, 0.55)).normalized()
    cam.location = mid + d * size * 1.9
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    sc.camera = cam
    for rot, energy in (((50, 0, 30), 3.0), ((60, 0, 200), 1.2)):
        L = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
        L.data.energy = energy
        L.rotation_euler = [math.radians(r) for r in rot]
        sc.collection.objects.link(L)
    sc.world = bpy.data.worlds.new("w")
    sc.world.use_nodes = True
    sc.world.node_tree.nodes["Background"].inputs[0].default_value = (0.6, 0.6, 0.62, 1)
    sc.world.node_tree.nodes["Background"].inputs[1].default_value = 0.6
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x = sc.render.resolution_y = 384
    sc.render.film_transparent = True
    sc.render.filepath = f"{out_dir}/{name}.png"
    bpy.ops.render.render(write_still=True)

old = {}
try:
    old = json.load(open(sizes_path))
except Exception:
    pass
old.update(sizes)
json.dump(old, open(sizes_path, "w"), indent=1)
