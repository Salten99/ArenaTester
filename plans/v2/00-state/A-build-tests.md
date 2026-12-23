# Lane A: build and test health

Checked on branch valley-mode, base commit 8fdcb77, 2026-12-19. Lane A ran Godot itself (the only lane allowed to).

## Summary
1. Clean import (`godot --headless --path game --import`) exits 0 in 14 s. Two full runs of `tools\run_tests.bat` both exit 0.
2. Arena suite: 119 tests, 1134 checks, 0 failed (both runs). Valley suite: 70 tests, 1001 checks, 0 failed (both runs). 189 PASS lines, 0 FAIL lines.
3. Full run time: run 2 took 619 s (about 10.3 min). Run 1 was not timed exactly (the run was backgrounded; no start/end stamp).
4. Runner hand lists match the test functions: no missing names in the arena list; the valley list has no missing function (its one unmatched entry, `test_beasts`, is a dictionary key inside a test, not a test).
5. Every run prints the same engine ERROR lines at exit and during two save tests. All are on run_tests.py's EXPECTED list, so the gate still passes. A Windows export works (exit 0, 178 MB exe, no errors), into %TEMP%, not the repo.

## Facts (with sources)

### Clean import and test runs
- Import: `Godot --headless --path game --import` exit 0, 14.2 s. Log: `%TEMP%\import.log`.
- Run 1 (`tools\run_tests.bat`): log `%TEMP%\run1.log` (251 lines), exit 0. Timing not recorded exactly.
- Run 2: log `%TEMP%\run2.log`, exit 0, **619 s** (start/end stamps `%TEMP%\run2.start`, `run2.end`).
- Arena suite (`tests/test_main.tscn`): "1134 checks passed, 0 failed" (run1.log:126, run2.log:126). 119 PASS lines (`1/119` to `119/119`).
- Valley suite (`tests/valley/valley_main.tscn`): "1001 checks passed, 0 failed" (run1.log:247, run2.log:247). 70 PASS lines (`1/70` to `70/70`).
- test_tutorial passed in both runs (run1.log:84, run2.log:84, "81/119"). It did not flake in these two runs. The 2026-12-18 baseline says it failed 1 in 4 full runs, so 2 clean runs do not settle it (unchecked: flakiness rate).

### Warnings and errors printed while passing (same in both runs)
Counts per run (the messages are identical between runs):
- `ERROR: N RID allocations ... were leaked at exit` (6 kinds: DummyMesh, DummyMaterial, DummyShader, DummyTexture, RendererSceneCull Instance and Camera), arena run, after the summary line (run1.log:127-132).
- `WARNING: 100 ObjectDB instances were leaked at exit` (arena, run1.log:133) and `WARNING: 5 ObjectDB instances were leaked at exit` (valley, run1.log:248).
- `ERROR: 44 resources still in use at exit` (arena, run1.log:135) and `ERROR: 2 resources still in use at exit` (valley, run1.log:250).
- `ERROR: Condition "CryptoCore::b64_decode(...)" ... Returning: Vector<uint8_t>()`, from `scripts/valley/fog_of_war.gd:21`, called by `test_fog_of_war` (valley_runner.gd:2027) on purpose (run1.log:186).
- `ERROR: Parse JSON failed. Error at line 0: Expected key` x3, from `scripts/run/save_system.gd:82` (`load_run`, called by `test_audit_2026_12_19` at valley_runner.gd:2222 and by other save tests) (run1.log:198, 205, 235). Expected per the test's comment.
- `WARNING: SaveSystem: the profile couldn't be read; kept it as user://test_profile.broken.json` (run1.log:212). This is a deliberate damaged-save test.
- Source of the EXPECTED list: `tools/run_tests.py` lines 13-19. Covers "leaked at exit", "resources still in use at exit", the b64 message, "Parse JSON failed", and "/asset_library/".
- No `SCRIPT ERROR`, no `FAIL` lines, no unexpected `ERROR` lines in either run.

### Runner hand lists vs test functions
- Method: a Python script (`%TEMP%\hand.py`) compared each `"test_..."` string in the runner list with `^func test_` definitions.
- Arena: `game/tests/test_runner.gd` lists 119 names (lines 22-28); 119 `func test_` in `game/tests/*.gd`. Missing from list: none. In list with no function: none. Function not listed: none.
- Valley: `game/tests/valley/valley_runner.gd` lists 70 test names. 70 `func test_` in `game/tests/valley/*.gd`. Missing function: none. The script also reported `test_beasts`, which is a dictionary key (valley_runner.gd:2339-2342), not a test: a false positive.
- Hand list runs the whole list in order (test_runner.gd `_ready`). `ONLY=a,b` is supported (test_runner.gd:30).

