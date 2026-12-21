# Testing and quality: earlier decisions
Type: grilling
Branch: 30 Testing and quality
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-decisions-ledger.md D11, D14; 00-state/A-build-tests.md; 02-breadth.md row 30 ("keep the suites")

## Question
Go through each earlier decision about testing. Keep, change or drop each:
- D14: tests run after every change; each new system gets a test; commit after each working step.
- D11: gameplay decisions are not made during code-fix work.
- The two suites stay: arena (`tests/test_main.tscn`) and valley (`tests/valley/valley_main.tscn`), run by `tools\run_tests.bat`.
- Hand-run scenes: all nine are kept (the user's answer to lean item LEAN-4).
Keep as built: both suites and the nine hand-run scenes stay as they are.

## Facts it rests on
- D14 and D11 in 00-decisions-ledger.md (rows and sources listed there).
- 189 tests and 2,135 checks in both suites, all passing (00-state/A-build-tests.md summary items 2 and 3).
- LEAN-4: the user kept all nine tool scenes (00-state/N-bugs.md LEAN-4).

## Resolution
Closed 2026-12-21 (D237). "Keep as built". Earlier testing decisions kept as built: D14, D11, the arena and valley suites run by tools/run_tests.bat, and all nine hand-run scenes.
