# Score, failure and endings: does a death end a valley run
Type: grilling
Branch: 05 Score, failure and endings
Status: closed
Blocked by: Score, failure and endings: earlier decisions
Needs from other branches: none
Sources: ledger D76, D77; 00-state/D-modes.md section 3 (Defeat); 00-state/E2-world.md section 4; L-paper-trail.md 1.1 (AUDIT_2026-12-19b items 8 and 9, branch 5)

## Question
Keep as built (first option): a death always wakes you at a shrine (option a, as today).

In the valley, does a death ever end the run in 2.0? Choose one:
- (a) no: a death always wakes you at a shrine (today, D76/D77);
- (b) yes: a death ends the run and the profile counts it as a loss;
- (c) a death ends the run only after a set number of deaths or at a set point;
- (d) another rule (the user's words).

## Facts it rests on
- Falling wakes at the last shrine (valley.gd:1025-1036, 1062-1073; D-modes.md section 3). The run is not ended.
- Only the custom battle's loss calls Run.end(false) (valley.gd:1074).
- The profile counts the valley deaths only through record_run (meta.gd:65-82).

## Resolution
Closed 2026-12-20 (D170). "Yes, death ends the run": option (b). A death in the valley ends the run and the profile counts it as a loss. This overtakes D76 (deaths do not end runs) and D77 (wake at the last shrine). Built with the valley piece, under D159.
