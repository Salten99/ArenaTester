# The sand floor as a height grid
Type: wayfinder:prototype (HITL) · Status: open · Assignee: — · Blocked by: Godot and Jolt facts for mass destruction
Phase: 2 (goes ahead only if [Phase 2: go or stop](36-phase-two-go.md) says so)

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md).

## Question

How the Colosseum sand becomes diggable. Decide:
- Cell size and area (the pit only?), the collision update, and a floor shader that reads a height image.
- Crater and trench shapes (raised lip, noise), sand and turf thrown up, scorch marks.
- Smoothing back between waves.
- Effects on enemy movement, the quicksand and the hazards.
Prototype one crater and one trench.

## From the council (2026-12-18)

- **Council notes:** batch the edits and rebuild the HeightMapShape3D at most once a frame (Jolt rebuilds all 121×121 on each assign); never edit every tick. After a dig, re-check the support of the structures standing on it.
