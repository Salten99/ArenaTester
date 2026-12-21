# Valley HUD: what it shows
Type: grilling
Branch: 26 UI, HUD and menus
Status: closed
Blocked by: Which screens 2.0 has
Needs from other branches: none
Sources: 03-council.md (seat 6, UI: add HUD tickets for the valley and Field Battle)

## Question
Which rows of the valley HUD stay in 2.0? For each row: keep, move, or cut.
Keep as built: every row stays where it is in the valley HUD today.
Decide also: whether the valley map buttons (M and Tab) keep their place in the HUD.

## Facts it rests on
- The valley HUD script is `valley_hud.gd` (cited in 26-06: Save & quit and Abandon at lines 205-214).
- The valley HUD's rows are not listed in the state report (unchecked).

## Resolution
Closed 2026-12-21 (D271). "Take all three". The valley HUD keeps every row where it is today, including the M and Tab map buttons.
