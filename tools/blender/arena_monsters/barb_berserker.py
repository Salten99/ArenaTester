"""The Barbarian Berserker: a broad northern savage (the Greeks' wild outsider) in a wolf pelt worn head and all,
bare scarred torso streaked with blue woad, wild hair, a braided beard, leather wraps and fur boots. Built by
make_arena_monster.py; the battle axe in hand comes from the game."""
import make_characters as mc
from mathutils import Vector

hexc, shade, INK, SIDES, J = mc.hexc, mc.shade, mc.INK, mc.SIDES, mc.J
SKIN = hexc("d39a74")
HAIR = hexc("8a3a1e")       # rust red: the northerner, apart from every dark-haired Greek
PELT = hexc("6e6a62")       # grey wolf
PELT_DARK = hexc("4a4540")
PELT_LIGHT = hexc("8f887a")
WOAD = hexc("2a6ad8")
SCAR = hexc("e8b8a0")
LEATHER = hexc("4a3222")
WRAP = hexc("8a6a48")
BRONZE = hexc("c08a3a")
BONE = hexc("e8dcc0")
EYE = hexc("ff6a20")       # one hot focal point

UNIT = "barb_berserker"
FACE = [EYE, INK, BONE, SCAR, WOAD]  # plain face: the wolf hood, hair and beard stay
PROFILE = dict(mc.BARB, skin=SKIN, hair=HAIR, cloth=LEATHER, cloth2=hexc("7a5a3c"), trim=WRAP, shield={}, outfit_style=None, hair_style="long",
               W=1.12, D=1.05, A=1.15, build={"shoulder": 1.5, "arm": 1.08, "hunch": 0.18},
               looks={UNIT: {"outfit": "simple", "bare_chest": True, "beard": "", "necklace": "teeth", "bare_feet": True}})
HEIGHT = 1.9


