# Stage 0, Lane D: modes, scenes and flow

Written 2026-12-19 from commit 8fdcb77 (branch valley-mode). Read-only lane; the game was not run (Stage 0 rule). Each claim is a fact with its source (file:line), or marked **unchecked**.

## Summary
1. Launch opens `scenes/start_menu.tscn` (`project.godot:15`, `run/main_scene`). Its script (`scripts/ui/start_menu.gd:14-16`) offers six buttons: Pantheon Valley, Tutorial, Play, Field Battle, Test, Jail, plus Controls and Quit.
2. Ten scenes exist in `game/scenes`. All ten are reachable. The only scene that is never a menu target is `gladiator_arena.tscn`, which is loaded as the arena floor by `Arena` (`arena/arena.gd:14,149`).
3. Arena modes (Tutorial, Play, Test, Jail, Field Battle, Practice) run with `Run.active = false`. They never write the run save (`user://run_save.json`) and never write the profile (`user://profile.json`). Arena results do not reach `Meta` (`autoload/run.gd` `end()` returns early when inactive).
4. Only the Pantheon Valley mode (and Custom battle, which runs through the valley with `Run.practice = true`) writes the run save and the profile.
5. **Finding:** the Practice arena's weapon pick is ignored. `Flow.practice_weapon` is set (`autoload/flow.gd:80`) and never read. The arena always starts with fists (`arena/arena.gd:144`, `Run.start_new(START_RACE, god, run_seed)` with no weapon). **Fact.** Confirmed by grep: `practice_weapon` appears only in `flow.gd`.
6. **Finding:** the Play and Tutorial race is fixed: `START_RACE = "dwarf"` (`arena/arena.gd:8`). The god is chosen in the arena menu (`Flow.practice_god`).
7. Playtest logging: every arena fight and valley fight is logged to `user://playtest_log.txt` (`autoload/playtest.gd:6,126-134`). F11 toggles the on-screen overlay (`autoload/controls.gd:15`).

## 1. Launch to start menu

```
Launch (project.godot run/main_scene)
  -> scenes/start_menu.tscn  [scripts/ui/start_menu.gd]
     autoloads loaded first: GameData, Meta, RunRng, HitStop, Controls, Combat, Run, Flow, Playtest
     (project.godot:20-28)
     Meta._ready loads user://profile.json (autoloads/meta.gd:14-19)
```

Start menu buttons (`scripts/ui/start_menu.gd:14-16` list, `:52-58` open):

