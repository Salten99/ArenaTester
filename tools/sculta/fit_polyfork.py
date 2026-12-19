# Fits the user's four Polyfork picks to the game's weapon convention: hand (grip) at the origin,
# pointing up +Y (glTF), the old model's length. Polyfork models stand with their lowest point at y=0.
# blender -b -P tools/sculta/fit_polyfork.py -- <repo root>
import bpy, sys, os
root = sys.argv[sys.argv.index("--") + 1]
PF = os.path.join(root, "mockups/sculta/polyfork")
OUT = os.path.join(root, "game/models/gen")
# name: (polyfork file, glTF y of the hand on the Polyfork model, target length in m = the old model's)
FITS = {
    "gear_sword": ("arming-sword-ab8738", 0.15, 1.07),          # middle of the grip, between pommel and guard
    "weapon_battle_axe": ("double-bit-greataxe-d4f81b", 0.3125, 1.0),  # 25% up the haft, like the old axe
    "gear_wand": ("magic-wand-83682a", 0.08, 0.69),              # middle of the thick handle
    "gear_chakram": ("chakram-fe3ecf", 0.0, 0.248),              # bottom of the ring, like the old chakram
}
for name, (pf, hand_y, length) in FITS.items():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(PF, pf + ".glb"))
    objs = list(bpy.context.scene.objects)
    print(name, [(o.name, o.type) for o in objs])
    zs = [(o.matrix_world @ v.co).z for o in objs if o.type == "MESH" for v in o.data.vertices]
    s = length / (max(zs) - min(zs))
    for o in objs:
        if o.parent is None:  # glTF y is Blender z
            o.location.z -= hand_y
            o.location = o.location * s
            o.scale = o.scale * s
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), export_format="GLB")
