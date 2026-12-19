# Sidearms: the bow and the staff on C and the wheel
Type: grilling
Branch: 9 Weapon classes and movesets
Status: open
Blocked by: 09-02 List the weapon classes as the data has them
Needs from other branches: 4: sidearm unlocks, if any
Sources: E1-player.md 3.2; ledger D2 (kept), D100 (overtaken)

## Question
Does the sidearm switch stay (C, mouse wheel)? Which sidearms: bow (13 damage, 2 per second, 35 m, arrows that pin to walls) and staff (12 damage, 1.8 per second, 20 m, blast 8 m ahead in the god's element)? Does the class set the sidearm (D100, overtaken), or does the player choose?

## Facts it rests on
- _use_sidearm player.gd:1781. Controls: C, wheel (controls.gd:21-22).
- The bow and staff numbers are in weapons.json; fire_projectile (1958) and fire_burst_bolt (2008) take values from the caller (E1 3.2, unchecked).
- Sidearm tests: 3 bow test files, 4 bow, 3 staff (E1 3.2).

## Resolution
(empty until closed)
