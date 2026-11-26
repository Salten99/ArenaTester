"""The goblins: small, wiry, green raiders. A wide, low head with a hooked nose that juts far forward, a wide grin
of small pointed teeth with underbite tusks, a heavy brow over big yellow eyes and long back-swept ears; bare
ribby green bodies in dark scavenged leather with one red accent. The warrior wears a dented, too-big bronze
helmet tilted on its head, a single pauldron and a ragged loincloth; the archer (horde_goblin_archer.py) wears a
dark hide hood, a leather vest, a red scarf and a quiver. Built by make_arena_monster.py."""
import make_characters as mc
from mathutils import Vector

hexc, shade, INK, SIDES, J = mc.hexc, mc.shade, mc.INK, mc.SIDES, mc.J
SKIN = hexc("79a83e")       # bright leaf green: the brightest value on the body
SKIN_DARK = hexc("4f7428")  # brow, nostrils, ear insides
EYE = hexc("ffd23a")
TOOTH = hexc("efe6cc")
GUM = hexc("3a1a18")
DARK = hexc("2e2420")       # scavenged leathers, near-black against the green
RAG = hexc("b0302a")        # the one accent: red rags
BRONZE = hexc("b8873a")
BONE = mc.BONE_C
ROPE = hexc("a08a5a")
WARRIOR, ARCHER = "horde_goblin_warrior", "horde_goblin_archer"

PROFILE = dict(mc.MONSTER, skin=SKIN, hair=DARK, cloth=DARK, cloth2=DARK, trim=RAG, metal=BRONZE, animal="goblin",
               ears="none", eyes_glow=EYE, W=0.68, D=0.66, A=1.1, hs=1.75, head=(1.35, 1.05, 0.95),
               build={"hunch": 0.3, "arm": 1.15, "leg": 0.78, "shoulder": 0.86},
               hats={}, held={WARRIOR: "gear_saber", ARCHER: "weapon_bow"},
               looks={WARRIOR: {"outfit": "patch", "bare_chest": True, "bare_arms": True, "bare_feet": True, "goblin": "warrior"},
                      ARCHER: {"outfit": "leather", "bare_arms": True, "bare_feet": True, "goblin": "archer"}})
HEIGHT = 1.25
KINDS = [(SKIN_DARK, "skin"), (DARK, "leather"), (RAG, "cloth"), (BRONZE, "metal"), (ROPE, "cloth"), (EYE, "plain"),
         (TOOTH, "plain"), (GUM, "plain")]


