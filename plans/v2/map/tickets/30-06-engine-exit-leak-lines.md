# Testing and quality: the leak lines printed at exit
Type: grilling
Branch: 30 Testing and quality
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/A-build-tests.md "Questions for the user" item 2 and "Warnings and errors printed while passing"; `tools/run_tests.py` lines 13-19 (EXPECTED list)

## Question
Every run prints engine lines at exit: RID and ObjectDB leaks ("leaked at exit") and "resources still in use at exit". The test runner hides them through the EXPECTED list. Should 2.0 chase them (find whether any is a real leak) or keep them ignored? Choices: chase, keep ignored, or chase only the ones on the game's side.
Keep as built: the lines stay hidden by the EXPECTED list, as today.

## Facts it rests on
- Arena run: 100 ObjectDB instances and 44 resources still in use at exit; valley: 5 and 2 (00-state/A-build-tests.md).
- The EXPECTED list in `tools/run_tests.py` lines 13-19 hides them (00-state/A-build-tests.md).
- Whether they are a real leak is unchecked (00-state/A-build-tests.md Gaps).

## Resolution
Closed 2026-12-21 (D243). "Chase the game's own". Exit leak lines: when building, find which come from the game's own code and fix the real leaks; engine-side lines stay hidden by the EXPECTED list.
