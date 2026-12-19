# Code architecture and health: check the whole game for functions with no caller
Type: task
Branch: 29 Code architecture and health
Status: open
Blocked by: none
Needs from other branches: none
Sources: 00-state/N-bugs.md "Unchecked list" (callerless-function check, only `_air_clip` checked); 00-state/B-code.md "Unchecked list"

## Question
Run a search across `game/` for every `func` with no caller and every constant with no reader, and list the results with the file and line. Output is a list for the code-health tickets, not a decision.

## Facts it rests on
- Only `_air_clip` has been checked for callers (00-state/N-bugs.md notes).
- Grep is the method used by lanes B and N; no full search exists (00-state/B-code.md).

## Resolution
(empty until closed)
