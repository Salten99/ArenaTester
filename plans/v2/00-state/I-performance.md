# Lane I: performance

Checked on branch valley-mode, base commit 8fdcb77, 2026-12-19. All numbers are headless (no rendering), as the tests print them. Compared with `docs/archive/council/baseline-2026-12-18.md` (taken from commit e5c9196).

## Summary
1. Frame-time tests run twice inside the full suite (runs 1 and 2) and twice on their own (isolated runs). All four pass their own limits.
2. The 40-enemy test is in line with the baseline (2.8-3.6 ms now; baseline 2.4-2.8 ms; limit 8 ms).
3. The two field-battle tests are about 40-60% slower than the baseline: 500 soldiers 13.3-14.9 ms (baseline 8.7-10.3 ms); 498 soldiers 9.9-10.3 ms (baseline 6.1-7.5 ms). That is well outside the baseline's stated +/-15% noise. Cause not found (unchecked).
4. No frame-time test exists for the valley (no `ms`/`per frame` print or timing check in `game/tests/valley/valley_runner.gd`).
5. A windowed run exists: the Pantheon Valley / tutorial screenshots show an on-screen FPS counter (48 and 60 FPS at capture, Lane P). It is a single frame reading, not a measurement.

## Machine (facts)
- OS: Microsoft Windows 11 Home, build 10.0.26300 (`systeminfo`).
- CPU: AMD Ryzen 7 7700X, 8 cores, 16 logical processors (Win32_Processor via PowerShell).
- GPU: NVIDIA GeForce RTX 5060 Ti, driver 32.0.16.1088 (Win32_VideoController). Godot's log: "Vulkan 1.4.341 - Forward+ - Using Device #0: NVIDIA GeForce RTX 5060 Ti" (`plans/v2/00-state/shots` run log, `%TEMP%\shot_03_tutorial.log`). The WMI AdapterRAM value (4,293,918,720 bytes) is capped at 4 GB by WMI, so it does not give the real VRAM.
- RAM: 32,314 MB (systeminfo "Total Physical Memory").
- Machine of the baseline: **not recorded** in the baseline doc (unchecked). So a machine difference cannot be ruled out or confirmed.

## Facts (with sources)

### The frame-time tests (in the arena suite)
- `test_performance_40_enemies`: `game/tests/tests_arena.gd:48-58`. Prints "40 enemies: X ms per frame"; checks `avg_ms < 8.0`.
- `test_field_battle` prints "field battle, N soldiers: X ms per frame (headless)" at `tests_arena.gd:988`. Its label is printed from the army counts (`f.armies[0].size() + f.armies[1].size()`).
- `test_field_battle_400` (`tests_arena.gd:1092`) prints the same kind of line at `tests_arena.gd:1127` (count from `f.alive(0)` and `f.alive(1)`) and checks `ms < 25.0` (`tests_arena.gd:1128`), "500 soldiers (400 and your line of 100)".
- Which of the two printed labels ("500" and "498") comes from which test was not confirmed (unchecked); the runner order and the labels were read from the output only.

### Results
Headless, ms per frame, from the printed line:

| Test (label) | Baseline 2026-12-18 (2 samples) | Suite run 1 | Suite run 2 | Isolated run 1 | Isolated run 2 |
|---|---|---|---|---|---|
| 40 enemies | 2.80, 2.42 | 2.99 | 3.59 | 2.83 | 3.02 |
| Field battle, 500 soldiers | 10.28, 8.71 | 14.92 | 13.31 | 14.53 | 13.25 |
| Field battle, 498 soldiers | 7.52, 6.07 | 9.90 | 10.32 | 9.94 | 10.16 |

- "Suite" = `tools\run_tests.bat` full run (logs `%TEMP%\run1.log` and `run2.log`, lines 24, 102, 106).
- "Isolated" = `Godot --headless --path game --fixed-fps 60 res://tests/test_main.tscn` with `ONLY=test_performance_40_enemies,test_field_battle,test_field_battle_400` (logs `%TEMP%\perf1.log`, `perf2.log`; 28 checks, 0 failed, both runs).
- Each run stays under its limit: 40 enemies < 8 ms; 500 soldiers < 25 ms (all runs).
- Ratio against the baseline midpoint: 40 enemies about +10% to +35% (within the noise range for the top numbers, unclear); 500 soldiers about +40% to +55%; 498 soldiers about +45% to +65%.

### Valley frame-time tests
- Searched `game/tests/valley/valley_runner.gd` for "ms", "per frame", "frame" timing and `get_ticks_usec`: no timing test found. The valley suite has no performance check.

### Windowed numbers
- Lane P (windowed captures, one frame each): Pantheon Valley start screen (no FPS shown); tutorial "48 FPS" (`plans/v2/00-state/shots/03_tutorial.png`, top right); Test "60 FPS" (`06_test_arena.png`); Jail "60 FPS" (`07_jail_museum.png`). Play and Field Battle captures show no FPS line (`04_play_endless.png`, `05_field_battle.png`). These are on-screen counters at one moment, not a benchmark.
- Harness: `agent-harness/` is a tuning CLI (`tuning`, `data`, `test`, `engine` groups, see `agent-harness/ARENA.md` Phase 2). It has no frame-time or windowed run command. So no windowed frame-time test was run (see Gaps).

## Gaps
- No windowed (rendered) frame-time measurement. The headless numbers exclude rendering (as the task said).
- No valley frame-time test at all.
- Only two suite runs and two isolated runs for each test. The noise band (+/-15%) was not measured on this machine.
- The baseline machine is not recorded, so "slower" cannot yet be split into "slower code" and "different machine".

## Contradictions with docs
- `docs/archive/council/baseline-2026-12-18.md` says the headless numbers are "two samples" and the noise is about +/-15%. The 2026-12-19 samples are 40-60% above the baseline for both field-battle tests. Either the code got slower in the 56 commits since e5c9196 (`git log --oneline e5c9196..HEAD`, count 56), or the machine differs, or both. Not decided here.
- The baseline says test_field_battle_400 checks run under 25 ms: still true (the test passes).

## Unchecked
- Cause of the field-battle slowdown: whether it is code (the valley merge adds `Run.active` checks in shared scripts, per `HANDOFF.md`), or the machine. Not checked by bisecting commits (out of scope, no Godot writes beyond the run).
- Baseline machine specification.
- Windowed frame times for each mode (the harness has no command for it).
- Whether the frame-time tests vary with the random seed (the seeds of field battle are not checked).

## Questions for the user
1. Should 2.0 start with a fixed machine for performance numbers (record the CPU and GPU with each number), so future comparisons are fair?
2. Is a windowed frame-time test wanted in the suite or in the harness (for example the 500-soldier field battle with rendering on)? That is a design choice; not answered here.
3. Is a valley performance limit wanted (none exists today)? Not answered here.
