"""The gladiator arena (game/models/gen/world/arena.glb): a Roman/Greek amphitheatre.

    blender -b -P tools/blender/arena_props/arena.py -- <output.glb>

Game contract (kept from Pantheon Valley's make_props.py arena): sand floor top at z=0, podium wall inner face
at r=50, outer wall at r=65, one visible mesh named "arena" (Arena._build_level puts materials/arena_ground.tres
on it) and the invisible "arena-colonly" floor disc + closed ring wall, unchanged (Godot makes the static body).
The ground shader textures sand (r>0.6, b>0.2 linear) and grey stone (r-b<0.12); every painted color here
(tier bands, meander, banners, bronze, iron) is chosen to fall outside both so it keeps its own color.
"""
import math
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, r"C:\Users\samue\Desktop\GodsGame\tools\blender")
from lowpoly import Builder, export_glb, hexc, shade, tri_count, vertex_color_material  # noqa: E402

R = 50.0           # podium wall inner face (fights rely on it)
OUTER = 65.0       # outer wall center radius
N = 48
GATES = {0, 24}    # two great gates facing each other

SAND = hexc("e0c896")
STONE = hexc("a8a196")
STONE_DARK = hexc("857e74")
TIER_BAND = hexc("8a7560")    # darker riser under each seat row
INK = hexc("2a2420")
GOLD = hexc("e0b54a")
PAINT_RED = hexc("8a2a1e")    # podium dado
CLOTH = hexc("c0392b")
BRONZE = hexc("b07a3a")
BRONZE_DARK = hexc("8c5a2b")
IRON = hexc("3a3d42")
FIRE = hexc("ff8a2a")
FIRE2 = hexc("ffd23a")
UPV = Vector((0, 0, 1))


def poly(b, pts, color, facing):
    """One flat n-gon facing `facing` (decals painted onto walls: cheap, 2 tris a quad)."""
    f = b.bm.faces.new([b.bm.verts.new(Vector(p)) for p in pts])
    f.normal_update()
    if f.normal.dot(facing) < 0:
        f.normal_flip()
    b.paint(f, color)


def wall_quad(b, out, tan, r, u0, u1, z0, z1, color, facing):
    """Rectangle on a wall at radius r, from u0..u1 along the tangent and z0..z1."""
    c = out * r
    poly(b, [c + tan * u0 + UPV * z0, c + tan * u1 + UPV * z0, c + tan * u1 + UPV * z1, c + tan * u0 + UPV * z1],
         color, facing)


def half_disk(b, center, tan, radius, color, facing, sides=8):
    pts = [center + tan * math.cos(math.pi * k / sides) * radius + UPV * math.sin(math.pi * k / sides) * radius
           for k in range(sides + 1)]
    poly(b, pts, color, facing)


def cloth(b, top, tan, facing, w, h, color):
    """A hanging banner with a swallow-tail point, two-sided."""
    p = [top - tan * w / 2, top + tan * w / 2, top + tan * w / 2 - UPV * h, top - UPV * h * 0.8,
         top - tan * w / 2 - UPV * h]
    poly(b, p, color, facing)
    poly(b, [q + facing * 0.02 for q in p], shade(color, 0.8), -facing)


def brazier(b, base):
    for k in range(3):  # tripod
        a = k * 2 * math.pi / 3
        b.cyl(base + Vector((math.cos(a) * 0.45, math.sin(a) * 0.45, 0)), base + Vector((0, 0, 0.9)), 0.06, 0.06, 4,
              BRONZE_DARK)
    b.cyl(base + Vector((0, 0, 0.85)), base + Vector((0, 0, 1.35)), 0.25, 0.7, 8, BRONZE)
    b.cone(base + Vector((0, 0, 1.3)), base + Vector((0, 0, 2.3)), 0.55, 6, FIRE)
    b.cone(base + Vector((0.1, 0, 1.3)), base + Vector((0.1, 0, 1.9)), 0.32, 5, FIRE2)


def statue(b, base, out, tan, rot):
    """A bronze hoplite on a pedestal, facing the sand."""
    b.box(base + UPV * 0.4, (1.2, 1.2, 0.8), STONE_DARK, rot=rot)
    z = base + UPV * 0.8
    for s in (-1, 1):
        b.seg(z + tan * s * 0.15, z + tan * s * 0.15 + UPV * 0.9, 0.12, 0.1, BRONZE_DARK, sides=5)
    b.chunk(z + UPV * 1.3, (0.6, 0.35, 0.8), BRONZE, sides=6, taper=1.25, rot=rot)
    b.blob(z + UPV * 1.95, 0.2, BRONZE, rot=rot)
    b.cone(z + UPV * 2.05, z + UPV * 2.5, 0.12, 4, CLOTH)  # helmet crest
    b.cyl(z + tan * 0.45 - out * 0.1 + UPV * 0.6, z + tan * 0.45 - out * 0.1 + UPV * 3.0, 0.04, 0.04, 4, BRONZE_DARK)
    b.cyl(z - tan * 0.4 - out * 0.15 + UPV * 1.3, z - tan * 0.4 - out * 0.3 + UPV * 1.3, 0.45, 0.45, 8, GOLD)


