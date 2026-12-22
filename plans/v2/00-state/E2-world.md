# Lane E part 2 (the world's systems) and Lane O (playtest record)

Read-only check on `valley-mode`, base commit 8fdcb77, 2026-12-19. Every claim is a fact with its source, or marked **unchecked**. Nothing was run (no Godot). Paths are relative to the repo root; `game/` is the Godot project.

Source tags: `file:line` = read in the code; `data:` = a row or column in `game/data/*.json`; `tuning:` = an `@export` in `game/scripts/combat/combat_tuning.gd` (its default value; the `.tres` holds none, see Gaps); `audit:` = a finding in `docs/` (its status is copied as written).

---

## 1. Enemies by type

**What it does today.** Enemy units are data rows. Counts:
- `data/barbarians_beasts.json`: 112 unit rows (barbarians, beasts, monsters, the Colossus at line 1003).
- `data/army_units.json`: 100 unit rows (the human, orc and goblin soldiers used by armies and the field battle).
- `data/tribe_members.json`: 80 rows (villagers and tribe members, not enemies).
- `data/evil_tribe.json`: 21 rows, all settings (`setting_id`), **no unit rows**. The name says tribe, but it is the dark god's settings table.

Each unit row has hp, damage, damage_type, attacks_per_sec, move_speed, attack_range_m, role, behavior (text only), group_size_min/max, xp_reward, status_effect, rig_type, model_file. Behavior is a text column; code does not read it as data (**unchecked** for every row; spot check: `barb_raider` behavior "Swarms in loose packs; runs from Large units." has no matching code I looked for).

Arena enemy roster in code: `scripts/arena/endless_arena.gd:9-53` (`START_SIZE := 4`, `GROWTH := 1`, `CASTER := "monster_gorgon"`, `SHOOTER := "horde_goblin_archer"`, `BASIC_ALT := "horde_goblin_warrior"`, `LARGE_ALT := "horde_troll"`, `COLOSSUS := "monster_colossus"` line 33). Base units: `WaveDirector.BASIC_UNIT = "horde_skeleton_warrior"`, `TOUGH_UNIT = "barb_berserker"`, `LARGE_UNIT = "monster_cyclops"`, `DARTER_UNIT = "arcadian_beastman"` (`scripts/arena/wave_director.gd:10-13`).

**AI.** `scripts/enemies/enemy.gd` (2052 lines, 89 functions). Think loop `_think` at line 421. Key constants: `MARCH_ENGAGE 8.0` (line 39), `STUCK_AFTER 0.5` (61), `RAGDOLL_SECONDS 3.5` (63), `PIN_WATCH_SECONDS 1.5` (65), `DETOUR_TIME 0.9` (78), `POISE_BY_KIND` light 30 / heavy 70 / ability 50 (97), `SHIELD_ARC 0.35` (98), charger list = barbarian + minotaur (99-100). The 2026-12-18 decision list moved 43 of these into tuning (see Stage 0 notes in `docs/archive/council/audit-swarm-2026-12-18.md`, "Lane C").

**Crowd director (tokens).** `scripts/enemies/crowd_director.gd`:
- `request_token` at line 43; `full()` at line 76.
- `MAX_TOUCHING := 6` (line 87): at most 6 touching the player at once (**unchecked** whether this is per token or total; read the function before a design call).
- `FULL_RATE_UNITS := 100` (89): above 100 units, the stride grows (line 159: `clampi(ceili(n / 100), 1, MAX_STRIDE)`), with `MAX_STRIDE := 6` (91).
- `RANK_EVERY := 8` (126): ranking every 8 ticks (comment: sorting 500 every tick cost 1 ms).
- `CELL := 4.0` (85), `FAR_CELL := 16.0` (95).
- Tuning: `battle_size := 35` (`combat_tuning.gd:635`): enemies on the field at once in an arena wave, the rest wait in `WaveDirector.reserve`.
- Tuning: `crowd_full_fighters := 80` (785): in a crowd bigger than this, 80 nearest fight at full rate.
- Tuning: `crowd_far_range := 45.0` (788), `crowd_far_stride_mult := 2` (789).
- Audit B13 (shooters refused a token keep walking in) was parked and then decided "hold at range" on 2026-12-18 (`docs/archive/council/audit-swarm-2026-12-18.md`, decisions table). Done per that report; **unchecked** in code today.

**Far crowd.** `scripts/enemies/far_crowd.gd`: draws soldiers past `crowd_impostor_range` as one MultiMesh per unit type, baked from a real pose. Constants: `CLIPS = [Idle_A, Walking_A, Running_A, Melee_1H_Attack_Chop, Hit_A, Hit_B]` (line 10), `FPS 30`, `TEXELS 6` (12). Commit `7bd2f6c` is on valley-mode (festive `3c2efd0` is its counterpart; see section 9).

