# Stage 0, Lane C: game data (game/data)

Written 2026-12-19 from commit 8fdcb77 (branch valley-mode). Read-only lane. Each claim is a fact with its source, or marked **unchecked**.

## Summary
- 21 files in `game/data`: 20 tables of rows, plus `lists.json`, which is a dictionary of dropdown lists. (Task brief said 20 files; the folder holds 21 JSON files, with `lists.json` as the one dict.)
- All `*.json` files load generically in `GameData.load_all()` (`game/scripts/autoload/game_data.gd:44-68`). A table is reached in code by its name (`GameData.rows("x")`, `GameData.row("x", id)`, `GameData.where(...)`) or through helper accessors.
- Only two shelving lists exist in code: `SHELVED_RACES` (4 races) and `SHELVED_GODS` (10 gods). They are applied to the `races` and `gods` tables at load (`game_data.gd:44-68` filter). Rows stay in the JSON and still load by id.
- `DataCheck.run()` checks only six tables for "has rows" and cross-references (weapons, gods, races, god_abilities, status_effects, army_units) (`game/scripts/autoload/data_check.gd:1-40`). The other 14 tables are not checked.
- 3 tables have **no code reader at all**: `barbarian_camps`, `home_base_buildings`, `starting_options`.
- Design notes and lore sit in data columns, and some are read by the game as display text (see section 4).
- The dark god's name is in the data (`evil_tribe.json`, setting `dark_god_name`) but is also typed literally in 62 lines across 24 scripts (section 7, item 1). This is the biggest data-versus-code gap found.

## 1. Table inventory

Row counts and columns are from a direct read of each JSON file (Python, `json.load`). "Readers" is the code that names the table (grep of `game/scripts` and `game/tests`, excluding `game_data.gd`) or uses a generic accessor.

| Table | Rows | Columns | Read by (code) |
|---|---|---|---|
| army_units | 100 | 20 | `game_data.gd` (`unit()`), `valley/valley.gd`, `valley/world_events.gd`, `world/encounter_system.gd`, `enemies/enemy.gd` via `unit()`, `arena/`, tests |
| barbarian_camps | 4 | 8 | **none** (no name reference in scripts or tests) |
| barbarians_beasts | 112 | 18 | `game_data.gd` (`unit()`), `autoload/meta.gd`, `ui/bestiary.gd`, `world/encounter_system.gd`, `enemies/enemy.gd` via `unit()` |
| champions | 20 | 12 | only `game_data.gd:135` (`unit()` loops over it by table name). No row is looked up by a champion id outside `unit()` (**unchecked** for dynamic callers) |
| duo_godly_gifts | 20 | 12 | `arena/arena.gd:553`, `combat/godly_gift_manager.gd:61,81,152,190`, `ui/hud.gd` |
| encounters | 14 | 16 | `arena/arena.gd:386`, `autoload/playtest.gd:258`, `run/run_state.gd`, `valley/encounter_site.gd`, `valley/valley_map.gd`, `world/encounter_system.gd`, `world/evil_tribe.gd`, `world/valley_generator.gd` |
| evil_tribe | 21 | 3 (`setting_id`, `value`, `description`) | `world/evil_tribe.gd:27` (`row("evil_tribe", "advance_interval_min")`) |
| god_abilities | 55 | 16 | `game_data.gd` (`abilities_for()`), `data_check.gd`, tests |
| godly_gifts | 94 | 15 | `arena/arena.gd`, `game_data.gd` (`godly_gifts_for()`), `combat/godly_gift_manager.gd`, `combat/status_effects.gd`, `run/run_state.gd`, `ui/hud.gd`, tests |
| gods | 15 | 18 | `game_data.gd`, `data_check.gd`, `autoload/meta.gd`, `autoload/run.gd`, `flow/run_director.gd`, `ui/arena_menu.gd`, `world/valley_generator.gd`, tests |
| home_base_buildings | 9 | 7 | **none** |
| level_up_options | 18 | 8 | `arena/arena.gd:500`, `progression/level_system.gd`, `ui/hud.gd`, tests |
| lists | dict | dict keys: damage_types, weapon_classes, attack_category, ability_slots, trigger_events, effect_types, rarity, yes_no, army_roles, archetypes, encounter_types, option_types, stats | `game_data.gd` only (`lists` var, line ~190 area). **unchecked:** whether any code reads `GameData.lists` by key (grep for `.lists` found no caller outside `game_data.gd`) |
| mounts | 20 | 15 | `flow/race_preview.gd:97`, `flow/run_director.gd:190`, `player/mount.gd`, `visual/model_registry.gd`, tests |
| races | 20 | 31 | `game_data.gd`, `data_check.gd`, `autoload/meta.gd`, `flow/run_director.gd`, `visual/model_registry.gd`, `world/valley_generator.gd`, tests |
| starting_options | 11 | 5 | **none** (`meta.gd` comment at line 3 says it holds "starting options", but no code reads the table) |
| status_effects | 16 | 11 | `game_data.gd` (`status()`), `data_check.gd`, tests |
| tribe_members | 80 | 10 | `game_data.gd` (`unit()`), `valley/village.gd`, `valley/world_events.gd`, tests |
| valley_regions | 11 | 10 | `flow/run_director.gd`, `valley/loot_spots.gd`, `valley/valley_hud.gd`, `valley/valley_terrain.gd`, `valley/wilds.gd`, `valley/world_events.gd`, `world/encounter_system.gd`, `world/valley_generator.gd`, `world/valley_layout.gd`, tests |
| weapons | 7 | 22 | `game_data.gd` (`weapon()`, `weapon_options()`, `pickup_weapons()`), `arena/arena.gd`, `arena/tutorial_arena.gd`, `combat/cleave.gd:43`, `autoload/combat.gd:200`, `data_check.gd`, tests |

