# Count the numbers typed in code
Type: task
Branch: 29 Code architecture and health
Status: open
Blocked by: none
Needs from other branches: none
Sources: 03-council.md (seat 3, Engine; missing tickets: a count of the numbers typed in code)

## Question
Count the numbers typed directly in `game/scripts` (not in the tuning file). Give a count per file, and split the feel numbers (values that set how things play or look) from the other numbers (for example array sizes, indexes and UI layout). Output is a list, not a decision.

## Facts it rests on
- The 2026-12-18 audit found about 80 bare numbers (00-state/N-bugs.md RULE-1). The 2026-12-19 line count is larger (29-04, Question).
- The number-literal line count is highest in `enemy.gd` (223), `player.gd` (164) and `endless_arena.gd` (148) (00-state/B-code.md "Hard-coded feel numbers").

## Resolution
(empty until closed)
