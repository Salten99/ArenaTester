# Performance budgets: a frame budget for each mode
Type: grilling
Branch: 31 Performance budgets
Status: closed
Blocked by: Performance budgets: the target machine
Needs from other branches: 03-02 which modes stay and what happens to the rest (the modes that remain)
Sources: 00-state/I-performance.md "Gaps" and "Windowed numbers"; 02-breadth.md row 31; 01-brief.md "Scope in" (modes)

## Question
What is the frame target, and the budget in milliseconds per frame, for each mode: Pantheon Valley, Play (endless arena), Tutorial, Field Battle? Question: frame rate target (the user states it), and whether budgets are headless numbers, rendered numbers, or both.

## Facts it rests on
- Windowed single-frame counters seen: tutorial 48 FPS, Test 60 FPS, Jail 60 FPS. Play and Field Battle show no counter (00-state/I-performance.md "Windowed numbers"; 00-state/P1-modes-seen.md).
- Headless: 40 enemies about 2.8 to 3.6 ms, limit 8 ms in the test (00-state/I-performance.md).
- The harness has no windowed frame-time command (00-state/I-performance.md).

## Resolution
Closed 2026-12-21 (D312). "Take all six". Frame target: 60 fps on screen, measured rendered on this PC (D244).
