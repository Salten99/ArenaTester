# cli-anything-arena test plan

Written before the test code (HARNESS.md Phase 4). Results are appended at the end.

## Test inventory plan

- `test_core.py`: about 30 unit tests, synthetic data only (tmp folders and inline text).
- `test_full_e2e.py`: about 14 tests. Real project files, the real Godot 4.7 engine,
  and the installed `cli-anything-arena` command via `_resolve_cli`.

## Unit test plan (test_core.py)

### core/tuning.py
- `parse_exports`: group tracking from `@export_group`; `@export_range` min/max;
  plain `@export var` (no range); int, float, bool and `Color(...)` kinds (`other`);
  the `var x: float = 1.0` form; ignores non-export lines.
- `read_overrides`: reads only properties under `[resource]`; skips `script`;
  ignores properties in other sections.
- `check_value`: float in range; out of range fails with the range; bool needs
  true/false; int refuses decimals; float keeps a `.0` for whole numbers; `other`
  kinds are refused with a pointer to the .gd file; non-numbers refused.
- `set_override`: replaces an existing line, appends a new one at the end of
  `[resource]`, keeps CRLF line endings, leaves other sections alone; fails with no
  `[resource]` section.
- `remove_override`: removes only the named line.

### core/data.py
- `get_path`: dotted and slash paths; list indexes; missing key lists available keys;
  out-of-range index; stepping into a scalar.
- `_file_path` (via `load`): refuses a path with a folder part, a non-json name, and an
  unknown file.
- `validate`: a bad JSON file is reported with its name; good files give no problems.
- `list_files`: type and count per file; a broken file is shown as `invalid`.

### utils/godot_backend.py
- `find_godot`: a missing GODOT_BIN path raises with install help.

### arena_cli.py
- `find_game_dir`: finds `game/project.godot` walking up from a nested folder; raises
  outside any project.

## E2E test plan (test_full_e2e.py)

### Real project files (no Godot needed to read)
- The parser finds every `@export var` / `@export_range` line in the real
  `combat_tuning.gd` (count equals a plain text count).
- Every real default parses to a number, bool or other kind with a group name.
- `data validate` on the real `game/data/*.json` reports no problems; `data list`
  shows all seven files.

### Real Godot engine (fails if Godot is missing, never skips)
- Scratch game copy (`tuning/`, `scripts/combat/combat_tuning.gd`, a minimal
  project.godot). `tuning set move_speed 6.5` writes the .tres, then
  `tuning check move_speed` makes Godot load the .tres and it prints 6.5.
- `tuning reset` removes the override; Godot then loads the script default.
- `tuning check` on a bad value (`set` refused) leaves the .tres byte-identical.

### Installed command (subprocess, `_resolve_cli`)
- `--help` exits 0 and lists the tuning, data, test and engine groups.
- `--json tuning get hitstop_light` gives JSON with the default.
- `--json data validate` on the real project reports ok.
- `--dry-run` on `tuning set` leaves the scratch .tres unchanged.

## Realistic workflow scenarios
- **Feel tuning pass**: list the Knockback group, set `knockback_heavy` to 12,
  check Godot reads 12, reset it, confirm the .tres is back to its original bytes.
- **Data audit**: list data files, read `gods.json` entry 0's display name, validate
  every file parses.
- **Bad edit guard**: try to set an out-of-range value; the command fails loudly and
  nothing is written.

## Verified
- Each write leaves the rest of the .tres byte-identical (line endings included).
- Godot's own load of the value matches what was written.
- Real files parse with the same count as the text search.

## Test results (Phase 6)

Run: `CLI_ANYTHING_FORCE_INSTALLED=1 python -m pytest cli_anything/arena/tests -v --tb=no`, against the installed `cli-anything-arena` on PATH, with Godot 4.7.2 (console exe).

