# Playtesting and logging: the result kinds for a run
Type: grilling
Branch: 34 Playtesting and logging
Status: closed
Blocked by: none
Needs from other branches: 05-02 does a death end a valley run (how a valley run ends); 05-04 how Play and Tutorial end (how Play and Tutorial end); 05-05 how Field Battle ends (how Field Battle ends)
Sources: 00-state/N-bugs.md A19b-8 (shrine wake counted as run end); 00-state/P1-modes-seen.md; 00-state/STATE.md section 6 (the "left" endings on 12-18, 30:03 with 890 kills and 45:12 with 71 kills: were they deaths)

## Question
What result kinds exist, and what makes each one? Choices to settle: the list of kinds (for example died, won, quit, left the area, time out) and the rule for each. The 12-18 "left" endings are a question: were they deaths.

## Facts it rests on
- The 12-18 playtest endings: 30:03 with 890 kills and 45:12 with 71 kills, listed as "left" (00-state/STATE.md section 6).
- A shrine wake is logged as a run end (00-state/N-bugs.md A19b-8, LEFT).

## Resolution
Closed 2026-12-21 (D335). "Take all four". Run result kinds: died, won, quit, left the area; 'left' is kept separate from deaths.
