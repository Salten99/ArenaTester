# Code architecture and health: earlier decisions
Type: grilling
Branch: 29 Code architecture and health
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-decisions-ledger.md D1, D11, D14, D15, D16 (and section 9 for process); 02-breadth.md row 29; 01-brief.md ("Arena Game is the one game")

## Question
Go through each earlier decision about code and tuning. Keep, change or drop each:
- D1: the arena game is the one game (Pantheon Valley 2.0); arena mechanics, characters, assets and data win where the two disagreed.
- D11: gameplay decisions are not made during code-fix work; they are listed for a planning session.
- D14: tests run after every change; each new system gets a test; commit after each working step.
- D15: feel numbers go in `game/tuning/combat_tuning.tres` so the user can tune them in the Inspector.
- D16: no invented names except places; gods go by titles.

## Facts it rests on
- The decisions and their sources are in 00-decisions-ledger.md (rows D1, D11, D14, D15, D16).
- CLAUDE.md "Working rules" states D14 and D15 (ArenaGame `CLAUDE.md`).

## Resolution
Closed 2026-12-20 (D190). "Keep as built". Earlier code decisions kept as built: D1, D11, D14, D15, D16.
