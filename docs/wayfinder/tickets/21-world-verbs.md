# The world verbs every spell calls
Type: wayfinder:grilling (HITL) · Status: open · Assignee: — · Blocked by: What knocks a piece loose, and what happens after
Phase: 1

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md).

## Question

Define the one API spells use to touch the world: blast, fling, heave, hang, cleave, orbit (black hole), twist (tornado). For each: its parameters, what it does to pieces, enemies, props, ground and fire, and its caps. Decide how Breakable, Vfx.chunk and Throwable debris fold into it, so every piece is counted by one budget.

## From the council (2026-12-18)

- **Council requirement:** `Breakable`, `Vfx.chunk` and `Throwable` debris all fold into the verbs and draw from the one master budget (the destruction bench). Rubble sound is one emitter per structure, keyed on impact energy, never one sound per piece.
