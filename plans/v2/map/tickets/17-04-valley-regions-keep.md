# Which of the 11 valley regions stay in 2.0
Type: grilling
Branch: 17 Valley mode content
Status: closed
Blocked by: Valley mode content: earlier decisions; Which valley data rows are read at runtime
Needs from other branches: 19-02 Terrain and plants: what stays (the terrain and plant set each region uses)
Informs: 14-13 Waves, encounters and bosses: monster and encounter mix per valley region (14-13 waits on this ticket)
Sources: 00-state/E2-world.md line 155 (valley_regions.json, 11 regions); ledger D113; 00-plan-for-the-plan.md Part 5.1 item 17 (regions)

## Question
The valley has 11 regions: highlands, old_forest, river_farmland, grassland_steppe, swamp_delta, red_canyons, sky_cliffs, ashlands, frostpeak, jungle, sunken_ruins. Which stay in 2.0? For each kept region, does it keep its own animals, monster and myths (D113)? Keep as built: each region as the data and the valley have it today, with its own animals, monster and myths (D113). . Options per region: keep as is, change, or cut.

## Facts it rests on
- 11 regions in data/valley_regions.json (E2-world.md line 155).
- D113: each region has its own animals, a monster and myths; the jungle is the eleventh (ledger D113, valley, section-level).
- Which regions the run actually visits is part of the usage check (ticket "Which valley data rows are read at runtime"), unchecked until then.

## Resolution
Closed 2026-12-21 (D301). "Take all five". All 11 valley regions stay, each with its own animals, monster and myths (D113).
