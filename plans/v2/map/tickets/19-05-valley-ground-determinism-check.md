# Valley ground determinism check
Type: task
Branch: 19 Nature and environment
Status: closed
Blocked by: none
Needs from other branches: 31-05 Performance budgets: measure the known per-frame hot spots (the valley height cost (performance, if it fails the check))
Sources: modular-destruction PLAN.md section 6.2 (valley edits only, needs deterministic flats and lakes from the seed); 00-state/E2-world.md line 173 (valley terrain not audited)

## Question
Test that the valley height is the same each time from the same seed: generate one area twice with the same seed and compare heights, before any valley edit code is written. Report: pass or fail, the area tested, and the largest difference. Do not change the valley code.

## Facts it rests on
- The valley's height reads per-run flats and lakes, so it is not a pure formula (PLAN section 2).
- The plan requires this test before any edit code (PLAN section 6.2).
- The valley's terrain code is not in any audit yet (E2-world.md line 173); the generator audit is the valley branch's ticket "Audit what the valley generator builds".

## Resolution
Closed 2026-12-21 (D408), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Claude runs the valley ground determinism check before any valley edit code is written.
