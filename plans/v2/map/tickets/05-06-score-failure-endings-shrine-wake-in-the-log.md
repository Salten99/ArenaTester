# Score, failure and endings: shrine wake in the playtest log
Type: grilling
Branch: 05 Score, failure and endings
Status: closed
Blocked by: Score, failure and endings: does a death end a valley run
Needs from other branches: 34-02 Playtesting and logging: what each run writes to the log (how the playtest log records a wake)
Sources: docs/archive/AUDIT_2026-12-19b.md item 8 (open, branch 5 per L-paper-trail.md 1.1); 00-state/E2-world.md question 7 and section 10

## Question
Keep as built (first option): a shrine wake is logged as a death (option a, as today).

A shrine wake is logged as a death today. Choose one:
- (a) keep it logged as a death;
- (b) log it as "fell, woke at the shrine" with the run still open;
- (c) another line (the user's words).

## Facts it rests on
- Audit 12-19b item 8: a shrine wake counts as a run end in the log (AUDIT_2026-12-19b.md).
- valley.gd:1069 writes the death line (E2-world.md section 10).

## Resolution
Closed 2026-12-21 (D339). "Take all five". A shrine respawn (D277) is logged as a death.
