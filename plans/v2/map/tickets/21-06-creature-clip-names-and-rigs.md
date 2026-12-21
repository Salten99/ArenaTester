# Creature clip names and rigs
Type: grilling
Branch: 21 Characters, creatures and animation
Status: closed
Blocked by: none
Needs from other branches: 14-03 Arena wave mix and count + 14-08 Bosses per arena setting and valley (the list of creatures in each wave and boss)
Sources: lane G sections 2, 8, 12 (question 5), unchecked item 3; old ticket 12

## Question
Keep as built: each creature keeps its own clip names, as today. . Creatures use their own clip names today (for example `Gallop`, `HitReact`, `Attack_Headbutt`), and the code maps each name to a role by a list. Should creatures share one role set and one rig standard, or keep their own names per model? And should animals keep the whole-body tumble on death, or get a bone ragdoll like people?

## Facts it rests on
- Beast role lists: `game/scripts/visual/beast_model.gd` lines 11-28 (idle, walk, run, attack, hit, death, jump).
- Clips per creature: free horse 5, free bighorn 7, gen hawk 7, own war ram 7, own horde slime 3 (lane G section 3).
- Bone counts: hawk 11, horse 28, bighorn 46, war ram 30 (samples only; the rest unchecked).
- Animals tumble as one solid body on death; `beast_model.gd` line 132 onward.

## Resolution
Closed 2026-12-21 (D297). "Take all seven". Creatures keep their own clip names, mapped to roles as today.