def berserker(p, look, R):
    _extras(p, look, R)
    b, W, D, hc, hw, hh = p.b, p.W, p.D, p.hc, p.hw, p.hh
    # Wolf head worn as a hood: a fur cap over the skull, the wolf's snout jutting over the brow, fangs down.
    p.head_loft(scale=1.13, z_from=0.25, shift=(0, 0.03, 0.02), color=PELT)
    brow = Vector((0, p.front(0.55) + 0.02, p.hz(0.6)))
    # The wolf's skull: a broad forehead tapering into a long muzzle well out past his brow.
    b.loft([(brow + Vector((0, 0.06, 0.05)), 0.17, 0.11), (brow + Vector((0, -0.08, 0.01)), 0.15, 0.09),
            (brow + Vector((0, -0.18, -0.03)), 0.12, 0.09), (brow + Vector((0, -0.28, -0.05)), 0.09, 0.07)], PELT,
           bone="head", u=mc.X, v=mc.Z)
    b.chunk(brow + Vector((0, -0.31, -0.04)), (0.08, 0.06, 0.06), INK, bone="head", sides=5)  # nose
    b.box(brow + Vector((0, -0.08, 0.075)), (0.06, 0.4, 0.03), PELT_DARK, bone="head")  # dark ridge down the snout
    for k in range(6):  # the upper teeth, a row along his forehead
        x = (k - 2.5) * 0.034
        b.cone(brow + Vector((x, -0.06, -0.09)), brow + Vector((x, -0.06, -0.18 if k in (0, 5) else -0.13)),
               0.022, 3, BONE, bone="head")
    for s in (1, -1):
        e = brow + Vector((0.11 * s, -0.08, 0.045))
        b.chunk(e, (0.07, 0.06, 0.05), INK, bone="head", sides=5)  # empty eye hole
        b.chunk(e + Vector((0.008 * s, -0.012, 0)), (0.04, 0.03, 0.03), EYE, bone="head", sides=4)  # glint
        ear = hc + Vector((hw * 0.6 * s, 0.04, hh * 1.0))
        b.tube([ear, ear + Vector((0.06 * s, 0.08, 0.13))], [0.09, 0.0], 4, PELT, bone="head", flat=0.5, up_hint=(0, 1, 0))
        b.box(ear + Vector((0, -0.025, 0.06)), (0.06, 0.01, 0.08), PELT_DARK, bone="head")  # inner ear
        # The pelt's sides drape past his cheeks to the shoulders.
        top = hc + Vector((hw * 1.08 * s, 0.03, hh * 0.35))
        b.tube([top, top + Vector((0.03 * s, 0.0, -hh * 0.9)), top + Vector((0.06 * s, 0.04, -hh * 1.7))],
               [0.06, 0.06, 0.02], 4, PELT, bone="head", flat=0.5, up_hint=(1, 0, 0))
    b.box(hc + Vector((0, hw * 0.4, hh * 1.0)), (0.07, 0.3, 0.05), PELT_DARK, bone="head", rot=(0.6, 0, 0))  # ridge
    # Wild hair spiking out under the pelt.
    for k in range(5):
        t = k / 4 * 2 - 1
        root = hc + Vector((hw * 1.05 * t, 0.02 + 0.08 * (1 - abs(t)), -hh * 0.05))
        b.tube([root, root + Vector((0.18 * t, 0.06, -0.32 - 0.08 * (k % 2)))], [0.08, 0.0], 4,
               HAIR if k % 2 else shade(HAIR, 0.8), bone="head")
    # Blue woad across the eyes, a scar down the cheek.
    b.box((0, p.front(0.22) - 0.01, p.hz(0.22)), (hw * 1.85, 0.03, 0.06), WOAD, bone="head")
    for s in (1, -1):  # his own glaring eyes in the band
        b.chunk((0.07 * s, p.front(0.22) - 0.03, p.hz(0.22)), (0.03, 0.02, 0.03), EYE, bone="head", sides=4)
    b.box((0.09, p.front(-0.15) - 0.01, p.hz(-0.1)), (0.02, 0.02, 0.14), SCAR, bone="head", rot=(0, 0.3, 0))
    # Braided beard: a full jaw and two braids with bronze rings.
    b.loft([((0, p.front(-0.2) + 0.1, p.hz(-0.2)), hw * 0.85, 0.13), ((0, p.front(-0.6) + 0.06, p.hz(-0.75)), hw * 0.9, 0.13),
            ((0, p.front(-0.9) + 0.03, p.hz(-1.05)), hw * 0.55, 0.1)], HAIR, bone="head")
    p.mustache(HAIR)
    for s in (1, -1):
        top = Vector((0.06 * s, p.front(-0.9) + 0.02, p.hz(-1.0)))
        b.tube([top, top + Vector((0.01 * s, -0.02, -0.12)), top + Vector((0, -0.01, -0.22))], [0.04, 0.035, 0.02], 5,
               shade(HAIR, 0.85), bone="head")
        b.ring(top + Vector((0, -0.015, -0.14)), 0.042, 0.015, BRONZE, bone="head", segs=6)
    # The pelt: a shaggy mantle over the shoulders and down the back, the forelegs knotted on the chest.
    for k in range(5):  # one hulking fur hump over the shoulders
        a = k * mc.math.pi / 4
        q = Vector((mc.math.cos(a) * 0.3 * W, 0.06 + mc.math.sin(a) * 0.1 * D, 1.3 + 0.06 * (k in (0, 4))))
        b.chunk(q, (0.32, 0.26, 0.24), PELT if k % 2 else PELT_LIGHT, bone="chest", sides=5)
    # The hide down the back, hugging the shoulder blades and tapering to ragged points and the tail.
    b.loft([((0, 0.25 * D + 0.04, 1.27), 0.34 * W, 0.03), ((0, 0.29 * D + 0.03, 1.05), 0.33 * W, 0.03),
            ((0, 0.26 * D + 0.03, 0.9), 0.27 * W, 0.025)], PELT, bone="chest", sides=4, u=mc.X, v=mc.Y)
    b.loft([((0, 0.26 * D + 0.03, 0.92), 0.27 * W, 0.025), ((0, 0.23 * D + 0.03, 0.7), 0.21 * W, 0.025)], PELT,
           bone="spine", sides=4, u=mc.X, v=mc.Y)
    b.box((0, 0.27 * D + 0.05, 1.0), (0.06, 0.02, 0.5), PELT_DARK, bone="chest")  # dark spine stripe
    for x in (-0.14, 0.14):
        b.cone(Vector((x * W, 0.24 * D + 0.03, 0.72)), Vector((x * 1.2 * W, 0.25 * D + 0.04, 0.5)), 0.05, 3, PELT,
               bone="spine")
    b.tube([Vector((0, 0.24 * D + 0.04, 0.6)), Vector((0, 0.26 * D + 0.06, 0.45)), Vector((0, 0.27 * D + 0.05, 0.28))],
           [0.07, 0.065, 0.0], 5, PELT_DARK, bone="hips")  # the wolf's tail
    for s in (1, -1):
        sh = Vector((0.27 * W * s, -0.05, 1.27))
        knot = Vector((0.04 * s, -0.27 * D - 0.02, 1.13))
        b.tube([sh, sh.lerp(knot, 0.5) + Vector((0, -0.05, 0.02)), knot], [0.09, 0.08, 0.06], 5, PELT, bone="chest")
        b.tube([knot, knot + Vector((0.05 * s, -0.03, -0.18))], [0.05, 0.04], 5, PELT, bone="chest")
        for f in (-1, 0, 1):
            b.cone(knot + Vector((0.05 * s + 0.02 * f, -0.04, -0.18)), knot + Vector((0.05 * s + 0.025 * f, -0.06, -0.24)),
                   0.012, 4, BONE, bone="chest")
    # Woad on the chest and belly, scars across the ribs, a bronze torc.
    for s in (1, -1):  # bands curving under each pec, a chevron on the belly
        for x0, z0, r in ((0.15, 1.01, 0.15), (0.23, 1.05, 0.6)):
            b.box((x0 * s, -0.27 * D - 0.004, z0), (0.1, 0.012, 0.035), WOAD, bone="chest", rot=(0, r * s, 0))
        b.box((0.07 * s, -0.26 * D, 0.93), (0.15, 0.012, 0.035), WOAD, bone="chest", rot=(0, -0.6 * s, 0))
    b.box((-0.1, -0.28 * D - 0.008, 1.05), (0.025, 0.02, 0.22), SCAR, bone="chest", rot=(0, 0.7, 0))
    b.box((0.08, -0.26 * D - 0.008, 0.72), (0.18, 0.02, 0.02), SCAR, bone="spine", rot=(0, 0.2, 0))
    b.ring((0, -0.04, 1.3), 0.15 * W, 0.022, BRONZE, bone="chest", segs=10)
    with mc.real_space(b):
        for s, side in SIDES:
            # Woad bands on the upper arms, leather wraps on the forearms.
            sh, el, wr = J(f"upperarm.{side}"), J(f"lowerarm.{side}"), J(f"wrist.{side}")
            for t in (0.35, 0.65):
                b.chunk(sh.lerp(el, t), (0.17 * p.A, 0.17 * p.A, 0.025), WOAD, bone=f"upperarm.{side}", sides=6)
            for t in (0.2, 0.5, 0.8):
                b.chunk(el.lerp(wr, t), (0.165 * p.A, 0.165 * p.A, 0.035), WRAP, bone=f"lowerarm.{side}", sides=8)
            # Fur boots to mid-shin with leather cross-wraps above, and a bone charm at the hip.
            knee, ankle = J(f"lowerleg.{side}"), J(f"foot.{side}")
            for k in (0, 3):
                b.chunk(knee.lerp(ankle, 0.5) + Vector((0.06 * ((k % 2) * 2 - 1), 0.04 * (k // 2 * 2 - 1), 0)),
                        (0.12, 0.12, 0.14), PELT_DARK, bone=f"lowerleg.{side}", sides=5)
            for k, t in enumerate((0.2, 0.35)):  # cross-gartering from boot to knee
                b.chunk(knee.lerp(ankle, t), (0.19 * p.L, 0.19 * p.L, 0.025), WRAP, bone=f"lowerleg.{side}", sides=6,
                        rot=(0, 0.4 if k % 2 else -0.4, 0))
            b.chunk(Vector((ankle.x, -0.04, 0.1)), (0.17, 0.32, 0.09), PELT_DARK, bone=f"foot.{side}", sides=6)
    for k in (0, 1, 5, 6):  # a fur kilt of pelt strips at the sides (the front ones ride the thighs, below)
        a = -mc.math.pi / 2 + (k - 3) * 0.5
        q = Vector((mc.math.cos(a) * 0.3 * W, mc.math.sin(a) * 0.25 * D, 0.45))
        b.chunk(q, (0.14, 0.08, 0.3), PELT if k % 2 else PELT_DARK, bone="hips", sides=4, taper=0.6)
    with mc.real_space(b):
        for s, side in SIDES:
            q = J(f"upperleg.{side}") + Vector((0, -0.13, -0.08))
            b.chunk(q, (0.14, 0.08, 0.3), PELT_DARK if s > 0 else PELT, bone=f"upperleg.{side}", sides=4, taper=0.6)
        b.chunk(J("hips") + Vector((0, -0.16, -0.12)), (0.14, 0.08, 0.3), PELT, bone="hips", sides=4, taper=0.6)
        hip = J("hips")
        b.tube([hip + Vector((0.3 * W, -0.12, 0.15)), hip + Vector((0.32 * W, -0.13, 0.0))], [0.012, 0.012], 4, LEATHER,
               bone="hips")
        b.chunk(hip + Vector((0.32 * W, -0.14, -0.03)), (0.06, 0.03, 0.08), BONE, bone="hips", sides=5)
        b.chunk(hip + Vector((0.26 * W, -0.15, -0.02)), (0.05, 0.03, 0.06), BRONZE, bone="hips", sides=6)


KINDS = [(PELT, "hair"), (PELT_DARK, "hair"), (PELT_LIGHT, "hair"), (HAIR, "hair"), (WOAD, "plain"), (SCAR, "skin"),
         (WRAP, "leather"), (LEATHER, "leather"), (BRONZE, "gold"), (BONE, "plain"), (EYE, "plain")]
_extras = mc.extras


def no_bracers(R, outfit):
    c = _clothes(R, outfit)
    if R is PROFILE:  # his own forearm wraps replace the profile's bracers
        c.update(bracer=SKIN, cuff=SKIN)
    return c


_clothes = mc.clothes


def install(mc, R):
    mc.extras = berserker
    mc.clothes = no_bracers
