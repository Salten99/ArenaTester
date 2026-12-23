# Particle pools and a soft cap
Type: wayfinder:grilling (HITL) · Status: open · Assignee: — · Blocked by: The destruction bench: a measured budget
Phase: 1

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md).

## Question

How particles are made from now on: GPUParticles3D or a MultiMesh pool (per the research), the kinds (flash, spark, dust, chip, mote, glow, ring), drag, gravity, wind, a vortex and an attractor, and a soft cap that thins spawns above the budget. Which ElementFx paths move over first.

Widened 2026-12-18: the same pool rule covers everything the game creates during a fight, not only particles. The bench evidence in [ticket 17](17-destruction-bench.md) shows 24-67 ms frames when these are made mid-fight. Also decide:
- Damage numbers: a pool of Label3D, or one MultiMesh of digit quads.
- 3D sound players: a fixed set of voices that sounds borrow and return, and what happens when all are busy (steal the quietest or skip).
- Effect meshes (rings, flashes, beams) and RigidBody3D chunks: pooled, with the debris budget from the bench.
- Enemy bodies: a dead enemy's body resets and becomes the next spawn, instead of freeing it and creating a new one.
- One rule for the code: nothing calls `new()` or `instantiate()` during a fight except through a pool; a test spawns a wave and checks the node count stays flat.

## From the council (2026-12-18)

- **Council notes:** a MultiMesh pool (not GPUParticles3D) whose cap comes from the master budget, which also drives `ElementFx`'s per-frame hit budget.
