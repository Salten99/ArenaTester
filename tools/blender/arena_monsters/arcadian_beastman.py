"""The Arcadian Beastman: a goat-headed, goat-legged beast-man (the arena's tzaangor). Built by
make_arena_monster.py; design council 2026-11-21."""
import make_characters as mc
from horde_goblin_warrior import helmet
from mathutils import Vector

hexc, shade, INK, SIDES, J = mc.hexc, mc.shade, mc.INK, mc.SIDES, mc.J
# Design council (2026-11-21): a lighter coat framed by near-black legs, arms and mane; dark horns with bone
# tips; a dark goat nose so the hot amber eyes lead the face; gold trinkets for the tzaangor's ornament.
FUR = hexc("7a5a3c")        # warm tawny coat
BELLY = hexc("9a7a58")      # the one light mass
FUR_DARK = hexc("2a1f1a")   # shaggy legs, forearms, beard, mane
MUZZLE = hexc("5a4a3c")     # dark nose
HORN = hexc("2e2620")
HORN_TIP = hexc("d8c8a8")
HOOF = hexc("1b1512")
EYE = hexc("ffb000")        # amber, with a goat's flat bar pupil
GOLD = hexc("d4a020")
NAIL = hexc("1b1512")

FACE = [EYE, INK]  # plain face: the goat nose, horns and beard stay
PROFILE = dict(mc.MONSTER, skin=FUR, hair=FUR_DARK, beard_color=FUR_DARK, cloth=hexc("5a3a2a"), cloth2=hexc("3f2a20"),
            trim=GOLD, metal=GOLD, animal="goat", feet="goat", outfit_style=None, ears="none",
            tail="short", W=0.82, D=0.85, A=1.05, build={"shoulder": 1.3, "hunch": 0.35},
            looks={"arcadian_beastman": {"outfit": "simple", "bare_chest": True, "bare_arms": True}})


def head_goat(self):
    b, hc, hw, hh = self.b, self.hc, self.hw, self.hh
    self.head_loft(scale=0.92)
    # A long, narrow muzzle with a straight bridge (a goat's face is longer and slimmer than a bull's).
    y0, z0 = self.front(0.1) + 0.06, self.hz(0.1)
    b.loft([((0, y0 + 0.04, z0 - 0.02), 0.13, 0.17), ((0, y0 - 0.08, z0 - 0.05), 0.11, 0.13),
            ((0, y0 - 0.18, z0 - 0.09), 0.09, 0.10), ((0, y0 - 0.28, z0 - 0.15), 0.06, 0.07),
            ((0, y0 - 0.30, z0 - 0.16), 0.0, 0.0)], FUR, bone="head", u=mc.X, v=mc.Z)
    nose = Vector((0, y0 - 0.27, z0 - 0.14))
    b.chunk(nose, (0.08, 0.06, 0.06), MUZZLE, bone="head", sides=6)
    for s in (1, -1):  # slit nostrils
        b.box(nose + Vector((0.025 * s, -0.03, 0.012)), (0.022, 0.01, 0.01), INK, bone="head", rot=(0, 0.5 * s, 0))
    b.box(nose + Vector((0, 0.0, -0.045)), (0.07, 0.06, 0.012), INK, bone="head")  # mouth line
    # The beard: a goatee under the chin, short enough not to stab the chest on a nod.
    chin = Vector((0, y0 - 0.17, z0 - 0.19))
    b.tube([chin, chin + Vector((0, 0.02, -0.1)), chin + Vector((0, -0.01, -0.22))], [0.05, 0.04, 0.0], 5, FUR_DARK,
           bone="head")
    # Eyes high on the sides, amber with a flat bar pupil, under a scowling brow.
    for s in (1, -1):
        e = hc + Vector((hw * 0.62 * s, self.front(0.25) * 0.55, hh * 0.25))
        b.chunk(e, (0.075, 0.06, 0.055), EYE, bone="head", sides=6)
        b.box(e + Vector((0.006 * s, -0.022, 0)), (0.045, 0.012, 0.012), INK, bone="head")
        b.box(e + Vector((0.01 * s, -0.01, 0.015)), (0.12, 0.07, 0.03), shade(FUR_DARK, 0.7), bone="head", rot=(0, -0.45 * s, 0))
    # Long ears drooping out to the sides, a gold ring in the left one.
    for s in (1, -1):
        root = hc + Vector((hw * 0.85 * s, 0.06, hh * 0.0))
        tip = root + Vector((0.24 * s, -0.02, -0.2))
        b.tube([root, root + Vector((0.12 * s, -0.02, -0.07)), tip], [0.035, 0.04, 0.0], 5, FUR, bone="head",
               up_hint=(0, 1, 0), flat=0.35)
        if s == 1:
            b.ring(root.lerp(tip, 0.55) + Vector((0, 0, -0.03)), 0.03, 0.01, GOLD, bone="head", axis=(1, 0, 0), segs=8)
    # Great horns, thick enough to read across the arena: up and back off the brow (an ibex's ridged sweep),
    # then out and curling forward past the ears to frame the face (the tzaangor's crown). They stay within
    # 0.3 m behind the head so they don't sink into the back when it looks up.
    for s in (1, -1):
        base = hc + Vector((hw * 0.4 * s, -0.03, hh * 0.9))
        pts = [base, base + Vector((0.04 * s, 0.1, 0.2)), base + Vector((0.14 * s, 0.26, 0.38)),
               base + Vector((0.34 * s, 0.3, 0.3)), base + Vector((0.44 * s, 0.22, 0.12)), base + Vector((0.46 * s, 0.12, 0.02))]
        b.tube(pts, [0.12, 0.1, 0.08, 0.055, 0.035, 0.0], 6, HORN, bone="head", color2=HORN_TIP, stripe=2)
        b.cone(pts[4], pts[5] + Vector((0.02 * s, -0.03, 0.02)), 0.035, 6, HORN_TIP, bone="head")
        for t in (0.25, 0.5, 0.75):  # ridges across the front of the sweep
            b.chunk(pts[1].lerp(pts[3], t), (0.13, 0.035, 0.04), shade(HORN, 1.4), bone="head", sides=5)
        for q in (pts[2], pts[3]):  # gold rings
            b.chunk(q, (0.11, 0.11, 0.06), GOLD, bone="head", sides=8)
    # A near-black mane down the back of the head.
    for k in range(4):
        b.chunk(hc + Vector((0, hw * 0.4 + 0.06 * k, hh * (0.6 - 0.35 * k))), (0.1, 0.12, 0.14), FUR_DARK, bone="head",
                sides=5)


