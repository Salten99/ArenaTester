# The destruction bench: a measured budget
Type: wayfinder:task (AFK) · Status: open · Assignee: — · Blocked by: Godot and Jolt facts for mass destruction
Phase: 1

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md).

## Question

Build a bench scene that brings down a test structure of N pieces with 8 enemies fighting, and measure frame time on the user's PC at 1080p. The output is the budget the caps are tuned to: the most live pieces, debris, particles and ragdolls at once that still hold 60 fps.

## Evidence so far (2026-12-18, headless probe of today's Play scene)

The CPU cost today is in hitches, not the average. With a fixed 60 fps headless run of `endless_arena.tscn`, seed 5:

| Phase | Average frame | Worst frame | Made in the worst frame |
|---|---|---|---|
| Empty arena | 6.9 ms | 7.7 ms | nothing |
| 8 enemies spawning | 7.0 ms | 47 ms | 5 CharacterBody3D enemies, a fire blast |
| 15 enemies | 6.9 ms | 10.8 ms | nothing in particular |
| 40 enemies, several dying at once | 7.4 ms (p95 14 ms) | 28 ms | CPUParticles3D, Label3D damage numbers, MeshInstance3D |
| Spells with 15 enemies | 7.5 ms (p95 12 ms) | 67 ms | CPUParticles3D, Label3D, AudioStreamPlayer3D, MeshInstance3D; 24 ms when RigidBody3D chunks spawn |

Each spike matches a frame that creates nodes in the middle of the fight. The bench should report the worst frame and the 95th percentile, not just the average, and log what was created in each spike frame (the old `tests/_probe_bench.gd` did this; it's gitignored and was deleted). A windowed run, which adds rendering, hasn't been measured yet.

## From the council (2026-12-18)

- **Council requirement:** measure the worst case, all at once: every piece released, 8 enemies ragdolling, a dig, a particle burst, the screen pass and grade on, a Cleave, and the sound voice and node count. The output is **one master budget** with named caps (live pieces, rubble, cut halves, particles, ragdolls, voices), enforced in one place. Check Jolt's Max Bodies and temporary buffer against it. Timebox: if 60 fps fails at the smallest size, the overhaul shrinks, not the budget.