| Button | Goes to | Note |
|---|---|---|
| Pantheon Valley | `scenes/run_director.tscn` (`Flow.DIRECTOR`) | the valley's own start (section 3) |
| Tutorial | `scenes/tutorial_arena.tscn` | `arena/tutorial_arena.gd` |
| Play | `scenes/endless_arena.tscn` | `arena/endless_arena.gd` |
| Field Battle | map list, then `scenes/field_battle.tscn` | `arena/field_battle.gd`, maps in `FieldBattle.MAPS` |
| Test | `scenes/test_arena.tscn` | `arena/test_arena.gd` |
| Jail | `scenes/museum_arena.tscn` | `arena/museum_arena.gd` (the script's own comment calls it the museum; the button says Jail) |
| Controls | Controls menu overlay (`ui/controls_menu.gd`) | |
| Quit | `get_tree().quit` | no save step here |

`start_menu.gd:52-54`: `open()` sets `Arena.loadout_picked = false`, so Play, Tutorial, Test, Field Battle ask for your element first. Scene change: `change_scene_to_file` (`start_menu.gd:58`).

## 2. Scene inventory

| Scene | Script (root) | Reached from | Contents | How it ends | Saves | Logs |
|---|---|---|---|---|---|---|
| `start_menu.tscn` | `ui/start_menu.gd` | launch; Main menu buttons in the arena menu (`arena_menu.gd:56`), valley HUD quit (`valley_hud.gd:209-214` goes to director, not here) | six mode buttons | Quit (`start_menu.gd:37`) | nothing | nothing |
| `run_director.tscn` | `flow/run_director.gd` | Start menu (Pantheon Valley); `Flow.goto_director` from valley HUD, arena end screens | race and god picker, length, weapon, Continue, Practice arena, Custom battle, Bestiary, Controls, Quit | Quit; or Begin (valley run) | reads `run_save.json` for Continue (`run_director.gd:129`); deletes it on a new run (`:281`) | none directly |
| `tutorial_arena.tscn` | `arena/tutorial_arena.gd` (extends EndlessArena) | Start menu; arena menu (`arena_menu.gd:63`) | teaching steps (hints gated on actions), then "Fight the waves" (`tutorial_arena.gd:74`) | "Fight the waves" changes to `endless_arena.tscn`; death shows Try again | nothing | Playtest run log (Arena._ready, `arena.gd:46`) |
| `endless_arena.tscn` | `arena/endless_arena.gd` (extends Arena) | Start menu Play; tutorial's Fight the waves | waves of foes (ROSTER, WAVE constants, `endless_arena.gd:8-60`), random one of four settings (`:60+`), hazards, boss every 5 waves | death: "You fell." then Try again (reload); clearing all `GameData.tuning.wave_sizes` waves: "The arena is cleared!" (`arena.gd:536-540`) | nothing (`Run.end` returns early, inactive) | Playtest run started / died / left / quit |
| `field_battle.tscn` | `arena/field_battle.gd` (extends Arena) | Start menu Field Battle, then a map | two armies; rout the enemy army to win (`field_battle.gd:6,506`) | win or lose: `Fight again` (`field_battle.gd:516`); no other exit on the battle screen beyond the arena menu | nothing | Playtest run log |
| `test_arena.tscn` | `arena/test_arena.gd` (extends EndlessArena) | Start menu Test | test targets, element switch keys (`test_arena.gd:68-78`), layouts | as endless | nothing | Playtest run log |
| `museum_arena.tscn` | `arena/museum_arena.gd` (extends TestArena) | Start menu Jail | the defeated enemies as exhibits in cells (`museum_arena.gd:16-61`) | as test (leave via menu) | nothing | Playtest run log |
| `main.tscn` | `arena/arena.gd` (root Node3D, class Arena) | Practice arena "Fight!" (`run_director.gd:327` -> `Flow.goto_practice` -> `Flow.FIGHT`, `flow.gd:19,78-82`) | plain arena with the god from the picker; `practice_weapon` ignored (see Summary 5) | death: Try again; arena menu | nothing | Playtest run log |
| `valley.tscn` | `valley/valley.gd` (extends Arena) | `Flow.goto_valley` (`flow.gd:44-66`), from the director (Begin, Continue, Custom battle) | the valley: map, villages, encounters, shrines, tower, Final battle | see section 3 | `run_save.json` at checkpoints (`autoload/run.gd:150-160`), `profile.json` at run end | Playtest run log |
| `run_director.tscn` also loads `loading_screen.gd` | `flow/loading_screen.gd` | `Flow.goto_valley` builds the valley behind it (`flow.gd:44-66`) | progress screen | none (it frees itself) | none | none |
| `gladiator_arena.tscn` | (scene has no own script in lane D; **unchecked** script) | preloaded by `Arena.world_scene` (`arena/arena.gd:14`) and set to null by valley and field battle (`valley.gd:58`, `field_battle.gd:109`) | arena floor (the gladiator arena) for all arena-based fights | n/a (not a menu target) | n/a | n/a |

Scene roots (`game/scenes/*.tscn`) not opened in lane D: `scenes/start_menu.tscn` (root script `ui/start_menu.gd`), `scenes/run_director.tscn` (`flow/run_director.gd`), `scenes/main.tscn` (`arena/arena.gd`), `scenes/valley.tscn` (**unchecked** root script, presumably `valley/valley.gd`; the valley is entered through `Flow.VALLEY`).

**Unreachable scenes:** none of the ten `.tscn` files in `game/scenes` is unreachable from the start menu. `gladiator_arena.tscn` is not a menu target but is loaded by the arena code. Note: `main.tscn` is reached only through the Practice arena (`Flow.FIGHT`), not from the start menu directly.

**Unreachable scripts (classes never instantiated):** `scripts/arena/debug_tools.gd`, `ledge_anchor.gd`, `arena_course.gd`, `rally_banner.gd`, `ballista.gd`, `arena_hazard.gd`, `weapon_rack.gd`, `arena_pickup.gd` (**unchecked** each: a grep for the class name in scene files was not run; lane B owns the script inventory).

## 3. Pantheon Valley: the valley's own start, run and end

Flow (`scripts/flow/run_director.gd`, `autoloads/flow.gd`, `valley/valley.gd`):

```
Start menu "Pantheon Valley"
  -> run_director.tscn (flow/run_director.gd)
     _ready: if Run.active (a run still open) -> Flow.goto_valley()  (run_director.gd:37-41)
     picks: race (PLAYABLE_RACES = dwarf only, shown others locked), god, weapon, length
     buttons: Begin (new run), Continue saved run (only if run_save.json exists),
              Practice arena, Custom battle, Bestiary, Controls, Quit
     Begin -> _start_run:
        if a save exists: confirm dialog -> _begin_new_run
        _begin_new_run (run_director.gd:282): SaveSystem.delete_run(), Run.start_valley(race, god, -1, length, weapon), Flow.goto_valley()
     Continue -> _on_continue (run_director.gd:492): Run.resume() -> Flow.goto_valley()
  -> Flow.goto_valley (autoloads/flow.gd:44-66)
     if not Run.active: change to valley.tscn directly (no loader)
     else: LoadingScreen, ValleyTerrain + ValleyWorld built behind it, then valley.tscn
  -> valley.tscn (valley/valley.gd, extends Arena)
     _prepare_run (valley.gd:55-66): battle = Run.state.flags.battle if Run.active else {}
        if not Run.active: starts a short test run (Run.start_valley ... 0.34 length)
        any "active" encounter -> reset to "available" (the game closed mid-fight: the fight starts over)
     Inside: explore the map, encounters (Arena fights with Flow.pending_encounter), shrines (rest and respawn), potions (H), levels, godly gifts, the evil tribe clock (autoload/run.gd tick)
     Exits from the valley:
       - valley_hud.gd Save & quit: remember position, Run.checkpoint("menu"), Run.active = false, Flow.goto_director  (valley_hud.gd:205-209)
       - valley_hud.gd Abandon: Run.abandon() -> delete save, end(false, record=false), Flow.goto_director  (valley_hud.gd:212-214)
       - Run.end(true) via final battle win (valley.gd finish path, arena.gd:436) -> "Back to the start screen" -> Flow.goto_director  (valley.gd:1056-1057)
       - Custom battle lost: death inside a custom battle -> Run.end(false) -> "Back to the start screen" (valley.gd:1069-1075, inside _on_player_died)
       - death: valley.gd:1062+ _on_player_died: if not a custom battle, wake_at_shrine (saves "fell", respawns at last shrine, Flow.goto_valley after 2 s) (valley.gd:1025-1036, 1062-1073);
         if no shrine: Arena._on_player_died -> "You fell." Try again (reload_current_scene) (arena.gd:249-253).  **unchecked**: state after reload in the valley (Run.active still true).
       - window close: Run.checkpoint("quit") (autoloads/run.gd:166-168; NOTIFICATION_WM_CLOSE_REQUEST)
```

What the valley saves (`scripts/run/save_system.gd`, `autoloads/run.gd:150-160`):
- `user://run_save.json` (`save_system.gd:10`): the whole `RunState`. Written at checkpoints: `after_<encounter>`, `border_attack`, `region_fell`, `fell`, `menu`, `quit`, and when `Run.checkpoint` is called. Deleted at run end (`Run.end`), on Abandon, and when a new run begins (`run_director.gd:281`).
- `user://profile.json` (`save_system.gd:11`): via `Meta.save()` (`autoloads/meta.gd:34-36`). Written by `Meta.record_run` at the valley's run end (`meta.gd:65-82`; victory or defeat). Not written for abandon (`Run.end(..., record=false)`).
- Codex and bestiary entries are written at once by `Meta.discover` / `add_codex` (`meta.gd:51-62`).

End states and what they write:
- **Victory:** the final battle (`encounter_id == "final_battle"`) won: `Run.finish_encounter` calls `Run.end(true)` (`autoloads/run.gd` finish_encounter). Save deleted, profile updated (`record_run`, victory counted), `last_result` set.
- **Defeat:** the run is not ended by falling. You wake at the last shrine (`valley.gd:1025`). The valley's run ends only through custom battle loss (`valley.gd:1074`) or by abandoning. **Fact** (comment at `valley.gd:1063-1064`: "Falling doesn't end the run").
- **Abandon:** save deleted, nothing recorded (`autoloads/run.gd` abandon, end(false, false)).
- **Quit or window close:** checkpoint saved; the run stays resumable.

Custom battle (run_director.gd:426-434): `Run.start_valley(..., 0.34, ...)`, `Run.practice = true`, `Run.state.flags["battle"]` set, `Flow.goto_valley()`. A practice run: no save (`Run.checkpoint` returns early when `practice`, `autoloads/run.gd:150`), no profile (`Run.end` returns early when practice, `run.gd` end). A lost custom battle: `Run.end(false)` then Back to start (`valley.gd:1051-1057`).

Practice arena (run_director.gd:318-327): a separate setup screen (god and weapon chips). "Fight!" -> `Flow.goto_practice(god, weapon)` -> `main.tscn` (plain Arena). The weapon is dropped (Summary 5). Practice uses `Run.start_new` (inactive, fists).

## 4. Arena modes: how each ends and what it logs

Common (`scripts/arena/arena.gd`):
- `_ready` (`arena.gd:41-46`): `Playtest.run_started(mode, god, seed)`, except when carried through the gate.
- Death: `_on_player_died` (`arena.gd:249-253`): `Playtest.death()`, message "You fell.", button "Try again" (restart = `reload_current_scene`, `arena.gd:263-267`).
- Leaving: `_exit_tree` logs `Playtest.run_ended("left")` (`arena.gd:34-37`). Arena menu "Main menu" goes to the start menu (`ui/arena_menu.gd:56`).
- Victory (waves cleared): `_on_wave_cleared` (`arena.gd:521-530`) -> `_on_victory` -> message "The arena is cleared! F9 to play again." -> `Run.end(true)` (no-op when inactive). Endless waves end when `index + 1 >= GameData.tuning.wave_sizes.size()`. **unchecked:** where `wave_sizes` is defined (not in `game/tuning/combat_tuning.tres` by grep; likely in `scripts/combat/combat_tuning.gd`).
- Encounter mode (valley): `_finish_encounter(won)` (`arena.gd:431-441`) -> `Run.finish_encounter`, return to valley.
- Field Battle end: `_finish_encounter` override (`field_battle.gd` near 506, "Their army breaks ... You win"); Field Battle is not a valley fight.

Mode-specific:
- Tutorial: teaching hints, then endless. Logs as `tutorial_arena` (scene name).
- Play (endless): waves until death; score is wave and kills (`endless_arena.gd:3-4`). Result is logged as "run ended (died)" with the wave detail (`playtest.gd:111`; `endless_arena` passes detail).
- Test: runs `TestArena.start_test` layouts, element switch (`test_arena.gd:68-78`).
- Jail: exhibits from `museum_arena.gd`; defeated enemies only (**unchecked** source of "defeated": `Meta.discover` / bestiary).
- Field Battle: army rout. Logs via Playtest.
- Practice (main.tscn): plain Arena.

## 5. What each mode teaches, scores, saves and logs

| Mode | Teaches | Scores | Saves | Logs (playtest_log.txt) |
|---|---|---|---|---|
| Pantheon Valley | the valley: exploring, encounters, gods, gifts, shrines, the evil tribe | final battle win; region falls | run save at checkpoints; profile at end | run start, encounters, deaths, run end (`playtest.gd`, via `Run` and `Playtest.fight_started/ended`) |
| Tutorial | moves, chain, grab, throw, weapons | none | none | run start/end |
| Play | survival in the arena | wave and kills (display only) | none | run start, death with wave, run end |
| Field Battle | army control, rout | army broken | none | run start/end |
| Test | fight testing, element switch | none | none | run start/end |
| Jail | sees defeated enemies | none | none | run start/end |
| Practice | fights with a chosen god (weapon ignored) | none | none | run start/end |
| Custom battle | valley battle with its own flags | battle won or lost | none (practice) | run start/end |

**Fact (scores):** the only score shown is the wave and kills in the endless arena (`endless_arena.gd:3-4`). No high-score table exists in code (grep for `high_score`, `best` not run; **unchecked**).

## 6. Quit paths (summary)
- Start menu Quit: `get_tree().quit` (`start_menu.gd:37`). No save step. Arena runs are not saved anyway; a valley run may be left mid-fight (its checkpoint from the last save).
- Run director Quit: `get_tree().quit` (`run_director.gd:136` area, button "Quit"). Not a checkpoint: the valley run is whatever was last saved.
- Window close during a valley run: `Run.checkpoint("quit")` (`autoloads/run.gd:166-168`).
- Window close in an arena: `Playtest.run_ended("quit")` (`playtest.gd:116-118`).

## 7. Playtest logging (`autoloads/playtest.gd`)
- File: `user://playtest_log.txt` (`playtest.gd:6`). Appended, not truncated (`:126-136`).
- Events: run started, run ended (died, left, quit), death, fight started, fight ended, region entered, notes. Kill counts from `Combat` kill signal (`playtest.gd:121-124`).
- F11 toggles the overlay (`controls.gd:15` maps F11 to `playtest_overlay`).
- Logged only while the arena or valley is running; start menu and director log nothing.

## 8. Gaps, contradictions, unchecked
- **Gap:** `Flow.practice_weapon` is set but unread (Summary 5). Likely a leftover from a weapon chip that was not wired up. This is a fact; whether it was intended is a question (section 9, Q1).
- **Gap:** the valley's "Try again" after death with no shrine reloads the valley scene (`arena.gd:249-253`, `valley.gd:1062-1073`). Run state after reload is **unchecked**.
- **Gap:** `gladiator_arena.tscn` script unchecked.
- **Gap:** `valley.tscn` root script not read.
- **Gap:** `FieldBattle` end, Jail source of "defeated", high-score logic: **unchecked**.
- **Contradiction with plan doc:** `plans/v2/00-plan-for-the-plan.md` Part 3 lane D says "what each mode ... saves and logs". Facts above answer that. Also the plan says a "jail" scene exists; the code calls it `museum_arena` (`start_menu.gd:14`, `museum_arena.gd:7`), with the button labelled Jail. Name mismatch only.
- **Contradiction with CLAUDE.md:** CLAUDE.md says "Play is `game/scenes/endless_arena.tscn` ... Test is `test_arena.tscn` (`TestArena`, built on `EndlessArena`)". Matches code (`test_arena.gd:2`). CLAUDE.md does not mention Pantheon Valley's own start; the code's start menu does (`start_menu.gd:14`).
- **Contradiction with HANDOFF.md:** HANDOFF says "Valley-only behaviour is gated on `Run.active`" (line 22). Confirmed: `Run.start_new` sets `active = false` (`autoloads/run.gd` start_new), `start_valley` sets true.
- **Contradiction with the start-menu comment:** the comment at `start_menu.gd:3` lists "Pantheon Valley (the valley's runs, user 2026-12-18), Tutorial, Play, Test and Jail" and omits Field Battle. Code includes Field Battle (`start_menu.gd:14`).
- **Unchecked:** whether `Arena.loadout_picked` gates Field Battle's element pick exactly as the comment says (`start_menu.gd:52-54`).
- **Unchecked:** whether any scene is loaded by `preload` only and unreachable (`grep -rn preload` not run in full).
- **Not run:** no game launch, no headless run, no click-through. Screen layouts and button labels are from code only.

## 9. Questions for the user
Design and product questions. None answered here.
- **Q1. Practice weapon.** The Practice arena's weapon chips are shown, but the choice is never used (the arena starts with fists). Should the chosen weapon be used, or should the chips be removed? Facts: `run_director.gd:318-327`, `flow.gd:74,80`, `arena.gd:144`.
- **Q2. Valley death without a shrine.** Today the game shows "You fell." and reloads the valley scene. Should it go to the director, or wake the player somewhere? Fact: `arena.gd:249-253`, `valley.gd:1062-1073`.
- **Q3. Modes list for 2.0.** Keep all seven modes (Tutorial, Play, Field Battle, Test, Jail, Practice, Custom battle) and the valley, or cut any? Facts: sections 1-2.
- **Q4. Score.** Only wave and kills are shown in Play, and nothing is saved. Should Play keep a best score, and where? Fact: section 5.
- **Q5. Jail name.** The start menu button says Jail, the scene is `museum_arena`, the plan says jail. Which name should 2.0 use? (Names are the user's; no change proposed.) Fact: `start_menu.gd:14`, `museum_arena.gd:7`.
- **Q6. Quit behaviour.** Start menu and director Quit do not save; window close saves the valley run. Should Quit save too? Facts: section 6.
- **Q7. Arena runs and profile.** Arena results never reach the profile (Meta). Should arena wins or kills count toward unlocks or the codex? Fact: `autoloads/run.gd` end().

## 10. Unchecked list (consolidated)
- `wave_sizes` location and value (endless victory condition).
- Valley state after "Try again" reload (no-shrine death).
- `gladiator_arena.tscn` script; `valley.tscn` root script.
- The Field Battle end conditions in full (`field_battle.gd` near 500-520).
- Jail exhibit source ("defeated").
- Any high-score or best-score logic (none found by reading).
- Whether `Arena.loadout_picked` gates Field Battle exactly as described.
- Unreachable script classes (listed in section 2) beyond the grep of names.
- Playtest log content on a real run (not played).
