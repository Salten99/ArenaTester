# Cleave: the blades' charged heavy
Type: wayfinder:prototype (HITL) · Status: open · Assignee: — · Blocked by: One pace for the world: time control, The world verbs every spell calls
Phase: 1

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md).

## Question

How Cleave plays for the sword, axe and twin blades. Decide:
- Input: hold heavy to aim (world to about 5%), then how you draw the line (sweep the camera while holding? a second press?), release to cut, a way to cancel; gamepad.
- Its timings scaled to the arena (Small Magic: freeze 0.1 s, cut at 0.167 s, recover over 0.45 s), reach (Small Magic's 95 m is too far), and the ring's size.
- Cost: stamina, cooldown or a charge.
- The look: the seam with runes, the clip-plane split with caps, cut faces glowing, the top half sliding off, the ground trench, the gold and indigo screen beats.
- Sound beats (draw, release, hit).

## From the council (2026-12-18)

- **Decided (2026-12-18):** v1 keeps the world freeze and the clip-plane split (at most about 6 live split halves; the rest shrink and fade) and **drops the ring**. Timber and tile aren't convex, so their cap needs another trick or a fade.
- **Council questions to settle here:** what a tapped heavy stays; what `heavy_move_factor` 0.35, the dodge-cancel and the lunge do during aim; how to cancel and what it refunds; whether enemies off the line are frozen or live during the draw; who takes damage first during a freeze; whether a 0.1 s freeze reads as lag in a horde. Playtest with 8 enemies, not a dummy. Record a reference clip of your favourite Small Magic Cleave first.
