# Testing and quality: find the cause of the flaky tutorial test
Type: task
Branch: 30 Testing and quality
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/N-bugs.md row BL-1; 00-state/A-build-tests.md "Facts" (test_tutorial passed in two runs; flakiness rate unchecked)

## Question
Find which seed makes `test_tutorial` fail, and what state causes it (a drop kick passes while a weapon lies ready; the random seed moves weapons). Method from the lane: run the tutorial test twenty times with fixed seeds, and record the failing seed. Output is the cause and the seed, not a fix.

## Facts it rests on
- test_tutorial failed 1 time in 4 full runs in the 2026-12-18 baseline (00-state/N-bugs.md BL-1).
- test_tutorial passed in two runs on 2026-12-19 (00-state/A-build-tests.md "Clean import and test runs").
- The check now prints the step and the weapon (00-state/N-bugs.md BL-1).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.

## Findings
**Failing seed: 12.** Run 2026-12-19, read only. The real `test_tutorial` (`game/tests/tests_arena.gd:660-705`) never sets a seed on the arena it builds (`run_seed` stays -1 = a clock-based seed, `arena.gd:18`, `run_rng.gd:start_run`), so it cannot be repeated as written. I ran a scratch copy of its body (outside the repo, in `%TEMP%`, a script that extends `tests_arena.gd` and sets `_arena.run_seed = N` before the arena enters the tree), one fresh Godot process per seed, `--headless --fixed-fps 60`.
- Seeds 1 to 60 and 1234: 60 pass, 1 fails (seed 12). Seed 12 failed in 3 of 3 re-runs (so it is deterministic per seed). The ticket asked for 20 runs; 61 were done.
- Failing check (`tests_arena.gd:697`, the "drop kick passes, and a weapon lies ready" check): `step 7, holding naginata`. It expects step 6.

**State that causes it (seed 12, printed just before the drop kick):** the player already holds a naginata at step 5 (`weapon naginata`), standing at (1.38, 0.0, 4.38). Five weapon pickups remain lying in the arena (warhammer, greatsword, twin_khopesh, warhammer, greatsword). The arena lays six at the start on a ring 5 to 14 m from the centre, positions drawn from the seeded `RunRng` (`arena.gd:171-186`, `weapon_pickups` = 6 at `combat_tuning.gd:596`); the sixth, a naginata, is the one in the player's hand. So the player had picked up a scattered weapon during the chain lessons (the hook, reel, hurl and yank moves a foe or the player to new spots). Lesson 7 "Weapons: walk over the glowing weapon" (`tutorial_arena.gd:41-42`) is done as soon as `player.weapon_id != fists`, so the moment the drop kick passes, steps 6 and 7 pass on the next tick and the arena is at step 7, not 6. In seed 13 (passes) the player holds fists at the same point, the six pickups all lie on the ring (one naginata at (4.3, 0, -12.3)), and the step ends at 6.
- Why the full suite failed 1 in 4 (00-state/N-bugs.md BL-1) while this fails 1 in 61: not measured. The full-suite runs used clock seeds; which seeds they had was not recorded.
- Not checked: whether another seed fails only inside the full suite (earlier tests leave nodes or static state; the scratch run runs the test alone after `_setup`).
- Cause in one line: a seed that puts a scattered weapon where the player is moved to during lessons 1-5 hands them a weapon before the "Weapons" lesson, which skips it. No fix attempted.