**Tests for enemies.** Headless: `game/tests/tests_arena.gd` (33 test functions) and `tests/tests_combat.gd` (34); each class has its own checks. Performance: `test_performance_40_enemies`, baseline 2.42-2.80 ms (`docs/archive/council/baseline-2026-12-18.md`).

**Known bugs (enemies).**
- Audit 12-18 B13 shooter refusal: parked, decided "hold at range" (see above). **unchecked** in code.
- Audit 12-18 B14 global `randi()` in `enemy.gd:239`: CONFIRMED and fixed (`baseline-2026-12-18.md`, Lane A). Verify it stays fixed: **unchecked** today.
- Audit 12-18 R1 "dead enemy gets up": REFUTED.
- Audit 12-19 item 5 minigun demon crash with no model: fixed (`docs/archive/AUDIT_2026-12-19.md`, item 5).
- Audit 12-19b item 6: villagers' cheer does nothing; no clip loaded (`docs/archive/AUDIT_2026-12-19.md` item 15). Open, user's call.

---

## 2. Waves and the wave ramp

**Arena waves.** `endless_arena.gd:97-123` (`wave_units`), formula for wave index `i`:
- count = `ceil((START_SIZE + GROWTH x index) x wave_count_mult)` = `ceil((4 + index) x 3.3)` (tuning `wave_count_mult := 3.3`, `combat_tuning.gd:837`). Wave 1 = 14 and wave 2 = 17, matching `docs/archive/council/baseline-2026-12-18.md`.
- Slots: every 3rd enemy shoots (`i % 3 == 2`); caster from wave index 2 (`CASTER_FROM`); tough from index 3 (`TOUGH_FROM`); brute from index 1 (`BRUTE_FROM`, `i % 6 == 3`); darter from index 1 (`i % 4 == 3`); shield from index 1 (`i % 4 == 1`); the rest basic or basic_alt.
- Large every 4th wave (`LARGE_EVERY := 4`, line 26): `horde_troll` on every second large, else the setting's large unit. Boss every 5th wave (`BOSS_EVERY := 5`, line 31).
- Audit 12-18 B1 (wave mix): decided "keep today's mix" on 2026-12-18. Baseline table matches code for waves 1-2 (checked); the rest of the table is **unchecked**.

**Settings (levels).** `endless_arena.gd:60-79`: four arena settings (Colosseum, Western Town, Fantasy Forest, Medieval Castle). Each has its own roster and boss:
- Colosseum: boss `human_hired_ogre`.
- Western Town: `horde_minigun_demon`; large `horde_troll`.
- Fantasy Forest: boss `monster_wendigo`; large `horde_troll`.
- Medieval Castle: boss `monster_colossus` (the Colossus); the only setting with the Colossus (line 77). Also in `test_arena.gd:86` (spawned in tests).
- `HINT` text at line 80 names the controls. `SETTINGS` also holds hazards (fire and spikes, lines 61-79).

**Wave ramp (timed reinforcements).**
- `endless_arena.gd:587-591`: every `wave_ramp_every` (tuning `12.0`, `combat_tuning.gd:839`) seconds of one wave, one basic or basic_alt joins the reserve (`RunRng.chance(50)`).
- Runs on physics ticks since the 12-19b fix (`AUDIT_2026-12-19b.md` item 3, fixed). Verified in code: `_physics_process` at line 582.
- Reinforcements: `REINFORCE_PER_CHECK := 3` per quarter second (`wave_director.gd:15`); `battle_size := 35` on the field.
- `wave_gap := 5.0` s between waves (tuning line 841; used at `endless_arena.gd:203, 651`).
- `wave_health_mult := 0.8` (tuning 834): enemy health = 0.8 x hits-to-kill row.
- Audit 12-18 scale note: the reserve grows one token per 12 s while a wave stalls (strings only).

**Valley encounter fights (not the arena).** `scripts/world/encounter_system.gd:16-56`: a valley fight is 3 waves (`wave_count := 3`, tuning 1141), each `wave_growth := 1.5` times bigger (1144), first wave 4-12 (`first_wave_min/max`, 1148/1151), max wave size 28 (`max_wave_size`, 1136), `wave_sizes [8, 14, 22, 30, 40]` (1161), `wave_overlap 0.25` (1132), `final_battle_on_field := 500` (1120). Readers: `arena.gd`, `valley.gd`, `encounter_system.gd` (grep). Whether `wave_sizes` is read at all: **unchecked** (grep found it only in `combat_tuning.gd` and tests; verify before any design call).

**Bosses.** Boss rows (`barbarians_beasts.json`): e.g. `barb_warlord` 400 hp, 22 dmg, "calls reinforcements at 50% h..." (row truncated in read; **unchecked** full text). Ogre Gladiator 220 hp, 27.5 dmg, knocks you down (`army_units.json`).

