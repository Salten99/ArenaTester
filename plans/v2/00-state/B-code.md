# Stage 0, Lane B: code inventory (state at commit 8fdcb77, branch valley-mode)

Read-only. Nothing in the game was changed or run. Line counts are `wc -l`. "Arena-only / valley-only / shared" is judged from which mode's scripts use the class (checked by grep for the names in the per-file table); where a file's mode was judged from its name and one grep, it is marked **unchecked**.

## Summary

1. The code has 103 `.gd` files under `game/scripts` (30,629 lines in total). Nine autoloads are registered in `game/project.godot`.
2. The arena is the bigger part of the game in code: `arena/`, `combat/`, `enemies/`, `player/`, `visual/`. The valley folders (`valley/`, `world/`, `flow/`) hold about 8,000 lines (6,493 + 570 + 910), and most of it is in four files.
3. Seventeen scripts carry a `# ---- from Pantheon Valley (2026-12-18)` marker. The marked sections total about 2,230 lines (sum of the Marker column), mostly in `hud.gd` (271), `combat_tuning.gd` (399), `enemy.gd` (387), `breakable.gd` (194) and `run.gd` (192). These are the parts that came from the valley and are the first to check during the 2.0 overhaul.
4. Ten files are over 1,000 lines. `player.gd` (2,172) and `enemy.gd` (2,052) are the two biggest. `CODE_MAP.md` says `player.gd` is "~1,500 lines"; that is out of date.
5. Literal numbers in scripts are still common. A rough count of lines with a number literal (not a count of numbers, and not checked by hand) is highest in `enemy.gd` (223 lines), `player.gd` (164) and `endless_arena.gd` (148). The 2026-12-18 council said "roughly 80" numbers; today's count is larger, so that figure is out of date (**unchecked** for an exact number).
6. Dead code still present: `player.gd:_air_clip` (line 2115) has no caller anywhere in `game/`. The 12-19b audit said this, and it is still true.
7. Duplicates still present: `_on_player_died` in three files (`arena/arena.gd:249`, `arena/endless_arena.gd:768`, `valley/valley.gd:1062`); `blood()` drop effect in `combat/vfx.gd:78` with a similar path in `element_fx.gd`; `_flat_gap` (one caller, `chain.gd:243`).
8. Already fixed since the audits: `debug_teleport` (F10) and `debug_final_battle` (F12) are registered in `autoload/controls.gd:15`. The 12-19b audit item 1 is done. `HORDE_ROW` (12-19b item 5) is gone (no match in `game/`).
9. Already fixed since the 12-18 audit: `ultimate_released` in `player_intent.gd` no longer has any reader (no match in scripts), but the field may still be declared (**unchecked**).
10. Docs disagree with code in places (see Contradictions). `ARCHITECTURE.md` lists `DataCheck` and `RetroLook` as parts of `autoload/` but they are not autoloads. Both are `class_name` scripts.

## Autoloads (project.godot lines under `[autoload]`)

| Name | File | What it owns | Used by (grep count of `Name.`) |
|---|---|---|---|
| GameData | scripts/autoload/game_data.gd | Loads `data/*.json` and the tuning resource; the data lookups; a data check at start (line 77) | 815 |
| Meta | scripts/autoload/meta.gd | Meta-progression save data | 13 |
| RunRng | scripts/autoload/run_rng.gd | The only gameplay random source, seeded per fight (its own header says so) | 54 |
| HitStop | scripts/autoload/hit_stop.gd | Short slow-down on impact | 17 |
| Controls | scripts/autoload/controls.gd | Registers input actions and key bindings in code (`KEYS`, `MOUSE`), loads player bindings | 14 |
| Combat | scripts/autoload/combat.gd | Applies all damage (`Combat.deal`), statuses, chains, the `killed` signal | 212 |
| Run | scripts/autoload/run.gd | The fight's player state (`start_new`, `end`, `state`) | 243 |
| Flow | scripts/autoload/flow.gd | Keeps the chosen god across scene reloads; UI theme | 20 |
| Playtest | scripts/autoload/playtest.gd | F11 overlay, playtest log at `user://playtest_log.txt` | 10 |