def gate(b, out, tan, rot, seg_w):
    inward = -out
    half = seg_w * 0.45
    for s in (-1, 1):  # jambs, a brazier on each
        p = out * (R + 0.95) + tan * s * half
        b.box(p + UPV * 3.75, (1.2, 1.4, 7.5), STONE_DARK, rot=rot)
        brazier(b, p + UPV * 7.5)
    b.box(out * (R + 0.95) + UPV * 6.4, (seg_w + 0.6, 1.4, 1.6), STONE, rot=rot)        # lintel
    b.box(out * (R + 0.65) + UPV * 4.4, (seg_w - 1.0, 0.8, 2.4), STONE, rot=rot)        # spandrel
    ar = half - 0.75                                                                   # arch radius
    b.box(out * (R + 1.4) + UPV * 2.6, (seg_w - 1.0, 0.3, 5.2), INK, rot=rot)          # dark tunnel
    half_disk(b, out * (R + 0.23) + UPV * 3.4, tan, ar, INK, inward)
    half_disk(b, out * (R + 0.24) + UPV * 3.4, tan, ar + 0.3, GOLD, inward)            # gilt arch rim
    for k in range(-3, 4):  # portcullis
        x = k * ar / 3.6
        h = 3.4 + math.sqrt(max(ar * ar - x * x, 0.0))
        b.box(out * (R + 0.6) + tan * x + UPV * h / 2, (0.14, 0.14, h), IRON, rot=rot)
    for z in (1.0, 2.2, 3.4):
        b.box(out * (R + 0.55) + UPV * z, (ar * 2, 0.12, 0.14), IRON, rot=rot)
    wall_quad(b, out, tan, R + 0.24, -1.3, 1.3, 6.0, 6.8, PAINT_RED, inward)        # titulus panel on the lintel
    wall_quad(b, out, tan, R + 0.23, -1.1, 1.1, 6.15, 6.65, GOLD, inward)


def meander(b, out, tan, r, u0, w, z0, h, color, facing):
    """Greek key: one unit is a hook (up, over, down, back) and a base line."""
    t = 0.14

    def q(a0, a1, b0, b1):
        wall_quad(b, out, tan, r, u0 + a0 * w, u0 + a1 * w, z0 + b0 * h, z0 + b1 * h, color, facing)
    q(0.0, 0.12, 0.0, 1.0)
    q(0.12, 0.8, 1.0 - t, 1.0)
    q(0.68, 0.8, 0.35, 1.0 - t)
    q(0.35, 0.68, 0.35, 0.35 + t)
    q(0.12, 1.0, 0.0, t)


