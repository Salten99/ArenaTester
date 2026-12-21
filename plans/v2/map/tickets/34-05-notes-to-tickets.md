# Playtesting and logging: how notes from play become tickets
Type: grilling
Branch: 34 Playtesting and logging
Status: closed
Blocked by: Playtesting and logging: what each run writes to the log
Needs from other branches: 33-03 a weekly rhythm for 5 to 10 hours (the rhythm and the review after each 10 tickets)
Sources: 02-breadth.md row 34 ("a way for notes to become tickets"); 01-brief.md "How the plan is worked"; plans/v2/map/TICKET-RULES.md (ticket format)

## Question
How do notes from a play session become tickets? Choices to settle: where the notes are written (a file under `plans/v2/` per session, the playtest log, or a ticket straight away); who writes the ticket (Claude from the notes, after the user reads them); and how a note is sorted (bug, design question, or feel note). Notes that are design calls wait for the user (D10).

## Facts it rests on
- Ticket format and the sorting of bugs (BUG and DESIGN) are set in `plans/v2/map/TICKET-RULES.md` and 00-state/N-bugs.md key.
- D10: no design or balance call is made by Claude on the user's behalf (00-decisions-ledger.md row D10).

## Resolution
Closed 2026-12-21 (D346). "Take all three". Play notes go in one file per session under plans/v2/playtests/; Claude turns them into tickets after the user has read them.
