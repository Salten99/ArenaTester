# The feedback kit: charge, shake, jolt, FOV
Type: wayfinder:grilling (HITL) · Status: open · Assignee: — · Blocked by: —
Phase: 1

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md).

## Question

One contract for spell feedback. Decide:
- Charge as one 0-1 value that drives glow, circle size, light, spark rate, sound and damage.
- Phased casting (aim, draw, strike) for which spells.
- The camera: keep squared trauma shake or move to additive per-source shake; add a jolt channel (fast decay, random direction); FOV kicks that add up (aim pull-in, dash kick).
- Which current tuning values change, and new ones in combat_tuning.tres.

## From the council (2026-12-18)

- **Decided (2026-12-18), Phase 1:** a hard feedback ceiling in combat_tuning.tres (max FOV kick, max flash rate, max shake), with a test, plus player toggles for flashes and shake. Council advice: keep FOV kicks to the aim pull and the dash.
