# Testing and quality: find the cause of the flaky tutorial test
Type: task
Branch: 30 Testing and quality
Status: open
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
(empty until closed)