Accessor notes (`game/scripts/autoload/game_data.gd`):
- `unit(id)` searches `army_units`, `barbarians_beasts`, `champions`, `tribe_members` in that order (line 133-139). The loop covers `champions`, so the table is reachable there.
- `row`, `rows`, `where`, `num`, `text` are generic (lines 70-92). Any table can be read through them, so "no reader" above means "no code names this table".
- Table keys (`ID_KEYS`, line 11-16): races `race_id`, gods `god_id`, weapons `weapon_id`, god_abilities `ability_id`, status_effects `status_id`, army_units and barbarians_beasts `unit_id`. All other tables are keyed by their first column (`game_data.gd:60`).
- Column-name caveat: the read checks below are literal string matches. A column read through a computed key, or a row read through a variable, would be missed. **unchecked** for those.

Duplicates: no id appears in two tables (checked across 18 id columns, Python). Army and barbarian ids do not overlap.

## 2. Shelving and filters

How shelving works (`game/scripts/autoload/game_data.gd`):
- `SHELVED_RACES` (line 29-30): `owl`, `elephant`, `dragon`, `fennec`. Rows are dropped from `tables["races"]` at load (line 63-64). They remain in `by_id`, so an old save with one still loads. Test: `game/tests/tests_arena.gd:13,119`.
- `SHELVED_GODS` (line 33-36): `nature_god`, `war_god`, `disease_god`, `death_god`, `chaos_god`, `sun_god`, `moon_god`, `harvest_god`, `sea_god`, `wind_god`. Kept gods: `forge_god`, `snow_god`, `storm_god`, `animal_god`, `desert_god` (5 of 15). Same filter on `tables["gods"]`.
- `START_HIDDEN_RACES` (line ~150-160 of the valley block): `gnome`, `gnoll`, `centaur`, `treekin`, `ratfolk`, `cat`. Hidden from start only; still in the valley (`game_data.gd` comment, user 2026-11-09).
- `PLAYABLE_RACES` = `["dwarf"]` (line ~169). Only race you can start as; the rest show blacked out (`flow/run_director.gd:205`).

Shelved row counts (from the JSON): races 4 of 20 shelved (16 load); gods 10 of 15 shelved (5 load).

