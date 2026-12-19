# Check how the shipped build is exported
Type: task
Branch: 27 Controls and input
Status: open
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
(empty until closed)
