"""Goblin warrior's blade (also the orc champion's): a crude scavenged kopis/falcata, single edge bending forward
and widening toward the tip, hooked bird-head pommel, rag-wrapped grip. Grip at the origin, blade up +Z, flat in Y."""
import sys
sys.path.insert(0, r"C:\Users\samue\Desktop\GodsGame\tools\blender")
import bpy
from lowpoly import Builder, hexc, vertex_color_material, export_glb, tri_count

OUT = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
b = Builder(seed=7, jitter=0.04)
NAME = "gear_saber"
BLADE, EDGE, RUST, WOOD, RAG, DARK = hexc("7a6a55"), hexc("d8dce0"), hexc("b8542a"), hexc("5b3b22"), hexc("8f8466"), hexc("3a3b3d")
# hooked bird-head pommel curling toward the edge side (+X)
b.tube([(0, 0, -0.17), (0, 0, -0.22), (0.03, 0, -0.255), (0.07, 0, -0.24), (0.075, 0, -0.2)],
       [0.03, 0.034, 0.03, 0.022, 0.0], 6, WOOD)
b.cyl((0, 0, -0.18), (0, 0, 0.1), 0.024, 0.026, 6, WOOD)
for z in (-0.13, -0.06, 0.01):
    b.cyl((0, 0, z), (0, 0, z + 0.05), 0.03, 0.029, 6, RAG)
b.box((0, 0, 0.115), (0.1, 0.05, 0.035), DARK)
# kopis: spine on -X curving forward, edge on +X concave near the grip then swelling to a wide belly at the tip
spine = [(-0.03, 0.13), (-0.04, 0.45), (-0.03, 0.75), (0.0, 0.93), (0.04, 1.021)]
edge = [(0.092, 0.9), (0.09, 0.76), (0.06, 0.6), (0.03, 0.42), (0.022, 0.28), (0.03, 0.13)]
b.sheet([(x, 0, z) for x, z in spine + edge], BLADE, thickness=0.028)
b.sheet([(0.04, 0, 1.021), (0.092, 0, 0.9), (0.09, 0, 0.76), (0.06, 0, 0.6), (0.03, 0, 0.42), (0.022, 0, 0.28),
         (0.005, 0, 0.3), (0.012, 0, 0.44), (0.04, 0, 0.62), (0.068, 0, 0.77), (0.07, 0, 0.9), (0.025, 0, 0.99)],
        EDGE, thickness=0.031)  # bright honed edge
b.sheet([(-0.035, 0, 0.36), (0.01, 0, 0.33), (0.02, 0, 0.5), (-0.035, 0, 0.56)], RUST, thickness=0.034)
b.sheet([(-0.03, 0, 0.66), (0.02, 0, 0.64), (0.04, 0, 0.8), (-0.01, 0, 0.86)], RUST, thickness=0.034)

o = b.to_object(NAME, vertex_color_material())
print("tris", tri_count(o))
export_glb([o], OUT)
