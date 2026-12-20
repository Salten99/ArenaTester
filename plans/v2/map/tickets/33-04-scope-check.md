# Production and workflow: the scope check against "it never gets finished"
Type: grilling
Branch: 33 Production and workflow
Status: closed
Blocked by: none
Needs from other branches: 01-02 the pillars (the pillars the scope is checked against)
Sources: 01-brief.md "Biggest worry" ("It never gets finished"); 01-brief.md "How the plan is worked" (review after every 10 closed tickets); 00-state/STATE.md section 6

## Question
How does the scope check work, so the user can see early if 2.0 will not finish? Choices to settle: the review after every 10 closed tickets (what it checks, who reads it); a hard line for what is cut when the review says the scope is too big (the user names the cut order or a rule); and whether the cut list is written now. Nothing is cut here.

## Facts it rests on
- The user's biggest worry is that it never gets finished (01-brief.md "Biggest worry").
- The brief sets a review after every 10 closed tickets (01-brief.md "How the plan is worked").
- The old stop rule (every ticket closed before building starts, 01-brief.md "Limits") is replaced by D159: each piece is built once its tickets close.

## Resolution
Closed 2026-12-20 (D165). Nothing is cut here.
- **What the review after every 10 closed tickets checks:** that the open count dropped since the last check, that the map tools are clean, and it updates the existing progress dashboard ("Open count dropped", "Map tools clean", "updates to a dashboard i would like to build for this project to track progress"; then "Update the existing one"). Recorded in `map/CHECKS.md`.
- **If the open count did not drop:** the review flags it and the user decides ("Flag it, you decide"). This replaces the council's automatic "next session cuts something".
- **Cut order:** whatever serves the five pillars (D163) least goes first, and the user confirms each cut ("Whatever fails the pillars most").
- **Cut list:** not written now, only when a check triggers ("No, only when a check triggers").
