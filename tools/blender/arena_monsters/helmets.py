"""Shared fantasy helmets, sized off each monster's head (hw, hh, hd) so one shape fits a goblin or a troll.
Bold silhouettes over detail: horns, spikes, brims and crests read across the arena; a riveted band adds a little
craft. Each is called from a monster's install(), after its own head."""
import math

import make_characters as mc
from mathutils import Vector

hexc, shade = mc.hexc, mc.shade
IRON = hexc("70767c")
BRONZE = hexc("c08a3a")
BONE = mc.BONE_C
GOLD = hexc("d4a020")


def _band(self, z, color, scale=1.18, rivets=None):
    """A thick band around the head at height z (fraction of hh), with rivets along the front half."""
    b, hc, hw, hh, hd = self.b, self.hc, self.hw, self.hh, self.hd
    c = hc + Vector((0, 0.04, hh * z))
    b.loft([(c + Vector((0, 0, -hh * 0.08)), hw * scale, hd * scale), (c + Vector((0, 0, hh * 0.08)), hw * scale, hd * scale)],
           color, bone="head", sides=12)
    for k in range(-3, 4) if rivets else ():
        a = k * 0.42
        p = c + Vector((hw * scale * math.sin(a), -hd * scale * math.cos(a), 0))
        b.chunk(p, (0.035, 0.035, 0.035), rivets, bone="head", sides=6)


def horned_iron(self, horn=BONE):
    """An iron war-cap: riveted brow band, a ridge and spike on top, two thick horns curving out and up."""
    b, hc, hw, hh = self.b, self.hc, self.hw, self.hh
    self.head_loft(scale=1.14, z_from=0.0, shift=(0, 0.04, 0.04), color=IRON)
    _band(self, 0.12, shade(IRON, 0.6), rivets=shade(IRON, 1.4))
    b.box(hc + Vector((0, 0.04, hh * 1.0)), (0.05, hw * 1.4, 0.06), shade(IRON, 0.6), bone="head")  # ridge
    b.cone(hc + Vector((0, 0.04, hh * 1.02)), hc + Vector((0, 0.02, hh * 1.5)), 0.06, 6, shade(IRON, 1.3), bone="head")
    for s in (1, -1):
        r = hc + Vector((hw * 0.95 * s, 0.04, hh * 0.5))
        b.tube([r, r + Vector((hw * 0.75 * s, 0, hh * 0.08)), r + Vector((hw * 1.3 * s, -0.03, hh * 0.7)),
                r + Vector((hw * 1.2 * s, -hw * 0.4, hh * 1.4))], [hw * 0.28, hw * 0.22, hw * 0.13, 0.0], 8, horn,
               bone="head")
        b.loft([(r + Vector((hw * 0.08 * s, 0, 0)), hw * 0.3, hw * 0.3), (r + Vector((hw * 0.16 * s, 0, 0)), hw * 0.3,
               hw * 0.3)], shade(IRON, 0.6), bone="head", sides=8, u=(0, 1, 0), v=(0, 0, 1))  # horn collar


def spangen(self, color=BRONZE):
    """A pointed war-helm: a dome rising to a spike, four ribs, a riveted band low on the brow (it shades the face
    instead of a brow) and a mail drape over the nape."""
    b, hc, hw, hh, hd = self.b, self.hc, self.hw, self.hh, self.hd
    self.head_loft(scale=1.18, z_from=0.4, shift=(0, 0.04, 0.1), color=color)
    top = hc + Vector((0, 0.04, hh * 1.75))
    b.cone(hc + Vector((0, 0.04, hh * 1.05)), top, hw * 0.55, 8, color, bone="head")
    for k in range(4):  # ribs from the band up to the point
        a = k * math.pi / 2 + math.pi / 4
        p = hc + Vector((hw * 1.18 * math.sin(a), 0.04 - hd * 1.18 * math.cos(a), hh * 0.55))
        b.tube([p, p.lerp(top, 0.55), top], [0.03, 0.025, 0.0], 5, shade(color, 0.6), bone="head")
    _band(self, 0.5, shade(color, 0.55), scale=1.2, rivets=GOLD)
    b.loft([(hc + Vector((0, 0.04 + hd * 0.35, hh * 0.45)), hw * 1.15, hd * 0.9),
            (hc + Vector((0, 0.04 + hd * 0.5, -hh * 0.4)), hw * 1.3, hd * 0.85)], shade(IRON, 0.7), bone="head",
           sides=8)  # mail over the nape


def bone_crown(self, band=hexc("5a3a2a")):
    """A savage crown: a hide brow band with a gold disc at the front and a ring of bone spikes."""
    b, hc, hw, hh, hd = self.b, self.hc, self.hw, self.hh, self.hd
    _band(self, 0.35, band, scale=1.12)
    for k in range(-2, 3):
        a = k * 0.5
        p = hc + Vector((hw * 1.12 * math.sin(a), 0.04 - hd * 1.12 * math.cos(a), hh * 0.4))
        b.cone(p, p + Vector((hw * 0.15 * math.sin(a), -0.03, hh * (0.55 - 0.12 * abs(k)))), 0.045, 5, BONE, bone="head")
    b.chunk(hc + Vector((0, 0.04 - hd * 1.17, hh * 0.35)), (0.09, 0.03, 0.09), GOLD, bone="head", sides=8)