Not autoloads, but in `scripts/autoload/`: `data_check.gd` (`class_name DataCheck`, called from GameData line 77), `retro_look.gd` (`class_name RetroLook`, `Meta.` only), `hit_stop.gd` is an autoload. Shared: all of the above.

## Per-folder tables

Mode key: **A** arena-only, **V** valley-only, **S** shared, **?** unchecked. Marker = a `from Pantheon Valley (2026-12-18)` section, with its size from the marker line to the end of the file.

### arena/ (17 files, 3,140 lines)

| File | Lines | What it does (one line) | Depends on | Mode | Marker |
|---|---|---|---|---|---|
| arena.gd | 554 | Base arena: builds level, player, HUD, run start | Combat, Flow, GameData, HitStop, Meta, Playtest, Run, RunRng | A (base) | 216 lines (from line 338) |
| arena_course.gd | 42 | Course layout helper | ? | A | - |
| arena_hazard.gd | 163 | Spikes and fire pits | Combat, GameData | A | - |
| arena_pickup.gd | 49 | Floor pickup base | Combat | A | - |
| ballista.gd | 92 | Ballista turret | Combat, GameData | A | - |
| debug_tools.gd | 45 | F12 and debug helpers | Combat | A | 2 lines (from line 43) |
| endless_arena.gd | 772 | Endless waves, settings, bosses, gates; extends Arena | Combat, GameData, HitStop, Playtest, RunRng | A | - |
| field_battle.gd | 516 | 400-unit field battle | GameData | A | - |
| jail.gd | 34 | Jail cage | ? | A | - |
| ledge_anchor.gd | 50 | Ledge grab point | ? | A | - |
| museum_arena.gd | 103 | Museum test arena | GameData | A | - |
| rally_banner.gd | 93 | Rally banner | Combat, GameData | A | - |
| test_arena.gd | 116 | Test scene; extends EndlessArena | Flow, GameData, Run | A | - |
| tutorial_arena.gd | 99 | Tutorial arena | Controls, GameData | A | - |
| wave_director.gd | 256 | Wave spawning and reserve | Combat, GameData, RunRng | A | 77 lines (from line 180) |
| weapon_pickup.gd | 110 | Weapon on the floor | Combat, GameData | A | - |
| weapon_rack.gd | 46 | Weapon rack | Combat, GameData | A | - |

### autoload/ (11 files, 1,472 lines)

| File | Lines | What it does | Depends on | Mode | Marker |
|---|---|---|---|---|---|
| combat.gd | 242 | Damage, statuses, lightning, `killed` | GameData, HitStop, Run | S | - |
| controls.gd | 168 | Input actions and keys | - | S | - |
| data_check.gd | 41 | Cross-checks the JSON data | GameData | S | - |
| flow.gd | 87 | God choice kept across reloads; theme | HitStop, Run | S | 75 lines (from line 12) |
| game_data.gd | 195 | JSON and tuning loader | - | S | 53 lines (from line 142) |
| hit_stop.gd | 59 | Impact slow-down | GameData | S | - |
| meta.gd | 83 | Meta save data | GameData, Run | S | - |
| playtest.gd | 267 | F11 overlay and log | Combat, GameData, Run | S | 119 lines (from line 148) |
| retro_look.gd | 69 | Retro screen look | Meta | S | - |
| run.gd | 211 | Fight player state | GameData, Meta, RunRng | S | 192 lines (from line 19) |
| run_rng.gd | 50 | Seeded random | - | S | 13 lines (from line 37) |

Note: `run.gd`'s marker covers most of the file (192 of 211 lines), so the marker is not a clean "extra" section here.

