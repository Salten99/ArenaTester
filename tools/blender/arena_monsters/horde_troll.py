"""The Troll: a hunched, long-armed brute of grey-green warty hide, moss and stones grown into its back, a long
drooping nose and underbite tusks. Built by make_arena_monster.py; the game draws it big and puts a club in its hand.
Reads apart from the cyclops (tan, upright, one eye) by its stooped silhouette, knuckle-low arms and cold colors."""
import make_characters as mc
from horde_goblin_warrior import helmet
from mathutils import Vector

hexc, shade, INK, SIDES, J = mc.hexc, mc.shade, mc.INK, mc.SIDES, mc.J
HIDE = hexc("6f7d62")       # grey-green hide
HIDE_DARK = hexc("2c3428")  # back, forearms, shins: dark limbs frame a lighter belly
BELLY = hexc("7f8466")      # pale lichen belly and face
MOSS = hexc("4f6a2a")
LICHEN = hexc("b8b060")
STONE = hexc("9a948a")
NAIL = hexc("8a8471")
TUSK = hexc("e6dcbc")
EYE = hexc("ffc830")        # small glowing eyes
HAIR = hexc("2c3026")
RAG = hexc("6a5236")        # ragged hide loincloth
ROPE = hexc("8a7650")

FACE = [EYE, INK, mc.MOUTH, TUSK]  # plain face: the long nose and ears stay
PROFILE = dict(mc.MONSTER, skin=HIDE, hair=HAIR, cloth=RAG, cloth2=HIDE, trim=RAG, metal=STONE, animal="troll",
               large="brute_troll", large_bulk=1.3, large_head=0.95, W=1.25, D=1.25, A=1.45, L=1.15,
               build={"hunch": 0.5, "arm": 1.65, "leg": 0.8, "shoulder": 1.3, "torso": 0.95},
               held={"Large": "gear_club"}, looks={"horde_troll": {"bare_feet": True}})


def head_troll(self):
    b, hc, hw, hh = self.b, self.hc, self.hw, self.hh
    self.head_loft(scale=0.85)
    # A thick neck growing forward out of the shoulder mass, so the head juts ahead of the chest.
    b.chunk(hc + Vector((0, hw * 0.5, -hh * 1.2)), (hw * 1.9, hw * 1.6, hh * 1.1), HIDE_DARK, bone="head", sides=7)
    # A heavy, knobbly brow shelf that shades deep-set eyes.
    by, bz = self.front(0.32) - 0.02, self.hz(0.32)
    b.chunk((0, by + 0.03, bz), (hw * 1.7, 0.10, 0.09), HIDE_DARK, bone="head", sides=6)
    for s in (1, -1):
        b.chunk((hw * 0.55 * s, by - 0.02, bz + 0.03), (0.08, 0.07, 0.07), HIDE, bone="head", sides=5)
    # Small glowing eyes sunk in dark sockets under the brow.
    for s in (1, -1):
        e = Vector((hw * 0.38 * s, self.front(0.15) - 0.02, self.hz(0.15)))
        b.chunk(e + Vector((0, 0.01, 0)), (0.09, 0.03, 0.065), INK, bone="head", sides=6)
        b.chunk(e + Vector((0, -0.012, 0)), (0.06, 0.02, 0.045), EYE, bone="head", sides=6)
    # Chunky underbite: a wide jaw thrust forward past the upper lip, tusks rising from it.
    jaw_y, jaw_z = self.front(-0.6) - 0.03, self.hz(-0.78)
    b.chunk((0, jaw_y + 0.05, jaw_z), (hw * 2.2, self.hd * 1.35, hh * 0.7), BELLY, bone="head", sides=8)
    b.box((0, jaw_y - 0.07, jaw_z + 0.08), (hw * 1.4, 0.03, 0.03), mc.MOUTH, bone="head")
    for s in (1, -1):
        p = Vector((hw * 0.55 * s, jaw_y - 0.07, jaw_z + 0.06))
        b.cone(p, p + Vector((0.06 * s, -0.02, 0.18)), 0.05, 5, TUSK, bone="head")
    # The long pale nose, drooping down over the lip, with a wart on the end.
    n0 = Vector((0, self.front(0.1) + 0.01, self.hz(0.1)))
    tip = n0 + Vector((0, -0.32, -0.30))
    b.tube([n0, n0 + Vector((0, -0.2, -0.06)), tip + Vector((0, 0.02, 0.05)), tip], [0.08, 0.09, 0.10, 0.11], 6,
           BELLY, bone="head")
    b.chunk(tip + Vector((0.05, -0.06, 0.03)), (0.06, 0.06, 0.06), HIDE_DARK, bone="head", sides=5)
    # A scraggly beard under the jaw and coarse tufts on the skull.
    for k in (-1, 0, 1):
        q = Vector((k * hw * 0.45, jaw_y + 0.02, jaw_z - hh * 0.25))
        b.tube([q, q + Vector((k * 0.02, -0.02, -0.14 + 0.03 * abs(k)))], [0.04, 0.0], 4, HAIR, bone="head")
    for k in range(6):
        q = hc + Vector(((k - 2.5) * 0.045, 0.02 + 0.025 * (k % 3), hh * 0.8))
        b.tube([q, q + Vector(((k - 2.5) * 0.04, 0.12, 0.04)), q + Vector(((k - 2.5) * 0.07, 0.2, -0.04))], [0.035, 0.025, 0.0], 4, HAIR, bone="head")
    # Big drooping ears with a notch bitten out of each.
    for s in (1, -1):
        root = hc + Vector((hw * 0.92 * s, 0.03, hh * 0.05))
        b.tube([root, root + Vector((0.14 * s, 0.02, -0.02)), root + Vector((0.28 * s, 0.05, -0.2))],
               [0.08, 0.06, 0.0], 5, HIDE, bone="head", up_hint=(0, 1, 0), flat=0.4)
        b.box(root + Vector((0.15 * s, 0.02, 0.0)), (0.03, 0.05, 0.03), INK, bone="head")


