# Valley digging: collision now or cosmetic first
Type: grilling
Branch: 18 Destruction and modular building
Status: closed
Blocked by: none
Needs from other branches: 19-05 Valley ground determinism check (Valley ground determinism check (a task; no edit code before it passes))
Sources: modular-destruction PLAN.md section 9 #13; section 6.2 (valley, edits only, 32 m tiles); plans/wayfinder/tickets/28-sand-floor.md

## Question
Does a dug valley change real collision, or only how it looks? The plan's suggestion: cosmetic first in the valley; real collision only in the arena and field battles (PLAN section 9 #13, council suggestion, not a decision).

## Facts it rests on
- The valley ground is already split into tiles with concave collision (valley_world.gd; PLAN section 2).
- Valley height is not a pure formula (ValleyTerrain.height() reads per-run flats and lakes; PLAN section 2).
- The determinism check is a separate ticket in branch 19 and must pass before any valley edit code.

## Resolution
Closed 2026-12-21 (D404), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Valley digging is cosmetic first; real collision only in the arena and Field Battle.
