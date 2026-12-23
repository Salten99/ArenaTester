# Score, failure and endings: what the run recap shows
Type: grilling
Branch: 05 Score, failure and endings
Status: closed
Blocked by: Score, failure and endings: does a death end a valley run
Needs from other branches: 17-05 What barbarian camps are for in 2.0 (whether dungeons and camps exist in 2.0 (the recap counts them)); 17-10 Are caves and castles dungeons in 2.0 (whether dungeons exist in 2.0 (the recap counts them))
Sources: docs/archive/AUDIT_2026-12-19b.md item 9 (recap numbers counted but not shown, open, branch 5); 00-state/E2-world.md question 8 and item 10; 00-state/D-modes.md section 2 (run_director.gd)

## Question
Keep as built (first option): the valley recap shows the numbers it shows today.

After a valley run ends (win or loss), which numbers does the recap show? Choose any: deaths; dungeons cleared; camps taken; time played; kills; level reached; encounters won; none.

## Facts it rests on
- The recap in flow/run_director.gd counts deaths, dungeons cleared and camps taken, but does not show them (AUDIT_2026-12-19b item 9; E2-world.md section 3).
- Dungeons and camps are valley content (E2-world.md section 2 and C-data.md section 4 for barbarian_camps, which has no reader).

## Resolution
Closed 2026-12-21 (D280). "Take all five". The valley recap keeps the numbers it shows today.