def goat_legs(self, c, feet):
    """Goat legs on a person's leg bones: a short haunch, a high knee, then a long shin slanting back to the hock
    and a thin cannon bone down to a cloven hoof. The bend lives inside the shin bone, so every animation fits."""
    if feet != "goat":
        return _legs(self, c, feet)
    b, L = self.b, self.L
    for s, side in SIDES:
        hip, knee, ankle = J(f"upperleg.{side}"), J(f"lowerleg.{side}"), J(f"foot.{side}")
        up, lo = f"upperleg.{side}", f"lowerleg.{side}"
        b.tube([hip + Vector((0, 0, 0.06)), hip.lerp(knee, 0.35) + Vector((0, -0.06, 0)), knee + Vector((0, -0.02, 0))],
               [0.15 * L, 0.12 * L, 0.07 * L], 8, FUR_DARK, bone=up)
        hock = knee.lerp(ankle, 0.5) + Vector((0, 0.28, 0))
        b.tube([knee + Vector((0, -0.02, 0)), knee.lerp(hock, 0.5), hock], [0.075 * L, 0.065 * L, 0.055 * L], 7,
               FUR_DARK, bone=lo)
        heel = Vector((ankle.x, -0.03, 0.14))
        b.tube([hock, hock.lerp(heel, 0.5), heel], [0.05 * L, 0.038 * L, 0.042 * L], 6, FUR_DARK, bone=lo)
        for k in range(3):  # a ragged fringe of dark fur on the back of the haunch
            q = hip.lerp(knee, 0.2 + 0.25 * k)
            b.chunk(q + Vector((0.05 * s, 0.08, -0.03)), (0.1 * L, 0.1 * L, 0.09), FUR_DARK, bone=up, sides=5)
        for a in (0.0, 1.0, 2.0):  # shaggy fringe around the hip: shaggy from the waist down
            b.chunk(hip + Vector((0.09 * s * (a != 1), -0.08 + 0.08 * a, -0.06)), (0.12, 0.1, 0.12), FUR_DARK, bone=up,
                    sides=5)
        b.chunk(hock + Vector((0, 0.03, 0.0)), (0.08, 0.08, 0.1), FUR_DARK, bone=lo, sides=5)  # tuft at the hock
        b.chunk(heel + Vector((0, 0.05, -0.01)), (0.03, 0.03, 0.04), HOOF, bone=lo, sides=5)  # dewclaw
        x = ankle.x
        b.seg(heel, Vector((x, -0.05, 0.08)), 0.045, 0.05, FUR_DARK, bone=f"foot.{side}", sides=6)  # pastern
        for t in (1, -1):  # two toes of the cloven hoof
            b.chunk((x + 0.03 * t, -0.07, 0.05), (0.055, 0.13, 0.1), HOOF, bone=f"foot.{side}", sides=6, taper=0.7)