**Colossus.** `monster_colossus`, `barbarians_beasts.json:1003`, rig "Colossus humanoid (stone)". Size: `colossus_scale := 5.0` (tuning 764, x a man). Hook reach 14 m, swing pump 10, release boost 1.5 (765-767). Enemy code: `enemy.gd:106` (`is_colossus`), `enemy.gd:122` (size). XP: `giant_xp_mult := 10.0` (tuning 1188) multiplies a giant's xp_reward (`enemy.gd:1783`). Test: `test_arena` spawns it (`test_arena.gd:86`). No dedicated Colossus test found (**unchecked**: grep for `colossus` in `tests/` before any call).

**Tests for waves.** `tests_arena.gd`: wave ramp test `test_wave_ramp_on_physics_ticks` (named in 12-19b). Valley waves: `tests/valley/valley_runner.gd` (70 test functions total).

---

## 3. Friendly units, teams, villagers, the field battle

**Teams.** `scripts/enemies/enemy.gd:1667`: `enum Team { HOSTILE, FRIENDLY, NEUTRAL }`. Arena foes use `team = -1` (`wave_director.gd` `spawn`, default). Field battle uses 0/1 as sides with no valley rules (per `docs/HANDOFF`). The 12-19b audit says friendly units are never counted as foes because HOSTILE is first (`AUDIT_2026-12-19b.md`, "Big battles" line).

**Field battle (`scripts/arena/field_battle.gd`, 516 lines).** Today on valley-mode:
- Map: `FIELD_W 160`, `FIELD_L 700` (lines 48-49): thin, long valley (commit `5d0380e`). Floor 35 m (`VALLEY_FLOOR`), hills 30 m (`HILL_HIGH`).
- River: `RIVER_HALF 9`, `RIVER_DEPTH -3.5`, `WATER_Y -0.4` (52-55). Fords at `FORD_X 25`, `FORD_HALF 7`, `FORD_DEPTH -0.9` (57-59). Bridge `BRIDGE_HALF 6` (61). Gorge 20 m / 40 m high (63-64). Shore line `SHORE_Z -95` (66).
- Your side: `ALLIES 20` per block (line 12); `LINE_BLOCKS 5` blocks; `LINE_GAP 14` m apart; `LINE_ENGAGE 25` m (15-17). The middle block follows you; flanks hold until a foe is within 25 m, then charge and return (commit `2d77bca`). Ally unit `human_man_at_arms` (18).
- Their army: `FOES = [horde_skeleton_warrior, orc_axe_warrior]` (19). `REGIMENTS := 20` (35), `REG_COLS 5`, `REG_ROWS 4` (36-37), `SPACING 1.8` m (38), `FULL_FIGHTERS := 24` (40), `ROUT_AT := 0.8` (42), `FLEE_TIME := 6.0` (44). Kinds: `KINDS` (21), order `ORDER` (28).
- Regiments fight as blocks (commit `97941c5`, in valley-mode): a regiment picks the nearest foe group every `formation_retarget` (0.5 s), keeps each soldier's slot, breaks out for a foe within `formation_break` 3 m (tuning; both present in valley-mode, 4 hits each).
- Morale and routs: `banner_rout_per_sec 0.01`, `banner_rout_cap 0.1` (tuning 823-824), a rally banner speeds and strengthens allies in reach. Route when the army is 80% fallen (`ROUT_AT`). Code: `morale`, `rout` appear in 4 and 8 files.
- Budget: commit `2d77bca` says 500-soldier budget 20 to 25 ms headless (user). Baseline on 2026-12-18 for 500 soldiers: 8.71-10.28 ms (`baseline-2026-12-18.md`, Lane A/I; that baseline was taken on a different map). Today's number: **unchecked** (Lane I).

**Festive branch comparison.** See section 9.

**Paper fights (far clashes on paper).** Not in valley-mode (`git grep` for `paper_contact`, `paper_range`, `paper_kill_rate`: 0 hits on valley-mode; 4-5 hits on `claude/festive-meitner-b5a1be`). Festive commit `f9bab48`. The 2026-12-19 user direction was not found in the repo as a decision. **Question for the user** (section 11).

**Villagers.** `data/tribe_members.json` (80 rows: elders, artisans, soldiers; `home_base_job`, `behavior_in_combat`). Code: `scripts/world/evil_tribe.gd`, `scripts/valley/village.gd`. Cheer: no clip loaded (`AUDIT_2026-12-19.md` item 15, open). **Unchecked** which villager rows are placed in a village at runtime.

