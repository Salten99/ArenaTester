# Field Battle HUD: what it shows
Type: grilling
Branch: 26 UI, HUD and menus
Status: closed
Blocked by: Which screens 2.0 has
Needs from other branches: 15-04 Army composition in a field battle (what the HUD must show about the army)
Sources: 03-council.md (seat 6, UI: add HUD tickets for the valley and Field Battle)

## Question
Which elements does the Field Battle show in 2.0? For each: keep, move, or cut.
Keep as built: every element stays where it is in the Field Battle today.
Decide also: whether the army numbers, the morale signal and the rout signal show on the HUD.

## Facts it rests on
- Field Battle is the mode script `scripts/arena/field_battle.gd`.
- The Field Battle's HUD elements are not listed in the state report (unchecked).
- The in-fight HUD table is in `scripts/ui/hud.gd` (K-ui-controls.md section 2); Field Battle is not listed there separately.

## Resolution
Closed 2026-12-21 (D329). "Take all six". The Field Battle HUD stays as it is and also shows army numbers, morale and a rout signal.
