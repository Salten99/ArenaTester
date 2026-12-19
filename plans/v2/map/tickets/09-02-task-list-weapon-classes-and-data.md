# List the weapon classes as the data has them
Type: task
Branch: 9 Weapon classes and movesets
Status: open
Blocked by: none
Needs from other branches: none
Sources: E1-player.md 2.3 and 3.1 (only the Barbarian row read); weapons.json (class_name field); ledger D74 and D102 (four classes: Barbarian, Rogue, Guardian, Lancer)

## Question
Task (AFK): read game/data/weapons.json (every row, class_name and attack_category fields) and game/scripts/player (class and weapon_class functions), and report: each weapon id, its class_name, its attack_category, and which of the four classes (Barbarian, Rogue, Guardian, Lancer) map to which weapon. Also list the knife tuning fields used by homing_knife.gd (220 lines) and the bow and staff values used by fire_projectile (player.gd:1958) and fire_burst_bolt (2008). The user uses this list in 09-03.

## Facts it rests on
- Seven weapon rows (fists, warhammer, greatsword, twin_khopesh, naginata, bow, staff) with class names Fists, Heavy, Blade, Twin, Polearm, Ranged, Caster (E1 2.3 table).
- Only the warhammer row (class Barbarian) was read (E1 2.3, 3.1).
- Knife tuning fields not checked (E1 2.10). Bow and staff values come from the caller (E1 3.2).

## Resolution
(empty until closed)
