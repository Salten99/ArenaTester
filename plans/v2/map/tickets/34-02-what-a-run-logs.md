# Playtesting and logging: what each run writes to the log
Type: grilling
Branch: 34 Playtesting and logging
Status: closed
Blocked by: none
Needs from other branches: 05-07 what the run recap shows (the run recap and the result kinds); 03-04 how long a run lasts in each mode (the run structure in each mode)
Sources: 02-breadth.md row 34 ("every run logged with a result"); 00-state/N-bugs.md A19b-2, A19b-4, A19b-8, A19b-9; 00-state/STATE.md section 6 (Quit saving; shrine wakes in the log); the Stage 2 question text for branch 34 (55 run starts and 0 deaths in the log, many runs with no end line; not checked against the log file here)

## Question
What does each logged run record? Today the log records run starts and ends in `user://playtest_log.txt`. Choose the fields: mode, seed, start and end time, result (for example died, won, quit, left), the level or area reached, the kills, and the cause of an end. Choose which of these are required for every run.
Keep as built: the log writes run starts and ends to `user://playtest_log.txt`, as it does today.

## Facts it rests on
- The playtest log is written to `user://playtest_log.txt` by `autoload/playtest.gd` (00-state/B-code.md autoloads table).
- A fight you died in was not logged as lost (fixed, eabcdda, A19b-2) (00-state/N-bugs.md).
- A shrine wake is logged as "run ended (died)" then a new run (LEFT, A19b-8) (00-state/N-bugs.md).
- The log has 55 starts and 0 deaths, and many runs have no end line (the Stage 2 question text for branch 34; not checked against the log file).

## Resolution
Closed 2026-12-21 (D334). "Take all four". Each logged run records mode, seed, start and end time, result, and the area or level reached.
