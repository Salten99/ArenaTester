# One pace for the world: time control
Type: wayfinder:prototype (HITL) · Status: open · Assignee: — · Blocked by: —
Phase: 1

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md).

## Question

How does the world slow and freeze while the player doesn't? Decide:
- Engine.time_scale with the player and camera on unscaled time, or a world delta that every system reads (enemies, ragdolls, debris, particles, tweens, sounds).
- How HitStop, the chain, ragdolls, the post pass and audio pitch obey the pace.
- The pace product: which sources exist (hit-stop, Cleave aim, Cleave strike, big blasts) and how they combine.
- Which tests prove it (a frozen enemy doesn't move; the player's camera still turns).

Prototype: Cleave's aim slow (world to about 5% in 0.22 s) in the Test arena, then react to it.

## From the council (2026-12-18)

- **Council requirement:** the first deliverable is a world clock with `world_delta` and `real_delta`. The camera, aim input, UI and the player's own cut sounds use real time; enemies, debris, timers and ambience use world time. Don't slow the physics step: slow debris by scaling its velocity, gravity and damping, so pieces don't fall asleep in mid-air. Tests: the camera turns at pace 0; cooldowns and i-frames hold; slowed pieces don't hang.
- **Decided (2026-12-18):** sounds split into real-time (your cut, release, hit, UI) and paced (debris, enemies, ambience, pitched with the world).
