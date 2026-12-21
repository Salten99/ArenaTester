# Performance budgets: a windowed frame-time test
Type: grilling
Branch: 31 Performance budgets
Status: closed
Blocked by: Performance budgets: a frame budget for each mode
Needs from other branches: 30-01 earlier decisions (the test suite's rules)
Sources: 00-state/I-performance.md "Questions for the user" items 2 and 3 and "Gaps"

## Question
Does 2.0 add a windowed frame-time check for Pantheon Valley (none exists today)? If yes, where does it live: in the test suite, in the harness, or as a separate hand-run scene? Choices for each.

## Facts it rests on
- All frame-time tests are headless; the valley has no frame-time test (00-state/I-performance.md summary item 4).
- The harness has no windowed frame-time command (00-state/I-performance.md "Windowed numbers").

## Resolution
Closed 2026-12-21 (D331). "Take all six". A windowed frame-time check for the valley lives as a hand-run scene.
