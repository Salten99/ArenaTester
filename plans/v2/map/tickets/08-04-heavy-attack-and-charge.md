# Heavy attack and heavy charge
Type: grilling
Branch: 8 Core combat
Status: closed
Blocked by: 08-02 Check which combat feel gaps are built, and whether the Cleave ring is gone
Needs from other branches: 09-05 Weapon moves per class (weapon_moveset.gd): keep, rework or rebuild (what each class's heavy does)
Sources: E1-player.md 2.2; ledger D41, D55; ticket 05 ("heavies root you" changed 2026-11-25)

## Question
Keep as built (first option): the heavy attack and charge stay with today's numbers.

Which heavy parts stay, change or go? Parts: windup 0.42 s and recovery 0.35 s, the damage multiplier, the charge (time 1.0 s, bonus, stamina 30), movement during a heavy (0.35 factor, down from root), and the knockback on a full charge.

## Facts it rests on
- D204 (2026-12-20): no classes in 2.0; fists equal every weapon's damage; weapons are mostly cosmetic with their own effects, found in the world and taken from enemies; signature moves dropped. Reread this ticket's question against D204 before asking it.
- heavy windup and recovery in player.gd:849-853 and combat_tuning.gd:158-159; heavy_multiplier 1.5 (T:161); heavy_charge_time 1.0, heavy_charge_bonus 1.0 (T:164-165); heavy_charge_stamina 30 (T:166); heavy_move_factor 0.35 (T:115); heavy_charge_knockback 1.0 (T:168).
- Heavy for the sword is a dash-slash (weapon_moveset.gd:135-141).

## Resolution
Closed 2026-12-21 (D282). "Take all five". Heavy attacks and the charge stay with today's numbers: windup 0.42 s, recovery 0.35 s, the damage multiplier, the 1.0 s charge (30 stamina), 0.35 move factor, full-charge knockback.
