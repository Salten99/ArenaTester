"""The Cyclops: a towering one-eyed giant herdsman and smith of the forge. Built by make_arena_monster.py.
Upright and human-built (the troll is the hunched one); the single great eye leads the face."""
import math

import make_characters as mc
from horde_goblin_warrior import helmet
from mathutils import Vector

hexc, shade, INK, SIDES, J = mc.hexc, mc.shade, mc.INK, mc.SIDES, mc.J
SKIN = hexc("c49a72")       # sun-weathered tan
HAIR = hexc("2e2119")       # wild dark beard and mane
HIDE = hexc("b8a888")       # pale fleece, the lightest big shape on him
LOIN = hexc("5a4030")       # dark hide loincloth: a dark lower mass
LEATHER = hexc("3f2619")    # dark smith's apron and bracers
ROPE = hexc("6e5a3e")
BRONZE = hexc("c58a3e")
EYE = hexc("f4ecd2")
IRIS = hexc("e8501e")
TEETH = hexc("e6dcc6")
MOUTH = hexc("3a1a16")
HOOF = hexc("2a201a")
F = (math.pi / 2, 0, 0)     # turns a chunk's polygon to face forward (-Y)

FACE = [TEETH, MOUTH]  # the one eye is what makes him a cyclops, so it stays; no mouth
PROFILE = dict(mc.MONSTER, skin=SKIN, hair=HAIR, beard_color=HAIR, cloth=LOIN, cloth2=SKIN, trim=BRONZE,
               metal=BRONZE, animal="cyclops", ears="pointy_small", large="brute_cyclops", large_head=0.95,
               W=1.12, D=1.05, A=1.2, build={"shoulder": 1.4, "hunch": 0.0},
               held={"Large": "gear_club"}, looks={"monster_cyclops": {"bare_feet": True}})


