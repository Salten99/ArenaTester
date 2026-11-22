"""Builds the Arcadian Beastman (goat head, goat legs) with Pantheon Valley's people generator, so it
matches the game's low-poly people and plays the shared KayKit animations.

    blender -b -P tools/blender/make_beastman.py -- [--preview <folder>]

Writes game/models/own/monster_arcadian_beastman.glb. Needs Pantheon Valley next to this project
(C:/Users/samue/Desktop/GodsGame), whose tools/blender/make_characters.py does the building.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
GODS = os.path.abspath(os.path.join(ROOT, "..", "GodsGame", "tools", "blender"))
sys.path.insert(0, GODS)
import make_characters as mc  # noqa: E402
from mathutils import Vector  # noqa: E402

hexc, shade, INK, SIDES, J = mc.hexc, mc.shade, mc.INK, mc.SIDES, mc.J
# Design council (2026-11-21): a lighter coat framed by near-black legs, arms and mane; dark horns with bone
# tips; a dark goat nose so the hot amber eyes lead the face; gold trinkets for the tzaangor's ornament.
FUR = hexc("9a7a58")        # warm tawny coat
FUR_DARK = hexc("2a1f1a")   # shaggy legs, forearms, beard, mane
MUZZLE = hexc("5a4a3c")     # dark nose
HORN = hexc("2e2620")
HORN_TIP = hexc("d8c8a8")
HOOF = hexc("1b1512")
EYE = hexc("ffb000")        # amber, with a goat's flat bar pupil
GOLD = hexc("d4a020")
WAR_PAINT = hexc("a8261e")

GOAT = dict(mc.MONSTER, skin=FUR, hair=FUR_DARK, beard_color=FUR_DARK, cloth=hexc("5a3a2a"), cloth2=hexc("3f2a20"),
            trim=GOLD, metal=GOLD, animal="goat", feet="goat", outfit_style=None, ears="none",
            tail="short", W=0.82, D=0.85, A=1.05, build={"shoulder": 1.2, "hunch": 0.22},
            looks={"arcadian_beastman": {"outfit": "simple", "bare_chest": True, "bare_arms": True, "necklace": "teeth", "paint": WAR_PAINT}})


def head_goat(self):
    b, hc, hw, hh = self.b, self.hc, self.hw, self.hh
    self.head_loft(scale=0.92)
    # A long, narrow muzzle with a straight bridge (a goat's face is longer and slimmer than a bull's).
    y0, z0 = self.front(0.1) + 0.06, self.hz(0.1)
    b.loft([((0, y0 + 0.04, z0 - 0.02), 0.15, 0.19), ((0, y0 - 0.08, z0 - 0.05), 0.13, 0.15),
            ((0, y0 - 0.18, z0 - 0.08), 0.11, 0.12), ((0, y0 - 0.28, z0 - 0.12), 0.08, 0.09),
            ((0, y0 - 0.30, z0 - 0.13), 0.0, 0.0)], FUR, bone="head", u=mc.X, v=mc.Z)
    nose = Vector((0, y0 - 0.27, z0 - 0.11))
    b.chunk(nose, (0.1, 0.06, 0.07), MUZZLE, bone="head", sides=6)
    for s in (1, -1):  # slit nostrils
        b.box(nose + Vector((0.025 * s, -0.03, 0.012)), (0.022, 0.01, 0.01), INK, bone="head", rot=(0, 0.5 * s, 0))
    b.box(nose + Vector((0, 0.0, -0.045)), (0.07, 0.06, 0.012), INK, bone="head")  # mouth line
    # The beard: a goatee under the chin, short enough not to stab the chest on a nod.
    chin = Vector((0, y0 - 0.17, z0 - 0.19))
    b.tube([chin, chin + Vector((0, 0.02, -0.1)), chin + Vector((0, -0.01, -0.18))], [0.05, 0.04, 0.0], 5, FUR_DARK,
           bone="head")
    # Eyes high on the sides, amber with a flat bar pupil, under a scowling brow.
    for s in (1, -1):
        e = hc + Vector((hw * 0.62 * s, self.front(0.25) * 0.55, hh * 0.25))
        b.chunk(e, (0.06, 0.05, 0.045), EYE, bone="head", sides=6)
        b.box(e + Vector((0.006 * s, -0.022, 0)), (0.045, 0.012, 0.012), INK, bone="head")
        b.box(e + Vector((0.01 * s, -0.01, 0.015)), (0.1, 0.06, 0.025), FUR_DARK, bone="head", rot=(0, -0.45 * s, 0))
    # Long ears drooping out to the sides, a gold ring in the left one.
    for s in (1, -1):
        root = hc + Vector((hw * 0.85 * s, 0.06, hh * 0.15))
        tip = root + Vector((0.2 * s, -0.04, -0.18))
        b.tube([root, root + Vector((0.12 * s, -0.02, -0.07)), tip], [0.035, 0.04, 0.0], 5, FUR, bone="head",
               up_hint=(0, 1, 0), flat=0.35)
        if s == 1:
            b.ring(root.lerp(tip, 0.55) + Vector((0, 0, -0.03)), 0.03, 0.01, GOLD, bone="head", axis=(1, 0, 0), segs=8)
    # Great horns, thick enough to read across the arena: up and back off the brow (an ibex's ridged sweep),
    # then out and curling forward past the ears to frame the face (the tzaangor's crown). They stay within
    # 0.3 m behind the head so they don't sink into the back when it looks up.
    for s in (1, -1):
        base = hc + Vector((hw * 0.4 * s, -0.03, hh * 0.9))
        pts = [base, base + Vector((0.04 * s, 0.1, 0.2)), base + Vector((0.14 * s, 0.26, 0.3)),
               base + Vector((0.3 * s, 0.3, 0.22)), base + Vector((0.44 * s, 0.18, 0.12)), base + Vector((0.5 * s, 0.02, 0.14))]
        b.tube(pts, [0.1, 0.09, 0.075, 0.055, 0.035, 0.0], 6, HORN, bone="head", color2=HORN_TIP, stripe=2)
        b.cone(pts[4], pts[5] + Vector((0.02 * s, -0.03, 0.02)), 0.035, 6, HORN_TIP, bone="head")
        for t in (0.25, 0.5, 0.75):  # ridges across the front of the sweep
            b.chunk(pts[1].lerp(pts[3], t), (0.11, 0.035, 0.04), shade(HORN, 1.4), bone="head", sides=5)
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
        b.tube([hip + Vector((0, 0, 0.06)), hip.lerp(knee, 0.35) + Vector((0, -0.03, 0)), knee + Vector((0, -0.02, 0))],
               [0.13 * L, 0.11 * L, 0.07 * L], 8, FUR, bone=up)
        hock = knee.lerp(ankle, 0.4) + Vector((0, 0.2, 0))
        b.tube([knee + Vector((0, -0.02, 0)), knee.lerp(hock, 0.5), hock], [0.075 * L, 0.065 * L, 0.055 * L], 7,
               FUR_DARK, bone=lo)
        heel = Vector((ankle.x, -0.03, 0.14))
        b.tube([hock, hock.lerp(heel, 0.5), heel], [0.05 * L, 0.038 * L, 0.042 * L], 6, FUR_DARK, bone=lo)
        for k in range(3):  # a ragged fringe of dark fur on the back of the haunch
            q = hip.lerp(knee, 0.2 + 0.25 * k)
            b.chunk(q + Vector((0.05 * s, 0.08, -0.03)), (0.1 * L, 0.1 * L, 0.09), FUR_DARK, bone=up, sides=5)
        b.chunk(hock + Vector((0, 0.03, 0.0)), (0.08, 0.08, 0.1), FUR_DARK, bone=lo, sides=5)  # tuft at the hock
        b.chunk(heel + Vector((0, 0.05, -0.01)), (0.03, 0.03, 0.04), HOOF, bone=lo, sides=5)  # dewclaw
        x = ankle.x
        b.seg(heel, Vector((x, -0.05, 0.08)), 0.045, 0.05, FUR_DARK, bone=f"foot.{side}", sides=6)  # pastern
        for t in (1, -1):  # two toes of the cloven hoof
            b.chunk((x + 0.03 * t, -0.07, 0.05), (0.055, 0.13, 0.1), HOOF, bone=f"foot.{side}", sides=6, taper=0.7)


def goat_arms(self, c):
    """The person's bare arms, with near-black fur on the forearms so dark limbs frame the lighter torso."""
    _arms(self, c)
    for _s, side in SIDES:
        el, wr = J(f"lowerarm.{side}"), J(f"wrist.{side}")
        self.b.tube([el, el.lerp(wr, 0.5), wr], [0.075 * self.A, 0.078 * self.A, 0.058 * self.A], 7, FUR_DARK,
                    bone=f"lowerarm.{side}")