**Army units table.** `data/army_units.json`: 100 rows, roles Melee, Ranged, Magic, Boss; includes `human_battle_priest`, `human_hired_ogre`, `orc_axe_warrior`. Used by the field battle and by valley armies (**unchecked** which rows each uses).

---

## 4. Levelling, level-up offers, starting options, meta progression, saves

**Levelling.** `scripts/progression/level_system.gd`:
- XP to next level: `round(20 x level ^ xp_curve_exponent x xp_scale)` with `xp_curve_exponent 1.7` (tuning 935) and `xp_scale 1.0` (930) (line 20-21). Level 10 = 1000 XP (tuning comment 933-934).
- `add_xp` (line 25): XP gain multiplied by `xp_gain_pct`; fractional XP kept (fixed by audit 12-19 item 1, commit `6c4b096`). Test: in `tests_*` (**unchecked** name).
- Level-up offers: `make_offer` (line 42) picks 3 upgrades from `data/level_up_options.json` (18 rows), weighted by rarity, skipping `max_picks` and any not implemented (`is_implemented`, line 38). Stats from picks go to PlayerStats source "levels" (line 68). Level-ups are universal (they stay when you switch gods, file header line 3-4).
- Stat keys used: `cdr_pct`, `status_chance_pct`, `xp_gain_pct` (lines 12-13).

**Starting options.** `data/starting_options.json`: 11 rows (`so_blessing_of_the_road`, `so_veteran`, `so_scouts_map`, `so_reroll`, `so_watchtower`, `so_market`, `so_training_grounds`, `so_stable`, `so_mount_race`, `so_mount_hyena`, `so_mount_pegasus`). Used by the valley start flow (`flow/run_director.gd`). **Unchecked** which of the 11 are offered in the arena (the arena has no starting-option screen in code as far as the grep shows).

**Starting weapons (valley).** HANDOFF.md open question: fists show in the valley's 5-choice starting-weapon pick. Open, user's call.

**Gods.** `data/gods.json`: 15 rows. `data/god_abilities.json`: 55 rows. `data/godly_gifts.json`: 94 rows. `data/duo_godly_gifts.json`: 20 rows. Read by `GameData.abilities_for`, `godly_gifts_for` (`scripts/autoload/game_data.gd:126, 194`).

**Meta progression.** `scripts/autoload/meta.gd`:
- Profile (`user://` `profile.json` via `SaveSystem.save_profile`): keys `runs`, `wins`, `deaths`, `gods`, `races`, `codex`, `buildings`, `options`, `retro_look` (seen in `Arena Game/profile.json`, dated 2026-11-20; **a profile for "Pantheon Valley 2.0" was not found**).
- `record_run` (line 65): adds `runs`, then `wins` or `deaths`; unlocks met gods and codex entries; `Run.end` calls it (`run.gd:188`).
- **Fact:** `Run.end` is called from `arena.gd:540` only with `true` (a win). The arena's death path does not call `Run.end(false)`; only `valley.gd:1074` does (`Run.end(false)`). So arena deaths are not counted in profile `deaths` (**checked by grep; confirm by playing one arena death**).
- Victory calls `Run.end(true)` (`arena.gd:540`). Unlocks announced by `_announce_unlocks`.

**Saves.** `scripts/run/save_system.gd`:
- `save_run` (14), `load_run` (25), `delete_run` (33), profile (39-44), `_write` (61) with a temp file, `_read` (79) tries the main file then the temp file (corrected in 12-19b).
- `RunState.VERSION := 7` (`run_state.gd:12`); `migrate` (line 120) upgrades old saves.
- `jail.cfg` in `user://` (jail saves; `arena/jail.gd`).
- Checked by 12-19b: save write, swap, version migrations, Continue, new run over an old save, abandon.

**Run start and resume.** `scripts/autoload/run.gd`: `start_new` (line 8) for arena modes (fists, `Run.active = false`), `start_valley` (line 195), `resume` (line 59, uses `sidearm_for`, fixed in 12-19 item 10), `end` (179), `abandon` (170), `checkpoint` (153), `note` (144). `RunRng` for seeds.

**Recap.** `flow/run_director.gd`: deaths, dungeons cleared and camps taken are counted but not shown (12-19b item 9, open).

---

## 5. Destruction today

