"""Greek dory for the skeleton hoplite (also the centaur lancer, owl champion): leaf-shaped bronze head,
ash shaft, bronze butt-spike (sauroter). Grip at the origin, point up +Z (Godot +Y), as the old file."""
import sys
sys.path.insert(0, r"C:\Users\samue\Desktop\GodsGame\tools\blender")
import bpy
from lowpoly import Builder, hexc, shade, vertex_color_material, export_glb, tri_count

OUT = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
b = Builder(seed=7, jitter=0.04)

NAME = "gear_lance"
BRONZE, DARK, ASH, LEATHER = hexc("d9a24a"), hexc("8a5e26"), hexc("a88660"), hexc("4a2e1a")
# sauroter: square-section spike tapering to a point, with a socket ring
b.loft([((0, 0, -0.24), 0, 0), ((0, 0, -0.17), 0.016, 0.016), ((0, 0, -0.07), 0.026, 0.026),
        ((0, 0, -0.05), 0.03, 0.03), ((0, 0, -0.035), 0.024, 0.024)], BRONZE, sides=4)
b.cyl((0, 0, -0.045), (0, 0, -0.035), 0.032, 0.032, 6, DARK)
b.cyl((0, 0, -0.04), (0, 0, 1.15), 0.021, 0.019, 6, ASH)  # ash shaft
b.cyl((0, 0, -0.1 + 0.08), (0, 0, 0.16), 0.026, 0.026, 6, LEATHER)  # grip wrap
b.cyl((0, 0, 0.16), (0, 0, 0.18), 0.029, 0.029, 6, DARK)
# socket + collar
b.cyl((0, 0, 1.08), (0, 0, 1.18), 0.024, 0.02, 6, BRONZE)
b.cyl((0, 0, 1.085), (0, 0, 1.1), 0.03, 0.03, 6, DARK)
# leaf blade: wide in X, flat in Y, with a raised midrib
b.loft([((0, 0, 1.16), 0.035, 0.022), ((0, 0, 1.27), 0.11, 0.018), ((0, 0, 1.34), 0.116, 0.016),
        ((0, 0, 1.45), 0.065, 0.011), ((0, 0, 1.56), 0, 0)], BRONZE, sides=4, u=(1, 0, 0), v=(0, 1, 0))
b.loft([((0, 0, 1.17), 0.016, 0.028), ((0, 0, 1.42), 0.01, 0.02), ((0, 0, 1.54), 0, 0)], DARK, sides=4,
       u=(0.707, 0.707, 0), v=(-0.707, 0.707, 0))

o = b.to_object(NAME, vertex_color_material())
print("tris", tri_count(o))
export_glb([o], OUT)

