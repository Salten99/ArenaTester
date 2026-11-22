"""Wolf-hooded berserker's big bearded northern axe (also raider, minotaur labrys warrior, orc/dwarf axemen):
two bearded iron blades either side of a socket, so it reads as a labrys too. Grip at the origin, haft up +Z,
blades out along X, flat in Y, as the old file."""
import sys
sys.path.insert(0, r"C:\Users\samue\Desktop\GodsGame\tools\blender")
import bpy
from lowpoly import Builder, hexc, shade, vertex_color_material, export_glb, tri_count

OUT = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
b = Builder(seed=7, jitter=0.04)

NAME = "weapon_battle_axe"
IRON, EDGE, DARK, WOOD, LEATHER, BRONZE = hexc("b07a3a"), hexc("e6c27a"), hexc("5a3a18"), hexc("6b4a2b"), hexc("3e2616"), hexc("b07a3a")
b.chunk((0, 0, -0.23), (0.065, 0.065, 0.04), DARK, sides=6)
b.cyl((0, 0, -0.22), (0, 0, 0.74), 0.026, 0.03, 6, WOOD)
b.cyl((0, 0, -0.2), (0, 0, 0.12), 0.031, 0.031, 6, LEATHER)
b.cyl((0, 0, 0.12), (0, 0, 0.14), 0.034, 0.034, 6, BRONZE)
b.cyl((0, 0, 0.5), (0, 0, 0.749), 0.045, 0.045, 6, DARK)  # socket
for s in (1, -1):
    def P(x, z): return (s * x, 0, z)
    b.sheet([P(0.04, 0.53), P(0.13, 0.56), P(0.13, 0.7), P(0.04, 0.72)], BRONZE, thickness=0.06)  # cheek
    # Minoan labrys wing: flaring, bearded, crescent edge (horns forward, middle hollowed toward the haft)
    b.sheet([P(0.12, 0.57), P(0.2, 0.5), P(0.27, 0.36), P(0.33, 0.3), P(0.31, 0.45), P(0.3, 0.55),
             P(0.31, 0.66), P(0.347, 0.749), P(0.24, 0.735), P(0.12, 0.69)], BRONZE, thickness=0.032)
    b.sheet([P(0.33, 0.3), P(0.31, 0.45), P(0.3, 0.55), P(0.31, 0.66), P(0.347, 0.749), P(0.325, 0.745),
             P(0.285, 0.66), P(0.275, 0.55), P(0.285, 0.45), P(0.31, 0.32)], EDGE, thickness=0.036)
    for x in (0.16, 0.185):  # incised double lines
        b.sheet([P(x, 0.555), P(x + 0.008, 0.555), P(x + 0.008, 0.7), P(x, 0.7)], DARK, thickness=0.036)

o = b.to_object(NAME, vertex_color_material())
print("tris", tri_count(o))
export_glb([o], OUT)

