# Villagers' cheer
Type: grilling
Branch: 15 Allies, factions and armies
Status: closed
Blocked by: none
Needs from other branches: 21-11 Valley animation picks: restore or drop (which clip set the villagers use; the cheer clip is missing today)
Sources: 00-state/N-bugs.md row A19-15 (LEFT) and question 3; 00-state/E2-world.md section 1 and section 11 item 5; 00-state/G-animation.md section 3

## Question
The villagers' cheer does nothing today, because no cheer, wave or fold-arms clip is loaded. Does 2.0 load a clip for it, or drop the feature? The choices are: Keep as built: the cheer as it is today, which does nothing; load a clip (which one, the user picks); drop the cheer; or other.

## Facts it rests on
- The cheer is called at `scripts/enemies/enemy.gd:2051` and by `scripts/valley/valley.gd:1114` (N row A19-15; E2 section 11 item 5).
- Clip loading is not re-checked (N row A19-15 says "Clip load not re-checked").
- The KayKit clip lists have no cheer clip; the General set has Idle_A, Idle_B, Interact, PickUp, Throw and Use_Item (G section 3).
- The Quaternius UAL clips are not used at runtime; the UAL library is loaded only by tests (G section 3). The example named by N question 3 (UAL2_Idle_FoldArms_Loop) is therefore not in the game.

## Resolution
Closed 2026-12-21 (D390), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The villagers' cheer, which does nothing today, is dropped.
