# Check how the shipped build is exported
Type: task
Branch: 27 Controls and input
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/K-ui-controls.md section 4 (export type unchecked), section 9 (shipped export type; whether `--perf` is documented)

## Question
Report, as facts with file and line:
1. Is the shipped build a debug or a release export? Read `export_presets.cfg` (one preset, "Windows Desktop", lines 3-16) and find the export command or script used to make a build (search the repo's tools folder). Do not run an export.
2. Is `custom_features` used, or any debug-only exclude?
3. Is the `--perf` switch written in any doc in the repo? List the files.

## Facts it rests on
- One export preset, "Windows Desktop", `custom_features` empty, `exclude_filter` = `tests/*` (K-ui-controls.md section 4).
- Whether the export is debug or release is unchecked.

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.

## Findings
Checked 2026-12-19, read only; no export run.
1. **Debug or release: the repo does not say.** `game/export_presets.cfg` has one preset (name "Windows Desktop", lines 3-16, `export_path="../build/ArenaGame.exe"`); a preset file does not hold the debug/release choice, the command does. There is **no export script**: `tools/` holds `run_tests.bat`, `run_tests.py`, `play.bat`, `open_editor.bat`, `build_model.py`, `build_monster.py`, `pixelfx_scene.py`, `blender/`, `sculta/`, and none exports. No `.bat`, `.py`, `.md` or `.yml` in the repo contains `--export-debug`. The only export command anywhere is `--export-release` in `plans/v2/00-state/A-build-tests.md:58` (a test export made by the state check, not a shipping routine). `build/` does not exist in the repo. So how a shipped build is made is undocumented; the editor's Export dialog default is a debug export when "Export With Debug" is ticked (not recorded here).
2. **`custom_features=""`** (`export_presets.cfg:8`). No `has_feature` use in `game/scripts` or `project.godot`. The only build checks are `OS.is_debug_build()` at `debug_tools.gd:15`, `playtest.gd:241`, `valley.gd:413`. The only exclude is `exclude_filter="tests/*"` (line 11); `include_filter="data/*.json"` (line 10). No debug-only exclude.
3. **`--perf` in docs:** none. It appears in code at `game/scripts/arena/debug_tools.gd:15-16` (comment says "unless started with -- --perf, to measure it"). Plan files that mention it: `plans/v2/00-state/K-ui-controls.md` (lines 12, 97, 100, 152), `plans/v2/map/tickets/27-07-debug-keys-in-release.md`, and this ticket. No README, CLAUDE.md, `tools` file or HELP text lists it. (Old worktree copies under `.claude/worktrees/` contain the same code line only.)