def _kinds(R):
    """The painted texture's material for each of the goat's own colors."""
    extra = [(FUR_DARK, "hair"), (MUZZLE, "skin"), (HORN, "plain"), (HORN_TIP, "plain"), (HOOF, "leather"),
             (EYE, "plain"), (GOLD, "gold"), (WAR_PAINT, "plain")] if R is GOAT else []
    return extra + _kinds_for(R)


def _load_or_empty(name):
    return _load(name) if os.path.exists(os.path.join(mc.DATA, name + ".json")) else []


_legs, _arms, _kinds_for, _load = mc.Person.legs, mc.Person.arms, mc.kinds_for, mc.load


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    prev = argv[argv.index("--preview") + 1] if "--preview" in argv else None
    out = os.path.join(ROOT, "game", "models", "own")
    mc.DATA = os.path.join(ROOT, "game", "data")  # this project's data: the beastman's row
    mc.PROFILES["goat"] = GOAT
    mc.PEOPLE["arcadian_beastman"] = "goat"
    mc.Person.head_goat = head_goat
    mc.Person.legs = goat_legs
    mc.Person.arms = goat_arms
    mc.kinds_for = _kinds
    mc.write_cloth_colors = lambda _out: None  # a monster has no god colors
    mc.load = _load_or_empty
    sys.argv = [sys.argv[0], "--", "--race", "goat", "--files", "monster_arcadian_beastman.glb", "--out", out] + (
        ["--preview", prev] if prev else ["--no-preview"])
    mc.main()
    held = os.path.join(out, "held.json")  # the generator's weapon list; the game reads gen/held.json, not this one
    if os.path.exists(held):
        os.remove(held)


if __name__ == "__main__":
    main()
