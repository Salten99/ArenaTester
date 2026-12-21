# Effect look: follows the style guide
Type: grilling
Branch: 23 Visual effects
Status: closed
Blocked by: none
Needs from other branches: 20-03 Look prototype: the same scene in 2-3 looks + 20-04 Style guide: what it must fix (the chosen look (20-03) and the style guide (20-04)); 20: Style guide: what it must fix (20-04)
Sources: old ticket 11 (effects look, closed, taken over by the Small Magic overhaul); lane H section 5; plans/small-magic-overhaul/PLAN.md

## Question
Effects are placeholders built from simple meshes (`game/scripts/combat/vfx.gd`). Should the 2.0 effects follow the style guide (flat, chunky or realistic, as 20 decides), or a separate effects style? Choose:
- Keep as built: effects as built today, simple placeholder meshes in vfx.gd, with no style rule
- A: Follow the style guide exactly.
- B: Follow it with its own rules for glow and particles (named by the user).
- C: Something else.

## Facts it rests on
- `vfx.gd` is placeholder by its header (384 lines) (lane H section 5).
- `element_fx.gd` has the Sand style at line 24 (lane H section 5).
- Ticket 11 was closed and taken over by the Small Magic overhaul (2026-12-18).

## Resolution
Closed 2026-12-21 (D433), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". Effects follow the style guide once the look is chosen.
