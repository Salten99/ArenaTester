# Are the giant lake and floating islands in 2.0
Type: grilling
Branch: 17 Valley mode content
Status: closed
Blocked by: Which of the 11 valley regions stay in 2.0
Needs from other branches: none
Informs: 19-10 Water and craters (whether a lake exists can be decided before its water level)
Sources: ledger D117 (giant lake and floating islands in every valley, 2026-11-07); 00-state/E2-world.md (water and lake in valley_terrain.gd, unchecked); modular-destruction PLAN.md section 4.7 (water per area)

## Question
Keep as built: a giant lake and floating islands in every valley (D117). . Does every 2.0 valley have a giant lake and floating islands (D117), a lake only, islands only, or neither? If kept, do the islands carry a castle and bands (as D117 says)?

## Facts it rests on
- D117: "a giant lake and floating islands (user, 2026-11-07)" with a castle and bands (ledger D117, GodsGame DECISIONS.md line 394).
- The lake level comes from ValleyTerrain.height(), which reads per-run lakes (modular-destruction PLAN.md section 2; unchecked code).
- The water plan in the destruction plan is per area: river, lake, sea (PLAN.md section 4.7).

## Resolution
Closed 2026-12-21 (D319). "Take all six". Every valley keeps its giant lake and floating islands, with a castle and bands (D117).
