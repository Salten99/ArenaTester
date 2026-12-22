# Pantheon Valley (working title)

Solo hobby side project in Godot 4.7, with a close third-person camera. The user makes the models; Claude writes the code and explains it in plain terms (the user is new to Godot).

## The game
- **Main game:** Pantheon Valley, where the player develops their character and plays out the story.
- **Extra modes:** the arena (Play, for quick, dense fights, D224) and field battles. For now they double as test arenas for field battle, fighting, movement and magic mechanics.
- **2.0** joins these once-split modes again in this repo. Its goal is a much stronger foundation, maybe a pre-beta that friends can playtest. Build the structure first; general refinement, revisions and detail work come after 2.0.
- The plan is in `plans/v2/`; planning is finished and building has started.

## Build hub
- `plans/v2/hub/hub.json` lists every part of 2.0 left to build, in the planned order (D476). The Build hub panel (`.claude/skills/build-hub/`, `/hub` opens it) shows it in every session here.
- Work on the part the user picks; with no pick, offer the next one in order.
- Every part gets its own new session; picking a part is the user's request to start it. In the session where it was picked: set its `status` to `doing`, commit just that, then call `start_session` (`user_asked`, `fresh`, `use_worktree: true`, `source_branch` = the current branch). The brief gives the part's text and decisions, and says "you are the session for this part: build it here, don't start another". If the part is already `doing`, link its existing session instead.
- Set `status` to `done` only when the user agrees it's finished, then ask before merging the part's branch back.
- New or reworded parts go in `plans/v2/hub/make_hub.py`; run it to rebuild `hub.json` (it keeps statuses by part number, so add new parts at the end of a piece).

## Working rules
- Main scene: `game/scenes/start_menu.tscn` (Tutorial, Play, Test). Play is `game/scenes/endless_arena.tscn` (`scripts/arena/endless_arena.gd`, built on `Arena`); Test is `test_arena.tscn` (`TestArena`, built on `EndlessArena`).
- Run `tools\run_tests.bat` after every change; all checks must pass. Add a test for each new system.
- Feel numbers belong in `game/tuning/combat_tuning.tres` so the user can tune them in the Inspector.
- Where files go: plans in `plans/`, guides in `docs/`, finished paperwork in `docs/archive/`, automated tests in `game/tests/`, tools run by hand in `game/dev/` (not in builds).
- Game data is `game/data/*.json`. There is no spreadsheet here; edit the JSON directly.
- Commit after each working step; end commit messages with the attribution line.
- Python: `C:/ProgramData/anaconda3/python.exe`. Godot console: `%USERPROFILE%\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`.
- Godot gotchas: a parse error in a headless scene makes Godot idle until the timeout. Values from untyped Arrays/Dictionaries need explicit types. A new `class_name` needs `godot --headless --path game --import` before tests.
- Coding style: Ponytail, full level (the smallest complete change, reuse what exists).
- No generated art or visuals (D487): the user makes all assets and effects. Claude never makes models, textures, sprites, icons, particle effects or effect shaders, by script, AI or code. Claude writes the code that plays, places and times them, and says what each one needs (file name, size, length). Models from Polyfork or free sources are fine once the licence is checked. What exists stays until the user replaces it; ask before deleting any.
- Never invent names, except places. Gods go by titles (for example, Lord of the Forge).

## Model routing
Work in the main session. Use the architect agent only after two failed fix attempts.
