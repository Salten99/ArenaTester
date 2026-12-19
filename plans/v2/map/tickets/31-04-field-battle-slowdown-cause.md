# Performance budgets: why the field battle tests got slower
Type: task
Branch: 31 Performance budgets
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/I-performance.md summary item 3 and "Contradictions with docs"; 00-state/I-performance.md "Unchecked" (cause not found)

## Question
The two field-battle frame tests run 40 to 60 percent slower than the 2026-12-18 baseline (500 soldiers 13.3 to 14.9 ms against 8.7 to 10.3 ms; 498 soldiers 9.9 to 10.3 ms against 6.1 to 7.5 ms). Find the cause: code (commits since e5c9196, 56 commits) or the machine. Method: check the baseline machine with the user, or bisect the commits. Output is the cause, not a fix.

## Facts it rests on
- Samples in 00-state/I-performance.md table (suite runs 1 and 2; isolated runs 1 and 2).
- 56 commits since e5c9196 (00-state/I-performance.md "Contradictions with docs").
- The valley merge adds `Run.active` checks to shared scripts (00-state/I-performance.md "Unchecked", citing HANDOFF.md).

## Resolution
Answered in Stage 0 (main session review, 2026-12-19): re-run with nothing else on the machine and `--fixed-fps 60`, 40 enemies took 2.41-2.50 ms and 498 soldiers took 6.19-6.45 ms, matching the baseline. The slowdown came from the other Stage 0 agents loading the PC (00-state/STATE.md section 1).
