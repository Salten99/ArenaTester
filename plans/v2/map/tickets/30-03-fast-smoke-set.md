# Testing and quality: a fast smoke set
Type: grilling
Branch: 30 Testing and quality
Status: closed
Blocked by: Testing and quality: define a major bug
Needs from other branches: none
Sources: 00-state/A-build-tests.md "Questions for the user" item 1; 00-state/A-build-tests.md summary item 3; 02-breadth.md row 30 ("a fast smoke set")

## Question
The full run of both suites took 619 seconds in one run (about 10 minutes). Should 2.0 add a smoke subset that runs in a few minutes, and what does it cover? Choices: keep only the full run; add a smoke set for each commit and keep the full run for milestones; or another split.
Keep as built: only the full run (about 10 minutes) stays. If a smoke set is added, the question is which tests are in it.

## Facts it rests on
- Run 2 took 619 s for both suites; run 1 was not timed (00-state/A-build-tests.md summary item 3).
- The runner has `ONLY=a,b` to run chosen tests (00-state/A-build-tests.md "Runner hand lists").
- Arena suite: 119 tests, 1,134 checks; valley suite: 70 tests, 1,001 checks (00-state/A-build-tests.md summary item 2).
- No per-test timing exists (00-state/A-build-tests.md Gaps).

## Resolution
Closed 2026-12-21 (D465), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all eleven". A fast smoke set is added: about 1 minute, loading each mode and one fight.
