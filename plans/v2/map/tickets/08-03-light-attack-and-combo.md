# Light attack and combo: keep, rework or rebuild
Type: grilling
Branch: 8 Core combat
Status: closed
Blocked by: 08-02 Check which combat feel gaps are built, and whether the Cleave ring is gone; 08-21 Core combat: the feel target (council fix: a feel target comes before 08-03)
Needs from other branches: 09-05 Weapon moves per class (weapon_moveset.gd): keep, rework or rebuild (combo length per weapon class)
Sources: E1-player.md 2.1; ledger D41 (25% faster light attacks per class); ticket 05

## Question
Keep as built (first option): the light attack and combo stay as built today.

Which light attack parts stay, change or go? Parts: the combo chain (length per weapon), the queued tap during a swing, the combo window, the arc, the reach bonus, light speed, move factor while swinging, the 0.3 s windup.

## Facts it rests on
- D204 (2026-12-20): no classes in 2.0; fists equal every weapon's damage; weapons are mostly cosmetic with their own effects, found in the world and taken from enemies; signature moves dropped. Reread this ticket's question against D204 before asking it.
- light_windup_fraction 0.25 (combat_tuning.gd:157), combo_window 0.45 (T:281), light_arc_degrees 95 (T:192), swing_reach_bonus 0.9 (T:194), light_speed_mult 1.25 (T:665), attack_move_factor 0.7 (T:113).
- Combo length from weapons.json light_combo_hits (fists 3, warhammer 3).
- Combo appears in 4 test files (names not read).

## Resolution
Closed 2026-12-21 (D281). "Take all five". Light attacks and combos stay as built: combo length per weapon, queued taps, the combo window, arc, reach bonus, speed, move factor, the 0.3 s windup.