Compared with `plans/modular-destruction/PLAN.md` section 2 "What we have today" (checked, the table there matches the code as far as read):
- **Props (barrels, crates, hay, carts, market stands, amphorae)**: `scripts/combat/breakable.gd` (340 lines). `KINDS` line 14 (`barrel, crate, hay, cart, market_stand, amphora`). Constants: `PIECES_LAST 5.0` s (line 15), `PUSH 5.0` m/s (16), `UP 3.0` (17). Broken models `models/gen/world/<name>_broken.glb` (generated; see no-generated-assets rule). Hit entry points: `smash_near` (56), `smash_line` (76), `smash` (102), `strike` (206). Building cut-up `_cut_up` (228) with `attach_building` (179).
- **Buildings (valley)**: slicer in `breakable.gd` (`_cut_up`): at the first hit, mesh cut into 2.4 m cubes (per PLAN.md). At most 10 fly, the rest shrink (PLAN.md). Source: PLAN.md section 2; **unchecked** the 10 cap (grep for the number before a call).
- **Cleave** (`scripts/combat/cleave.gd`, 235 lines): a held heavy aim cuts props, trees and rocks in two along a line (header lines 3-8). `split` at line 131. Max 6 live halves (PLAN.md). `cleave_aim_scale` slow in tuning. Cleave also hits enemies on the line (header line 5).
- **Arena hazards** (`scripts/arena/arena_hazard.gd`, 163 lines): spikes (impale a thrown body, line 114) and fire (burns, `fire_blast` line 143). Tuning: `hazard_fire_radius`, `hazard_burn_every` (named in Lane C, moved to tuning).
- **Ballista** (`scripts/arena/ballista.gd`, 92 lines): man it with F, fire with attack key, pierces foes in line, breaks props (header lines 3-5). `ballista_reload` tuning. Audit 12-18: the ballista gives you back if the camera is lost (commit `87289d5`).
- **Jail** (`scripts/arena/jail.gd`, 34 lines): a museum cell per enemy type you kill (header 2-3). Saved to `user://jail.cfg`; unlocks from Play kills only (`6ac76d7`).
- **Colosseum walls and seats, field battle fort and houses**: do not break (PLAN.md section 2).
- **Valley ground**: does not change (PLAN.md).
- Missing (PLAN.md): nothing knows what holds what up; pieces can't hurt enemies; no total budget; ground never changes.

Tests: `tests_battle_objects.gd` (4 test functions, covers the ballista, oil barrels, rally banner and weapon rack, per commit `0f7cdc8`); destruction checks in `tests_combat.gd` (**unchecked** exact names).

---

## 6. The valley

**Data (counts, checked):**
- `data/valley_regions.json`: 11 regions (highlands, old_forest, river_farmland, grassland_steppe, swamp_delta, red_canyons, sky_cliffs, ashlands, frostpeak, jungle, sunken_ruins).
- `data/encounters.json`: 14 rows (prefixes `tm_` raid defense, clear camp, escort caravan, hunt beast, border defense; `ct_` champion duel; `wg_` apostle in peril, war party, camp purge, shrine trial; `ba_` raid home, first raid).
- `data/champions.json`: 20 rows (champ_dwarf, champ_elf, ... champ_angel).
- `data/barbarian_camps.json`: 4 camps (raider outpost, war camp, beast den, stronghold).
- `data/home_base_buildings.json`: 9 buildings (shrine, forge, healers_hut, war_camp, stable, watchtower, market, training_grounds, race_hall).
- `data/mounts.json`: 20 mounts (war_ram, great_stag, warhorse, dire_hyena, terror_bird, war_boar, ... pegasus).
- `data/races.json`: 20 rows. `races.json` has 24 stat columns nothing reads (audit 12-18 Lean; the user kept every races.json column on 2026-12-18).

**Code.** `scripts/valley/*.gd` (20 files; `valley.gd` 1100+ lines, `valley_world.gd`, `valley_terrain.gd`, `world_events.gd`, `valley_map.gd`, `village.gd`, `shrines.gd`, `wilds.gd`, `fog_of_war.gd`, `compass.gd`, `loot_spots.gd`, `food_pickup.gd`, `grass_field.gd`, `throwable_field.gd`, `opening_clip.gd`, `encounter_site.gd`, `valley_hud.gd`). `scripts/world/*.gd`: `valley_generator.gd`, `valley_layout.gd`, `encounter_system.gd`, `evil_tribe.gd`, `diplomacy.gd`. `scripts/flow/run_director.gd`.

**The run.** `Run.start_valley` (`run.gd:195`) generates the valley and sets `Run.active = true`. Valley fights hook waves and kills once through `Arena._wire_waves()` (HANDOFF.md). Valley-only behaviour is gated on `Run.active`.

**Evil tribe.** Settings in `data/evil_tribe.json` (21 rows). Clock `interval`, `tick`, `resolve_defense`, `next_target`, `fall` in `world/evil_tribe.gd` (lines 25-93). Diplomacy: reputation -35 to +70 (audit 12-19 item 2, fixed). Encounters pay once (12-19 item 9, fixed).

