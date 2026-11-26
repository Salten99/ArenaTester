"""The Gorgon: a Medusa-type caster with a crown of living snakes, glowing petrifying eyes, tusk-fangs, a crimson
peplos with gold trim, a snake girdle, gold serpent armlets and small bronze wings. Built by make_arena_monster.py."""
import math
import make_characters as mc
from mathutils import Vector

hexc, shade, INK, SIDES, J = mc.hexc, mc.shade, mc.INK, mc.SIDES, mc.J
# Archaic gorgon takeaways: a frontal mask-face with huge staring eyes; a wide mouth with tusks; snakes at the head
# AND knotted at the waist; small wings on a woman's body; a rich dress. Green scales vs. a crimson dress for contrast.
SKIN = hexc("4f7a46")       # scaled green
BELLY = hexc("b8c890")      # pale face and throat
SCALE = hexc("2f5030")      # dark scales
SNAKE = hexc("3a6a2e")
SNAKE2 = hexc("6a8a2a")     # second, yellower snake green
SNAKE_B = hexc("d8cc80")    # snake belly stripe
EYE = hexc("e8ff60")        # petrifying glow
FANG = hexc("f0ead8")
DRESS = hexc("8a1f2a")      # crimson peplos
DRESS2 = hexc("5a1420")     # darker overfold and folds
GOLD = hexc("e0b030")
BRONZE = hexc("8a5a2a")
BRONZE_TIP = hexc("4a2a18")

FACE = [EYE, INK, FANG, mc.MOUTH]  # plain face: the snake crown stays
PROFILE = dict(mc.MONSTER, skin=SKIN, hair=SCALE, cloth=DRESS, cloth2=DRESS2, trim=GOLD, metal=GOLD, animal="gorgon",
               ears="none", outfit_style=None, W=0.8, D=0.78, build={"shoulder": 0.85},
               held={"monster_gorgon": "gear_skull_staff"},
               looks={"monster_gorgon": {"robe": DRESS, "bare_arms": True, "bare_feet": True, "necklace": None}})
HEIGHT = 1.85


def head_gorgon(self):
    b, hc, hw, hh, hd = self.b, self.hc, self.hw, self.hh, self.hd
    # A green cranium over a pale, sculpted face: wide cheekbones narrowing to a small pointed chin.
    self.head_loft(z_from=0.0)
    rings = []
    for zr, kw in ((-1.05, 0.25), (-0.75, 0.55), (-0.4, 0.82), (-0.05, 1.0), (0.05, 1.0)):
        rings.append((hc + Vector((0, -0.01, zr * hh)), kw * hw, self.prof(max(zr, -1.0))[1] * hd * 0.97))
    b.loft(rings, BELLY, bone="head")
    for s in (1, -1):  # cheekbones and scaled temples
        b.chunk(Vector((0.62 * hw * s, self.front(-0.2) + 0.04, self.hz(-0.2))), (0.07, 0.04, 0.05), shade(BELLY, 0.9),
                bone="head", sides=5)
        for k in range(3):
            b.chunk(hc + Vector((hw * (0.85 - 0.04 * k) * s, -hd * (0.3 - 0.25 * k), hh * (0.0 + 0.25 * k))),
                    (0.04, 0.07, 0.06), SCALE, bone="head", sides=4)
    # A heavy scaled brow ridge in a scowl, over huge glowing slit-pupiled eyes: the focal point.
    for s in (1, -1):
        e = Vector((0.4 * hw * s, self.front(0.12) - 0.01, self.hz(0.12)))
        b.box(e + Vector((0, 0.02, 0)), (0.15, 0.02, 0.12), INK, bone="head")
        b.chunk(e, (0.15, 0.05, 0.12), EYE, bone="head", sides=6)
        b.box(e + Vector((0, -0.025, 0)), (0.016, 0.01, 0.08), INK, bone="head")
        for k in range(3):
            b.chunk(e + Vector(((0.03 * k - 0.02) * s, 0.0, 0.07 + 0.012 * k)), (0.07, 0.06, 0.035), SCALE,
                    bone="head", sides=4, rot=(0, -0.4 * s, 0))
    b.chunk((0, self.front(-0.1) - 0.01, self.hz(-0.1)), (0.04, 0.02, 0.04), shade(BELLY, 0.8), bone="head", sides=5)
    for s in (1, -1):  # slit nostrils
        b.box((0.02 * s, self.front(-0.2) - 0.035, self.hz(-0.2)), (0.012, 0.01, 0.025), INK, bone="head")
    # A wide lipless mouth, corners pulled up, with long upper fangs and lower tusks.
    m = Vector((0, self.front(-0.55) - 0.005, self.hz(-0.55)))
    b.box(m, (0.22, 0.03, 0.05), mc.MOUTH, bone="head")
    for s in (1, -1):
        b.box(m + Vector((0.12 * s, 0, 0.015)), (0.07, 0.03, 0.025), mc.MOUTH, bone="head", rot=(0, -0.5 * s, 0))
        b.cone(m + Vector((0.045 * s, -0.01, 0.01)), m + Vector((0.05 * s, -0.025, -0.12)), 0.02, 4, FANG, bone="head")
        b.cone(m + Vector((0.075 * s, -0.01, -0.01)), m + Vector((0.09 * s, -0.02, 0.08)), 0.014, 4, FANG, bone="head")
    # The crown: 9 thick snakes, each an S-curve rising from the scalp, arching out, then curling forward to a wedge
    # head angled down. The front three rear toward the viewer; the back ones arch out and stay off the nape.
    for k in range(11):
        a = (k - 5) * 0.55  # 0 = straight forward
        out = Vector((math.sin(a), -math.cos(a), 0))
        front = abs(k - 5) <= 1
        root = hc + Vector((out.x * hw * 0.55, out.y * hd * 0.45 + 0.04, hh * 0.8))
        col = SNAKE if k % 2 else SNAKE2
        if front:
            pts = [root, root + out * 0.05 + Vector((0, 0.07, 0.2)), root + Vector((0, 0.03, 0.38)),
                   root + out * 0.17 + Vector((0, 0, 0.45)), root + out * 0.31 + Vector((0, 0, 0.36))]
        else:
            pts = [root, root + out * 0.14 + Vector((0, 0, 0.14)), root + out * 0.21 + Vector((0, 0, 0.31)),
                   root + out * 0.36 + Vector((0, 0, 0.34)), root + out * 0.48 + Vector((0, 0, 0.22))]
        b.tube(pts, [0.07, 0.065, 0.055, 0.05, 0.045], 5, col, bone="head", color2=SNAKE_B, stripe=2)
        d = (pts[4] - pts[3]).normalized()
        neck = pts[4]
        snout = neck + d * 0.11 + Vector((0, 0, -0.05))
        b.chunk(neck + d * 0.03, (0.1, 0.1, 0.065), col, bone="head", sides=5)
        b.cone(neck + d * 0.03, snout, 0.045, 5, col, bone="head")
        side = Vector((-d.y, d.x, 0)).normalized()
        for s in (1, -1):
            b.chunk(neck + d * 0.045 + side * 0.04 * s + Vector((0, 0, 0.02)), (0.022, 0.022, 0.022), EYE, bone="head",
                    sides=4)
        if front:  # fangs on the rearing ones
            b.cone(snout + Vector((0, 0, 0.01)), snout + Vector((0, 0, -0.05)), 0.01, 3, FANG, bone="head")