def arena(b):
    b.loft([((0, 0, -0.5), R + 1, R + 1), ((0, 0, 0.0), R + 1, R + 1)], SAND, sides=N)
    for k in range(10):  # scuffed patches
        a = b.rng.uniform(0, 2 * math.pi)
        r = b.rng.uniform(5, R - 8)
        b.loft([((math.cos(a) * r, math.sin(a) * r, 0.0), 3.5, 3.5), ((math.cos(a) * r, math.sin(a) * r, 0.02), 3.3, 3.3)],
               shade(SAND, 0.9), sides=8)
    b.loft([((0, 0, 0.0), 3.0, 3.0), ((0, 0, 0.015), 3.0, 3.0)], GOLD, sides=12)  # gold sun in the sand
    for i in range(N):
        am = (i + 0.5) * 2 * math.pi / N
        a0 = i * 2 * math.pi / N
        out = Vector((math.cos(am), math.sin(am), 0))
        tan = Vector((-out.y, out.x, 0))
        inward = -out
        rot = (0, 0, am + math.pi / 2)
        seg_w = 2 * math.pi * R / N + 0.1
        # seating: solid tiers stepping up and out, a darker riser band on each
        for t in range(4):
            r0, r1 = R + 1.5 + t * 3.0, (OUTER - 0.75 if t == 3 else R + 4.5 + t * 3.0)
            top = 5.6 + t * 1.8
            rm = (r0 + r1) / 2
            faces = b.box(out * rm + UPV * (4.8 + top) / 2, (2 * math.pi * rm / N + 0.1, r1 - r0, top - 4.8),
                          STONE if t % 2 else shade(STONE, 0.93), rot=rot)
            for f in faces:
                f.normal_update()
                if f.normal.dot(inward) > 0.7:
                    b.paint(f, TIER_BAND)
            hw = math.pi * r0 / N
            wall_quad(b, out, tan, r0 - 0.01, -hw, hw, top - 0.18, top - 0.06, BRONZE_DARK, inward)  # seat lip
        # outer wall: arcade of two storeys with pillars between the arches
        ow = 2 * math.pi * OUTER / N + 0.1
        b.box(out * OUTER + UPV * 6.5, (ow, 1.5, 13.0), STONE, rot=rot)
        rf = OUTER + 0.77
        for z0, z1, w in ((0.0, 4.2, 1.6), (6.8, 9.6, 1.25)):
            wall_quad(b, out, tan, rf, -w, w, z0, z1, INK, out)
            half_disk(b, out * rf + UPV * z1, tan, w, INK, out, sides=6)
        for z in (6.2,):  # cornice between the storeys
            b.box(out * (OUTER + 0.85) + UPV * z, (ow, 0.5, 0.4), STONE_DARK, rot=rot)
        pa = Vector((math.cos(a0), math.sin(a0), 0))
        b.box(pa * (OUTER + 0.95) + UPV * 6.3, (0.9, 0.5, 12.6), STONE, rot=(0, 0, a0 + math.pi / 2))
        if i % 2 == 0:  # vomitoria: doorways onto the top walkway
            wall_quad(b, out, tan, OUTER - 0.77, -0.7, 0.7, 11.0, 12.6, INK, inward)
        if i % 4 == 2:  # velarium masts with standards
            p = out * (OUTER + 0.3) + UPV * 13.0
            b.cyl(p, p + UPV * 4.5, 0.12, 0.08, 5, BRONZE_DARK)
            b.cone(p + UPV * 4.5, p + UPV * 5.0, 0.18, 4, GOLD)
            cloth(b, p + UPV * 4.3 + tan * 0.75, tan, inward, 1.4, 2.4, CLOTH if i % 8 == 2 else BRONZE)
        if i in GATES:
            gate(b, out, tan, rot, seg_w)
            continue
        if i - 1 in GATES or (i + 1) % N in GATES:  # statues flank the gates, on the podium top
            statue(b, out * (R + 0.8) + UPV * 5.25, out, tan, rot)
        # podium wall with a painted dado and a gilt meander band
        b.box(out * (R + 0.8) + UPV * 2.5, (seg_w, 1.6, 5.0), STONE, rot=rot)
        b.box(out * (R + 0.6) + UPV * 5.1, (seg_w, 2.0, 0.3), STONE_DARK, rot=rot)  # coping
        rw = R - 0.01
        wall_quad(b, out, tan, rw, -seg_w / 2, seg_w / 2, 0.0, 0.35, TIER_BAND, inward)  # plinth
        wall_quad(b, out, tan, rw, -seg_w / 2, seg_w / 2, 0.6, 1.9, PAINT_RED, inward)
        for k in range(2):
            meander(b, out, tan, rw - 0.01, -seg_w / 2 + 0.15 + k * (seg_w - 0.3) / 2, (seg_w - 0.3) / 2 * 0.9,
                    0.75, 1.0, GOLD, inward)
        if i % 3 == 1:  # banners hanging from the coping
            p = out * (R - 0.05) + UPV * 5.0
            b.box(p + UPV * 0.05, (1.8, 0.12, 0.12), BRONZE_DARK, rot=rot)
            cloth(b, p, tan, inward, 1.5, 2.6, CLOTH if i % 2 else BRONZE)


def arena_collision(b):
    """Invisible collision: the floor disc and the ring wall (as one closed band). Unchanged from make_props.py."""
    n = 32
    b.loft([((0, 0, -1.0), R + 2, R + 2), ((0, 0, 0.0), R + 2, R + 2)], SAND, sides=n)
    for i in range(n):
        am = (i + 0.5) * 2 * math.pi / n
        out = Vector((math.cos(am), math.sin(am), 0))
        b.box(out * (R + 0.8) + Vector((0, 0, 4.0)), (2 * math.pi * R / n + 0.3, 1.6, 8.0), SAND,
              rot=(0, 0, am + math.pi / 2))


if __name__ == "__main__":
    path = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
    bpy.ops.wm.read_factory_settings(use_empty=True)
    mat = vertex_color_material("LowPoly")
    b = Builder(seed=5, jitter=0.05)
    arena(b)
    o = b.to_object("arena", mat)
    cb = Builder(seed=1)
    arena_collision(cb)
    col = cb.to_object("arena-colonly", mat)
    export_glb([o, col], path)
    print(f"  arena: {tri_count(o)} tris, arena-colonly: {tri_count(col)} tris")