def head_goblin(self):
    b, hc, hw, hh = self.b, self.hc, self.hw, self.hh
    self.head_loft()
    for s in (1, -1):  # cheekbones: the skull is widest low, at the cheeks
        b.chunk(hc + Vector((hw * 0.75 * s, self.front(-0.3) * 0.6, -hh * 0.3)), (0.16, 0.16, 0.14), SKIN, bone="head",
                sides=6)
    # heavy brow ridge over big glowing eyes
    yb = self.front(0.25)
    b.chunk((0, yb - 0.02, self.hz(0.3)), (hw * 1.7, 0.09, 0.08), SKIN_DARK, bone="head", sides=6)
    for s in (1, -1):
        e = Vector((hw * 0.4 * s, yb + 0.01, self.hz(0.12)))
        b.chunk(e, (0.14, 0.05, 0.12), EYE, bone="head", sides=6)
        b.box(e + Vector((0, -0.022, 0)), (0.04, 0.01, 0.06), INK, bone="head")  # big round-ish pupil
    # a big hooked nose projecting well forward and hanging down
    yn, zn = self.front(-0.05), self.hz(-0.05)
    b.tube([Vector((0, yn + 0.03, zn + 0.07)), Vector((0, yn - 0.16, zn)), Vector((0, yn - 0.26, zn - 0.08)),
            Vector((0, yn - 0.22, zn - 0.2))], [0.07, 0.075, 0.05, 0.0], 6, SKIN, bone="head")
    for s in (1, -1):
        b.chunk(Vector((0.04 * s, yn - 0.07, zn - 0.07)), (0.06, 0.07, 0.06), SKIN_DARK, bone="head", sides=5)
    # a wide grin: dark mouth, a row of small pointed teeth, underbite tusks rising from the jaw
    ym, zm = self.front(-0.5) - 0.01, self.hz(-0.5)
    b.box((0, ym, zm), (hw * 1.4, 0.03, 0.06), GUM, bone="head")
    for k in range(-3, 4):
        b.cone(Vector((0.035 * k, ym - 0.012, zm + 0.03)), Vector((0.035 * k, ym - 0.014, zm - 0.005)), 0.014, 3, TOOTH,
               bone="head")
    b.chunk((0, ym + 0.02, self.hz(-0.75)), (hw * 1.3, 0.12, 0.1), SKIN, bone="head", sides=6)  # jutting chin
    for s in (1, -1):
        p = Vector((hw * 0.55 * s, ym - 0.02, zm - 0.04))
        b.cone(p, p + Vector((0.02 * s, -0.01, 0.12)), 0.028, 4, TOOTH, bone="head")
    # long ears swept out and back, drooping at the tip; a notch in the right, a bronze ring in the left
    for s in (1, -1):
        root = hc + Vector((hw * 0.92 * s, 0.04, 0.05 * hh))
        mid, tip = root + Vector((0.28 * s, 0.12, 0.1)), root + Vector((0.55 * s, 0.24, 0.08))
        b.tube([root, mid, tip], [0.17, 0.13, 0.0], 4, SKIN, bone="head", flat=0.55, up_hint=(0, 0, 1))
        b.tube([root + Vector((0.02 * s, -0.02, 0)), mid + Vector((0, -0.02, 0))], [0.06, 0.035], 4, SKIN_DARK,
               bone="head", flat=0.4, up_hint=(0, 0, 1))
        if s == 1:
            b.ring(root.lerp(mid, 0.6) + Vector((0, 0, -0.06)), 0.035, 0.011, BRONZE, bone="head", axis=(0, 1, 0), segs=8)
    if self.look.get("goblin") == "warrior":
        helmet(self)
    else:
        hood(self)


def helmet(self):
    """A dented, too-big bronze helmet tilted to one side: low dome, nasal bar, red crest stub, one cheek guard."""
    b, hc, hw, hh, hd = self.b, self.hc, self.hw, self.hh, self.hd
    col, top, t = shade(BRONZE, 0.75), hc + Vector((0.03, 0.02, hh * 0.75)), 0.15  # t: tilt in radians, as x lean per z

    def at(z):
        return top + Vector((t * z, 0, z))
    b.loft([(at(-0.04), hw * 1.05, hd * 1.08), (at(0.1), hw * 1.0, hd * 1.02), (at(0.22), hw * 0.62, hd * 0.66),
            (at(0.26), 0.0, 0.0)], col, bone="head", sides=7)
    b.loft([(at(-0.07), hw * 1.1, hd * 1.13), (at(-0.03), hw * 1.1, hd * 1.13)], shade(BRONZE, 0.55), bone="head",
           sides=7)  # rim
    b.chunk(at(0.12) + Vector((0.12, -0.1, 0)), (0.08, 0.04, 0.07), shade(BRONZE, 0.5), bone="head", sides=5)  # dent
    b.box(at(0.26), (0.06, 0.3, 0.15), RAG, bone="head")  # crest stub
    b.box(Vector((0, self.front(0.35) - 0.03, self.hz(0.4))), (0.025, 0.02, 0.12), col, bone="head")  # nasal bar
    b.box(hc + Vector((-hw * 1.15, self.front(-0.2) * 0.5, -hh * 0.15)), (0.03, 0.12, 0.2), col, bone="head")  # cheek guard


