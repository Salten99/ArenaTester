# Smooth motion on fast monitors: physics interpolation
Type: wayfinder:prototype (HITL) · Status: open · Assignee: — · Blocked by: —

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md). Added 2026-12-18.

## Question

Movement and combat run in `_physics_process` at 60 ticks a second, and `physics/common/physics_interpolation` is off in `project.godot` (only `far_crowd.gd` interpolates by hand). On a 144 Hz monitor, characters then move on only every second or third drawn frame, which reads as slight judder. Turn it on in the Test arena and react to it on your own monitor. Decide:
- Whether it stays on, and whether the camera follows the interpolated player (camera code may need to move to `_process`).
- Where characters teleport (spawns, the chain pull, throws, respawn), which need `reset_physics_interpolation()` so they don't slide across the arena.
- How it sits with hit-stop and the time control in [One pace for the world](15-pace-time-control.md).
- A test that a teleported enemy doesn't draw in between its old and new place.