### Hand-run scenes in game/tests (not in the suite)
| Scene (script) | What it does (from its header) | How it runs | Run by Lane A? |
|---|---|---|---|
| clip_probe (`clip_probe.gd`, 46 lines) | Times the shared attack clips: length, when the right hand is fastest, reach. Prints one line per clip. | Headless, console | Yes: exit 0, 64 "len" lines printed. No files written. |
| clip_shots (`clip_shots.gd`) | Saves PNG sheets of the shared clips to `--out=<folder>`. | Windowed (not headless) | No (needs a window and an output folder; not run). |
| move_shots (`move_shots.gd`) | Saves PNG sheets of the player's moves in the practice arena to `--out=`. | Windowed | No. |
| setting_shots (`setting_shots.gd`) | Saves a whole-arena picture and a shoulder picture per setting to `--out=`. | Windowed | No. |
| retarget_human (`retarget_human.gd`) | Converts the Human Throwing Animations FBX clips to Rig_Medium; saves `models/human/throws_rig_medium.res`. | Headless; **writes into the repo** | No (would write a tracked resource). |
| retarget_ual (`retarget_ual.gd`) | Converts the Quaternius UAL clips to Rig_Medium; saves `models/quaternius/ual_rig_medium.res`. Run via `tools\retarget_ual.bat`. | Headless; **writes into the repo** | No. |
| fx_preview (`fx_preview.gd`) | Plays one effect scene as a whole. Pick it in the Inspector, press F6. Space replays. | Editor (F6) | No (needs the editor). |
| art_checklist (`art_checklist.gd`, 836 lines) | Sticky-note checklist of models and animations to replace; model viewer for game models and `asset_library/`. Ticks saved to `art_checklist.json` in the project folder. Imports user files into `models/own/`. | Windowed tool (`tools\...`) | No. |
| anim_library (`anim_library.gd`, 486 lines) | Plays every people animation on the hero; Use/Maybe/Discard notes saved to `animation_notes.json`. Run via `tools\anim_library.bat`. | Windowed tool | No. |

- `test_art_checklist` and `test_anim_library` exist in the suite (test_runner.gd list), so those two scripts are also tested headless. Not checked in detail (unchecked).
- `tools/` holds `run_tests.bat`, `run_tests.py`, `play.bat`, `open_editor.bat`, and the Blender and sculpt helpers (`build_model.py`, `build_monster.py`, `pixelfx_scene.py`, plus folders `blender/` and `sculta/`). Not inventoried (unchecked).

### Export
- `game/export_presets.cfg` has one preset: `[preset.0]`, name "Windows Desktop", platform "Windows Desktop", `export_path="../build/ArenaGame.exe"` (lines 1-16).
- Export templates are installed: `%APPDATA%\Godot\export_templates\4.7.2.stable` contains 12 `windows_*` files.
- Command: `Godot --headless --path game --export-release "Windows Desktop" <TEMP>\export_test\ArenaGame.exe`. Exit 0. Output 178,722,312 bytes. Log `%TEMP%\export.log`: no ERROR or WARNING lines.
- Not checked: whether the exe starts. The export was not launched.
- Side effect: the export stored `.godot/exported` and re-imported assets (see Gaps: import churn).

### Git churn from Godot runs
- Every Godot run that opens the project rewrote tracked `game/**/*.import` files (about 76 files after the screenshot runs; line endings and metadata). One `.gd` file also changed: `game/scripts/player/player.gd` lost its trailing blank lines (a 1-line deletion) during a run at 15:39:25. Both were restored with `git checkout --` (only the files named in `git status`, and only the `.import` files plus `player.gd`). `git status -- game` is now empty (verified).
- Git printed "LF will be replaced by CRLF" warnings for the same `.import` files and for `player.gd` on every `git diff`. Cause: line-ending settings (unchecked).

## Gaps
- No per-test timing: the runner prints only the total.
- The "ERROR at exit" leak lines are hidden by the EXPECTED list ("leaked at exit"). Whether they hide a real leak is unchecked.
- Flakiness: only 2 full runs were made (not 4 or 8), and both were clean for test_tutorial.
- Hand-run scenes that write into the repo (retarget_*) were not run.
- No Windows export launch test.

## Contradictions with docs
- `HANDOFF.md` (Tests section): "69 valley tests". Actual: 70 `func test_` in valley_runner (70 PASS lines).
- `HANDOFF.md`: "A full run of both suites together was started but not finished: run `tools\run_tests.bat` first." Now finished in two runs, 0 failures. HANDOFF is out of date on this point.
- `docs/archive/council/baseline-2026-12-18.md`: "109 test functions, 1,108 checks, about 37 s". Now: 119 arena tests (1134 checks) plus 70 valley tests (1001 checks), about 619 s for both suites in one run. The baseline covered only the arena suite (no valley), so the time and count differences are not all comparable (the valley suite alone's time is unchecked).
- `CLAUDE.md` (project file) says: "The valley, world, run-flow and save code was removed on 2026-11-19". Now the valley code is in the repo and both suites run (see also H2 in the plan).

## Unchecked
- Flakiness rate of test_tutorial (2 of 2 runs passed; not enough to settle).
- Time of the arena suite alone vs the valley suite alone.
- Whether the "leaked at exit" RID and ObjectDB counts are a real leak (they match the 2026-12-18 pattern? not checked against that run's log).
- Whether run 1 used the same .import state as run 2 (run 1 followed an import; run 2 followed run 1).
- Whether the exported exe starts and plays.
- Contents of `tools/` helper scripts (blender/, sculta/).
- Contents of `retarget_*`, `art_checklist`, `anim_library` as tests (only headers read).

## Questions for the user
1. The arena and valley suites take about 10 minutes together. Is that acceptable for the gate, or should a faster "smoke" subset be part of 2.0?
2. The leak lines at exit are on the expected list. Should 2.0 chase them (they are Godot's own bookkeeping per the runner comment), or keep them ignored?
3. The hand-run scenes: keep all of them, or retire some in 2.0? (Design choice, not answered here.)
4. The `.import` churn comes back on every Godot run. Should the import files stay out of git, or be committed as they are?
