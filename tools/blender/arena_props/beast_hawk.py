"""Storm hawk the Cage spell summons (spells.gd HAWK): Pantheon Valley's beast_hawk rig and clips, restyled.

Run: blender -b -P tools/blender/arena_props/beast_hawk.py -- <output.glb>
Reuses make_creatures.py from Pantheon Valley so the armature, bone names and clips stay exactly as before;
only the look changes. Bone names and clips are the old hawk's; the body is smaller (design council: longer-looking wings, short
neck), which moves the bones a little, but the wingspan stays near 4.11 m (spells.gd HAWK_WINGSPAN).
"""
import os
import sys

import bpy
from mathutils import Vector

sys.path.append(r"C:\Users\samue\Desktop\GodsGame\tools\blender")
import make_creatures as mc  # noqa: E402
from lowpoly import Builder, export_glb, hexc, shade, tri_count, vertex_color_material  # noqa: E402

SLATE, SLATE_D, WHITE, BOLT, BOLT_L = hexc("6a7a8c"), hexc("3e4856"), hexc("eef1f4"), hexc("2f9bff"), hexc("8fe0ff")


def ex_storm_primaries(b, P):
    """Four broad fingered primaries at each wingtip, slate with electric-blue ends, raked back (no wider span)."""
    hy, bz = P["length"] / 2, P["hip"]
    for s, side in ((1, "l"), (-1, "r")):
        root = Vector((s * P["width"] * 0.7, -hy * 0.35, bz + P["depth"] * 0.7))
        tip = root + Vector((s * P["wings"], P["wing_sweep"] * P["wings"], 0.12))
        chord = P["wings"] * P["wing_chord"]
        for k in range(4):  # four primaries fanned apart so the gaps read in silhouette
            at = tip + Vector((-s * 0.1 * k, chord * (1.0 - P["wing_narrow"]) * k / 3, -0.02))
            end = at + Vector((s * (0.06 - 0.1 * k), 0.3 + 0.05 * k, -0.03))
            b.tube([at - Vector((s * 0.12, 0, 0)), end], [chord * 0.12, 0.0], 3, BOLT, bone=f"wing_{side}", up_hint=(0, 0, 1), flat=0.3)


mc.EXTRAS.update({"storm_primaries": ex_storm_primaries})
OLD = mc.CREATURES["beast_hawk"]
P = mc.bird(SLATE, WHITE, wings=OLD["wings"], length=0.8, width=0.18, depth=0.2, neck=(0.06, 0.06), neck_r=0.08,
            head=(0.12, 0.2, 0.12), wing_chord=0.3, wing_narrow=0.5, wing_sweep=0.22,
            wing_bands=[SLATE, SLATE, WHITE, SLATE, SLATE_D, SLATE_D], beak_k=0.5, beak_hook=1.8, beak_col=hexc("f2c23a"),
            tail_len=0.62, tail_wide=0.3, tail_col=BOLT, face=SLATE_D, muzzle=SLATE_D, neck_col=WHITE, legs=hexc("e8b83a"),
            eye=BOLT_L, extras=["beak", "wings_bird", "bird_tail", "storm_primaries"])

out = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.render.fps = mc.FPS
rig = mc.make_rig(P)
b = Builder(seed=11, bones=mc.bone_names(P), jitter=0.035)
mc.build(b, P)
mesh = b.to_object("beast_hawk", vertex_color_material("LowPoly"))
mesh.parent = rig
mesh.modifiers.new("Armature", "ARMATURE").object = rig
mc.animate(rig, P)
export_glb([rig, mesh], out, animations=True)
print(f"  beast_hawk: {tri_count(mesh)} tris")