def hood(self):
    """The archer's dark hide hood: a peak hanging forward past the brow and a cowl draping to the shoulders."""
    b, hc, hw, hh, hd = self.b, self.hc, self.hw, self.hh, self.hd
    self.head_loft(scale=1.1, z_from=-0.1, shift=(0, 0.04, 0.03), color=DARK)
    b.tube([hc + Vector((0, -hd * 0.3, hh * 1.05)), Vector((0, self.front(0.4) - 0.1, self.hz(0.45)))],
           [hw * 0.75, 0.0], 4, DARK, bone="head", flat=0.35, up_hint=(0, 0, 1))  # peak hanging over the brow
    b.cone(hc + Vector((0, hd * 0.7, hh * 0.7)), hc + Vector((0, hd * 1.4, hh * 0.1)), 0.14, 5, DARK, bone="head")
    b.loft([((0, 0.02, 1.36), 0.3 * self.W, 0.24 * self.D), ((0, 0.04, 1.22), 0.42 * self.W, 0.32 * self.D)], DARK,
           bone="chest", sides=7)  # cowl on the shoulders


def goblin_arms(self, c):
    """Bare wiry green arms with one thin dark wrap per forearm and green hands."""
    b, A = self.b, self.A
    for s, side in SIDES:
        sh, el, wr = J(f"upperarm.{side}"), J(f"lowerarm.{side}"), J(f"wrist.{side}")
        b.chunk(sh + Vector((0.03 * s, 0, 0.02)), (0.16 * A, 0.16 * A, 0.15 * A), SKIN, bone=f"upperarm.{side}")
        b.tube([sh, sh.lerp(el, 0.45), el], [0.065 * A, 0.07 * A, 0.055 * A], 7, SKIN, bone=f"upperarm.{side}")
        b.tube([el, el.lerp(wr, 0.3), wr], [0.055 * A, 0.06 * A, 0.045 * A], 7, SKIN, bone=f"lowerarm.{side}")
        b.seg(el.lerp(wr, 0.6), el.lerp(wr, 0.75), 0.05 * A, 0.05 * A, DARK, bone=f"lowerarm.{side}")
        hc = J(f"hand.{side}").lerp(J(f"hand.{side}", 1), 0.4)
        b.chunk(hc + Vector((0, -0.005, -0.008)), (0.15 * A, 0.13 * A, 0.15 * A), SKIN, bone=f"hand.{side}", rot=(0, 1.5708, 0))
        b.chunk(hc + Vector((-0.03 * s, -0.055 * A, -0.015)), (0.05 * A, 0.04, 0.055), SKIN_DARK, bone=f"hand.{side}")


def goblin_legs(self, c, feet):
    """Thin bare green legs that meet long, clawed feet (shin, ankle and foot overlap so nothing gaps)."""
    b, L = self.b, self.L
    for s, side in SIDES:
        hip, knee, ankle = J(f"upperleg.{side}"), J(f"lowerleg.{side}"), J(f"foot.{side}")
        b.tube([hip + Vector((0, 0, 0.06)), hip.lerp(knee, 0.5), knee], [0.1 * L, 0.085 * L, 0.065 * L], 7, SKIN,
               bone=f"upperleg.{side}")
        b.chunk(knee + Vector((0, -0.02, 0)), (0.11 * L, 0.11, 0.1), SKIN, bone=f"lowerleg.{side}", sides=6)  # knobbly knee
        b.tube([knee, knee.lerp(ankle, 0.5) + Vector((0, 0.01, 0)), ankle + Vector((0, 0, -0.03))],
               [0.065 * L, 0.06 * L, 0.05 * L], 7, SKIN, bone=f"lowerleg.{side}")
        b.seg(knee.lerp(ankle, 0.55), knee.lerp(ankle, 0.85), 0.07 * L, 0.065 * L, DARK, bone=f"lowerleg.{side}")  # wrap
        x = ankle.x
        heel = Vector((x, ankle.y + 0.04, 0.05))
        b.tube([ankle + Vector((0, 0, 0.02)), heel, Vector((x, -0.14, 0.04))], [0.07, 0.08, 0.06], 6, SKIN,
               bone=f"foot.{side}")
        for k in (-1, 0, 1):  # three long toes, each with a dark claw
            t0, t1 = Vector((x + 0.03 * k, -0.13, 0.035)), Vector((x + 0.06 * k, -0.24, 0.025))
            b.seg(t0, t1, 0.025, 0.02, SKIN, bone=f"toes.{side}", sides=5)
            b.cone(t1, t1 + Vector((0.01 * k, -0.06, -0.02)), 0.018, 4, DARK, bone=f"toes.{side}")


