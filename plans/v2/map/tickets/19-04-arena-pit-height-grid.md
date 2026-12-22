# The arena pit as a height grid
Type: prototype
Branch: 19 Nature and environment
Status: closed
Blocked by: Nature and environment: earlier decisions
Needs from other branches: 33-10 Production and workflow: Small Magic phase two, go or wait (Phase two go or stop (this pit is Phase 2 work)); 31-05 Performance budgets: measure the known per-frame hot spots (the budget for batched height updates)
Sources: plans/wayfinder/tickets/28-sand-floor.md (cell size, collision update, shader, crater and trench shapes); plans/wayfinder/tickets/16-jolt-destruction-facts.md (60 m pit at 0.5 m is 121 x 121 vertices); modular-destruction PLAN.md section 6.2

## Question
How is the Colosseum sand made diggable? Choose the cell size and area (the pit only, or every floor). The plan's first target is one 0.5 m grid over the pit (about 121 x 121 cells). Prototype one crater (raised lip, noise) and one trench (a cut along a line), with the sand and turf thrown up.

## Facts it rests on
- Jolt rebuilds the whole height shape on each map_data update; batch edits and update at most once a frame (ticket 28, council notes; ticket 16).
- map_data is copied on each read, so each edit sets the whole array (ticket 16, "HeightMapShape3D").
- The floor shader reads a height image and a bared image; no new mesh per dig (PLAN section 6.1).

## Resolution
Closed 2026-12-21 (D407), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The arena pit gets one 0.5 m height grid (about 121 by 121 cells).
