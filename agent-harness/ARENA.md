# Arena Game: CLI harness analysis and SOP

Software: the Arena Game in `game/` (Godot 4.7, GDScript). Harness: `cli-anything-arena`,
built per the plugin's HARNESS.md.

## Phase 1: what the game is, and what an agent needs from it

- **Engine and backend.** Godot 4.7. Its console exe is the real backend: the tests run
  `tools/run_tests.py` on it, and `tuning check` makes it load a value. No GUI is driven.
- **Native formats.** `game/scripts/combat/combat_tuning.gd` (the feel defaults, 398 `@export`
  values in 23 groups), `game/tuning/combat_tuning.tres` (Inspector overrides, a plain
  text resource), and `game/data/*.json` (seven hand-formatted data files).
- **Existing CLIs.** `cli-anything-godot` (CLI-Hub) covers generic project, scene and
  script reads. It does not know the arena's tuning, so this harness covers what is
  specific to this game and leaves the rest to it.
- **Undo/session.** None in the game. The `.tres` file is the state.

## Phase 2: command groups

| Group | Purpose | Writes |
|---|---|---|
| `tuning list / get` | Read defaults, overrides and ranges | no |
| `tuning set / reset` | Edit one line of the `.tres`, like the Inspector | yes (`--dry-run`) |
| `tuning check` | Godot loads the value from a scratch copy and prints it | no |
| `data list / get / validate` | Read the JSON data files | no |
| `test` | The project's `tools/run_tests.py` on Godot | no |
| `engine` | Which Godot, and its version | no |

The REPL is the default when no subcommand is given.

## Phase 3 decisions

- **Tuning writes are line edits, not a rewrite.** The `.tres` keeps its CRLF endings and
  every other line. A value outside its `@export_range` is refused before anything is written.
- **Data is read-only.** The JSON files use a hand layout (CRLF, mixed indentation). A JSON
  writer would change every line on each edit. Editing stays by hand; `data validate` checks it.
- **No session file.** Auto-save and `--dry-run` from the plugin guide apply to session
  CLIs. Here the `.tres` is the state, so `--dry-run` only suppresses the one write.
- **Godot is required.** `GODOT_BIN` or the default download path; no fallback.

## Phase 5 finding (fixed)

Reading the `.tres` in text mode turned CRLF into LF, so the first real `set`/`reset`
changed every line ending. The E2E test `test_reset_gives_the_script_default_back` caught
it. Fix: `tuning.load` reads raw bytes.

## Setup note found in the project run

On a fresh worktree, `tools\run_tests.bat` failed at first: `combat.gd` reported
`Identifier "Sfx" not declared`. The cause was setup, not code: `Sfx` is a new `class_name`,
and Godot's class cache (`game/.godot/`, gitignored) did not exist yet. Running
`godot --headless --path game --import` once fixed it, and the suite then passed
(1105 checks). CLAUDE.md lists this step for new class names.

The import also rewrote about 1,200 tracked `game/**/*.import` files (line endings and
regenerated metadata). Those were restored with `git checkout -- game`, so the commit
for this harness touches only `agent-harness/`. Expect the same after a fresh import.