def pauldron(b):
    """One heavy flattened bronze plate on the left shoulder, with a darker rim."""
    sh = J("upperarm.l")
    b.chunk(sh + Vector((0.05, 0, 0.09)), (0.3, 0.26, 0.1), BRONZE, bone="upperarm.l", sides=6, rot=(0, -0.4, 0))
    b.chunk(sh + Vector((0.06, 0, 0.06)), (0.32, 0.28, 0.04), shade(BRONZE, 0.55), bone="upperarm.l", sides=6,
            rot=(0, -0.4, 0))


def goblin_extras(p, look, R):
    _extras(p, look, R)
    kind = look.get("goblin")
    if not kind:
        return
    b, W, D = p.b, p.W, p.D
    b.loft([((0, 0, 0.6), 0.33 * W, 0.27 * D), ((0, 0, 0.66), 0.33 * W, 0.27 * D)], ROPE, bone="hips")  # rope belt
    for s in (1, -1):  # a pouch on each hip
        b.chunk((0.3 * W * s, -0.05, 0.53), (0.1, 0.1, 0.12), DARK if s > 0 else shade(ROPE, 0.7), bone="hips", sides=6)
    if kind == "warrior":
        # ragged loincloth: a red front flap with a torn hem, a dark back flap
        b.box((0, -0.28 * D, 0.45), (0.2 * W, 0.03, 0.26), RAG, bone="hips")
        for k in (-1, 1):
            b.cone(Vector((0.05 * k, -0.28 * D, 0.33)), Vector((0.05 * k, -0.28 * D, 0.26)), 0.04, 3, RAG, bone="hips")
        b.box((0, 0.28 * D, 0.45), (0.24 * W, 0.03, 0.28), DARK, bone="hips")
        # one mismatched pauldron on the left shoulder, strapped across the chest
        with mc.real_space(b):  # arm joints live in real space, like the generator's arms
            pauldron(b)
        b.box((0, -0.24 * D, 1.0), (0.05, 0.02, 0.4), DARK, bone="chest", rot=(0, 0.8, 0))
        for x in (-0.08, 0.0, 0.08):  # bone trinkets hung from the belt
            b.chunk((x, -0.3 * D, 0.55), (0.03, 0.03, 0.07), BONE, bone="hips", sides=5)
    else:
        b.loft([((0, 0, 1.15), 0.36 * W, 0.29 * D), ((0, 0, 1.24), 0.34 * W, 0.27 * D)], RAG, bone="chest")  # red scarf
        b.box((0.08, -0.3 * D, 1.02), (0.1, 0.03, 0.25), RAG, bone="chest", rot=(0, 0.3, 0))  # its loose end
        # quiver slung across the back at ~0.5 rad, dark against the mid-brown vest, five fletchings over the left shoulder
        q0, q1 = Vector((-0.14, 0.3 * D + 0.04, 0.75)), Vector((0.12, 0.3 * D + 0.06, 1.32))
        b.seg(q0, q1, 0.08, 0.09, DARK, bone="chest")
        for i in range(5):
            o = Vector(((i - 2) * 0.03, (i % 2) * 0.03, 0))
            b.cone(q1 + o, q1 + o + Vector((0.07, 0.0, 0.12)), 0.03, 3, BONE, bone="chest")
        b.box((0, -0.27 * D, 0.47), (0.18 * W, 0.03, 0.22), DARK, bone="hips")  # short loincloth


_extras = mc.extras


def install(mc, R):
    mc.Person.head_goblin = head_goblin
    mc.Person.legs = goblin_legs
    mc.Person.arms = goblin_arms
    mc.extras = goblin_extras