def gorgon_robe(p, col, trim):
    """A peplos: a darker overfold (apoptygma) at the waist, then a skirt flaring to a gold meander hem."""
    # shortcut: one skirt on the hips; a running stride pushes the legs through it. A split skirt on the thigh bones
    # was tried and swung out like wide trousers. Upgrade: weight-blended cloth (hips + thighs) in the rig.
    b, W, D = p.b, p.W, p.D
    b.loft([((0, 0, 0.7), 0.26 * W, 0.24 * D), ((0, 0, 0.45), 0.36 * W, 0.31 * D), ((0, 0, 0.2), 0.48 * W, 0.42 * D),
            ((0, 0, 0.0), 0.6 * W, 0.5 * D)], col, bone="hips")
    b.loft([((0, 0, 0.0), 0.605 * W, 0.505 * D), ((0, 0, 0.09), 0.57 * W, 0.475 * D)], trim, bone="hips")
    for k in range(8):  # meander: dark steps on the gold hem
        a = k * math.tau / 8
        b.box((math.sin(a) * 0.585 * W, -math.cos(a) * 0.49 * D, 0.045 + 0.02 * (k % 2)), (0.05, 0.03, 0.025), DRESS2,
              bone="hips", rot=(0, 0, a))
    for k in range(6):  # folds
        a = (k - 2.5) * 0.45
        b.box((math.sin(a) * 0.47 * W, -math.cos(a) * 0.41 * D, 0.26), (0.035, 0.03, 0.32), DRESS2, bone="hips",
              rot=(0.08, 0, a))
    b.loft([((0, 0, 0.95), 0.3 * W, 0.25 * D), ((0, 0, 0.72), 0.36 * W, 0.31 * D)], DRESS2, bone="spine")
    b.loft([((0, 0, 0.72), 0.365 * W, 0.315 * D), ((0, 0, 0.68), 0.36 * W, 0.31 * D)], trim, bone="hips")


