# Which valley data rows are read at runtime
Type: task
Branch: 17 Valley mode content
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/C-data.md lines 10, 30, 94, 100, 124, 131 (tables with no reader); 00-state/E2-world.md lines 111, 155-159, 277, 290 (valley data counts and unchecked placements); 02-breadth.md (17: "cut what stays unused")

## Question
For each valley table, find which code reads it at runtime, and which rows are placed or used in a play session. Tables to check, with row counts from the data:
- valley_regions.json (11 rows)
- encounters.json (14 rows)
- champions.json (20 rows)
- barbarian_camps.json (4 rows)
- home_base_buildings.json (9 rows)
- tribe_members.json (80 rows)
- evil_tribe.json (21 settings rows, no unit rows)
- starting_options.json (11 rows)
- mounts (20 rows)
Report: table, reader (file and line), rows used at runtime, rows never used. Do not change anything.

## Facts it rests on
- barbarian_camps, home_base_buildings and starting_options have no code reader at all (C-data.md lines 10, 94).
- home_base_buildings "describes an old design", and barbarian_camps "may be an unbuilt feature" (C-data.md lines 100, 131).
- Which villager rows are placed in villages at runtime is unchecked (E2-world.md line 277).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.


## Findings
Read-only; checked by searching `game/scripts` and `game/tests` for each table name, the generic readers (`GameData.row/rows/where/unit`, `autoload/game_data.gd:81-92,134-141`) and the column names. Nothing reads a table by a computed name (`GameData.tables` is not used outside `game_data.gd`). Paths below are under `game/`. "Used" = placed or read when a run is played, by reading the code (nobody ran seeds).

| Table | Reader | Rows used at runtime | Rows never used |
|---|---|---|---|
| `valley_regions` (11) | `valley/valley_terrain.gd:192,233,877`, `world/valley_generator.gd:17,27`, `world/valley_layout.gd:27-40`, `valley/wilds.gd:186`, `valley/loot_spots.gd:262`, `valley/world_events.gd:125`, `world/encounter_system.gd:89`, `valley/valley_hud.gd:243`, `flow/run_director.gd:191` | All 11: every row is a region with a centre, biome and neighbours; the player's home swaps with the south end (`valley_layout.gd:49-51`) | none. Columns read: `region_id`, `biome`, `map_x`, `map_z`, `neighbors`, `player_home`, `display_name`. Columns with no reader: `area_share_pct`, `home_races` |
| `encounters` (14) | `arena/arena.gd:386`, `world/encounter_system.gd:28,182`, `valley/encounter_site.gd:46`, `valley/valley_map.gd:159`, `autoload/playtest.gd:258` | 10 rows are ever created: `ba_first_raid`, `tm_raid_defense`, `ct_champion_duel`, `tm_clear_camp` (as welcomes and 6 camps), `tm_border_defense` (`world/evil_tribe.gd:59`), `wg_apostle_in_peril`, `wg_war_party`, `wg_camp_purge`, `wg_shrine_trial`, `ev_final_battle` (`world/valley_generator.gd:41,120,127-147`) | `tm_escort_caravan`, `tm_hunt_beast`, `ba_raid_home`, `ev_assault` (no code names them). Columns read: `type`, `display_name`, `objective`, `enemy_source`, `target_minutes`; ten more columns have no reader (see ticket 14-05) |
| `champions` (20) | Only through `GameData.unit()` (`autoload/game_data.gd:134-141`) as `champ_<race>`: `world/encounter_system.gd:40-47` (boss of a champion fight), `enemies/enemy.gd:121-122` | The champion of each tribe whose welcome is the champion duel (`valley_generator.gd:41,131-136`): a run-dependent subset of the 9 tribes (about a quarter, per the comment at `:122-123`) | `champ_dwarf` (the only playable race, `game_data.gd:153`, is never a tribe: `valley_generator.gd:50`); the final battle uses the Evil Dragon, not a champion, since the evil race is always the horde (`valley_generator.gd:67`, `encounter_system.gd:44-45`). Columns `signature_move` and `phase_two` have no reader; `hp`, `damage`, `damage_type`, `xp_reward` come through the unit row |
| `barbarian_camps` (4) | **None** (no `barbarian_camps` string in `scripts/` or `tests/`) | 0 | all 4. The valley's 6 camps are `tm_clear_camp` encounters filled from the hard-coded `BARBARIANS`/`BEASTS` lists (`valley_generator.gd:38,144-146`, `encounter_system.gd:8-9`) |
| `home_base_buildings` (9) | **None** | 0 | all 9 (`shrine`, `forge`, `healers_hut`, `war_camp`, `stable`, `watchtower`, `market`, `training_grounds`, `race_hall`). The valley's village buildings are built from model lists in `valley/valley_world.gd:69-83`, not this table |
| `tribe_members` (80) | `valley/village.gd:163`, `valley/world_events.gd:148,254,336-338`, `game_data.gd:135` (unit lookup) | All four of a race at a full village (10 villagers cycle the 4); the first three at a hamlet (3 villagers); event bystanders (details in ticket 15-03) | In practice none when the race has a full village. Columns `home_base_job`, `behavior_in_combat`, `settlement_role`, `look_notes` have no reader; `archetype` is only tested for presence (`enemies/enemy.gd:118`) |
| `evil_tribe` (21 settings, no unit rows) | `world/evil_tribe.gd:27` (`GameData.row("evil_tribe", "advance_interval_min")`) | 1 row: `advance_interval_min` (12 minutes, scaled by run length and `evil_push_scale`) | the other 20 (`dark_god_*`, `corruption_hp_bonus_pct`, `corruption_damage_bonus_pct`, `magic_unit_element`, `captive_god`, `starting_territory`, `final_battle_phase_1/2`, `void_rule`, `conquered_tribe_rule`, `avatar_model_file`, `corruption_set_file`, `void_shrine_model_file`, ...): no code reads the ids (a `captive_god` key exists in the run state, `valley_generator.gd:98`, but is set by code, not read from this row) |
| `starting_options` (11) | **None** | 0 | all 11 (4 starting godly gifts, 4 home buildings, 3 mounts). Unlock logic lives in `autoload/meta.gd` and reads only races and gods (`meta.gd:27,30`) |
| `mounts` (20) | `player/mount.gd:71` (the player's race), `flow/race_preview.gd:97` and `flow/run_director.gd:190` (start screen preview, all races), `visual/model_registry.gd:229-234` (look and saddle by `rig_type`) | The row of the player's race (dwarf: `war_ram`, `PLAYABLE_RACES`); on the start screen, every race's row is shown (name and model); a companion walks beside you (`enemies/enemy.gd:1690`, `mount.gd:394`) | The other 19 are never ridden in play with only the dwarf playable (tests use several, `tests/valley/valley_runner.gd:1160,2711-2819`). Columns read: `hp`, `speed_mps`, `sprint_mps`, `charge_damage`, `jump_mps`, `double_jump`, `attack_force`, `model_file`, `rig_type`, `display_name`. `unlocked_at_start` is not read for mounts (the meta reader checks races and gods only); `notes` not found in any reader |

Summary of "no reader at all": `barbarian_camps` (4 rows), `home_base_buildings` (9), `starting_options` (11), and 20 of the 21 `evil_tribe` rows. That matches C-data lines 10, 94 and the facts listed in this ticket.
