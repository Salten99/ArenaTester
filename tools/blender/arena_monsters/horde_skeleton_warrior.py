"""The Skeleton Warrior: a risen dead hoplite (the sown warriors of the hydra's / dragon's teeth). Bare bones with
dark gaps, a heavy-browed skull with glowing sockets, scraps of bronze gear and a tattered red kilt and cloak.
Built by make_arena_monster.py; the spear comes from the game, and so does the hoplon (gear_shield.glb), but
only for the skeletons that block frontal hits, so you can see which ones do."""
import math

import make_characters as mc
from mathutils import Vector

hexc, shade, SIDES, J = mc.hexc, mc.shade, mc.SIDES, mc.J
BONE = hexc("e8dcc0")
BONE_D = hexc("b0a080")     # the shadowed side of bones: pelvis, vertebrae, knobs
GAP = hexc("1e1a1c")        # the dark behind the ribs and inside the sockets
BRONZE = hexc("b87a34")
BRONZE_D = hexc("6e4a22")   # old, darkened bronze
RED = hexc("9a2620")
RED_D = hexc("62181a")
GLOW = hexc("c070ff")
HELM = hexc("5a4022")      # weathered helmet bronze, darker than the shield
VERD = hexc("4f8a74")      # verdigris
SHIELD = hexc("7a5228")
INK = mc.INK  # the horde's purple undead fire (matches the archer and necromancer)

FACE = [GAP, GLOW]  # plain skull: no sockets or mouth, the helm stays
PROFILE = dict(mc.SKELETON, skin=BONE, cloth=BRONZE, cloth2=RED, metal=hexc("4a3018"), trim=RED, animal="skull",
               eyes_glow=GLOW, build={"arm": 0.9, "shoulder": 0.92, "hunch": 0.12},
               shield={}, looks={"horde_skeleton_warrior": {"outfit": "bare"}})  # the shield comes from the game, only on the skeletons that block (#shield)


def bone_limb(b, p0, p1, r, bone):
    """A thin long bone with knobby ends."""
    b.seg(p0, p1, r, r * 0.85, BONE, bone=bone, sides=6)
    b.chunk(p1, (r * 2.6, r * 2.4, r * 2.2), BONE_D, bone=bone, sides=6)


