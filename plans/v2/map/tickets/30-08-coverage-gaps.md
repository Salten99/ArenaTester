# Testing and quality: systems with no test
Type: grilling
Branch: 30 Testing and quality
Status: closed
Blocked by: none
Needs from other branches: 13-01 earlier decisions (enemy rules to test); 11-01 earlier decisions (status rules to test)
Sources: 00-state/N-bugs.md TEST-5; 00-state/A-build-tests.md "Gaps"

## Question
Which systems have no test today? The lane N table lists HUD timers, status rules, Ignite and Ice reactions, the ranged token and wing mutation. Question: which of these need a test in 2.0, and which are covered by the hands-on check? Each one is yes or no.

## Facts it rests on
- No test for HUD timers, status rules, Ignite and Ice, ranged token, wing mutation (00-state/N-bugs.md TEST-5, confirmed gap from the 2026-12-18 audit).
- Ice reset now has a test (`test_review_decisions`, d1045ed) (00-state/N-bugs.md B4).

## Resolution
Closed 2026-12-21 (D311). "Take all six". HUD timers, status rules, the Ignite and Ice reactions, the ranged token and wing mutation all get tests.
