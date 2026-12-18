# How a structure is described
Type: wayfinder:grilling (HITL) · Status: open · Assignee: — · Blocked by: Godot and Jolt facts for mass destruction
Phase: 1

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md).

## Question

How are destructible structures defined and built? Decide:
- Data (game/data/structures.json) or code builders like the current _ring_wall and _house.
- Materials (stone, brick, timber, plaster, tile...): density, toughness, sound, dust colour; whether they live in a data file.
- Piece sizes and the course and offset patterns that make walls look built, not stacked.
- How the support graph is found (face contacts within a tolerance) and what counts as ground.
- Drawing (one MultiMesh per material?) and collision (one box per piece).

## From the council (2026-12-18)

- **Council notes:** the support graph runs on events (a piece removed or dug under), never every tick. Released pieces go through a queue of about 10-20 per physics tick. Start with **one section** (a podium-wall stretch or a pillar set): the worst-case bench must pass before more of the Colosseum is converted.