```
============================= test session starts =============================
platform win32 -- Python 3.13.9, pytest-8.4.2, pluggy-1.5.0 -- C:\ProgramData\anaconda3\python.exe
rootdir: C:\Users\samue\Desktop\ArenaGame\.claude\worktrees\large-throw-1fe8e0\agent-harness
plugins: anyio-4.10.0
collecting ... collected 32 items

cli_anything/arena/tests/test_core.py::test_parse_exports_reads_group_range_and_kind PASSED [  3%]
cli_anything/arena/tests/test_core.py::test_parse_exports_plain_export_has_no_range PASSED [  6%]
cli_anything/arena/tests/test_core.py::test_parse_exports_kinds PASSED   [  9%]
cli_anything/arena/tests/test_core.py::test_parse_exports_typed_form_and_skips_plain_vars PASSED [ 12%]
cli_anything/arena/tests/test_core.py::test_read_overrides_only_under_resource PASSED [ 15%]
cli_anything/arena/tests/test_core.py::test_check_value_in_range PASSED  [ 18%]
cli_anything/arena/tests/test_core.py::test_check_value_out_of_range_names_the_range PASSED [ 21%]
cli_anything/arena/tests/test_core.py::test_check_value_bool_and_int PASSED [ 25%]
cli_anything/arena/tests/test_core.py::test_check_value_refuses_other_kinds_and_non_numbers PASSED [ 28%]
cli_anything/arena/tests/test_core.py::test_set_override_replaces_and_keeps_crlf PASSED [ 31%]
cli_anything/arena/tests/test_core.py::test_set_override_adds_line_inside_resource_section PASSED [ 34%]
cli_anything/arena/tests/test_core.py::test_set_override_without_resource_section_fails PASSED [ 37%]
cli_anything/arena/tests/test_core.py::test_remove_override_only_that_line PASSED [ 40%]
cli_anything/arena/tests/test_core.py::test_get_path_dict_list_and_slash PASSED [ 43%]
cli_anything/arena/tests/test_core.py::test_get_path_errors_are_clear PASSED [ 46%]
cli_anything/arena/tests/test_core.py::test_load_refuses_paths_and_unknown_files PASSED [ 50%]
cli_anything/arena/tests/test_core.py::test_validate_reports_only_the_broken_file PASSED [ 53%]
cli_anything/arena/tests/test_core.py::test_list_files_marks_invalid PASSED [ 56%]
cli_anything/arena/tests/test_core.py::test_find_game_dir_walks_up_from_nested_folder PASSED [ 59%]
cli_anything/arena/tests/test_core.py::test_find_game_dir_outside_project_raises PASSED [ 62%]
cli_anything/arena/tests/test_core.py::test_find_godot_missing_env_path_raises PASSED [ 65%]
cli_anything/arena/tests/test_core.py::test_cli_data_validate_json_on_scratch_game PASSED [ 68%]
cli_anything/arena/tests/test_full_e2e.py::test_real_script_parses_every_export PASSED [ 71%]
cli_anything/arena/tests/test_full_e2e.py::test_real_tres_has_no_stray_overrides_it_cannot_read PASSED [ 75%]
cli_anything/arena/tests/test_full_e2e.py::test_real_data_files_all_parse PASSED [ 78%]
cli_anything/arena/tests/test_full_e2e.py::test_godot_reads_a_set_value_back PASSED [ 81%]
cli_anything/arena/tests/test_full_e2e.py::test_reset_gives_the_script_default_back PASSED [ 84%]
cli_anything/arena/tests/test_full_e2e.py::test_refused_value_writes_nothing PASSED [ 87%]
cli_anything/arena/tests/test_full_e2e.py::test_help_lists_command_groups PASSED [ 90%]
cli_anything/arena/tests/test_full_e2e.py::test_json_tuning_get_reads_real_default PASSED [ 93%]
cli_anything/arena/tests/test_full_e2e.py::test_json_data_validate_on_real_project PASSED [ 96%]
cli_anything/arena/tests/test_full_e2e.py::test_dry_run_leaves_the_tres_unchanged PASSED [100%]

============================= 32 passed in 1.78s ==============================
```

## Summary

- Total: 32 tests: 22 unit (`test_core.py`) and 10 E2E (`test_full_e2e.py`: 3 real project files, 3 real Godot, 4 installed command). Pass rate: 100%. Run time about 2 s.
- Real Godot calls: `tuning check` (on a scratch copy of the tuning files), and `tuning set` / `reset` / `--dry-run` on a scratch game copy.
- Real files: the parser finds all 398 tuning values; all 7 data JSON files parse.

## Coverage notes

- `test` (the project's full suite) is not in pytest: it is the game's long run. Run it with `tools\run_tests.bat` or `cli-anything-arena test`.
- `data` is read-only by design (ARENA.md, Phase 3), so there is no data-write test.
- Colors (`Color(...)`) are refused by `tuning set`; covered by a unit test only.
- The REPL is not covered by pytest (interactive).
- Bug found and fixed during Phase 5: the .tres was read in text mode and CRLF was lost on write. Caught by `test_reset_gives_the_script_default_back`.