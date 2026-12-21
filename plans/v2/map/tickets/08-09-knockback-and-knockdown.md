# Knockback, knockdown and enemy launches
Type: grilling
Branch: 8 Core combat
Status: closed
Blocked by: none
Needs from other branches: 21-05 Enemy hit, stagger, knockdown and get-up clips (knockdown, get-up and stagger clips (the branch 21 answer says none exist yet)); 13-07 Enemy reactions to hits (enemy weight rules)
Sources: E1-player.md 2.7; ledger D55 (launches and ragdolls); branch 21 answer (no stagger, knockdown or get-up)

## Question
Keep as built (first option): the knockback values stay as they are today.

Which knockback parts stay? Parts: light knockback (5.5), heavy knockback (14.5), explosion knockback (7), knockback friction (9), knockdown time (1.0 s), enemy launch speed, lift and fall gravity, and whether bosses and champions stand firm (D55).

## Facts it rests on
- combat_tuning.gd 35-41 and 598-610 (E1 2.7). knockback_friction appears twice in the E1 list (check the duplicate).
- No stagger, knockdown or get-up animation exists (branch 21 answer, E2/E3 inputs).
- Knockback appears in combat tests (names unchecked).

## Resolution
Closed 2026-12-21 (D336). "Take all five". Knockback stays as built: light 5.5, heavy 14.5, explosions 7, friction 9, knockdown 1.0 s, launches; bosses and champions stand firm (D55).
