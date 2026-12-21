# Ally formation layout
Type: grilling
Branch: 15 Allies, factions and armies
Status: closed
Blocked by: Allies, factions and armies: earlier decisions
Needs from other branches: 16-02 Which maps 2.0 ships + 16-03 What each 2.0 map is for, and its size and layout (which field battle map or maps 2.0 has)
Sources: 00-state/E2-world.md sections 3 and 9 (table row for 77d3230, and the open-ground row a367937); 02-breadth.md (15: formations)

## Question
Where does your side stand in a field battle, and how does it move? Two layouts exist in the two branches. The choices are: Keep as built: the valley's five line blocks, which follow you; the valley's five line blocks (which follow you, with flanks that hold until a foe is near); the festive branch's posts at the fords, bridge and behind; a mix; or other.

## Facts it rests on
- valley-mode: `LINE_BLOCKS 5` blocks, `LINE_GAP 14` m apart, `LINE_ENGAGE 25` m. The middle block follows you; the flanks hold until a foe is within 25 m, then charge and return (`field_battle.gd:12-17`, commit 2d77bca) (E2 section 3).
- valley-mode regiments fight as blocks: a regiment picks the nearest foe group every `formation_retarget` (0.5 s) and breaks out for a foe within `formation_break` (3 m) (E2 section 3; commit 97941c5).
- festive branch: five posts at both fords, bridge sides and behind (`ALLY_POSTS`, `ALLY_REGIMENTS 5`), with no `LINE_BLOCKS` (E2 section 9).
- Open-ground straight stepping (festive a367937): `open_height` is absent in valley-mode; the rest is not checked line by line (E2 section 9, unchecked).

## Resolution
Closed 2026-12-21 (D299). "Take all five". Your side keeps the valley's five line blocks that follow you.
