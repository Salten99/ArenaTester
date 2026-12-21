# Field battle map size for 2.0
Type: grilling
Branch: 16 Levels and maps
Status: closed
Blocked by: Which maps 2.0 ships
Needs from other branches: 31-03 Performance budgets: a frame budget for each mode (frame budget for 400 soldiers on one map); 15: Paper fights (15-02)
Sources: 00-state/E2-world.md lines 84-91 and 208-223 (valley-mode 160 x 700 vs festive 400 square); ledger D91; modular-destruction PLAN.md Milestone C ("the field battle maps at 400 soldiers"); 00-state/L-paper-trail.md (festive branch, "paper fights" and "your regiments" not in valley-mode)

## Question
Which size is the 2.0 field battle map: Keep as built: the 160 m by 700 m valley-mode shape, with a river and fords; the thin valley shape of valley-mode (160 m by 700 m, with a river and fords), the 400 m square of the festive branch, or another size? The choice sets how many soldiers fit and how far apart the lines stand.

## Facts it rests on
- valley-mode: FIELD_W 160, FIELD_L 700 (field_battle.gd:48-49, commit 5d0380e; E2-world.md line 85).
- festive branch: FIELD := 400.0 square, VALLEY_FLOOR := 70.0 (E2-world.md line 211); its paper fights and regiments are not in valley-mode (L-paper-trail.md line 59).
- 500-soldier budget was 20 to 25 ms headless (commit 2d77bca, user); the current number is unchecked (E2-world.md line 91).
- Decision D91: 400 enemy soldiers in the arena field battle.

## Resolution
Closed 2026-12-21 (D318). "Take all six". Field Battle keeps the 160 by 700 m map with its river and fords.
