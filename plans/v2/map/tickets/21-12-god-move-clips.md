# Clip names for each god's specials and casts
Type: grilling
Branch: 21 Characters, creatures and animation
Status: closed
Blocked by: 21-04 Player attack clips for each moveset
Needs from other branches: 10-09 Abilities per god and how often you cast (each god's kit (the specials and casts each god has))
Sources: `plans/wayfinder/movesets/MAP.md` (Ice double jump names none yet, out of scope list); lane G sections 3 and 9 (spells); old tickets 32-35 (spells per god, branch 10)

## Question
Each god has special moves and casts. Keep as built: the Ranged_Magic clips as the code uses them today. . Which clip does each one use? Today there are five `Ranged_Magic_*` clips (`Raise`, `Shoot`, `Spellcasting`, `Spellcasting_Long`, `Summon`) and no cast differs per element. Ice's double jump names no clip yet. For each god, the user picks the clip or asks for a new one.

## Facts it rests on
- Magic clips: `Rig_Medium_CombatRanged.glb`, `Ranged_Magic_*` (lane G section 3, 5 clips).
- Movesets map: Ice's double jump names no animation yet (movesets map, "Not yet specified").

## Resolution
Closed 2026-12-21 (D425), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". God specials and casts use today's Ranged_Magic clips.