def head_cyclops(self):
    b, hc, hw, hh, hd = self.b, self.hc, self.hw, self.hh, self.hd
    self.head_loft()
    # A heavy skull: forehead sloping back over the brow, a broad jaw and jowls, a thick neck below.
    b.chunk(hc + Vector((0, 0.03, hh * 0.55)), (hw * 1.9, hd * 1.7, hh * 0.7), SKIN, bone="head", rot=(-0.35, 0, 0))
    b.chunk((0, self.front(-0.65) + 0.1, self.hz(-0.7)), (hw * 2.4, hd * 1.5, hh * 0.75), SKIN, bone="head")
    b.chunk(hc + Vector((0, 0.04, -hh * 1.05)), (hw * 1.9, hd * 1.6, hh * 0.6), SKIN, bone="head")  # neck
    # One great round eyeball bulging out of a deep socket: the face's focal point.
    ez, ey = self.hz(0.3), self.front(0.3)
    b.chunk((0, ey - 0.01, ez), (0.5, 0.42, 0.08), shade(SKIN, 0.55), bone="head", sides=10, rot=F)  # socket
    b.chunk((0, ey - 0.05, ez), (0.42, 0.36, 0.12), EYE, bone="head", sides=10, rot=F, bevel=0.45)
    b.chunk((0, ey - 0.11, ez), (0.22, 0.22, 0.03), IRIS, bone="head", sides=10, rot=F)
    b.chunk((0, ey - 0.125, ez), (0.1, 0.11, 0.02), INK, bone="head", sides=8, rot=F)
    b.box((0.05, ey - 0.135, ez + 0.035), (0.03, 0.01, 0.03), EYE, bone="head")  # glint
    for x, z, r in ((-0.13, 0.04, 0.5), (0.13, -0.05, -0.4), (-0.1, -0.08, -0.6)):  # red veins
        b.box((x, ey - 0.1, ez + z), (0.06, 0.01, 0.012), IRIS, bone="head", rot=(0, r, 0))
    # One heavy, curved brow arching over the eye.
    brow = [Vector((x, ey - 0.06 - 0.05 * (1 - abs(x) / 0.3), ez + 0.2 + 0.06 * (1 - abs(x) / 0.3) ** 0.5))
            for x in (-0.3, -0.15, 0, 0.15, 0.3)]
    b.tube(brow, [0.05, 0.07, 0.075, 0.07, 0.05], 6, HAIR, bone="head")
    # Broad flat nose under the eye, then a wide mouth with a few crooked teeth.
    b.chunk((0, self.front(-0.1) - 0.1, self.hz(-0.1)), (0.2, 0.14, 0.14), shade(SKIN, 0.88), bone="head",
            taper=0.6)
    for s in (1, -1):
        b.box((0.045 * s, self.front(-0.1) - 0.17, self.hz(-0.15)), (0.035, 0.01, 0.02), INK, bone="head")
    my, mz = self.front(-0.5) - 0.1, self.hz(-0.5)
    b.box((0, my, mz), (0.34, 0.03, 0.09), MOUTH, bone="head")
    for x, h, t in ((-0.11, 0.06, 0.25), (-0.02, 0.045, -0.15), (0.09, 0.055, 0.2)):
        b.box((x, my - 0.02, mz + 0.045 - h / 2), (0.045, 0.02, h), TEETH, bone="head", rot=(0, t, 0))
    for x, t in ((-0.14, 0.15), (0.13, -0.2)):  # lower tusks
        b.cone((x, my - 0.02, mz - 0.05), (x + t * 0.1, my - 0.03, mz + 0.05), 0.03, 4, TEETH, bone="head")
    self.ears("pointy_small")
    # Wild dark mane: big shaggy clumps over the crown, sides and back, visible from front and side.
    for k in range(13):
        a = -2.0 + k * (4.0 / 12)
        q = hc + Vector((hw * math.sin(a), hd * 0.55 + hd * 0.4 * math.cos(a) ** 2, hh * (0.75 - 0.25 * abs(a))))
        b.chunk(q, (0.2, 0.2, 0.24), shade(HAIR, 1.0 + 0.12 * (k % 2)), bone="head", sides=5)
    for k in range(4):  # tufts sticking up
        b.cone(hc + Vector((-0.15 + 0.1 * k, 0.05, hh * 0.95)), hc + Vector((-0.22 + 0.15 * k, 0.12, hh * 1.4)), 0.06, 4,
               HAIR, bone="head")
    # A big beard, one merged mass in two rows, tapering to a dark point on the chest.
    for row in range(2):
        for k in range(5):
            t = k / 4 * 2 - 1
            q = Vector((t * hw * (0.85 - 0.2 * row), self.front(-0.65) - 0.14 - 0.06 * row + 0.06 * abs(t),
                        self.hz(-0.7) - 0.18 * row - 0.05 * (1 - abs(t))))
            b.chunk(q, (0.17, 0.14, 0.24), shade(HAIR, 1.0 + 0.15 * ((k + row) % 2)), bone="head", sides=6)
    tip = Vector((0, self.front(-0.65) - 0.22, self.hz(-0.7) - 0.3))
    b.cone(tip + Vector((0, 0.02, 0.1)), tip + Vector((0, 0.0, -0.18)), 0.1, 5, shade(HAIR, 0.8), bone="head")
    for s in (1, -1):  # drooping moustache over the corners of the mouth
        b.tube([Vector((0.02 * s, my - 0.03, mz + 0.07)), Vector((0.14 * s, my - 0.02, mz + 0.04)),
                Vector((0.19 * s, my, mz - 0.1))], [0.04, 0.04, 0.0], 5, HAIR, bone="head")


