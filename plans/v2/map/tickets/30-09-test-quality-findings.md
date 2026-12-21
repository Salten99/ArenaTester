# Testing and quality: the test-quality findings
Type: grilling
Branch: 30 Testing and quality
Status: closed
Blocked by: none
Needs from other branches: 29-05 which open bugs are fixed before building (the open bug list decision)
Sources: 00-state/N-bugs.md TEST-1, TEST-2, TEST-3, TEST-4; 00-state/A-build-tests.md "Hand list vs test functions"

## Question
Four test-quality problems are confirmed in the code. Which ones are fixed in 2.0 and how:
- TEST-1: `test_controls_rebind` has an `or file_exists` escape and reads the player's real controls.
- TEST-2: a wall-clock wait (`OS.delay_msec`) in `tests_arena.gd`.
- TEST-3: a timer wait in `tests_spells.gd`.
- TEST-4: the arena runner keeps a hand list of test names; a forgotten name never runs. Keep the list, or find tests by name at run time?
Keep as built: TEST-1 to TEST-4 stay as they are, and the hand lists stay.

## Facts it rests on
- TEST-1 to TEST-3 are CONFIRMED, still there (00-state/N-bugs.md).
- The hand lists match the test functions today: 119 arena, 70 valley, no missing names (00-state/A-build-tests.md "Runner hand lists").

## Resolution
Closed 2026-12-21 (D467), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all eleven". TEST-1 to TEST-4 and the hand lists stay.