### combat/ (22 files, 5,477 lines)

| File | Lines | What it does | Depends on | Mode | Marker |
|---|---|---|---|---|---|
| breakable.gd | 340 | Breakable props | Combat, GameData, Run, RunRng | S | 194 (from line 147) |
| cleave.gd | 235 | Cleave arc attack | Combat, GameData, HitStop | S | - |
| combat_tuning.gd | 1251 | Exported feel numbers (script side of `combat_tuning.tres`) | - | S | 398 (from line 853) |
| damage_info.gd | 55 | Damage data object | Combat | S | - |
| element_fx.gd | 621 | Element visual effects | Combat, GameData | S | - |
| element_reactions.gd | 104 | Element pair reactions | Combat, GameData | S | - |
| fire_dragon.gd | 115 | Fire dragon attack | GameData | A | - |
| godly_gift_manager.gd | 402 | God gifts and triggers | Combat, GameData, RunRng | S | - |
| godly_gift_rules.gd | 46 | Gift rule table | ? | S | - |
| hazard.gd | 45 | Hazard base | Combat | S | - |
| health_component.gd | 45 | Health node | ? | S | - |
| homing_knife.gd | 220 | Homing knife projectile | Combat, GameData | S | - |
| player_stats.gd | 57 | Player stat block | Combat | S | 6 (from line 51) |
| projectile.gd | 189 | Projectile base | Combat, GameData | S | - |
| sfx.gd | 85 | Sound effect helper | GameData | S | - |
| status_effects.gd | 131 | Status effects | Combat, GameData | S | - |
| swing_trail.gd | 57 | Weapon swing trail | GameData | S | - |
| throwable.gd | 267 | Throwable objects | Combat, GameData | S | - |
| ultimate_fx.gd | 414 | Ultimate effects | GameData | S | - |
| vfx.gd | 384 | General effects (blood, dust) | Combat, GameData | S | - |
| weapon_moveset.gd | 320 | Weapon attack sequences | Combat, GameData | S | - |
| witch_circle.gd | 94 | Witch circle area | Combat, GameData | A | - |

### enemies/ (3 files, 2,538 lines)

| File | Lines | What it does | Depends on | Mode | Marker |
|---|---|---|---|---|---|
| crowd_director.gd | 209 | Big-crowd grid and targeting | GameData | S | 33 (from line 176) |
| enemy.gd | 2052 | Every enemy: AI, hits, death, tribe handling | Combat, GameData, HitStop, Run, RunRng | S | 386 (from line 1666) |
| far_crowd.gd | 277 | Far-away crowd rendering | ? | A | - |

### player/ (11 files, 6,249 lines)

| File | Lines | What it does | Depends on | Mode | Marker |
|---|---|---|---|---|---|
| ability_runner.gd | 477 | Runs god abilities | Combat, GameData, HitStop, RunRng | S | - |
| cage_hold.gd | 10 | Cage hold helper | ? | A | - |
| camera_rig.gd | 118 | Close third-person camera | GameData | A | - |
| chain.gd | 769 | The chain weapon | Combat, GameData | A | - |
| god_moves.gd | 475 | God move implementations | Combat, GameData | S | - |
| grabber.gd | 264 | Grab mechanic | Combat, GameData | A | - |
| mount.gd | 417 | Mount (Ice Snake) | Combat, Controls, GameData, Playtest | S | - |
| player.gd | 2172 | Player body: states, movement, attacks, animation | Combat, GameData, HitStop, Run, RunRng | S | - |
| player_input.gd | 112 | Keys to intent | ? | A | - |
| player_intent.gd | 43 | Plain intent object | ? | A | - |
| spells.gd | 1393 | Spell implementations | Combat, GameData, HitStop, RunRng | S | - |

### progression/ (1 file, 83 lines)

