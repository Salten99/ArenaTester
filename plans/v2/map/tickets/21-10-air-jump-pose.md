# Air jump pose
Type: grilling
Branch: 21 Characters, creatures and animation
Status: closed
Blocked by: none
Needs from other branches: 06-04 Jump, charged jump, fall gravity and double jump + 06-05 Dash, dodge and the god dash rows (whether double jump and air dash exist in 2.0)
Sources: `docs/archive/AUDIT_2026-12-19b.md` item 6; lane N (2026-12-19b item 6); lane G section 6

## Question
In the air the player always shows `Jump_Idle`. The `_air_clip()` pick still runs but its result is not used since the merge (commit 383bdfc). Which pose should show in the air, and does it change while rising and falling?
- Keep as built: one pose for the whole air time (Jump_Idle), as today
- A: One pose for the whole air time (today's `Jump_Idle`).
- B: Rising and falling poses (`Jump_Start` on the way up, `Jump_Idle` at the top, `Jump_Land` on landing; choose).
- C: Something else, named by the user.

## Facts it rests on
- `game/scripts/player/player.gd` `_update_animation` and `_air_clip` (audit item 6).
- The clip names in `Rig_Medium_MovementBasic.glb`: `Jump_Full_Long`, `Jump_Full_Short`, `Jump_Idle`, `Jump_Land`, `Jump_Start` (lane G section 3).

## Resolution
Closed 2026-12-21 (D423), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". One pose for all of air time (Jump_Idle), as today.