def cyclops_extras(p, look, R):
    _extras(p, look, R)
    b, W, D = p.b, p.W, p.D
    # Barrel chest and a modest gut: top-heavy, not a pear.
    b.chunk((0, -0.12 * D, 1.08), (0.6 * W, 0.34 * D, 0.32), SKIN, bone="chest", sides=8)
    b.chunk((0, -0.1 * D, 0.78), (0.42 * W, 0.34 * D, 0.28), SKIN, bone="spine", sides=8)
    # A fleece draped as one pelt over the left shoulder, flush across chest and back to the right hip.
    for side_y in (-1, 1):
        for k in range(5):
            t = k / 4
            q = Vector((0.24 * W - 0.46 * W * t, side_y * 0.28 * D, 1.3 - 0.46 * t))
            bone = "chest" if q.z > 0.97 else "spine"
            b.chunk(q, (0.26, 0.15, 0.22), shade(HIDE, 1.0 + 0.08 * (k % 2)), bone=bone, sides=6)
    b.chunk((0.30 * W, 0, 1.28), (0.2, 0.14 * 3, 0.12), HIDE, bone="chest", sides=6)  # over the shoulder
    leg = [Vector((0.25 * W, -0.27 * D, 1.24)), Vector((0.29 * W, -0.29 * D, 1.08)), Vector((0.29 * W, -0.29 * D, 0.98))]
    b.tube(leg, [0.06, 0.045, 0.035], 5, HIDE, bone="chest")  # the fleece's dangling foreleg
    b.chunk(leg[2] + Vector((0, 0, -0.03)), (0.05, 0.05, 0.05), HOOF, bone="chest", sides=5)
    # Dark hide loincloth with ragged strips: front/back strips on the hips, side ones ride the thighs.
    b.loft([((0, 0, 0.6), 0.33 * W, 0.27 * D), ((0, 0, 0.4), 0.36 * W, 0.3 * D)], LOIN, bone="hips")
    for k in range(10):
        a = k * 0.628
        x, y = math.cos(a) * 0.33 * W, math.sin(a) * 0.28 * D
        bone = "hips" if abs(math.sin(a)) > 0.7 else ("upperleg.l" if x > 0 else "upperleg.r")
        b.box((x, y, 0.35 - 0.02 * (k % 3)), (0.08, 0.02, 0.1), shade(LOIN, 0.9 + 0.15 * (k % 2)), bone=bone,
              rot=(0, 0, a + math.pi / 2))
    # Dark smith's apron with bronze studs, short enough to stay on the hips.
    b.loft([((0, -0.31 * D - 0.03, 0.6), 0.18 * W, 0.02), ((0, -0.33 * D - 0.05, 0.32), 0.2 * W, 0.02)], LEATHER,
           bone="hips", sides=4, u=mc.X, v=mc.Y)
    for x in (-0.11, 0.11):
        for z in (0.52, 0.4):
            b.chunk((x * W, -0.33 * D - 0.07, z), (0.035, 0.02, 0.035), BRONZE, bone="hips", sides=5)
    # A rope belt wide enough to hide the generator's buckle belt, knotted at the front.
    b.loft([((0, 0, 0.52), 0.35 * W, 0.29 * D), ((0, 0, 0.68), 0.35 * W, 0.29 * D)], ROPE, bone="hips")
    b.chunk((0, -0.31 * D - 0.05, 0.6), (0.2, 0.16, 0.16), shade(ROPE, 0.85), bone="hips", sides=6)
    b.tube([Vector((0.05, -0.34 * D, 0.57)), Vector((0.08, -0.35 * D, 0.44))], [0.025, 0.02], 4, ROPE, bone="hips")
    with mc.real_space(b):
        sh, el = J("upperarm.r"), J("lowerarm.r")  # a thick bronze band on the right bicep
        b.seg(sh.lerp(el, 0.5), sh.lerp(el, 0.7), 0.12 * p.A, 0.12 * p.A, BRONZE, bone="upperarm.r")
        for _s, side in SIDES:  # leather smith's bracers with a bronze rim
            el, wr = J(f"lowerarm.{side}"), J(f"wrist.{side}")
            b.seg(el.lerp(wr, 0.45), el.lerp(wr, 0.95), 0.085 * p.A, 0.072 * p.A, LEATHER, bone=f"lowerarm.{side}")
            b.seg(el.lerp(wr, 0.42), el.lerp(wr, 0.5), 0.09 * p.A, 0.088 * p.A, BRONZE, bone=f"lowerarm.{side}")
            hc = J(f"hand.{side}").lerp(J(f"hand.{side}", 1), 0.4)  # soot-dark forge hands
            b.chunk(hc + Vector((0, -0.005, -0.008)), (0.125 * p.A, 0.115 * p.A, 0.13 * p.A), shade(SKIN, 0.7),
                    bone=f"hand.{side}", rot=(0, math.pi / 2, 0))


KINDS = [(HAIR, "hair"), (HIDE, "cloth"), (LOIN, "leather"), (LEATHER, "leather"), (ROPE, "cloth"), (BRONZE, "metal"),
         (EYE, "plain"), (IRIS, "plain"), (TEETH, "plain"), (MOUTH, "plain"), (HOOF, "plain")]
_extras = mc.extras


def install(mc, R):
    mc.Person.head_cyclops = lambda self: (head_cyclops(self), helmet(self, LEATHER))  # the goblins' leather helm
    mc.extras = cyclops_extras