def body(self, c):
    b, W, D, SH = self.b, self.W, self.D, self.SH
    with mc.real_space(b):
        self.legs(c, "bare")
    # Pelvis: a dark bowl with two flared hip blades.
    b.chunk((0, 0.02, 0.5), (0.3 * W, 0.18 * D, 0.13), BONE_D, bone="hips", sides=8, taper=1.3)
    for s in (1, -1):
        b.chunk((0.12 * s * W, 0.02, 0.57), (0.16, 0.13, 0.08), BONE, bone="hips", sides=6, rot=(0, 0.5 * s, 0))
    # Spine: chunky vertebrae from the pelvis to the ribcage, one up the neck.
    for k in range(6):
        z = 0.6 + k * 0.06
        b.chunk((0, 0.05, z), (0.1, 0.09, 0.045), BONE if k % 2 else BONE_D, bone="spine" if z < 0.9 else "chest", sides=6)
    for z in (1.3, 1.37):
        b.chunk((0, 0.03, z), (0.08, 0.08, 0.05), BONE_D, bone="chest", sides=6)
    # Ribcage: a dark core so the gaps read, four curved ribs a side, a breastbone, collarbones.
    b.loft([((0, 0.03, 0.88), 0.15 * W, 0.13 * D), ((0, 0.03, 1.1), 0.22 * W * SH, 0.17 * D),
            ((0, 0.03, 1.27), 0.14 * W, 0.11 * D)], GAP, bone="chest")
    for k in range(4):
        z = 1.2 - k * 0.085
        rx, ry = (0.36 - 0.03 * k) * W * SH, (0.3 - 0.015 * k) * D
        for s in (1, -1):
            pts = [Vector((math.sin(math.radians(a)) * rx * s, -math.cos(math.radians(a)) * ry + 0.03, z + dz))
                   for a, dz in ((170, 0.08), (125, 0.05), (85, 0.0), (45, -0.07), (12, -0.13))]
            b.tube(pts, [0.03, 0.032, 0.03, 0.026, 0.024], 5, BONE, bone="chest")
    for s in (1, -1):  # a short floating rib
        b.tube([(0.06 * s, 0.1 * D, 0.9), (0.2 * W * s, 0.0, 0.87), (0.22 * W * s, -0.1 * D, 0.82)], [0.026, 0.026, 0.0], 5,
               BONE, bone="spine")
    b.box((0, -0.28 * D, 1.08), (0.06, 0.04, 0.3), BONE, bone="chest", taper=(0.7, 1.0))
    for s in (1, -1):
        b.seg((0.03 * s, -0.2 * D, 1.27), (0.3 * W * SH * s, -0.02, 1.29), 0.028, 0.025, BONE, bone="chest", sides=5)
    # A belt and a tattered red kilt of strips (pteruges) of uneven length.
    b.loft([((0, 0.02, 0.53), 0.25 * W, 0.2 * D), ((0, 0.02, 0.58), 0.25 * W, 0.2 * D)], BRONZE_D, bone="hips")
    with mc.real_space(b):
        zb = mc.trunk_z(0.55)
        for k in range(7):
            a = math.radians(-75 + k * 25)
            x, y = math.sin(a) * 0.29 * W, -math.cos(a) * 0.24 * D + 0.02
            ln = (0.16, 0.2, 0.13, 0.18, 0.12, 0.2, 0.15)[k]
            bone = ("upperleg.l" if x > 0 else "upperleg.r") if abs(math.degrees(a)) < 30 and abs(x) > 0.02 else "hips"
            b.box((x, y, zb - ln / 2), (0.08, 0.025, ln), RED if k % 3 else RED_D, bone=bone, rot=(0, 0, a),
                  taper=(0.75, 1.0))
    # A torn red cloak hanging from the left shoulder down the back.
    b.loft([((0.05, 0.23 * D, 1.3), 0.2 * W, 0.025), ((0.0, 0.27 * D, 1.0), 0.26 * W, 0.025),
            ((-0.03, 0.29 * D, 0.85), 0.24 * W, 0.025)], RED, bone="chest", sides=4, u=mc.X, v=mc.Y)
    for x, ln in ((-0.16, 0.12), (-0.05, 0.14), (0.07, 0.08), (0.16, 0.13)):
        b.box((x * W, 0.29 * D, 0.85 - ln / 2), (0.08, 0.03, ln), RED_D, bone="chest", taper=(0.4, 1.0))
    b.chunk((0.24 * W * SH, 0.0, 1.3), (0.1, 0.1, 0.06), BRONZE, bone="chest", sides=6)  # cloak pin
    with mc.real_space(b):
        self.arms(c)


def legs(self, c, feet):
    b = self.b
    for s, side in SIDES:
        hip, knee, ankle = J(f"upperleg.{side}"), J(f"lowerleg.{side}"), J(f"foot.{side}")
        up, lo, ft = f"upperleg.{side}", f"lowerleg.{side}", f"foot.{side}"
        b.chunk(hip + Vector((0, 0, 0.02)), (0.1, 0.1, 0.1), BONE_D, bone=up, sides=6)  # femur head
        bone_limb(b, hip, knee, 0.042, up)
        b.chunk(knee + Vector((0, -0.04, 0)), (0.06, 0.04, 0.06), BONE, bone=lo, sides=5)  # kneecap
        bone_limb(b, knee, ankle + Vector((0, 0, 0.02)), 0.036, lo)
        if side == "l":  # one bronze greave left on the left shin
            b.loft([(knee.lerp(ankle, 0.2), 0.06, 0.06), (knee.lerp(ankle, 0.45), 0.065, 0.065),
                    (knee.lerp(ankle, 0.7), 0.05, 0.05)], BRONZE_D, bone=lo, u=mc.X, v=mc.Y)
        x = ankle.x
        b.chunk((x, 0.0, 0.05), (0.08, 0.1, 0.08), BONE_D, bone=ft, sides=6)  # heel
        for k in (-1, 0, 1):
            b.seg((x + 0.025 * k, -0.04, 0.05), (x + 0.035 * k, -0.17, 0.02), 0.02, 0.016, BONE,
                  bone=f"toes.{side}", sides=5)


