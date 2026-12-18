# Warm up every effect while the arena loads
Type: wayfinder:task (AFK) · Status: open · Assignee: — · Blocked by: Particle pools and a soft cap

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md). Added 2026-12-18 from the bench evidence in [ticket 17](17-destruction-bench.md).

## Question

The first time a spell, hit or death effect plays, Godot may still have to prepare its shader and resources, so the first fireball of a run can stall. The Play arena already builds each roster type while it loads; do the same for effects. Decide and build:
- Which effects to warm: every ElementFx kind, each god's spells, kill and gore effects, the post pass, the destructible pieces' materials.
- How: play each once off-screen behind the loading step, then return it to its pool (so this needs the pools first).
- How to prove it: a test, or a bench run, where the first cast of each spell is no slower than the second.
