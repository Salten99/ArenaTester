# Audit what the valley generator builds
Type: task
Branch: 17 Valley mode content
Status: open
Blocked by: none
Needs from other branches: none
Sources: 02-breadth.md (17: "audit generation"); 00-state/E2-world.md lines 163, 173, 279 (valley terrain, world and events generation unchecked); 00-state/L-paper-trail.md (valley generation not read by the 12-19 audits)

## Question
Read scripts/valley/valley_terrain.gd, valley_world.gd, world_events.gd, valley_map.gd and scripts/world/valley_generator.gd and valley_layout.gd (about 3,100 lines). Report, for each generated thing (ground, flats, lakes, regions, roads, villages, encounters, events, loot, props): what it generates, from which data table, and whether anything it generates is never seen in play. Write the findings as a list with file and line for each. Do not change code.

## Facts it rests on
- The valley generation is not in the 12-19 audits (E2-world.md line 173, unchecked).
- ValleyTerrain.height() reads per-run flats and lakes, so the ground is not a pure formula (modular-destruction PLAN.md section 2).
- The valley's height and generation must be deterministic from the seed for diggable valley ground (modular-destruction PLAN.md section 6.2).

## Resolution
(empty until closed)
