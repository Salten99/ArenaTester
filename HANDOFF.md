# Handoff: Pantheon Valley 2.0 (2026-12-18)

## What this is
The Arena Game (this repo) is now the one game, **Pantheon Valley 2.0** (user, 2026-12-18). Pantheon Valley's
gameplay (`C:\Users\samue\Desktop\GodsGame`) came in as a mode: a **Pantheon Valley** button on the start screen
opens its own start (race, god, run). The arena's mechanics, characters, assets and data win everywhere.
Kept from the valley (user): Mount (X), Spyglass (Z), homing knife (V; G throws your weapon), bow/staff sidearm
switch (C, wheel). Race active skills dropped. Plan: `docs/archive/PANTHEON_MERGE_PLAN.md`.

## Where it is
- Branches `valley-mode` and `main` were the same commit (`1bd3ccd`) on 2026-12-20.
- Two test runners, both run by `tools\run_tests.bat`: the arena's `tests/test_main.tscn` and the valley's
  `tests/valley/valley_main.tscn` (69 valley tests, `tests/valley/valley_runner.gd`). `ONLY=a,b` runs just those. The tool splits them into parts that run side by side.
- Last full run, 2026-12-20 on `1bd3ccd`: arena 1126 checks and valley 991 checks passed, 0 failed.

## How the valley sits on the arena
- Valley-only code is in `scripts/valley`, `world`, `flow`, `run`, `progression`, plus sections marked
  `# ---- from Pantheon Valley (2026-12-18)` at the end of shared scripts (enemy, arena, hud, run, game_data, ...).
- Runs: arena modes use `Run.start_new` (fists, `Run.active = false`); the valley uses `Run.start_valley`
  (generates the valley, `Run.active = true`). Valley-only behaviour is gated on `Run.active`.
- Enemy `team` is an int: -1 an arena foe; `Enemy.Team.HOSTILE=0`, `FRIENDLY=1`, `NEUTRAL=2`. Field Battle uses
  0/1 as sides without valley rules (Run inactive). Pass the team to `Enemy.setup(..., team)` / `WaveDirector.spawn`.
- Valley fights hook waves and kills once through `Arena._wire_waves()`.
- Data: arena rows win; valley-only tables, rows and columns were added. Arena-only stats: races and weapon
  classes give no stats (arena rule since 2026-11-24).

## Open questions for the user
- Answered: the valley drops its start-screen weapon pick (D216, to be built); the tower climb gap stays 4.3 m
  (D393, provisional).
- The valley's own animation picks (`models/picked`, POOLS in character_model) were removed: the arena's clips
  win. Swimming and emotes may now show plain clips; check in play.
- The retro screen filter is off (arena dropped it); the valley ground still uses its grit texture.

## Gotchas
- Write Python file edits with `encoding='utf-8'`; a cp1252 write broke `hud.gd` once.
- After pulling, run `godot --headless --path game --import` (new class_names), and don't commit the
  `.import` churn it causes.
- Worktrees from the agents are under `.claude/worktrees/` (all merged); they can be removed.
- Nothing has been played by hand yet.
