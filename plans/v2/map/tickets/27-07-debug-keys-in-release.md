# Debug keys in release builds
Type: grilling
Branch: 27 Controls and input
Status: closed
Blocked by: Check how the shipped build is exported
Needs from other branches: 34-02 what each run writes to the log (whether the playtest log and overlay stay in the shipped game)
Sources: 02-breadth.md branch 27 ("debug keys out of release"); 00-state/K-ui-controls.md section 4 and section 8 item 3; 00-state/L-paper-trail.md (AUDIT: "F10/F12 dead"; N lane, branch 29)

## Question
Which debug keys and switches leave a release build, and which stay? For each: remove from release, hide, or keep.
Keep as built: P stays in a release build, F11 has no build check, `--perf` unlocks the F-keys, and the cheat keys stay debug-only.
- P (god mode): works in a release build today (`arena/debug_tools.gd:15`).
- F11 (playtest overlay): not gated at all (`autoload/playtest.gd:47`); it writes the playtest log.
- The `--perf` command-line switch: re-enables every F-key in a release build (`debug_tools.gd:15`). Keep it, or remove it?
- F2, F3, F6 to F10, F12 (cheat keys): gated to debug builds today. Keep that rule?
Decide also: whether the F1 help text (see "Help screen rewrite") says which keys are debug-only.

## Facts it rests on
- `debug_tools.gd:15-16`: a release build passes only P and any run with `--perf` (K-ui-controls.md section 4).
- `playtest.gd:47`: F11 has no build check (K-ui-controls.md section 4).
- The export type of the shipped build is unchecked (ticket "Check how the shipped build is exported").

## Resolution
Closed 2026-12-21 (D344). "Take all three". Release builds drop god mode (P) and the cheat keys; F11 gets a build check; --perf stays a developer switch.