**Known bugs (valley).** 12-19 deep audit: all 8 must-fix items fixed (`docs/archive/AUDIT_2026-12-19.md`). 12-19b: F10 and F12 debug actions were unregistered (fixed, `docs/archive/AUDIT_2026-12-19b.md` item 1); a fight you died in was not logged (fixed, item 2). Open: jump clips (`AUDIT_2026-12-19b.md` item 6, `_air_clip` never called); shrine wake logged as a death (item 8); starting-weapon fists (HANDOFF open question).

**Tests.** `tests/valley/valley_runner.gd`: 70 test functions (`valley_main.tscn`, run by `tools\run_tests.bat`). Last known result on valley-mode: HANDOFF.md says a full run of both suites together was started and not finished. **unchecked** (Lane A).

**Not checked by the 12-19 audits** (their list): the valley's terrain, world and events generation (`valley_terrain.gd`, `valley_world.gd`, `world_events.gd`, about 3,100 lines). Still unchecked.

---

## 7. Gaps

1. **`combat_tuning.tres` holds no values.** `game/tuning/combat_tuning.tres` (10 lines) only points at `res://scripts/combat/combat_tuning.gd` and has an empty `[resource]`. All 583 exports take their defaults from the `.gd` file. The Inspector can still edit them (saving writes overrides into the `.tres`), but no feel number lives in the `.tres` today. CLAUDE.md says "Feel numbers belong in `game/tuning/combat_tuning.tres`". The rule is literally met only by the `.gd` defaults.
2. **About 80 feel numbers still sit in code.** 2026-12-18 Lane C moved 43 (`audit-swarm-2026-12-18.md`). "Not moved yet: bare numbers inside functions (god_moves, spells, element_fx, vfx)" and wave slot rules (`CASTER_FROM` and friends) were left on purpose.
3. **Festive branch content not in valley-mode** (see section 9).
4. **Arena deaths not in the profile** (fact in section 4): the record counts arena wins, not arena deaths.
5. **No Colossus test found** (grep, section 2): unchecked.
6. **Valley wave tuning readers:** `wave_sizes`, `max_wave_size`, `wave_overlap`, `final_battle_on_field` (section 2): which code reads each is unchecked.
7. **Behavior text in data** is not read by code (all unit rows carry `behavior` text; checked for one row only).
8. **`evil_tribe.json` is not a tribe list.** Name mismatch with content (21 settings, 0 units).
9. **Villager cheer**: no clip, no hook (12-19 item 15).
10. **Recap does not show deaths, dungeons cleared, camps taken** (12-19b item 9).
11. **Kills in play don't count for the bestiary or for the jail on valley runs** (12-19 item 16; jail is arena-only per `jail.gd` header, bestiary valley-only).
12. **Ultimate "lasts 30% longer" (storm_tempest) never offered** (12-19 item 17).
13. **Hand-run scenes**: 9 kept by the user (12-18 Lane D); not wired to the runner.

## 8. Contradictions

| # | Source A | Source B | Note |
|---|---|---|---|
| C1 | CLAUDE.md: "Feel numbers belong in `game/tuning/combat_tuning.tres`" | `combat_tuning.tres` has no values; defaults live in `combat_tuning.gd` | Rule is met only by the `.gd` defaults. Fact. |
| C2 | CLAUDE.md "Test ... every change, add a test" | 12-18 Lane C: 43 constants moved; ~80 remain | Not a contradiction in rule; a gap in following it. |
| C3 | `evil_tribe.json` name | Holds settings, no units | Name mismatch. Fact. |
| C4 | `council-xi` memory: "playtest log writes only on death" | Log writes starts and ends too (`playtest.gd` `run_started`, `run_ended`) | The memory is stale; the log now writes every run start and end. Fact (code). |
| C5 | HANDOFF.md: "Worktrees ... under `.claude/worktrees/` (all merged)" | Festive branch has 8 commits not in valley-mode by content | HANDOFF says merged; the festive branch is not merged (section 9). |
| C6 | `AUDIT_2026-12-19b.md` item 6 says the merge commit `383bdfc` made `_air_clip` lose its caller | Consistent with code: `_air_clip` has no caller (checked by grep in 12-19b, not re-run here) | Not a contradiction; open choice. |
| C7 | `AUDIT_2026-12-19b.md` says `_read` tries the main file first | `AUDIT_2026-12-19.md` item 3 says it tries the `.tmp` first | 12-19b corrected it. Fact: code order is main then temp (`save_system.gd:79`, per 12-19b). |
| C8 | Council XI memory: "zero deaths ever logged" | Logs: 0 "died" lines in either log (checked) | Consistent. |

## 9. Festive branch (`claude/festive-meitner-b5a1be`) against valley-mode, by content

`git log valley-mode..claude/festive-meitner-b5a1be` lists **8 commits** (7 of field battle work plus one merge, `93f0006`):
`77d3230` (five blocks on the south bank, fords and bridge), `f9bab48` (paper fights), `93f0006` (merge), `a367937` (open-ground straight stepping), `3c2efd0` (far crowd), `90aad17` (ragdoll simulator dropped), `8be1211` (crowd re-ranked every 10 frames), `93adc4d` (far stride).