def goat_arms(self, c):
    """Own arms (like the troll's): dark shoulder tuft, tawny upper arm, shaggy near-black forearm, blocky hands."""
    b, A = self.b, self.A
    for s, side in SIDES:
        sh, el, wr = J(f"upperarm.{side}"), J(f"lowerarm.{side}"), J(f"wrist.{side}")
        ua, la, hd = f"upperarm.{side}", f"lowerarm.{side}", f"hand.{side}"
        b.chunk(sh + Vector((0.03 * s, 0.02, 0.03)), (0.14 * A, 0.14 * A, 0.12 * A), FUR_DARK, bone=ua, sides=6)
        b.tube([sh, sh.lerp(el, 0.5), el], [0.07 * A, 0.072 * A, 0.06 * A], 7, FUR, bone=ua)
        b.tube([el, el.lerp(wr, 0.4), wr], [0.07 * A, 0.08 * A, 0.055 * A], 7, FUR_DARK, bone=la)
        for t, o in ((0.25, (0.05 * s, 0.04, 0.0)), (0.55, (0.0, 0.06, -0.01)), (0.8, (-0.04 * s, 0.04, 0.0))):
            b.chunk(el.lerp(wr, t) + Vector(o) * A, (0.07, 0.07, 0.08), FUR_DARK, bone=la, sides=5)
        hc = J(hd).lerp(J(hd, 1), 0.45)
        b.chunk(hc, (0.12 * A, 0.11 * A, 0.13 * A), FUR, bone=hd, sides=6)
        for k in (-1, 0, 1):  # dark nails
            b.chunk(hc + Vector((0.03 * k * A, -0.05 * A, -0.03 * A)), (0.028, 0.025, 0.03), NAIL, bone=hd, sides=5)


def beast_extras(p, look, R):
    _extras(p, look, R)
    b, W, D = p.b, p.W, p.D
    top, skull = J("chest", 1), J("head")
    # A thick bull neck from the chest top forward-up into the skull, split across the two bones so it bends.
    mid = top.lerp(skull, 0.5)
    b.tube([top + Vector((0, 0.02, -0.04)), mid], [0.17 * W, 0.14 * W], 7, FUR_DARK, bone="chest")
    b.tube([mid, skull + Vector((0, 0.02, 0.06))], [0.14 * W, 0.11 * W], 7, FUR_DARK, bone="head")
    # Trapezius: one solid shoulder mass closing the torso top, the mane over it.
    b.chunk((0, top.y + 0.04 * D, top.z - 0.04), (0.6 * W, 0.42 * D, 0.18), FUR_DARK, bone="chest", sides=8)
    for k in range(3):
        b.chunk((0, top.y + (0.14 + 0.04 * k) * D, top.z + 0.02 - 0.12 * k), (0.3, 0.2, 0.18), FUR_DARK, bone="chest",
                sides=6)
    # Chest ruff sat on the chest's front surface, under the beard; the light belly below it.
    for k in range(3):
        b.chunk((0, -0.3 * D - 0.03, top.z - 0.08 - 0.1 * k), (0.14, 0.08, 0.12), FUR_DARK, bone="chest", sides=5)
    b.chunk((0, -0.27 * D - 0.02, 0.98), (0.34 * W, 0.08, 0.3), BELLY, bone="spine", sides=7)

def beast_clothes(R, outfit):
    c = _clothes(R, outfit)
    if R is PROFILE:  # no bracers or cuffs; a dark fur belt with a gold buckle
        c.update(bracer=FUR, cuff=FUR, belt=FUR_DARK, buckle=GOLD)
    return c


KINDS = [(FUR_DARK, "hair"), (MUZZLE, "skin"), (HORN, "plain"), (HORN_TIP, "plain"), (HOOF, "leather"),
         (EYE, "plain"), (GOLD, "gold"), (BELLY, "skin")]
_legs = mc.Person.legs
_extras = mc.extras
_clothes = mc.clothes


def install(mc, R):
    mc.Person.head_goat = lambda self: (head_goat(self), helmet(self, hexc("5a3a2a")))  # the goblins' leather helm
    mc.Person.legs = goat_legs
    mc.Person.arms = goat_arms
    mc.extras = beast_extras
    mc.clothes = beast_clothes
