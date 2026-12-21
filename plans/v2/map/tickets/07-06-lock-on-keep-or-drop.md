# Lock-on: wanted in 2.0 or not
Type: grilling
Branch: 7 Camera
Status: closed
Blocked by: none
Needs from other branches: 08-13 The chain (grapple hook): keep, rework or drop (the chain and the combat aim rules)
Sources: E1-player.md 1.13 "Lock-on: NOT FOUND" and question 1; the 2.0 request that listed lock-on

## Question
The 2.0 request lists lock-on for the camera, but no lock-on exists in the code (grep found only the words unlocked and locking). Is lock-on wanted in 2.0? If yes, what does it lock to (nearest enemy in the arc, the chain target, a boss only), and does it change the camera or only the attack aim?

## Facts it rests on
- Grep for lock-on or lockon in game/scripts found only "unlocked" (spells.gd) and "locking" (run.gd) (E1 1.13).
- D50: aim anywhere; spells do not home.
- Chain has a target cone (chain_cone_deg 20, chain_range 25; combat_tuning.gd 688-689).

## Resolution
Closed 2026-12-21 (D364), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". No lock-on in 2.0 (none exists today).
