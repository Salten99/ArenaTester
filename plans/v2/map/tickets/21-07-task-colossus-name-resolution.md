# Check what the Colossus name resolves to
Type: task
Branch: 21 Characters, creatures and animation
Status: closed (duplicate)
Blocked by: none
Needs from other branches: none
Sources: lane G sections 10 and 11 (unchecked item 4), 12 (question 4); `game/scripts/arena/endless_arena.gd` line 32

## Question
`endless_arena.gd` line 32 sets `COLOSSUS := "monster_colossus"` and calls it a stand-in until its own model exists. No file of that name is on disk. Check, without changing anything: (a) whether the data tables resolve `monster_colossus` to a file, and which one, (b) what the boss shows in the game if it does not resolve, (c) whether any test covers the Colossus model. Output is a short report for ticket 21-08.

## Facts it rests on
- No file named `monster_colossus*` under `game/models/` (lane G section 10).
- The only colossus model is `game/models/gen/unit_angel_marble_colossus.glb` (lane G section 10).

## Resolution
Same check as 14-09 (the Colossus model name), which holds it. (main session review, 2026-12-19)