def troll_arms(self, c):
    """Long apelike arms: knotted shoulders, forearms thicker than the upper arm, huge hands near the knees."""
    b, A = self.b, self.A
    for s, side in SIDES:
        sh, el, wr = J(f"upperarm.{side}"), J(f"lowerarm.{side}"), J(f"wrist.{side}")
        ua, la = f"upperarm.{side}", f"lowerarm.{side}"
        b.chunk(sh + Vector((0.03 * s, 0.02, 0.03)), (0.15 * A, 0.15 * A, 0.14 * A), HIDE_DARK, bone=ua, sides=7)
        b.tube([sh, sh.lerp(el, 0.5), el], [0.085 * A, 0.09 * A, 0.07 * A], 7, HIDE, bone=ua)
        b.tube([el, el.lerp(wr, 0.35), wr], [0.08 * A, 0.1 * A, 0.07 * A], 7, HIDE_DARK, bone=la)
        b.chunk(el.lerp(wr, 0.4) + Vector((0, 0.05 * A, 0.04 * A)), (0.07, 0.06, 0.05), LICHEN, bone=la, sides=5)
        for t, o in ((0.3, (0.06 * s, 0.03, 0.0)), (0.65, (0.04 * s, -0.05, 0.02))):  # knobbly warts
            b.chunk(el.lerp(wr, t) + Vector(o) * A, (0.045, 0.045, 0.045), HIDE, bone=la, sides=5)
        b.chunk(sh.lerp(el, 0.4) + Vector((0.07 * s, 0.02, 0)) * A, (0.05, 0.05, 0.05), HIDE_DARK, bone=ua, sides=5)
        hc = J(f"hand.{side}").lerp(J(f"hand.{side}", 1), 0.45)
        b.chunk(hc, (0.13 * A, 0.12 * A, 0.13 * A), HIDE, bone=f"hand.{side}", sides=7)
        b.chunk(hc + Vector((-0.06 * s, -0.07 * A, 0.0)), (0.07 * A, 0.06, 0.07), shade(HIDE, 0.9), bone=f"hand.{side}")
        for k in (-1, 0, 1):  # thick blunt nails
            b.chunk(hc + Vector((0.04 * k * A, -0.065 * A, -0.03 * A)), (0.035, 0.03, 0.03), NAIL, bone=f"hand.{side}",
                    sides=5)


def troll_legs(self, c, feet):
    """Short, thick, bowed legs on big flat bare feet with stubby toes."""
    b, L = self.b, self.L
    for s, side in SIDES:
        hip, knee, ankle = J(f"upperleg.{side}"), J(f"lowerleg.{side}"), J(f"foot.{side}")
        x = ankle.x
        b.tube([hip + Vector((0, 0, 0.06)), hip.lerp(knee, 0.45) + Vector((0.04 * s, -0.01, 0)), knee],
               [0.13 * L, 0.135 * L, 0.095 * L], 8, HIDE, bone=f"upperleg.{side}")
        b.tube([knee, knee.lerp(ankle, 0.4) + Vector((0.02 * s, 0.02, 0)), ankle + Vector((0, 0, 0.02))],
               [0.095 * L, 0.1 * L, 0.085 * L], 8, HIDE_DARK, bone=f"lowerleg.{side}")
        b.chunk(knee + Vector((0, -0.07 * L, 0)), (0.1 * L, 0.06, 0.1), HIDE, bone=f"lowerleg.{side}", sides=6)
        b.chunk((x, -0.04, 0.05), (0.18 * L, 0.3, 0.1), HIDE_DARK, bone=f"foot.{side}", sides=7)
        for k in (-1, 0, 1):
            b.chunk((x + 0.05 * k * L, -0.2, 0.035), (0.055, 0.08, 0.06), HIDE, bone=f"toes.{side}", sides=5)
            b.chunk((x + 0.05 * k * L, -0.24, 0.035), (0.035, 0.02, 0.03), NAIL, bone=f"toes.{side}", sides=4)