Shelved race rows in JSON with `unlocked_at_start` = Yes: owl, elephant, dragon, fennec (all four). Shelved gods with `unlocked_at_start` = Yes: nature, war, disease, death, chaos, sun, moon, harvest, sea, wind. **Fact:** `Meta._ready` / `load_profile` unlocks these by the column (`autoload/meta.gd:27,30`), even though they are shelved. Effect of this: unlock data for shelved rows is still written to profile, and `run_director.gd:333` / `arena_menu.gd:32` filter them out of lists. **unchecked:** whether a shelved god can still be unlocked into a run's god choice through `Run.god_offer` (`autoload/run.gd` uses `GameData.rows("gods")` at the top of `god_offer()`, which is already filtered, so probably not).

Other "shelving" in data: `races.unlocked_at_start` and `gods.unlocked_at_start` are the Yes/No unlock columns. `weapons`, `status_effects`: no shelved flag found. `duo_godly_gifts`, `godly_gifts`: no shelving column; **unchecked** whether any row is hidden by a code list.

## 3. Columns nothing reads

Method: for each table column, search all of `game/scripts` and `game/tests` (excluding `game_data.gd`) for that column name as a quoted or dotted literal. A column with no match is listed. Caveats: a name shared with another table counts as read, and computed keys are not seen. Two rows (weapons stat block, races stat block) are confirmed by hand below.

Columns with **no literal reference** in code:
- army_units: `group_size_min`, `group_size_max` (**unchecked** for a concatenated key)
- barbarian_camps: `camp_id`, `reward` (table itself has no reader, section 4)
- barbarians_beasts: `group_size_min`, `group_size_max`
- champions: `champion_id`, `signature_move`, `phase_two`
- encounters: `enemy_count_min`, `enemy_count_max`, `time_limit_s`, `reward`, `reputation_change`, `reveals_god`, `valid_regions`, `repeatable` (**unchecked**: `encounters` rows are read by `encounter_system.gd`, so these may be read through a computed key or a generic `row.get`; the literal check cannot settle it)
- evil_tribe: `setting_id` (it is the key; read through `row()`), and the rest of this table is read only through one key, `advance_interval_min`. **Fact:** 20 of 21 rows in `evil_tribe.json` are never read by code (`world/evil_tribe.gd:27` reads one setting). The other settings (dark god name, epithet, element, lore, colour) have **no reader** by row lookup; their text is typed in code instead (section 5).
- god_abilities: `vfx_sfx_notes` (design note)
- gods: `domain`, `shrine_model_file`, `unlock_condition`
- home_base_buildings: all 7 columns (table unread)
- level_up_options: `value_is_pct`
- races: `stat_total`, `active_bonus_damage`, `active_cooldown_s`, `building_style`, `culture_inspo`, `unlock_condition`, `palette_colors`, `rig_base`, `height_m`
- starting_options: `option_id`, `unlock_condition` (table unread)
- status_effects: `status_id` (key), `other_effect`, `combo_notes` (design notes)
- tribe_members: `settlement_role`, `home_base_job`, `behavior_in_combat`, `look_notes` (design notes)
- valley_regions: `home_races`, `area_share_pct`
- weapons: `heavy_attack_description`

**Race stat columns, confirmed by hand (the 2026-11-24 question):**
- Columns `hp_mod_pct`, `melee_damage_mod_pct`, `missile_damage_mod_pct`, `magic_damage_mod_pct`, `attack_speed_mod_pct`, `move_speed_mod_pct`, `stamina_mod_pct` on `races` are read only in `game/scripts/flow/run_director.gd:18-20` (a list of bar labels) and `:185` (`GameData.num(r, s[0])`, for display in the start screen's race details). **Fact:** nothing in the combat, player or stats code reads these race columns. Race stats are therefore shown but not applied. (Matches the arena rule "races give no stats" in HANDOFF.md.)
- `races.stat_total` is the same: 0 readers, and all 20 rows are blank (Python check).
- `races.active_bonus_damage` is blank in 8 rows and unread; `races.active_cooldown_s`: no literal reader. **unchecked** whether the race active is driven by a different column (`active_name`, `duration`) through a generic lookup.

**Weapon stat columns, confirmed by hand:**
- `weapons` columns `hp_mod_pct`, `melee_damage_mod_pct`, `missile_damage_mod_pct`, `magic_damage_mod_pct`, `attack_speed_mod_pct`, `move_speed_mod_pct`, `stamina_mod_pct`, `armor_pct`, `stealth_pct`, `class_name`, `class_description`: the literal name matches only the race list in `run_director.gd` (for the first seven) or the player's own stat keys in `combat/player_stats.gd:56-57` and `progression/level_system.gd:12` (for `armor_pct`, `stealth_pct`, which are the player's stats, not a weapon column). **Fact:** no code reads these columns from a weapon row. **unchecked:** whether `weapon_class` is the only weapon column the game uses (`game_data.gd` `is_sidearm`, `combat.gd:200`, `cleave.gd:43`, `data_check.gd:16-17` do read it).
- `weapons.weapon_base_damage`, `weapon_attacks_per_sec`, `weapon_range_m`, `light_combo_hits`: **unchecked** (literal check counted them as read; the name also appears in the damage code. Not traced).

