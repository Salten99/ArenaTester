# Damage numbers and blood: cap, pool, setting, or none
Type: grilling
Branch: 23 Visual effects
Status: closed
Blocked by: none
Needs from other branches: 26-04 What the settings screen holds (the player controls for effects (a setting for gore or effect density, if any))
Sources: lane H section 5 and section 10 (question 3); lane N SCALE-1 (CONFIRMED), SCALE-2 (UNCHECKED); ledger D41, D42; 2026-12-18 audit

## Question
Damage numbers have no cap (one Label3D and one tween per hit). Blood has no per-frame budget. Which should happen?
- Keep as built: no cap and no setting, the effects stay as they are today
- A: A cap on the number of damage numbers and blood effects on screen at once, set in tuning.
- B: A player setting for blood and damage numbers (gore level, number on or off).
- C: Both A and B.
- D: Neither: the effects stay as they are.

## Facts it rests on
- `vfx.gd` lines 54-77: one Label3D and a tween per call; no cap found (lane H section 5; lane N SCALE-1 CONFIRMED).
- Blood drops scale by `gore_amount` (`combat_tuning.gd` line 642), a developer tuning value, not a player setting (lane H section 5).
- Whether blood runs at 400 hits per second without frame loss is unchecked (lane N SCALE-2).
- No player setting exists for gore or effect density (lane H section 7).

## Resolution
Closed 2026-12-21 (D438), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". Damage numbers and blood get a cap (31-06's numbers), plus a setting to turn damage numbers off.
