# Code architecture and health: dead code and duplicates
Type: grilling
Branch: 29 Code architecture and health
Status: closed
Blocked by: Code architecture and health: earlier decisions; Code architecture and health: check the whole game for functions with no caller
Needs from other branches: 21-10 Air jump pose (the jump clips decision (_air_clip)); 11-02 Statuses of the shelved gods: drop or park (the shelved gods' statuses)
Sources: 00-state/B-code.md summary items 6, 7 and "Dead code and duplicates"; 00-state/N-bugs.md A19b-6 and LEAN-2 and LEAN-3; 00-state/L-paper-trail.md section 1.1 (A19b item 6)

## Question
Known dead code and duplicates: `player.gd:_air_clip` (no caller), `_flat_gap` (one caller, `chain.gd:243`), `_on_player_died` in three files (`arena/arena.gd:249`, `arena/endless_arena.gd:768`, `valley/valley.gd:1062`), the `blood()` drop effect in `combat/vfx.gd:78` and a similar path in `element_fx.gd`. For each: delete now, merge now, or wait for the branch that decides it. A full search for functions with no caller is not done (unchecked).
Keep as built: the code listed stays as it is until its branch decides it.

## Facts it rests on
- `_air_clip` has no caller in `game/` (00-state/B-code.md summary item 6; 00-state/N-bugs.md A19b-6).
- The duplicates are listed in 00-state/B-code.md summary item 7.
- Only `_air_clip` was checked for callers; the rest of the game is unchecked (00-state/N-bugs.md notes).

## Resolution
Closed 2026-12-21 (D464), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all eleven". Dead code and duplicates go when their branch is built.
