# Code architecture and health: feel numbers into the tuning file
Type: grilling
Branch: 29 Code architecture and health
Status: closed
Blocked by: Code architecture and health: earlier decisions
Needs from other branches: none
Sources: 00-state/N-bugs.md row RULE-1; 00-state/B-code.md "Hard-coded feel numbers"; 00-decisions-ledger.md D15; 02-breadth.md row 29 ("numbers into tuning")

## Question
Where do the remaining feel numbers live? Options, in order:
- Keep as built: the values stay as code defaults in `combat_tuning.gd`, and `combat_tuning.tres` holds none today.
- Fill `game/tuning/combat_tuning.tres` with the values: all at once, per system as touched, or only the combat numbers.
- Change D15: say which numbers stay in code, and where the rest live.
Also moved here from 11-06 (closed as duplicate): the element reaction radii (Shatter 3.0, Ignite 3.5, Eruption 3.0, element_reactions.gd:14-16) and reaction multipliers (1.5, 0.9, 0.5, 0.4, element_reactions.gd:31-72), plus anything the element and status decisions (11-03, 11-04) leave in code.
The count is not settled: the 2026-12-18 council said about 80; the 2026-12-19 line count is larger (see 29-11, Count the numbers typed in code).

## Facts it rests on
- 43 numbers moved in commit 90aadb7; about 80 bare numbers remained per the 2026-12-18 audit (00-state/N-bugs.md RULE-1).
- The number-literal line count is highest in `enemy.gd` (223), `player.gd` (164) and `endless_arena.gd` (148). Exact number count unchecked (00-state/B-code.md "Hard-coded feel numbers").
- `combat_tuning.gd` is 1,251 lines. `combat_tuning.tres` holds no values: it is six lines, a script link only (checked 2026-12-19).

## Resolution
Closed 2026-12-21 (D273). "Take all four". Feel numbers move into combat_tuning.tres one system at a time as each is built; the element reaction radii and multipliers move with the elements system.
