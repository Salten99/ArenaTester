# Throwing your weapon (G): keep, rework or drop
Type: grilling
Branch: 8 Core combat
Status: open
Blocked by: none
Needs from other branches: 09-03 Which classes stay in 2.0 and what each one is (which weapons can be thrown)
Sources: E1-player.md 2.9; ledger D2 (G throws your weapon)

## Question
Keep as built (first option): the thrown weapon stays with its charge time, speed and damage multiplier as in code.

Does the thrown weapon stay? Parts: hold G to charge (0.6 s), speed (35 to 70), damage multiplier 3.0, drop, the launch speed for weapons, and the clip-plane throw. The user picks keep, rework or drop per part.

## Facts it rests on
- D204 (2026-12-20): no classes in 2.0; fists equal every weapon's damage; weapons are mostly cosmetic with their own effects, found in the world and taken from enemies; signature moves dropped. Reread this ticket's question against D204 before asking it.
- weapon_throw_speed 35, weapon_throw_speed_max 70, weapon_throw_charge_time 0.6, weapon_throw_damage_mult 3.0, weapon_throw_drop 6 (combat_tuning.gd 589-594). weapon_launch_speed 14 (T:602).
- Code: _update_throw player.gd:714, throw_weapon 733, _throw_clip 780.
- Throw appears in 13 test files.

## Resolution
(empty until closed)
