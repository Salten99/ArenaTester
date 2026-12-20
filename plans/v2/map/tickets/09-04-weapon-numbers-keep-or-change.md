# Weapon numbers: damage, attack speed, reach and heavy per weapon
Type: grilling
Branch: 9 Weapon classes and movesets
Status: closed
Blocked by: 09-03 Which classes stay in 2.0 and what each one is
Needs from other branches: 08-16 Damage, crit and the element share on hits (the damage and crit rules)
Sources: E1-player.md 2.3 table (weapons.json); ledger D56

## Question
Keep as built (first option): every weapon number stays as in weapons.json today.

Which weapon numbers stay? For each weapon the user picks keep or change: base damage, attacks per second, reach (metres), and the heavy move. Parts to check: fists 8 dmg, 3.6/s, 1.6 m; warhammer 22, 1.2/s, 2.8 m, ground slam; greatsword 24, 1.1/s, 3.2 m, dash-slash; twin khopesh 10, 2.8/s, 2.2 m, flurry; naginata 19, 1.3/s, 3.8 m, sweep; bow 13, 2/s, 35 m, pinning arrow; staff 12, 1.8/s, 20 m, blast 8 m ahead.

## Facts it rests on
- D204 (2026-12-20): no classes in 2.0; fists equal every weapon's damage; weapons are mostly cosmetic with their own effects, found in the world and taken from enemies; signature moves dropped. Reread this ticket's question against D204 before asking it.
- weapons.json rows as in E1 2.3 (FACT).
- Hard-coded numbers in weapon_moveset.gd _base (91-98) are unchecked (E1 2.3).
- weapon_damage_mult 1.3 on weapon and fist hits (combat_tuning.gd:197).

## Resolution
Closed 2026-12-20 (D210). "Same damage per second". Weapon numbers under D204: every weapon keeps its speed and reach, and its per-hit damage is set so its damage per second matches the fists; a fast weapon hits lighter, a slow one harder. Today's numbers (fists 8, warhammer 22, sword and shield 24, twin khopesh 10, polearm 19, bow 13, staff 12) are rebalanced to that rule when built (D187); heavy moves stay per D205.
