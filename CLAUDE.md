# Arena Game (working title)

Solo hobby side project: Godot 4.7, a mythical gladiator arena horde fighter. Endless survival in one arena, a close third-person camera. Its purpose is to work out movement, combat feel, animations and effects; what works here goes back to Pantheon Valley (`C:\Users\samue\Desktop\GodsGame`). The user makes the models; Claude writes the code and explains it in plain terms (the user is new to Godot).

## Origin
Copied from Pantheon Valley's `game/` folder on 2026-11-19 (Pantheon Valley commit `ed3b96e`). The valley code was removed on 2026-11-19, then merged back on the `valley-mode` branch for 2.0. Pantheon Valley is the main mode, and the arena (Play) is a mode for quick, dense fights (D224). The 2.0 plan is in `plans/v2/`. Planning is finished and building has started (D187).

## Build hub
- `plans/v2/hub/hub.json` lists every part of 2.0 left to build, in the planned order (D476). The Build hub panel (`.claude/skills/build-hub/`, `/hub` opens it) shows it in every session here.
- Work on the part the user picks; with no pick, offer the next one in order. Set its `status` to `doing` when you start, and to `done` only when the user agrees it's finished.
- New or reworded parts go in `plans/v2/hub/make_hub.py`; run it to rebuild `hub.json` (it keeps statuses by part number, so add new parts at the end of a piece).

## Working rules
- Main scene: `game/scenes/start_menu.tscn` (Tutorial, Play, Test). Play is `game/scenes/endless_arena.tscn` (`scripts/arena/endless_arena.gd`, built on `Arena`); Test is `test_arena.tscn` (`TestArena`, built on `EndlessArena`).
- Run `tools\run_tests.bat` after every change; all checks must pass. Add a test for each new system.
- Feel numbers belong in `game/tuning/combat_tuning.tres` so the user can tune them in the Inspector.
- Game data is `game/data/*.json`. There is no spreadsheet here; edit the JSON directly.
- Commit after each working step; end commit messages with the attribution line.
- Python: `C:/ProgramData/anaconda3/python.exe`. Godot console: `%USERPROFILE%\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`.
- Godot gotchas: a parse error in a headless scene makes Godot idle until the timeout. Values from untyped Arrays/Dictionaries need explicit types. A new `class_name` needs `godot --headless --path game --import` before tests.
- Coding style: Ponytail, full level (the smallest complete change, reuse what exists).
- No generated art or visuals (D487): the user makes all assets and effects. Claude never makes models, textures, sprites, icons, particle effects or effect shaders, by script, AI or code. Claude writes the code that plays, places and times them, and says what each one needs (file name, size, length). Models from Polyfork or free sources are fine once the licence is checked. What exists stays until the user replaces it; ask before deleting any.
- Never invent names, except places. Gods go by titles (for example, Lord of the Forge).

## Model routing
1. Delegate search, reading, and mechanical edits to the scout agent.
2. Handle normal implementation in the main session (Sonnet).
3. Escalate to the architect agent only for the cases in its description.
4. If output quality is insufficient, raise effort (/effort medium or high) before escalating to a larger model.
5. For large features, suggest the user run /model opusplan (Opus plans, Sonnet executes).