def troll_extras(p, look, R):
    _extras(p, look, R)
    if p.role != "Large":
        return
    b, W, D = p.b, p.W, p.D
    # Solid trapezius and hump: one muscled mass across the shoulders, dark like the back.
    b.chunk((0, 0.04 * D, 1.36), (0.66 * W, 0.5 * D, 0.2), HIDE_DARK, bone="chest", sides=8)
    b.chunk((0, 0.14 * D, 1.42), (0.5 * W, 0.34 * D, 0.26), HIDE_DARK, bone="chest", sides=6, taper=0.7)
    # A pale paunch sunk into the belly, with two fold lines.
    b.chunk((0, -0.16 * D, 0.8), (0.42 * W, 0.27 * D, 0.4), BELLY, bone="spine", sides=8)
    for z in (0.74, 0.86):
        b.box((0, -0.27 * D, z), (0.15 * W, 0.012, 0.018), shade(BELLY, 0.85), bone="spine")
    # Stones grown into the back, moss around them.
    for x, y, z, sz in ((0.0, 0.3, 1.42, 0.15), (0.18, 0.27, 1.17, 0.12), (-0.2, 0.28, 1.22, 0.13),
                        (0.08, 0.27, 1.0, 0.1), (-0.12, 0.24, 0.9, 0.09)):
        q, bone = Vector((x * W, y * D, z + 0.08)), "chest" if z > 1.05 else "spine"
        b.chunk(q + Vector((0, -0.02, -0.02)), (sz * 2.4, sz * 1.8, sz * 1.3), MOSS, bone=bone, sides=6)
        b.chunk(q + Vector((0, 0.03, 0.02)), (sz * 1.6, sz * 1.45, sz * 1.75), STONE, bone=bone, sides=5, taper=0.5)
    for x in (0.3, -0.3):  # moss and warts on the shoulders
        b.chunk((x * W, 0.05, 1.42), (0.14, 0.15, 0.06), MOSS, bone="chest", sides=6)
        b.chunk((x * W * 0.7, -0.1, 1.42), (0.05, 0.05, 0.05), LICHEN, bone="chest", sides=5)
    for x, z in ((0.15, 1.2), (-0.18, 1.08), (0.22, 0.95)):  # back warts
        b.chunk((x * W, 0.3 * D, z), (0.05, 0.05, 0.05), HIDE, bone="chest" if z > 1.05 else "spine", sides=5)
    # Ragged loincloth: strips hugging the hips front and back, torn to different lengths.
    for y, f in ((-0.26 * D, 1.0), (0.235 * D, 0.7)):
        for k, ln in ((-1.5, 0.2 * f), (-0.5, 0.3 * f), (0.5, 0.26 * f), (1.5, 0.17 * f)):
            b.box((k * 0.075 * W, y, 0.6 - ln / 2), (0.07 * W, 0.03, ln), RAG if int(k + 2) % 2 else shade(RAG, 0.8),
                  bone="hips", rot=(0, 0, 0))
    b.loft([((0, 0, 0.59), 0.33 * W, 0.27 * D), ((0, 0, 0.62), 0.33 * W, 0.27 * D)], ROPE, bone="hips")
    # A skull trophy hanging from the rope belt at the left hip.
    q = Vector((0.24 * W, -0.16 * D, 0.46))
    b.box(q + Vector((0, 0, 0.11)), (0.015, 0.015, 0.1), ROPE, bone="hips")
    b.chunk(q, (0.15, 0.15, 0.15), TUSK, bone="hips", sides=6)
    for s in (1, -1):
        b.box(q + Vector((0.033 * s, -0.075, 0.015)), (0.035, 0.01, 0.035), INK, bone="hips")


def troll_clothes(R, outfit):
    c = _clothes(R, outfit)
    if R is PROFILE:  # hide the generator's belt and buckle in the skin; troll_extras ties a thin rope on
        c.update(belt=HIDE, buckle=HIDE)
    return c


KINDS = [(HIDE_DARK, "skin"), (BELLY, "skin"), (MOSS, "hair"), (LICHEN, "plain"), (STONE, "stone"), (NAIL, "plain"),
         (TUSK, "plain"), (ROPE, "wood"), (EYE, "plain"), (HAIR, "hair"), (RAG, "leather")]
_extras = mc.extras
_clothes = mc.clothes


def install(mc, R):
    mc.Person.head_troll = lambda self: (head_troll(self), helmet(self, RAG))  # the goblins' leather helm
    mc.Person.arms = troll_arms
    mc.Person.legs = troll_legs
    mc.extras = troll_extras
    mc.clothes = troll_clothes
