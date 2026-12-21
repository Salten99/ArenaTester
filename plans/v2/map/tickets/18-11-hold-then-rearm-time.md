# Hold-then-rearm time
Type: grilling
Branch: 18 Destruction and modular building
Status: closed
Blocked by: One hit: whole building or steps
Needs from other branches: none
Sources: modular-destruction PLAN.md section 9 #16; section 1 point 5

## Question
How long is the hold-then-rearm step: how long after a break do the neighbouring blocks stay firm before they go back to normal strength? The council's suggestion is 3 s to start, kept in combat_tuning.tres. The earlier figure of 3 to 4 s was a guess (PLAN section 9 #16). Choose a value for the first version, and say where it lives.

## Facts it rests on
- Council suggestion: 3 s, in `game/tuning/combat_tuning.tres` (PLAN section 9 #16).
- The project rule: feel numbers belong in combat_tuning.tres (ArenaGame CLAUDE.md, working rules).

## Resolution
Closed 2026-12-21 (D305). "Take all six". Hold-then-rearm: neighbouring blocks hold firm for 3 s after a break, in combat_tuning.tres.
