# Weapon pickups, racks and the potion key (H)
Type: grilling
Branch: 9 Weapon classes and movesets
Status: closed
Blocked by: none
Needs from other branches: 16-03 What each 2.0 map is for, and its size and layout (where pickups and racks are placed); 04-04 Progression and meta: level-ups and healing per mode (potions and healing items in 2.0 progression)
Sources: E1-player.md 3.3 and 3.4 (potion unchecked, dead key until verified)

## Question
Keep as built (first option): weapon pickups, racks (F) and the potion key H stay as they are today.

(a) Do weapon pickups (6 per map, weapon_pickups 6) and weapon racks (throwing spears, F to interact) stay in 2.0? (b) The potion key H exists in controls.gd but nothing in player code uses it. Build a potion, or remove the key? The user picks.

## Facts it rests on
- D204 (2026-12-20): no classes in 2.0; fists equal every weapon's damage; weapons are mostly cosmetic with their own effects, found in the world and taken from enemies; signature moves dropped. Reread this ticket's question against D204 before asking it.
- weapon_pickup.gd 110 lines; weapon_rack.gd 46 lines (rack gives throwing spears, weapon_rack.gd:3). weapon_pickups 6 (combat_tuning.gd:596). Pickups in 8 test files, racks 7.
- Potion: key bound (controls.gd:9, 29); "potion" appears in run_state.gd; no handler in player.gd or player_input.gd (E1 3.4, unchecked whether it works).

## Resolution
Closed 2026-12-20 (D217). "Keep both; wire H to potions". Weapon pickups (6 per map) and the throwing-spear racks (F) stay as built; the potion key H is wired to drink a potion in the valley.
