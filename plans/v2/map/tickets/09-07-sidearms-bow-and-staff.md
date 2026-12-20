# Sidearms: the bow and the staff on C and the wheel
Type: grilling
Branch: 9 Weapon classes and movesets
Status: closed
Blocked by: 09-02 List the weapon classes as the data has them
Needs from other branches: 04-06 Progression and meta: unlocks between runs (sidearm unlocks, if any)
Sources: E1-player.md 3.2; ledger D2 (kept), D99 (revolver, UNCLEAR for 2.0), D100 (overtaken), D132 (guns out of the demo)

## Question
Keep as built (first option): the sidearm switch stays on C and the wheel, with bow and staff as built.

Does the sidearm switch stay (C, mouse wheel)? Which sidearms: bow (13 damage, 2 per second, 35 m, arrows that pin to walls) and staff (12 damage, 1.8 per second, 20 m, blast 8 m ahead in the god's element)? Does the class set the sidearm (D100, overtaken), or does the player choose? Is there a third sidearm class, Gun, with the revolver (the user's model) as in the valley (D99), or are guns left out as in the old demo map (D132)?

## Facts it rests on
- D204 (2026-12-20): no classes in 2.0; fists equal every weapon's damage; weapons are mostly cosmetic with their own effects, found in the world and taken from enemies; signature moves dropped. Reread this ticket's question against D204 before asking it.
- _use_sidearm player.gd:1781. Controls: C, wheel (controls.gd:21-22).
- The bow and staff numbers are in weapons.json; fire_projectile (1958) and fire_burst_bolt (2008) take values from the caller (E1 3.2, unchecked).
- Sidearm tests: 3 bow test files, 4 bow, 3 staff (E1 3.2).

## Resolution
Closed 2026-12-20 (D221). "Bow and staff only". Sidearms: bow and staff only (found like any weapon, D204; C switches to one you carry; numbers per D210). Guns stay out (D132 holds; the valley revolver, D99, is not in 2.0).
