# Performance budgets: a windowed frame-time test
Type: grilling
Branch: 31 Performance budgets
Status: open
Blocked by: Performance budgets: a frame budget for each mode
Needs from other branches: 30-01 earlier decisions (the test suite's rules)
Sources: 00-state/I-performance.md "Questions for the user" items 2 and 3 and "Gaps"

## Question
Where does the windowed frame-time check live: in the test suite, in the harness, or as a separate hand-run scene? Also: does 2.0 add a valley performance test (none exists today)? Choices for each.
Also (from 26-07): the HUD update cost, which is unchecked; no ticket checks it.

## Facts it rests on
- All frame-time tests are headless; the valley has no frame-time test (00-state/I-performance.md summary item 4).
- The harness has no windowed frame-time command (00-state/I-performance.md "Windowed numbers").

## Resolution
(empty until closed)