The festive branch is an older base: its field battle is `FIELD := 400.0` square and `VALLEY_FLOOR := 70.0` (valley-mode: 160 x 700, `5d0380e`). `git diff --stat` shows the two branches differ in 1661 files, mostly because valley-mode merged the valley code. Content check (grep, counts valley-mode / festive):

| Feature (commit) | In valley-mode by content? | Evidence |
|---|---|---|
| Far crowd, MultiMesh (`3c2efd0`, `7bd2f6c`) | Yes | `far_crowd.gd` exists; `crowd_far_stride_mult` 3 hits on valley-mode |
| Far stride, 2x less often (`93adc4d`) | Yes | `crowd_far_stride_mult` (tuning 789) |
| Regiments as blocks (`97941c5`) | Yes | `formation_retarget` / `formation_break` 4 hits on valley-mode |
| Paper fights (`f9bab48`) | **No** | `paper_contact`, `paper_range`, `paper_kill_rate`: 0 on valley-mode, 4-5 on festive |
| Open-ground straight stepping (`a367937`) | **No** (partly) | `open_height` 0 on valley-mode, 2 on festive. `open_ground` exists on valley-mode (3 hits) so the name is shared. Not verified line by line. |
| Five blocks on the south bank, fords, bridge, reserve (`77d3230`) | **Different layout, not identical** | valley-mode has `LINE_BLOCKS 5` (`2d77bca`, 4 hits) across a 160 m valley; festive has `ALLY_POSTS` (5 posts at both fords, bridge sides and behind) and `ALLY_REGIMENTS 5`, with no `LINE_BLOCKS`. The design is superseded, not copied. |
| Ragdoll simulator dropped (`90aad17`) | **Unchecked** | not grepped |
| Re-rank every 10 frames (`8be1211`) | **Different number** | valley-mode `RANK_EVERY := 8` (crowd_director.gd:126) |
| Festive field battle 400 square | Superseded | valley-mode 160 x 700 (`5d0380e`) |

So the "7 commits" are **not** all in valley-mode by content. Missing: the paper fights (the main missing feature) and possibly `a367937`. The rest are present in some form or superseded. The user must say whether paper fights come back (section 11).

## 10. Lane O: the playtest record

**The log (`scripts/autoload/playtest.gd`).** Writes `user://playtest_log.txt` (line 9, `LOG_PATH`), starts over at 1 MB (`MAX_LOG_BYTES`, line 10). Records: `session started`, `run started: <mode>, <god> (seed N)` (`run_started`), `run ended (<how>) after <time>, <kills> kills` (`run_ended`; how = died, left, quit), `died` (`death`), and fight lines (`fight_started`, `fight_ended` for valley and arena fights). F11 shows an on-screen overlay (`playtest.gd:_process`, line 73+).

