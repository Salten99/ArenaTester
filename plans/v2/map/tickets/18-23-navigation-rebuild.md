# Navigation rebuild after digging and rubble
Type: grilling
Branch: 18 Destruction and modular building
Status: closed
Blocked by: Enemy paths around rubble
Needs from other branches: 13-09 Enemies and AI: enemy pathing and movement (enemy pathing; the navigation owner is not in any plan)
Sources: modular-destruction PLAN.md section 9 #14 (re-path after the rubble settles, not on each piece; how navigation is rebuilt is still open); 'For the 2.0 plan' (Navigation: not yet owned by any plan); 01-council.md (navigation missing)

## Question
When do enemies re-path around fresh rubble and dug ground: on each piece, after the rubble settles (the council's suggestion), or on a timer? And how is the walk data rebuilt: the whole map, or only the changed patch?

## Facts it rests on
- The council's suggestion: re-path after the rubble settles, not on each piece (PLAN section 9 #14).
- Navigation data rebuild is not owned by any plan (PLAN "For the 2.0 plan").

## Resolution
Closed 2026-12-21 (D403), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Enemies re-path after rubble settles; only the changed patch of walk data is rebuilt.
