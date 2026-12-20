# Encounter data: check the columns and rows read
Type: task
Branch: 14 Waves, encounters and bosses
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/C-data.md section 3 and section 8; 00-state/E2-world.md section 6; 00-state/C-data.md section 4 (barbarian_camps has no reader)

## Question
Read-only check (no Godot run, no edits). Record in Resolution:
1. For the 14 rows of `data/encounters.json`, list each row's id, its family (the prefix: `tm_`, `ct_`, `wg_`, `ba_`), and its type column.
2. Check whether each of these columns is read, by literal name or by a computed key (`row.get` with a variable): `enemy_count_min`, `enemy_count_max`, `time_limit_s`, `reward`, `reputation_change`, `reveals_god`, `valid_regions`, `repeatable`, `objective`, `description`. C-data lists them as having no literal reader.
3. Check how `scripts/arena/arena.gd` (line 386) uses the encounters table: which rows it reads, and in which mode.
4. Check whether any encounter row or camp names a unit that is not in the unit tables.

## Facts it rests on
- 14 encounter rows, families: raid defense, clear camp, escort caravan, hunt beast, border defense (`tm_`); champion duel (`ct_`); apostle in peril, war party, camp purge, shrine trial (`wg_`); raid home, first raid (`ba_`) (E2 section 6).
- `encounters` is read by `arena/arena.gd:386` and by several valley scripts (C-data section 1).
- `barbarian_camps` has no code reader (C-data section 4); branch 17 owns camps.

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.
(empty until closed; the row table and the column readers go here)


## Findings
Read and checked on the repo as it is now (no Godot run, no edits).

**1. The 14 rows of `game/data/encounters.json`** (id, family, type column). The ticket lists four prefixes; there is a fifth, `ev_`.
- `tm_raid_defense`, `tm_clear_camp`, `tm_escort_caravan`, `tm_hunt_beast`: family `tm_`, type "Tribe Mission".
- `tm_border_defense`: family `tm_`, type "Border Defense".
- `ct_champion_duel`: family `ct_`, type "Champion Trial".
- `wg_apostle_in_peril`, `wg_war_party`, `wg_camp_purge`, `wg_shrine_trial`: family `wg_`, type "Wild God".
- `ba_raid_home`, `ba_first_raid`: family `ba_`, type "Barbarian".
- `ev_assault`, `ev_final_battle`: family `ev_`, type "Evil Tribe".

Which rows the code ever creates: `ba_first_raid` (`world/valley_generator.gd:120`), `tm_raid_defense` / `ct_champion_duel` / `tm_clear_camp` (tribe welcomes, `valley_generator.gd:41,131`), the four `wg_` rows (`valley_generator.gd:143`), `tm_clear_camp` again for 6 camps (`valley_generator.gd:38,144-146`), `ev_final_battle` (`valley_generator.gd:147`), and `tm_border_defense` (`world/evil_tribe.gd:59`). **Never created by any code: `tm_escort_caravan`, `tm_hunt_beast`, `ba_raid_home`, `ev_assault`** (grep over `game/` finds the ids only in the JSON).

**2. Column readers.** Searched every `.gd`, `.tscn`, `.tres` for the literal names and for computed keys (`get(var)`, `GameData.num/text(def, var)`); none of the encounter code uses a variable key.
- Read by literal name: `type` (`world/encounter_system.gd:75,191`, `valley/encounter_site.gd:50`, `valley/valley_map.gd:160`), `display_name` (`arena/arena.gd:393`, `valley/encounter_site.gd:49`, `autoload/playtest.gd:262`), `objective` (`arena/arena.gd:393` only), `enemy_source` (`arena/arena.gd:387`, `world/encounter_system.gd:36`), `target_minutes` (`world/encounter_system.gd:34`, `autoload/playtest.gd:234`).
- **No reader at all: `enemy_count_min`, `enemy_count_max`, `time_limit_s`, `reward`, `reputation_change`, `reveals_god`, `valid_regions`, `repeatable`, `description`, `waves`.** (`description` has readers only for other tables: `ui/bestiary.gd:153`, `ui/hud.gd:495,529`.) The fight size comes from `target_minutes` and the tuning file instead (`encounter_system.gd:34-62`: wave count, wave growth, first-wave min/max). The payout is in code, not the column: `encounter_system.gd:182-205` (`finish`) gives +20 supplies and branches on `type` ("Tribe Mission" / "Wild God" / "Barbarian" / "Border Defense"; "Champion Trial" and "Evil Tribe" have no branch). Reputation +30 for Border Defense is hard-coded at `encounter_system.gd:203`.
- `enemy_source` is matched by text prefix, not by exact value: "Evil tribe", "Champion", "Beasts" (`encounter_system.gd:83-93`). `wg_shrine_trial` says "Spirits (reuse army units with a ghost shader)"; it matches none of the prefixes, so it falls through to barbarians (`encounter_system.gd:95`). Valley raids can override the source per instance (`e.get("source")`, `valley_generator.gd:44,133-135`).
- The id prefix and the ids themselves are also used by code as keys (`valley/encounter_site.gd:24` AUTO list, `:64-66` look by id, `valley/valley.gd:491-492`).

**3. `arena/arena.gd:386`.** Inside `_start_encounter()` (line 380 area), the valley "encounter mode": it looks up the one row for the fight being played (`Run.state.encounters[encounter_id].def`), then uses `enemy_source` (line 387, sets `waves.corrupted` when it starts with "Evil") and `display_name` plus `objective` (line 393, the opening banner). It reads one row, never loops the table. It runs only for valley encounters (the Arena mode that has an `encounter_id`); the plan itself comes from `EncounterSystem.plan` (`arena.gd:381`).

**4. Units not in the unit tables.** None missing. Checked in Python against `army_units.json`, `barbarians_beasts.json`, `champions.json`:
- Encounter rows name no units directly (only the `enemy_source` text). The code behind them names `BARBARIANS`, `BEASTS` (`encounter_system.gd:8-9`), `barb_warlord`, `beast_cave_bear` (`:98,101`), `horde_evil_dragon`, `horde_count_fuckula` (`world/evil_tribe.gd:17,19`), every `wilds.gd` pack and monster id, and `champ_<race>` for all 20 races: all exist. (`champ_*` ids live in `champions.json`, found through `GameData.unit`, `autoload/game_data.gd:134-141`.)
- `barbarian_camps.json` (4 rows) names `barb_*`, `beast_*` and leaders `barb_warlord`, `beast_cave_bear`: all exist. But the table has **no code reader** (no `barbarian_camps` in any `.gd`); the six valley camps are `tm_clear_camp` encounters built from the hard-coded `BARBARIANS` list, not from the camp rows (`valley_generator.gd:38,144-146`).