def gorgon_arms(self, c):
    """The person's bare arms with a slim shoulder (no bulky deltoid ball) and dark scale plates on the forearms."""
    b, A = self.b, self.A
    for s, side in SIDES:
        sh, el, wr = J(f"upperarm.{side}"), J(f"lowerarm.{side}"), J(f"wrist.{side}")
        b.chunk(sh + Vector((0.02 * s, 0, 0.01)), (0.13 * A, 0.13 * A, 0.12 * A), SKIN, bone=f"upperarm.{side}", sides=6)
        b.tube([sh, sh.lerp(el, 0.45), el], [0.07 * A, 0.075 * A, 0.06 * A], 6, SKIN, bone=f"upperarm.{side}")
        b.tube([el, el.lerp(wr, 0.3), wr], [0.06 * A, 0.065 * A, 0.045 * A], 6, SKIN, bone=f"lowerarm.{side}")
        for t in (0.3, 0.65):
            b.chunk(el.lerp(wr, t) + Vector((0.05 * s, 0.01, 0.0)), (0.05, 0.08, 0.07), SCALE,
                    bone=f"lowerarm.{side}", sides=4)
        hc = J(f"hand.{side}").lerp(J(f"hand.{side}", 1), 0.4)
        b.chunk(hc + Vector((0, -0.005, -0.008)), (0.1 * A, 0.095 * A, 0.11 * A), SKIN, bone=f"hand.{side}",
                rot=(0, math.pi / 2, 0))
        b.chunk(hc + Vector((-0.03 * s, -0.05 * A, -0.015)), (0.045 * A, 0.04, 0.05), SCALE, bone=f"hand.{side}")


def gorgon_clothes(R, outfit):
    c = _clothes(R, outfit)
    c.update(belt=DRESS2, buckle=DRESS2, bracer=SKIN, cuff=GOLD)
    return c


def gorgon_extras(p, look, R):
    _extras(p, look, R)
    b, W, D = p.b, p.W, p.D
    # A knotted snake girdle at the waist, two snake heads hanging from the knot.
    b.loft([((0, 0, 0.8), 0.335 * W, 0.285 * D), ((0, 0, 0.75), 0.36 * W, 0.31 * D)], SNAKE, bone="spine")
    for s in (1, -1):
        k = Vector((0.06 * s, -0.31 * D, 0.76))
        b.tube([k, k + Vector((0.05 * s, -0.06, -0.12)), k + Vector((0.03 * s, -0.07, -0.24))], [0.03, 0.026, 0.02], 5,
               SNAKE, bone="spine", color2=SNAKE_B, stripe=2)
        b.cone(k + Vector((0.03 * s, -0.08, -0.22)), k + Vector((0.03 * s, -0.09, -0.32)), 0.035, 5, SNAKE, bone="spine")
    # A gold collar (shoulder brooches sat beside the low head and read as an earring).
    b.loft([((0, 0.01, 1.47), 0.13, 0.12), ((0, 0.01, 1.43), 0.17, 0.15)], GOLD, bone="chest")
    # Folded bronze wings from the shoulder blades: three layered feather rows (coverts over long primaries),
    # rising past the head and sweeping out past the shoulders. On the chest bone so they ride the torso.
    for s in (1, -1):
        root = Vector((0.1 * s, 0.22 * D, 1.18))
        for row, (n, length, col, tip) in enumerate(((4, 0.45, BRONZE, BRONZE_TIP), (3, 0.32, BRONZE, BRONZE),
                                                     (2, 0.24, shade(BRONZE, 1.25), BRONZE))):
            for f in range(n):
                ang = 0.7 + 0.2 * f  # from steep (up) to flatter (out)
                tipv = root + Vector((math.sin(ang) * length * s, 0.1 + 0.03 * row - 0.02 * f,
                                      math.cos(ang) * length * 0.9 - 0.05 * row))
                base = root + Vector((0.03 * row * s, -0.015 * row, -0.02 * row))
                b.tube([base, base.lerp(tipv, 0.55) + Vector((0, 0.03, 0)), tipv], [0.1 - 0.015 * row, 0.08, 0.0], 4,
                       col, bone="chest", flat=0.25, up_hint=(0, 1, 0), color2=tip, stripe=1)
    # Gold serpent armlets on the bare upper arms, and a coiled bracelet at each wrist.
    with mc.real_space(b):
        for _s, side in SIDES:
            for limb, t, r in (("upperarm", 0.4, 0.078), ("upperarm", 0.55, 0.075), ("upperarm", 0.7, 0.07),
                               ("lowerarm", 0.82, 0.06)):
                q = J(f"{limb}.{side}").lerp(J(f"{limb}.{side}", 1), t)
                ax = (J(f"{limb}.{side}", 1) - J(f"{limb}.{side}")).normalized()
                b.ring(q, r, 0.018, GOLD, bone=f"{limb}.{side}", axis=tuple(ax), segs=6)


KINDS = [(BELLY, "skin"), (SCALE, "skin"), (SNAKE, "skin"), (SNAKE2, "skin"), (SNAKE_B, "skin"), (EYE, "plain"),
         (FANG, "plain"), (DRESS, "cloth"), (DRESS2, "cloth"), (GOLD, "gold"), (BRONZE, "metal"),
         (BRONZE_TIP, "metal")]
_extras, _clothes, _arms = mc.extras, mc.clothes, mc.Person.arms


def install(mc, R):
    mc.Person.head_gorgon = head_gorgon
    mc.Person.arms = gorgon_arms
    mc.extras, mc.robe, mc.clothes = gorgon_extras, gorgon_robe, gorgon_clothes
