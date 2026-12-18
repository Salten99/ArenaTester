---
name: "cli-anything-arena"
description: "Read and tune the Arena Game (Godot 4.7) from the command line: combat feel values in combat_tuning.gd/.tres, the game/data JSON files, and the project's test suite on the real Godot engine."
---

# cli-anything-arena

Command-line harness for the Arena Game in this repo (`game/`, Godot 4.7).

## Prerequisites

- Python 3.10+ and the package installed: `python -m pip install -e agent-harness` (from the repo root).
- **Godot 4.7** console exe, set in `GODOT_BIN` (or in the default download folder). Godot is required; there is no fallback.

## Finding the game

Run commands from anywhere in the repo. The CLI walks up from the current folder to find `game/project.godot`, or use `--game <path to game folder>`.

## Command groups

| Group | Commands | Writes |
|---|---|---|
| `tuning` | `list [--group TEXT]`, `get NAME`, `set NAME VALUE [--dry-run]`, `reset NAME [--dry-run]`, `check NAME` | `set`/`reset` edit `game/tuning/combat_tuning.tres` |
| `data` | `list`, `get FILE [PATH]`, `validate` | read-only |
| `test` | runs `tools/run_tests.py` on Godot | no |
| `engine` | Godot path and version | no |

Run with no arguments for the interactive REPL (type commands without the prefix, `exit` to leave).

## Usage examples

```bash
# Browse and read tuning values
cli-anything-arena tuning list --group Knockback
cli-anything-arena tuning get knockback_heavy

# Change one, preview first, then have Godot confirm it loads
cli-anything-arena tuning set knockback_heavy 12 --dry-run
cli-anything-arena tuning set knockback_heavy 12
cli-anything-arena tuning check knockback_heavy

# Put it back to the script default
cli-anything-arena tuning reset knockback_heavy

# Data files
cli-anything-arena data list
cli-anything-arena data get gods.json gods.0.display_name
cli-anything-arena data validate

# Project tests on Godot
cli-anything-arena test
```

## Agent guidance

- Add `--json` before the command for machine-readable output: `cli-anything-arena --json tuning get move_speed`. Errors in JSON mode are `{"error": "..."}` with exit code 1.
- `tuning set` checks the value against the `@export_range` in `combat_tuning.gd` and refuses out-of-range values; nothing is written on refusal. Only number and bool values can be set. Colors must be edited in the script or the Inspector.
- Values are written as a single line under `[resource]` in the `.tres`; CRLF endings and all other lines are kept.
- `tuning check NAME` is the proof that a change reads back: Godot itself loads it and prints the value. Exit code 1 on mismatch.
- `data` commands are read-only. Edit `game/data/*.json` by hand, then run `data validate`.
- Use `--dry-run` on `tuning set` / `tuning reset` to see the change without writing.
- There is no session or undo; the `.tres` file is the state. Use `git` to revert a change.
