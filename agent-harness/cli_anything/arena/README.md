# cli-anything-arena

A command-line harness for the Arena Game (Godot 4.7). It reads and tunes the combat
"feel" numbers, checks the game data files, and runs the project's own test suite on the
real Godot engine. Built for coding agents, and for you at a terminal.

## Requirements

- Python 3.10+ with `click` and `prompt-toolkit` (installed automatically below).
- **Godot 4.7** (hard dependency, no fallback). Set `GODOT_BIN` to the console exe:
  ```powershell
  $env:GODOT_BIN = "C:\Users\samue\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"
  ```
  Without it, the CLI looks in that same default download folder.

## Install

From the `agent-harness` folder of the repo:
```powershell
python -m pip install -e .
```
Then `cli-anything-arena --help` should work from any folder.

## Finding the game

Commands look for `game/project.godot` starting from the current folder and walking up.
Run them from anywhere inside the repo, or pass `--game <path to the game folder>`.

## Usage

```powershell
cli-anything-arena tuning list --group Knockback      # the knockback feel values
cli-anything-arena tuning get move_speed              # value, default, range, override
cli-anything-arena tuning set move_speed 5.6          # writes the override into combat_tuning.tres
cli-anything-arena tuning set move_speed 5.6 --dry-run
cli-anything-arena tuning reset move_speed            # back to the script default
cli-anything-arena tuning check move_speed            # Godot itself loads the value and prints it
cli-anything-arena data list                          # the game/data/*.json files
cli-anything-arena data get gods.json gods.0.display_name
cli-anything-arena data validate                      # every data file parses as JSON
cli-anything-arena test                               # runs tools/run_tests.py on Godot
cli-anything-arena engine                             # which Godot, and its version
```

Add `--json` before the command for machine-readable output:
```powershell
cli-anything-arena --json tuning get knockback_heavy
```

Run with no arguments to enter the interactive REPL, then type commands without the prefix:
```
arena> tuning get hitstop_light
arena> exit
```

## How tuning works

The default for each value is its `@export` line in `game/scripts/combat/combat_tuning.gd`.
When you change a value in the Godot Inspector, Godot writes it into
`game/tuning/combat_tuning.tres` under `[resource]`. `tuning set` does the same edit: it
changes one line in that file and keeps the rest of the file (including CRLF line endings)
byte-for-byte. Values are checked against the `@export_range` in the script first, so an
out-of-range value is refused and nothing is written.

Only number and bool values can be set from the CLI. Colors (`Color(...)`) are shown but
must be changed in the script or the Inspector.

## Data files

`data` commands only read. The files in `game/data/` are hand-formatted, and a rewrite
through a JSON writer would change every line. Edit them by hand, then run `data validate`.

## Writes and --dry-run

There is no session file. The `.tres` is the state. `tuning set` and `tuning reset` write
when they run; `--dry-run` shows the change and writes nothing.

## Tests

With Godot set up:
```powershell
cd agent-harness
$env:CLI_ANYTHING_FORCE_INSTALLED = "1"
python -m pytest cli_anything/arena/tests -v -s
```
`-s` prints which command ran and the real values Godot loaded. The tests fail (not skip)
when Godot is missing. See `tests/TEST.md` for the plan and results.

The project's own suite is separate: `cli-anything-arena test`, or `tools\run_tests.bat`.