Whole-table unread: `barbarian_camps` (8 cols), `home_base_buildings` (7), `starting_options` (5).

## 4. Tables with no reader, and design notes in data

No code reads these at all (`grep` for the table name in `game/scripts`, `game/tests`, `game/scenes`):
- `barbarian_camps.json` (4 rows: camp_id, display_name, size, description, units, leader, behavior, reward). Probably the camp encounter data; no reader found. **Question for the user** (section 8).
- `home_base_buildings.json` (9 rows: building_id, display_name, function, cost_supplies, unlocked_at_start, unlock_condition, race_specific). "Home base" is a term of the old valley design. No reader. Check whether the valley's village (`valley/village.gd`) replaced it (**unchecked**).
- `starting_options.json` (11 rows). `autoload/meta.gd:3` comment says "starting options" are kept in Meta, but the table is not read. **Fact:** `meta.gd` keeps the comment but has no code for it. The valley's starting weapon pick is `valley/valley.gd` and `flow/run_director.gd`, which read `weapons` instead (**unchecked** full trace).

Design notes and prose inside data, used at runtime (not notes-only):
- `races.lore`, `races.short_description`, `races.passive_description`, `races.active_description` are shown on the start screen (`run_director.gd:174` shows `lore`).
- `gods.lore`, `gods.short_description`, `gods.passive_description` (the god's text is shown in menus; **unchecked** exact readers).
- `god_abilities.vfx_sfx_notes`, `status_effects.combo_notes`, `status_effects.other_effect`, `tribe_members.look_notes`, `godly_gifts.notes`, `duo_godly_gifts.notes`, `mounts.notes`: free text with no reader (design memos). Only `combo_notes`, `other_effect` are plausibly used as text; **unchecked**.
- `evil_tribe.description` (21 rows): "Not part of the pantheon and never pledgeable." (design rule in data, no reader).
- `races.culture_inspo`: real-world inspiration notes; no reader.
- `encounters.objective`, `encounters.description`: shown in the valley's encounter UI (**unchecked** reader).

## 5. Arena rows versus valley rows, and "arena wins"

Facts:
- HANDOFF.md (lines 26-29): "Data: arena rows win; valley-only tables, rows and columns were added. Arena-only stats: races and weapon classes give no stats (arena rule since 2026-11-24)."
- Shared rows: `races` (20 rows, one table), `gods` (15), `weapons` (7), `status_effects`, `army_units`/`barbarians_beasts` (arena units and valley enemies share these). The merge put valley-only columns on the same rows. Which columns are valley-only is visible from the code: e.g. `races.home_region`, `races.starting_gods`, `races.village_name`, `races.building_style` (valley and village), and `races.passive_name`/`active_name` (valley race abilities that the valley dropped, per the 2026-12-18 user note in HANDOFF.md, "Race actives dropped").
- **Contradiction with HANDOFF.md (line 31-32):** HANDOFF says race actives were dropped from the valley (the 2026-12-18 decision, `Kept from the valley: ... Race actives dropped`). `races.active_name`, `active_description`, `active_bonus_damage`, `active_cooldown_s` are still in the data. `active_name` and `active_description` are read (**unchecked** reader). `active_bonus_damage`, `active_cooldown_s` have no literal reader (above). Net: columns remain for dropped actives.
- "Arena wins" also decided the valley's animation picks: HANDOFF line 32 says `models/picked` pools were removed in favour of arena clips. That is code, not data (out of lane C).
- **Fists:** `weapons` has `fists` (`GameData.FISTS`, `game_data.gd` line 37). HANDOFF open question (line 30): fists in the valley's starting-weapon pick. The valley start pick reads `weapon_options()` (`game_data.gd:~180`), which filters by sheet; the fists row is in the weapons sheet, so **fact:** `weapon_options()` returns it unless it is excluded by the race's `weapon_options` column (the function returns all non-sidearm weapons when the column is blank; `game_data.gd` `weapon_options()` fallback). **Unchecked** whether the valley's 5-choice pick is this function.
- Race rows: `weapon_options` is blank in all 20 rows (Python check), so every race falls back to "all non-sidearm weapons" (`game_data.gd`, `weapon_options()`). **Fact.** Races therefore never restrict weapons in data.
- `races.unlock_condition` is blank in all 20 rows; `races.unlocked_at_start` drives unlocking instead.

## 6. Tables that the valley alone reads

From the reader lists above: `valley_regions`, `evil_tribe`, `tribe_members`, `encounters`, `mounts` (valley plus arena's race preview), `barbarian_camps` (none), `home_base_buildings` (none), `starting_options` (none). Arena-only tables: none exclusive. `level_up_options`, `duo_godly_gifts`, `godly_gifts` are read by both arena (`arena/arena.gd`) and valley code.

## 7. Findings (ranked)

1. **Dark god name is hard-coded in code, not read from data.** `Count Fuckula` appears in 62 lines of `game/scripts` across 24 files (e.g. `arena/arena.gd`, `arena/wave_director.gd`, `combat/combat_tuning.gd`, `combat/status_effects.gd`, `enemies/enemy.gd`, `flow/loading_screen.gd`, `flow/run_director.gd`, `run/war_chest.gd`, `valley/compass.gd`, `valley/encounter_site.gd`). The sheet has `dark_god_name` (`evil_tribe.json`, first row). **Fact.** Changing the name in the sheet would change nothing in these lines. The name itself is the user's own (the sheet's description reads "the user's name for the dark god"); CLAUDE.md says never invent names. This lane does not decide the name. See question Q2.
2. **Race stats are shown, never applied.** `races.*_mod_pct` columns only drive the start-screen bars (`run_director.gd:18-20,185`). Matches HANDOFF's arena rule. Stat-changing choices for 2.0 depend on this.
3. **Weapon stat columns are unread.** The seven `*_mod_pct` columns, `armor_pct`, `stealth_pct` on `weapons` have no reader for weapon rows (section 3). They look like the same idea as the races stats, copied onto the weapon sheet.
4. **Three tables with no reader:** `barbarian_camps`, `home_base_buildings`, `starting_options` (section 4). `home_base_buildings` and `starting_options` describe old designs; `barbarian_camps` may be an unbuilt feature.
5. **`evil_tribe` is a settings sheet read by one key.** 21 rows, 1 read (`advance_interval_min`, `world/evil_tribe.gd:27`). The other 20 settings are unread; the matching text is typed in code (finding 1).
6. **`DataCheck` covers 6 of 20 tables.** `data_check.gd:4` checks only weapons, gods, races, god_abilities, status_effects, army_units. Encounters, mounts, tribe_members, valley_regions, duo and godly gifts, and level_up_options have no check (**fact**; typo risk noted by data_check's own purpose line 1-3).
7. **`lists.json` has no reader** beyond its load (`game_data.gd`). **unchecked** whether a dropdown uses it at edit time only (it is for the spreadsheet the user no longer has: CLAUDE.md says "There is no spreadsheet here; edit the JSON directly").
8. **Shelved gods and races still get unlock flags.** `meta.gd:27,30` unlocks by `unlocked_at_start` without checking the shelved lists (section 2). Effect is only in the saved profile. **unchecked** consequence.
9. **Race rows give no weapon restriction.** `weapon_options` blank in all 20 races (section 5).
10. **Race active columns remain after the valley dropped race actives** (HANDOFF lines 31-32 contradiction, section 5).

## 8. Gaps and checks not done
- Full call-graph for `GameData.rows()` callers that pass a variable table name (a computed table name would be missed). Searched only literal table names.
- Whether `encounters`, `valley_regions`, `tribe_members` columns are read through `row.get(var)`. **unchecked.**
- The `valley/` village reading `starting_options` or `home_base_buildings` through a variable name. **unchecked.**
- Balance numbers in the data (e.g. `hp`, `damage`, `hits_to_kill`) were not reviewed for correctness. Out of scope; no assumptions made.
- Game run not performed (Stage 0 rule). No headless run, so load-time `push_warning` output from `DataCheck` was not captured. **unchecked.**

## 9. Unchecked list
- Columns flagged "unchecked" above (computed-key reads): `group_size_*`, `encounters.*` columns, `weapons.weapon_base_damage` and related, `races.active_cooldown_s`, `races.active_bonus_damage`, `status_effects.combo_notes`, `gods` text columns, `lists` consumers.
- `Meta` unlock of shelved rows: consequence not traced.
- The valley's 5-choice start weapon pick: which function builds it.
- Whether `barbarian_camps` is referenced by any scene file (`game/scenes/*.tscn`). Not grepped.

## 10. Questions for the user
Design questions, unanswered. The user decides.
- **Q1. Race stats.** The race `*_mod_pct` bars show on the start screen but change nothing in play. For 2.0: should races have real stats (and which columns count), or should the bars go? Facts: `run_director.gd:18-20,185`; HANDOFF arena rule.
- **Q2. Dark god name.** The name is typed in 62 code lines and also in `evil_tribe.json`. Should the code read the name from the sheet (one place to change it), and should the name stay as it is? The name is the user's; no change is proposed here. Facts: section 7, item 1.
- **Q3. Weapon stat columns.** Keep, wire up, or delete the seven `*_mod_pct` and `armor_pct`/`stealth_pct` columns on the weapons sheet? Facts: section 3.
- **Q4. `barbarian_camps`.** Is this a planned feature for 2.0 (camps as places), or dead? Fact: no reader.
- **Q5. `home_base_buildings` and `starting_options`.** Are these old-design tables to delete, or to rebuild in 2.0? Facts: no reader; `meta.gd:3` comment.
- **Q6. Race actives.** HANDOFF says actives were dropped from the valley on 2026-12-18. Should `active_*` columns be removed, or kept for a later decision? Facts: section 5.
- **Q7. Shelved gods and races.** Should their profile unlocks be skipped while shelved? Fact: `meta.gd:27,30`.
- **Q8. DataCheck scope.** Extend checks to the other 14 tables in 2.0? Fact: section 7 item 6.
- **Q9. Fists in the valley pick (HANDOFF open question).** Still open; the data path is in section 5. Decision is the user's.

## 11. Contradictions with docs
- HANDOFF.md says "Arena-only stats: races and weapon classes give no stats." Code agrees for races (`run_director.gd` display only). For weapon classes, `weapon_class` does drive sidearm and cleave behaviour (`game_data.gd:174,190`, `cleave.gd:43`, `combat.gd:200`): so weapon classes do affect play, which is a mismatch with "give no stats" if read as "no effect". Note only; the rule is about stat columns.
- HANDOFF.md "Race actives dropped" versus live `active_*` columns in `races.json` (section 5).
- `meta.gd:3` comment says Meta keeps "starting options"; the table has no reader (section 4).
- `game_data.gd` comment at line ~140 says "There is no spreadsheet here" (CLAUDE.md); the `lists` var still refers to "the Lists sheet" (`game_data.gd` `# dropdown lists from the Lists sheet`). Stale wording, no behaviour.
- `plans/v2/00-plan-for-the-plan.md` Stage 0 lane C asks for "design notes mixed into data": confirmed in section 4.