| File | Lines | What it does | Depends on | Mode | Marker |
|---|---|---|---|---|---|
| level_system.gd | 83 | XP and levels | GameData, RunRng | S | - |

### flow/ (3 files, 910 lines)

| File | Lines | What it does | Depends on | Mode | Marker |
|---|---|---|---|---|---|
| loading_screen.gd | 94 | Loading screen | ? | S | - |
| race_preview.gd | 144 | Race choice preview | GameData | V (**unchecked** - name suggests valley's race pick) | - |
| run_director.gd | 672 | Run flow: start, recap, end | Controls, Flow, GameData, Meta, Run | V (**unchecked**) | - |

### run/ (3 files, 385 lines)

| File | Lines | What it does | Depends on | Mode | Marker |
|---|---|---|---|---|---|
| run_state.gd | 160 | Run state (race, weapon, god) | ? | S | 150 (from line 11) |
| save_system.gd | 85 | Save file read and write | ? | V (**unchecked**; 12-19b says saves are part of the valley run flow) | - |
| war_chest.gd | 140 | War chest rewards | Combat, GameData, Run, RunRng | V (**unchecked**) | - |

### ui/ (6 files, 1,271 lines)

| File | Lines | What it does | Depends on | Mode | Marker |
|---|---|---|---|---|---|
| arena_menu.gd | 125 | Arena loadout and Esc menu | Flow, GameData, HitStop | A | - |
| bestiary.gd | 190 | Enemy list screen | GameData, Meta | S | - |
| controls_menu.gd | 154 | Key rebinding screen | Controls | S | - |
| hud.gd | 587 | Arena HUD | GameData, Meta, Run, RunRng | S | 271 (from line 317) |
| start_menu.gd | 64 | Start menu (Tutorial, Play, Test) | Flow | S | - |
| ui_style.gd | 151 | Theme and styles | ? | S | - |

### valley/ (17 files, 6,493 lines)

| File | Lines | What it does | Depends on | Mode |
|---|---|---|---|---|
| compass.gd | 63 | Compass HUD | Run | V |
| encounter_site.gd | 263 | Encounter sites | Combat, GameData, Run | V |
| fog_of_war.gd | 67 | Map fog | ? | V |
| food_pickup.gd | 46 | Food pickup | GameData, Run | V |
| grass_field.gd | 107 | Grass patches | ? | V |
| loot_spots.gd | 419 | Loot spots | GameData, Run, RunRng | V |
| opening_clip.gd | 133 | Opening clip | Run | V |
| shrines.gd | 109 | Shrines (respawn points) | GameData, Run | V |
| throwable_field.gd | 75 | Throwables in the valley | GameData, Run | V |
| valley.gd | 1116 | Valley scene controller | Combat, Controls, Flow, GameData, Playtest, Run, RunRng | V |
| valley_hud.gd | 243 | Valley HUD | Flow, GameData, Run | V |
| valley_map.gd | 234 | Map | GameData, Run | V |
| valley_terrain.gd | 1149 | Terrain generation | GameData | V |
| valley_world.gd | 1268 | World generation and state | ? | V |
| village.gd | 227 | Village | Combat, GameData, Run | V |
| wilds.gd | 286 | Wild areas | GameData, Meta, Run | V |
| world_events.gd | 688 | World events | GameData, Run, RunRng | V |

### visual/ (4 files, 2,040 lines)

| File | Lines | What it does | Depends on | Mode | Marker |
|---|---|---|---|---|---|
| anim_retarget.gd | 165 | Animation retargeting | ? | S | - |
| beast_model.gd | 304 | Animal model | ? | S | - |
| character_model.gd | 1336 | Character model and animation playback | GameData | S | 10 (from line 1326) |
| model_registry.gd | 235 | Model lookup | GameData | S | 30 (from line 206) |

### world/ (5 files, 570 lines)

| File | Lines | What it does | Depends on | Mode |
|---|---|---|---|---|
| diplomacy.gd | 31 | Tribe diplomacy | ? | V |
| encounter_system.gd | 202 | Encounter planning | GameData | V |
| evil_tribe.gd | 106 | Evil tribe clock | GameData | V |
| valley_generator.gd | 175 | Valley layout generator | GameData | V |
| valley_layout.gd | 56 | Layout data | GameData | V |

Mode totals were not summed (**unchecked**). Folder totals above are exact. Whether the valley uses the shared files `player.gd`, `enemy.gd`, `spells.gd` and `combat_tuning.gd` is **unchecked** per file.

Marker totals: 17 scripts; marked sections add up to about 2,230 lines (sum of the Marker column above). Several small files (run.gd, flow.gd, run_rng.gd, run_state.gd) are mostly marked, so the marker is not a clean "extra" section there.

## The 15 biggest files

| Rank | File | Lines | What makes it big |
|---|---|---|---|
| 1 | scripts/player/player.gd | 2172 | Every player state in one class (movement, attacks, cast, grab, chain, animation, damage) |
| 2 | scripts/enemies/enemy.gd | 2052 | All enemy kinds in one class; hit, death and tribe code added later (marker from line 1666) |
| 3 | scripts/combat/combat_tuning.gd | 1251 | Exported tuning fields, one per number, plus a marker block at 853 |
| 4 | scripts/visual/character_model.gd | 1336 | Model building, bones, animation clips, and the stretched-mesh fix |
| 5 | scripts/player/spells.gd | 1393 | One function per spell in one file |
| 6 | scripts/valley/valley_world.gd | 1268 | World state and generation |
| 7 | scripts/valley/valley_terrain.gd | 1149 | Terrain height and mesh generation |
| 8 | scripts/valley/valley.gd | 1116 | Valley scene controller: input, fights, saves, UI calls |
| 9 | scripts/arena/endless_arena.gd | 772 | Waves, settings, bosses, gates, all in one subclass |
| 10 | scripts/player/chain.gd | 769 | Chain attack in one class |
| 11 | scripts/valley/world_events.gd | 688 | Event list and effects |
| 12 | scripts/flow/run_director.gd | 672 | Run start, recap, end, all screens |
| 13 | scripts/combat/element_fx.gd | 621 | One visual function per element |
| 14 | scripts/ui/hud.gd | 587 | Every HUD element built in code |
| 15 | scripts/arena/arena.gd | 554 | Base arena build order and run start |

## Hard-coded feel numbers

- Rule (CLAUDE.md, "Working rules"): feel numbers belong in `game/tuning/combat_tuning.tres`.
- `combat_tuning.gd` (1251 lines) is the exported fields that the `.tres` file fills (**unchecked** whether every field is set in the `.tres`).
- Rough count of script lines that contain a number literal (outside `const`, `@export`, `enum`, `res://`), top files: enemy.gd 223, player.gd 164, endless_arena.gd 148, valley_world.gd 116, element_fx.gd 102, spells.gd 94, character_model.gd 82, valley_terrain.gd 78, vfx.gd 76, valley.gd 56, god_moves.gd 56, ultimate_fx.gd 54, chain.gd 52, field_battle.gd 46, hud.gd 39, playtest.gd 39. This is a line count, not a count of numbers; many are layout or colour values that are not feel (**unchecked** which).
- Named examples from the 2026-12-18 audit (still in place, checked by the names): `grabber.gd`, `chain.gd`, `player.gd`, `camera_rig.gd`, `enemy.gd` (charge, poise, ram, death launch, large resist), `endless_arena.gd` (HEALTH_MULT, COUNT_MULT, RAMP_EVERY, PACE, WAVE_GAP), `arena_hazard.gd`, `god_moves.gd`, `witch_circle.gd`, `spells.gd`, `element_fx.gd`, `vfx.gd`. Each named constant still exists in its file (**unchecked** the exact values).
- Comparison: the 12-18 council said "roughly 80". My method (line count, not number count) gives a larger figure. An exact count needs a separate pass (**unchecked**).

## Dead code and duplicates (check of the 12-18 "Lean" section and 12-19b)

| Item | Status now | Evidence |
|---|---|---|
| `_air_clip` in player.gd (12-19b item 6) | STILL PRESENT, no caller | only definition at player.gd:2115 |
| `HORDE_ROW` in evil_tribe.gd (12-19b item 5) | REMOVED | no match in game/ |
| `debug_teleport` / `debug_final_battle` (12-19b item 1) | FIXED, registered | controls.gd:15 |
| "Rings" shape: `_rings` and tuning exports | Rings shape still read in ability_runner.gd:70 and spells.gd:5 comment; the 12-18 claim that no row uses it is **unchecked** | ripple_rings in combat_tuning.gd:408 |
| `_update_cage` "bounce refill" branch (12-18) | Function exists, called at spells.gd:852; the branch itself **unchecked** | spells.gd:852, 863 |
| `_slam` redundant test | **unchecked** | - |
| FireDragon tint path | No `tint` match in fire_dragon.gd (path removed or renamed; **unchecked**) | fire_dragon.gd |
| `_boosted` unused target param | Exists, 8 matching lines in scripts; caller list **unchecked** | grep |
| `ArenaMenu.is_open` (tests only) | Still present; used by tests_arena.gd lines 330-1031 and the menu itself (arena_menu.gd:26). Not used in gameplay code outside the menu itself (**unchecked** for other callers) | grep |
| `player_intent.ultimate_released` (no reader) | No match in scripts | grep |
| `_flat_gap` (one caller) | STILL PRESENT, one caller | chain.gd:243, def chain.gd:617 |
| Look vector built 4x | **unchecked** (not counted) | - |
| Max hp/stamina formula 2x | **unchecked** | - |
| Crosshair raycast near-copy | **unchecked** | - |
| Hit-pose block 2x in enemy.gd | **unchecked** | - |
| Drop mesh/material in Vfx and ElementFx | `blood()` in vfx.gd:78; element_fx.gd drop code **unchecked** exact match | vfx.gd:78 |
| Stalagmite mesh in UltimateFx and Spells | `stalagmite` appears in ultimate_fx.gd; spells.gd match **unchecked** (grep listed only ultimate_fx.gd) | grep |
| TestArena/TutorialArena loadout-skip wrapper | **unchecked** | - |
| `_on_player_died` in Arena / EndlessArena / Valley | STILL PRESENT in 3 files | arena.gd:249, endless_arena.gd:768, valley.gd:1062 |
| Hand-run scenes in game/tests | STILL PRESENT: clip_probe, clip_shots, move_shots, setting_shots, retarget_human, retarget_ual, fx_preview, art_checklist, anim_library (9 .gd + .tscn) | game/tests listing |
| races.json unread columns (about -480 JSON lines) | **unchecked** (not read in this lane; data is Lane A/C) | - |

## Autoload and docs check

Docs checked: `game/ARCHITECTURE.md` (149 lines), `docs/CODE_MAP.md` (199 lines).

Contradictions and gaps (what the docs get wrong or miss):

1. **ARCHITECTURE.md line 43** lists `DataCheck` under "autoload/" as if it were an autoload. It is a `class_name` script, not in `project.godot`. The same is true of `RetroLook` (`autoload/retro_look.gd`). The table of autoloads (lines 55-66) is correct for the nine real ones.
2. **ARCHITECTURE.md lines 55-66** list nine autoloads, matching `project.godot`. Correct.
3. **ARCHITECTURE.md line 15** says `scenes/gladiator_arena.tscn` is edited in the editor. The file exists (game/scenes/gladiator_arena.tscn). Correct.
4. **CODE_MAP.md line 86** says `player.gd` is "~1,500 lines". Actual: 2172 lines. Wrong.
5. **ARCHITECTURE.md line 88** says the input split is `player_input.gd` to `player_intent.gd`. Both exist. Correct.
6. **CODE_MAP.md line 92/109** uses line refs (`player.gd:470`, `player.gd:850`, `player.gd:12`). These are **unchecked** against today's line numbers; the file has grown since they were written, so they are likely stale.
7. **ARCHITECTURE.md** has no mention of the valley mode, the `from Pantheon Valley` markers, or the valley scenes (`valley.tscn`, `field_battle.tscn`, `run_director.tscn`, `museum_arena.tscn`). It says the valley "was removed on 2026-11-19" (line 7), which is no longer true since the merge (see CLAUDE.md, same contradiction). Wrong.
8. **ARCHITECTURE.md line 41** lists the scene folder as having 6 scenes (start_menu, endless_arena, test_arena, tutorial_arena, main, gladiator_arena). Actual scene list also has `field_battle.tscn`, `museum_arena.tscn`, `run_director.tscn`, `valley.tscn`. Missing.
9. **Gaps:** neither doc lists the `progression/`, `run/` or `world/` folders in the "what each folder does" section (**unchecked** for CODE_MAP's folder list; ARCHITECTURE's folder tree at line 36-41 was not read in full).
10. **Test folder:** ARCHITECTURE and CODE_MAP do not mention the hand-run scenes in `game/tests/` (clip_probe, *_shots, retarget_*, fx_preview, art_checklist, anim_library).

## Shaders (list only, another lane covers them)

game/shaders/: arena_ground.gdshader, blood_overlay.gdshader, cleave_half.gdshader, element_skin.gdshader, far_crowd.gdshader, ground.gdshader, ice_snake_skin.gdshader, laid.gdshaderinc, quicksand.gdshader, retro_screen.gdshader (9 files, plus .uid files).

## Gaps (not covered by this lane)

- No line-by-line read of any file. Purposes come from file names and a grep of each class's use. Each "what it does" line is **unchecked** for the body of the code.
- No call-graph; "depends on" lists autoloads and `class_name` names found by grep only.
- Test files under `game/tests/` were not inventoried in detail beyond names.
- `game/data/*.json` and `combat_tuning.tres` values were not read.

## Unchecked list

- Mode (arena/valley/shared) for: arena_course, jail, ledge_anchor, cage_hold, far_crowd, player_input, player_intent, health_component, godly_gift_rules, loading_screen, race_preview, run_director, save_system, war_chest, run_state, ui_style, anim_retarget, beast_model, fog_of_war, grass_field, diplomacy, valley_world.
- "Depends on" for files marked `?`.
- Exact count of hard-coded numbers (the 80 figure is not re-counted).
- Whether each `combat_tuning.tres` field is set.
- Each dead-code claim marked **unchecked** in the table above.
- Duplicates: look vector, max hp/stamina formula, crosshair raycast, hit-pose block, TestArena/TutorialArena wrapper, element_fx drop code, spells stalagmite.
- Line refs in CODE_MAP.md are stale (not verified one by one).

## Questions for the user

1. Are the nine hand-run scenes in `game/tests/` (clip_probe, clip_shots, move_shots, setting_shots, retarget_human, retarget_ual, fx_preview, art_checklist, anim_library) still used? The 12-18 audit asked this and it is still open. The answer decides about ~600 lines.
2. `_air_clip` in `player.gd` has no caller since the merge. The 12-19b audit asked: bring back the jump clips, or delete `_air_clip` and the pick? Still open.
3. Should the marked "from Pantheon Valley" sections stay as they are, or be merged into the parent classes during the 2.0 overhaul? This is a design choice and is not answered here.
4. Should `ARCHITECTURE.md` and `CODE_MAP.md` be rewritten after Stage 0, as the housekeeping answer (H2) already says for CLAUDE.md?
