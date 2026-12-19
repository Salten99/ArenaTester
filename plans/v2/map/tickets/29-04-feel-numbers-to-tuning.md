# Code architecture and health: feel numbers into the tuning file
Type: grilling
Branch: 29 Code architecture and health
Status: open
Blocked by: Code architecture and health: earlier decisions
Needs from other branches: none
Sources: 00-state/N-bugs.md row RULE-1; 00-state/B-code.md "Hard-coded feel numbers"; 00-decisions-ledger.md D15; 02-breadth.md row 29 ("numbers into tuning")

## Question
Do all remaining feel numbers move into `game/tuning/combat_tuning.tres` now, or as each system is touched? Options: all at once, per system as touched, or only the combat numbers. The count is not settled: the 2026-12-18 council said about 80; the 2026-12-19 line count is larger.

## Facts it rests on
- 43 numbers moved in commit 90aadb7; about 80 bare numbers remained per the 2026-12-18 audit (00-state/N-bugs.md RULE-1).
- The number-literal line count is highest in `enemy.gd` (223), `player.gd` (164) and `endless_arena.gd` (148). Exact number count unchecked (00-state/B-code.md "Hard-coded feel numbers").
- `combat_tuning.gd` is 1,251 lines; whether every field is set in the `.tres` is unchecked (00-state/B-code.md).

## Resolution
(empty until closed)