def arms(self, c):
    b = self.b
    for s, side in SIDES:
        sh, el, wr = J(f"upperarm.{side}"), J(f"lowerarm.{side}"), J(f"wrist.{side}")
        b.chunk(sh + Vector((0.02 * s, 0, 0.01)), (0.14, 0.14, 0.12), BONE_D, bone=f"upperarm.{side}", sides=6)
        bone_limb(b, sh, el, 0.036, f"upperarm.{side}")
        for o in (0.02, -0.02):  # radius and ulna, a gap between them
            b.seg(el + Vector((0, o, 0)), J(f"hand.{side}").lerp(J(f"hand.{side}", 1), 0.3) + Vector((0, o * 0.5, 0)), 0.02, 0.018, BONE, bone=f"lowerarm.{side}", sides=5)
        b.chunk(wr, (0.05, 0.05, 0.05), BONE_D, bone=f"hand.{side}", sides=5)  # wrist knob
        hc = J(f"hand.{side}").lerp(J(f"hand.{side}", 1), 0.4)
        b.chunk(hc, (0.07, 0.08, 0.08), BONE_D, bone=f"hand.{side}", sides=6, rot=(0, math.pi / 2, 0))
        for k in (-1, 0, 1):  # finger bones curled down
            p0 = hc + Vector((0.02 * k, -0.01, -0.03))
            b.seg(p0, p0 + Vector((0.01 * k, -0.04, -0.06)), 0.014, 0.011, BONE, bone=f"hand.{side}", sides=4)


def head_skull(self):
    b, hc, hw, hd, hh = self.b, self.hc, self.hw, self.hd, self.hh
    # A rounded cranium (ten sides), deeper at the back than a face.
    b.loft([(hc + Vector((0, 0.03, zr * hh * 0.92)), kw * hw * 0.9, kd * hd * 1.0) for zr, kw, kd in self.PROFILE
            if zr >= -0.55], BONE, bone="head", sides=10)
    fy = self.front(0.1) * 0.92
    # Cheekbones flaring under the sockets, a narrower upper jaw between them.
    for s in (1, -1):
        b.chunk((hw * 0.55 * s, fy + 0.05, self.hz(-0.3)), (0.09, 0.12, 0.08), BONE, bone="head", sides=6)
    b.chunk((0, fy + 0.05, self.hz(-0.6)), (hw * 0.75, hw * 0.9, hh * 0.3), BONE, bone="head", sides=8, taper=1.2)
    # Deep sockets sunk under the brow, a small burning eye far inside each.
    for s in (1, -1):
        e = Vector((hw * 0.36 * s, fy + 0.01, self.hz(0.02)))
        b.chunk(e, (0.13, 0.05, 0.12), GAP, bone="head", sides=6)
        b.chunk(e + Vector((0, -0.02, 0)), (0.08, 0.02, 0.08), GLOW, bone="head", sides=5)
        b.box((hw * 0.36 * s, fy - 0.025, self.hz(0.22)), (0.16, 0.07, 0.05), BONE_D, bone="head", rot=(0, -0.3 * s, 0))
    b.cone(Vector((0, fy - 0.005, self.hz(-0.3))), Vector((0, fy - 0.005, self.hz(-0.08))), 0.06, 3, GAP, bone="head")
    # Upper teeth, a dark open mouth, then a narrower lower jaw hanging a little open with its own teeth.
    b.box((0, fy - 0.005, self.hz(-0.74)), (hw * 0.6, 0.035, 0.05), BONE, bone="head")
    for x in (-0.04, 0.0, 0.04):
        b.box((x * hw / 0.29, fy - 0.025, self.hz(-0.74)), (0.008, 0.01, 0.05), GAP, bone="head")
    b.box((0, fy + 0.02, self.hz(-0.86)), (hw * 0.6, 0.04, 0.07), GAP, bone="head")
    b.chunk((0, fy + 0.07, self.hz(-1.05)), (hw * 0.6, hw * 0.85, hh * 0.15), BONE_D, bone="head", sides=8, taper=1.5)
    b.box((0, fy + 0.0, self.hz(-0.96)), (hw * 0.5, 0.035, 0.045), BONE, bone="head")
    # A broken Corinthian helm of weathered bronze: tall dome, brow band, nose guard, the left cheek guard
    # still down beside the socket, the right one torn off, a green verdigris patch.
    b.loft([(hc + Vector((0, 0.03, hh * (0.3 + 1.1 * (zr - 0.3)))), kw * hw * 1.08, kd * hd * 1.1)
            for zr, kw, kd in self.PROFILE if zr >= 0.3] + [(hc + Vector((0, 0.03, hh * 1.12)), hw * 0.25, hd * 0.3)],
           HELM, bone="head", sides=10)
    b.loft([(hc + Vector((0, 0.03, hh * 0.24)), hw * 1.1, hd * 1.12), (hc + Vector((0, 0.03, hh * 0.38)), hw * 1.1,
                                                                    hd * 1.12)], BRONZE_D, bone="head", sides=10)
    b.box((0, self.front(0.3) * 1.1 + 0.01, self.hz(0.0)), (0.06, 0.035, hh * 0.6), HELM, bone="head", taper=(0.7, 1.0))
    b.box((hw * 0.8, fy * 0.45, self.hz(-0.22)), (0.04, hd * 1.0, hh * 1.0), HELM, bone="head", rot=(0, -0.08, 0.12))
    b.box((-hw * 0.8, fy * 0.45, self.hz(0.0)), (0.04, hd * 0.9, hh * 0.5), HELM, bone="head", rot=(0, 0.25, -0.12))  # broken
    for d in ((-0.55, 0.0, 0.6), (-0.7, 0.25, 0.45)):
        b.chunk(hc + Vector((hw * d[0] * 1.08, hd * d[1], hh * d[2])), (0.06, 0.13, 0.1), VERD, bone="head", sides=5)
    # A long horsehair crest ridge, front to back, trailing down behind the head.
    top = hh * 1.05
    for k in range(7):
        y = -hd * 0.6 + k * hd * 0.25
        h = 0.16 - 0.01 * abs(k - 2)
        b.chunk(hc + Vector((0, y, top + h * 0.45 - 0.012 * (k - 2) ** 2)), (0.06, 0.09, h),
                RED if k % 2 else hexc("c8322a"), bone="head", sides=5)
    back = hc + Vector((0, hd * 1.0, top - 0.06))
    b.tube([back, back + Vector((0, 0.08, -0.1)), back + Vector((0, 0.12, -0.2))], [0.045, 0.04, 0.0], 5, RED_D,
           bone="head", flat=0.5)


