# Audit what the valley generator builds
Type: task
Branch: 17 Valley mode content
Status: closed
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
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.


## Findings
Read-only audit (no Godot run). Files are under `game/scripts/`. Everything below was read in `world/valley_generator.gd`, `world/valley_layout.gd`, `valley/valley_terrain.gd`, `valley/valley_world.gd` (structure and every `_build_*` it calls), `valley/world_events.gd` and `valley/valley_map.gd`. Where a thing is built by another file (`wilds.gd`, `loot_spots.gd`, `village.gd`, `shrines.gd`), I say so and did not audit that file. "Not seen" means by reading the code; nobody played it.

### What decides the valley, and where the data tables come in
- Only one data table shapes the ground: `valley_regions.json` (11 rows). The terrain reads `biome`, `map_x`, `map_z` (`valley_terrain.gd:192-194,233-234`), the layout reads `player_home` (`world/valley_layout.gd:28`), the generator reads `neighbors` (`valley_generator.gd:17-18`), and the UI reads `display_name` (`valley_hud.gd:243`, `flow/run_director.gd:191`). `area_share_pct` and `home_races` have no reader (grep over `scripts/`).
- The biome look is a code table, not data: `ValleyTerrain.BIOMES` (`valley_terrain.gd:47-59`) holds ground colour, height, hills, tree/rock/bush/grass density, terrace and tint for the 11 biomes; tree, rock, bush models are lists in `valley_world.gd:44-59` (every model name listed exists in `models/gen/world/`).
- Comments say "10 regions" (`valley_terrain.gd:4`) and "one of each landmark per run" (`:133`), but the sheet has 11 regions and `LANDMARK_COPIES := 3` (`:138`). Comments are out of date.
- The ground is a function of the seed **and the player's race**: `ValleyTerrain._init(seed)` (`:180`) places region centres through `ValleyLayout.slot()` (`:233`), which reads the static `ValleyLayout.swap` set from the run's home region (`valley_layout.gd:13-17,49-51`). Same seed with a different race swaps two regions' positions, so the flats, and everything placed against them, move. (Relevant to the deterministic-ground rule in modular-destruction PLAN section 6.2.)
- Heights otherwise come only from seeded noise plus the lists below (`height()`, `:330-347`): flats (flattened circles) and lakes are seeded per run; roads and camps do not change the height.

