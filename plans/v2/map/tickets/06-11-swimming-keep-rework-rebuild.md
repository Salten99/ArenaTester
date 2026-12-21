# Swimming: keep, rework or rebuild
Type: grilling
Branch: 6 Movement and traversal
Status: closed
Blocked by: none
Needs from other branches: 19-10 Water and craters (where deep water goes in 2.0 terrain); 16-02 Which maps 2.0 ships (which maps have water)
Sources: E1-player.md 6.2; L-paper-trail (valley water monsters, audit item 4)

## Question
Keep as built (first option): swimming stays with all its parts as they are today.

Does swimming stay in 2.0, and if so, which parts: swim speed, swim sprint (Shift), mount wading, the stamina cost, and the arena's use of water? The user picks keep, rework or drop per part.

## Facts it rests on
- swim_speed 2.2, swim_sprint_speed 3.3, swim_mount_factor 1.5, swim_sprint_stamina 15 per second (combat_tuning.gd 1065-1076). Code: _update_swimming (player.gd:1795), _swim (1811).
- Deep water means swim: "Anyone deeper than about chest height swims" (combat.gd:26).
- Swimming appears in 1 test file (thin).
- Valley feature; arena use unchecked (E1 6.2).

## Resolution
Closed 2026-12-21 (D361), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Swimming stays with all its parts.