def hoplon(p, kind, R):
    """A big, slightly domed hoplon of dark bronze: rim, one red blazon ring, a boss."""
    b = p.b
    with mc.real_space(b):
        c = J("lowerarm.l").lerp(J("wrist.l"), 0.5) + Vector((0, -0.1, 0))
        b.loft([(c + Vector((0, 0.02, 0)), 0.3, 0.3), (c + Vector((0, -0.015, 0)), 0.31, 0.31),
                (c + Vector((0, -0.045, 0)), 0.25, 0.25), (c + Vector((0, -0.06, 0)), 0.14, 0.14)], SHIELD,
               bone="lowerarm.l", u=mc.X, v=mc.Z, sides=12)
        b.ring(c + Vector((0, -0.02, 0)), 0.3, 0.03, BRONZE_D, bone="lowerarm.l", axis=(0, 1, 0), segs=12)
        b.ring(c + Vector((0, -0.04, 0)), 0.2, 0.022, RED, bone="lowerarm.l", axis=(0, 1, 0), segs=12)
        b.chunk(c + Vector((0, -0.075, 0)), (0.09, 0.06, 0.09), BRONZE_D, bone="lowerarm.l", sides=6)


KINDS = [(BONE, "plain"), (BONE_D, "plain"), (GAP, "plain"), (BRONZE, "metal"), (BRONZE_D, "metal"),
         (RED, "cloth"), (RED_D, "cloth"), (GLOW, "plain"), (HELM, "metal"), (VERD, "metal"), (SHIELD, "metal")]


def install(mc, R):
    mc.Person.head_skull = head_skull
    mc.Person.body = body
    mc.Person.legs = legs
    mc.Person.arms = arms
    mc.shield = hoplon