### Generated things: what, from what, where
- **Ground** (`valley_terrain.gd:330,425-461` heights; `valley_world.gd:235-352` mesh and colours): rounded-rectangle valley 2,280 x 4,560 m (`SCALE 1.14`, `:16-19`), macro hills, per-biome hills and terraces blended over 150 m (`:32`). Mesh tiles of 40 cells (`valley_world.gd:15`); corrupted regions tint purple (`:174-197`).
- **Flats** (`_add_flat`, `:1139`): 11 villages (`VILLAGE_FLAT`), 5 encounter spots per region = 55 (`SLOTS`, `:34`; `SITE_FLAT`), plus 10 hamlets, landmarks, caves, towers and the giant island. Flats also keep plants off their middle (`near_flat`, `:984`, used at `valley_world.gd:700`).
- **Rivers** (`_build_rivers`, `:480`): 3 fixed rivers from the constant `RIVERS` (`:70-77`): "River" and "Rapids" crossing west-east, "Main River" running south-north (a hard-coded course); each run moves the crossing ones by up to 60 m. **Branches** (`:523`): up to 4 side rivers each ending in a lake (`BRANCHES`, `:79`).
- **Lakes**: up to 10 seeded lakes, the first 3 "deep" (only the Frogfolk swim them) (`_build_lakes`, `:677`), the branch-end lakes, and one giant lake with a castle island (`_build_giant_lake`, `:697`; radius from 230 down to 150 m).
- **Bridges** (`_build_bridges`, `:630`): up to 14 on the three fixed rivers (4 + 4 + 6, minus any within 90 m of a branch split) + 1 per branch + the giant lake's bridge (`:650`).
- **Waterfalls** (`:911`): 2 per non-branch river (6), where rivers leave the valley; drawn by `valley_world.gd:461`.
- **Hamlets** (`_build_hamlets`, `:802`): up to 10 fishing hamlets beside the main river and fed lakes (`HAMLETS`, `:110`); 12 names listed, only 10 can be used (`:800`).
- **Roads** (`build_roads`, `:1042`): one per pair of neighbouring regions that both have a tribe, over the nearest bridge; a pair with no dry way gets none. Drawn by `valley_world.gd:990`; the roads also decide where village gates face (`road_angles`, `:1128`; `valley_world.gd:883`).
- **Landmarks** (`:853`): 3 copies of 3 big places (Mammoth Graveyard, Abandoned Quarry, Castle) (`LANDMARKS`, `:135`) = up to 9, + the island castle, + 2 on floating islands (`_build_sky_islands`, `:720`, reached by a spiral of stepping stones). Each non-chest landmark gets a war band or beast pack to kill (`world_events.gd:80-85,207-232`; up to 12 "hold" events).
- **Caves and towers** (`_build_structures`, `:867`): 2 caves + 2 towers per region = up to 44, art chosen by the region's biome (`STRUCTURE_ART`, `:161`); towers rotate through plain / mirror / hollow variants (`:159`); each has a chest, built by `loot_spots.gd:70-81` (guards in `loot_spots.gd:256-275`; not audited).
- **Villages** (`valley_world.gd:875`): 11 (home + 9 tribes + the horde's), each from the race's own model kit (`<race>_house_a/b/c`, `_landmark`, `_hall/_row/_compound/_court`); the human race has no `_house_a`/`_landmark` model, so it uses the default houses (`:867-872`, files listed in `models/gen/world/`). Home has 4 inner houses, others 6 (`:884`). Walls, gates, streets, fields, pens, market, bonfire.
- **Encounters** (`valley_generator.gd:114-147`): 1 first fight at home, 1 per tribe (raid, champion duel, clear camp or siege, in four rotating kinds, `:41,127-136`), 2 wild-god encounters, 6 camps, 1 final battle; border defences are added later (`world/evil_tribe.gd:59`). Site spots: `assign_slots` (`valley_terrain.gd:246`) and `place_camps` (`:281`, camps are put in the wild at least 500 m from villages, in 600 tries, no flat ground made for them).
- **Events** (`world_events.gd:61-90`): 3 caravans (only if both tribes stand and a wooded region exists, `:122-135`), 3 rituals, one event per bridge (Bridge Troll 20 %, bandit camp 25 %, trader 25 %, else a quest-giver; `:29-31,300-324`), the lake-bridge war band, the strongholds above, one quest-giver per hamlet that has villagers (`:86-88`). The quest spawns a wild pack through `Wilds._spawn_group` (`:504-516`).
- **Loot**: supplies from events (`PAY`, `:37`), godly gifts from rituals and the trader (`:34-47`), chests in caves and towers (above), a dungeon reward in the castle (`:559`).
- **Props / plants** (`valley_world.gd:689-751`): trees, rocks, bushes and grass tufts on a 5 m grid, by biome density, kept off flats, water, bridges and roads; trees and rocks get colliders. Ancient forest also gets giant trees (`style.giants`, `:717-725`).
- **Map** (`valley_map.gd:84-170`): draws regions, rivers, lakes, roads, bridges, hamlets, villages, and (zoomed) landmarks, caves, towers and encounter diamonds; it does not draw waterfalls, sky islands' stones or events other than holds and the accepted quest.

### Things generated that, by the code, are never seen or never used
1. **Grass tufts: never placed.** `BLADES := false` (`valley_world.gd:30`) makes the placement skip at `:744`; the loop still runs and spends random numbers (`:736-745`). The biome `turf`, `TURF`, `TUFT_SCALE`, `GRASS` lists feed only this dead path. The visible grass is the separate grass carpet (`CARPET_COVER`, `:27`).
2. **Unused encounter spots (flats).** 55 flat circles are made (5 per region), but only about 13 slot-based sites exist at the start (1 first fight, 9 tribe events, 2 wild gods, 1 final battle; border defences are added late). Camps take a slot number too (`assign_slots` does not skip encounters that already have a position, `:246-263`) yet are drawn at their wild position (`site_point`, `:267`). The unused circles flatten the ground and clear plants for nothing visible.
3. **`ValleyTerrain.river_center`** (`:591`) has no caller anywhere in `scripts/` or `tests/`.
4. **Two spare hamlet names** (12 names, 10 hamlets max, `:800,110`).
5. **Many placements can fail silently** and so vary per seed: lakes (900 tries), giant lake (1,500), landmarks (400 per copy), caves/towers (60 per spot), sky islands (600), hamlets, branches (400). A seed can give fewer than the caps above; the code reports nothing when one fails. I did not run seeds to count.
6. Fallen or corrupted tribes' events are dropped at build time (`world_events.gd:119,236,667`); hamlets in Count Fuckula's land are empty and skipped (`:86-88`). Not a waste, but those places exist without their event.
7. **Data columns generated for but not read:** `valley_regions.json` `area_share_pct`, `home_races` (see top).

### Not audited (outside the six files)
Wild animals and packs (`valley/wilds.gd`, called from `world_events.gd:508`), `loot_spots.gd`, `shrines.gd`, `village.gd`'s villagers, and grass carpet (`GrassField`).
