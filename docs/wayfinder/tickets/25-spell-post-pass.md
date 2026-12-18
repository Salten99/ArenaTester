# The full-screen spell pass
Type: wayfinder:prototype (HITL) · Status: open · Assignee: — · Blocked by: Godot and Jolt facts for mass destruction
Phase: 1

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md).

## Question

How the screen effects are built and driven: shockwave ripple, Cleave's line and colour beats, flash, heat haze, vignette, and possibly the black-hole lens. One pass with uniforms each spell sets, built as the research advises. Prototype the shockwave and Cleave's beats, then react to them.

## From the council (2026-12-18)

- **Council notes:** pin it as Forward+ with a CompositorEffect. `hint_screen_texture` misses transparent objects, so decide the draw order (particles and the cut glow after the pass, or opaque). Prototype exactly three effects (shockwave, cut line, flash) and measure each at 1080p before adding more.