**Where the file is (checked on disk, read only).** Godot writes to `%APPDATA%\Godot\app_userdata\<project name>\`. The project name is `Pantheon Valley 2.0` (`game/project.godot:13`). Two folders exist:
- `C:\Users\samue\AppData\Roaming\Godot\app_userdata\Pantheon Valley 2.0\playtest_log.txt`: 1,552 bytes, last written 2026-12-19 07:02. The current project's log.
- `C:\Users\samue\AppData\Roaming\Godot\app_userdata\Arena Game\playtest_log.txt`: about 6,000 bytes, last written 2026-12-18 22:50. The older name of this project, same game (copied from Pantheon Valley on 2026-11-19 per CLAUDE.md, renamed later).
- Folder `Pantheon Valley` (the older valley-only game): its listing was cut short by `head`, so whether it holds a `playtest_log.txt` is **unchecked**.

**Counts (read from both files):**

| Log | Lines starting a run | Deaths (`died`) | `ended (left)` | `ended (quit)` | Modes seen |
|---|---|---|---|---|---|
| `Pantheon Valley 2.0` | 8 | **0** | 8 | 0 | field_battle x8 (all 2026-12-19) |
| `Arena Game` | 47 | **0** | 9 | 2 | endless_arena x4 (2026-12-18), field_battle x3, test_arena (several), and 2026-11-19 dwarf valley-era runs with mode column absent |

Combined: 55 "run started" lines, **0 deaths**, 0 valley runs (no `: valley` line in either file).

Notes on the counts:
- "run started" lines are not runs: `run_started` ends an open run first (`playtest.gd` line 46-48). A run that was never ended is logged as `left`.
- The Dec 18 endless runs: "left" after 2:32 with 41 kills, and "left" after 30:03 with 890 kills. The log says "left" (a restart or the menu), not "died". Whether the player died and the death was not logged, or left by choice: **unchecked** (ask the user).
- The 2026-12-18 field battle "left" after 45:12 with 71 kills: same question.

**Council XI gate: three recorded runs to death. NOT MET.** Recorded deaths = 0 in both logs. The log's `died` line is written from `arena.gd:250` (`Playtest.death()`) and `valley.gd:1069`; no death line appears. Also the arena's Run.end does not run on death (section 4), so the profile also has no arena deaths.

**Other Lane O facts.** No valley run is logged in either folder. The last recorded session is 2026-12-19 07:02 (field battle tests from this morning, likely the agent's own test runs: all end "left" after 1-3 s; **unchecked**, but the timing matches the 2026-12-19 `run_tests.bat` work).

## 11. Questions for the user (not answered here)

1. **Paper fights** (festive `f9bab48`): bring them back into valley-mode, or drop them? (They are the main missing feature from the festive branch.)
2. **Arena deaths in the profile**: should a death count as a run in `profile.deaths` (today it does not)?
3. **The "left" endings** on 2026-12-18 (30:03 with 890 kills; 45:12 with 71 kills): did you die there and not get a death line, or did you leave the game on purpose? (Affects the Council XI gate.)
4. **`combat_tuning.tres`**: should the defaults move into the `.tres` (so the Inspector saves there), or does CLAUDE.md's wording change to "the defaults live in `combat_tuning.gd`"?
5. **Villager cheer** (12-19 item 15): load a clip or drop the feature?
6. **Jump clips** (12-19b item 6): restore `_air_clip` or delete it?
7. **Shrine wake in the log** (12-19b item 8): keep as a death, or "fell, woke at the shrine" with the run open?
8. **Recap** (12-19b item 9): add deaths, dungeons and camps to the recap?
9. **Starting weapons** (HANDOFF): drop fists from the valley's 5-choice pick?
10. **Evil tribe name** (`evil_tribe.json`): keep the name for a settings table, or rename?
11. **Colossus**: only in the Castle setting (and as a boss row). Is that the intended place?

## 12. Unchecked list

- Every unit row's `behavior` text (only one row checked; code does not read it).
- Full wave table from `baseline-2026-12-18.md` beyond waves 1-2.
- Whether `wave_sizes`, `max_wave_size`, `wave_overlap`, `final_battle_on_field` and `wave_count` are read by code beyond encounter_system (section 2).
- The 10-piece cap on building cut-ups (PLAN.md states it; not grepped).
- The `barb_warlord` "calls reinforcements at 50% h..." row (text cut off in the read).
- Whether B13 (shooter token refusal) and B14 (global randi) are still fixed in code today.
- Any Colossus test (grep `tests/` for `colossus`).
- Which villager rows are placed in villages at runtime; which army rows each army uses; which starting options the arena offers.
- The festive commit `90aad17` (ragdoll simulator) and `a367937` (open-ground line by line).
- Valley terrain, world and events generation (about 3,100 lines; the 12-19b audit did not read them).
- `combat_tuning.gd` value-by-value review (only exports counted, 583).
- Full test results on valley-mode (Lane A).
- Frame numbers for today's code (Lane I).
- Whether a death in an arena run calls `Playtest.death()` and then not `Run.end(false)` (grep shows `Run.end` only with `true` in arena; confirm by one death in play).
- Whether the 2026-12-19 field_battle log lines are the agent's own test runs (timing suggests so).
- `models/` and sound effects for each system (Lanes F, J).

## Summary for the coordinator (plain)

- 103 scripts in `game/scripts`; the arena's waves are a formula in `endless_arena.gd`; 583 tuning exports, all with defaults in `combat_tuning.gd` (the `.tres` is empty).
- Enemy data: 112 barbarian/beast rows, 100 army rows, 80 tribe rows; the "evil_tribe" table is settings only.
- Field battle is on a thin 160 x 700 valley with regiments; the festive branch's paper fights are missing from valley-mode (a user question).
- Destruction: props break by swap; buildings slice; trees and rocks cut by Cleave; hazards and a ballista exist.
- Valley data: 11 regions, 14 encounters, 20 champions, 4 camps, 9 buildings, 20 mounts.
- Arena deaths never reach the profile (`Run.end` only called on victory from arena).
- Playtest log: 55 run starts, **0 deaths** in either log; Council XI's gate (three runs to death) is **not met**.
- Playtest log file: `%APPDATA%\Godot\app_userdata\Pantheon Valley 2.0\playtest_log.txt` (current) and `...\Arena Game\playtest_log.txt` (older name).
- Plan Part 3 lane E2 and O: done; gaps and contradictions listed (13 gaps, 8 contradictions).
- Nothing was run and no file was changed except this report.
