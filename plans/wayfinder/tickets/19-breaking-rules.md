# What knocks a piece loose, and what happens after
Type: wayfinder:grilling (HITL) · Status: open · Assignee: — · Blocked by: How a structure is described
Phase: 1

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md).

## Question

The rules of breaking. Decide:
- Per-piece health or impulse thresholds per material; how a verb's force falls off with distance.
- The cascade: when a support breaks, how much comes down, with a hold-then-rearm step like Small Magic so one hit doesn't level everything.
- Debris: when loose pieces settle and freeze again, when small rubble fades, the caps from the bench.
- Debris hurting enemies: what counts as a hit (mass x speed), damage, knockdown and ragdoll.
- The rebuild in the wave gap (WAVE_GAP is 5 s): how it looks and how long it takes.

## From the council (2026-12-18)

- **Council requirement:** a collision-layer matrix. A DEBRIS layer whose mask is ground, enemies and structures; the player and ragdolls are excluded. Today chunks use layer 0 and breakable pieces the ragdoll layer, and neither can hit an enemy. Heavy pieces get `contact_monitor`; a hit counts above an impulse threshold (mass × speed). One rubble cap with a fade rule. The rebuild skips cells with a body inside and works a few cells per tick of the wave gap.
