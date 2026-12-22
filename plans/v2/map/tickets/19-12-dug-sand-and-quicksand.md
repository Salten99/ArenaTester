# Dug sand and quicksand: effects on enemies
Type: grilling
Branch: 19 Nature and environment
Status: closed
Blocked by: The arena pit as a height grid
Needs from other branches: 13-09 Enemies and AI: enemy pathing and movement (enemy movement on soft ground)
Sources: plans/wayfinder/tickets/28-sand-floor.md (effects on enemy movement, quicksand, hazards); plans/SAND_FX_PLAN.md step 9 (quicksand: enemies caught sink a little)

## Question
What does a dug pit do to enemies and to the existing quicksand and hazards? Choose per effect: enemies slow in the dug area; enemies caught in quicksand sink (visual only, or real slowdown); hazards move with the dug ground or stay fixed.

## Facts it rests on
- Quicksand today is the generic Hazard disc in sand colour (SAND_FX_PLAN "Today", god_moves.gd and Hazard.spawn).
- The planned quicksand: enemies caught sink a little, as a visual offset (SAND_FX_PLAN step 9).
- The old ticket 28 asks the same question (plans/wayfinder/tickets/28-sand-floor.md).

## Resolution
Closed 2026-12-21 (D414), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Enemies slow a little in dug sand; quicksand stays as built.
