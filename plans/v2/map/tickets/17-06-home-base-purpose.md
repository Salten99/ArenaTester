# Is there a home base in 2.0, and what is it for
Type: grilling
Branch: 17 Valley mode content
Status: closed
Blocked by: Which valley data rows are read at runtime
Needs from other branches: 04-03 Progression and meta: what counts across modes (where build-ups and upgrades are kept (meta progression)); 03-02 Modes and flow: which modes stay and what happens to the rest (which modes have a base)
Sources: 00-state/C-data.md lines 30, 76, 100 (home_base_buildings.json: 9 rows, no reader; "home base is a term of the old valley design"); 00-state/E2-world.md lines 111, 159 (starting options that build base buildings); 02-breadth.md (17: "decide what the home base is for")

## Question
Keep as built: the home base and its 9 buildings in home_base_buildings.json, as the data has them today. . Does 2.0 have a home base? If yes, what is it for, and which of the 9 buildings (shrine, forge, healers_hut, war_camp, stable, watchtower, market, training_grounds, race_hall) stay? If no, the table home_base_buildings.json and the starting options that build base buildings (so_watchtower, so_market, so_training_grounds, so_stable) are cut.

## Facts it rests on
- home_base_buildings.json: 9 rows, 7 columns, no code reader (C-data.md line 30, 100).
- The term "home base" is from the old valley design (C-data.md line 100).
- The valley village code is scripts/valley/village.gd; whether it replaced the home base is unchecked (C-data.md line 100).
- The starting options that refer to base buildings have no reader (C-data.md line 94).

## Resolution
Closed 2026-12-20 (D200). "No home base; cut the table". No home base in 2.0: home_base_buildings.json (9 unread rows) and the 4 starting options that build base buildings (so_watchtower, so_market, so_training_grounds, so_stable) are cut when the valley is built (D187). The valley's villages stay.
