# Code architecture and health: when to split the big files
Type: grilling
Branch: 29 Code architecture and health
Status: closed
Blocked by: Code architecture and health: earlier decisions
Needs from other branches: none
Sources: 00-state/B-code.md summary items 4 and 5 and "The 15 biggest files" section; 02-breadth.md row 29 ("split big files ... as each system is touched"); 00-state/STATE.md section 2

## Question
The breadth answer says big files are split as each system is touched. Is that the rule for 2.0, or does the user want a first pass that splits the largest files before any system work starts? Ten files are over 1,000 lines. The two biggest are `player.gd` (2,172 lines) and `enemy.gd` (2,052 lines). Choices: (a) split only when a system is touched, (b) a first pass on named files before other work, (c) a mix, with the named list.
Keep as built: the big files stay whole until a system is touched.

## Facts it rests on
- Ten files over 1,000 lines; `player.gd` 2,172, `enemy.gd` 2,052 (00-state/B-code.md summary item 4).
- `CODE_MAP.md` says `player.gd` is about 1,500 lines; that is out of date (00-state/B-code.md summary item 4).
- The code is 103 `.gd` files under `game/scripts`, 30,629 lines (00-state/B-code.md summary item 1).

## Resolution
Closed 2026-12-20 (D191). "When a system is touched". Big files are split only when their system is built or reworked, not in a first pass. Today 7 files are over 1,000 lines: player.gd 2,171, enemy.gd 2,047, spells.gd 1,393, character_model.gd 1,336, valley_world.gd 1,268, combat_tuning.gd 1,251, valley_terrain.gd 1,149.
