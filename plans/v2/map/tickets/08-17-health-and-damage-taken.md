# Health and damage taken: the base number and the held-minion rule
Type: grilling
Branch: 8 Core combat
Status: closed
Blocked by: none
Needs from other branches: 04-04 Progression and meta: level-ups and healing per mode (health upgrades); 13-03 Enemy roles in a fight (enemy damage per enemy type (enemy_damage_scale))
Sources: E1-player.md 1.12; ledger D105 (health tripled to 600, valley, UNCLEAR for 2.0); audit B5

## Question
Keep as built (first option): base health stays at 400 (combat_tuning.gd:153), and the damage rules stay as in code.

What is the player's base health for 2.0: 400 (code, combat_tuning.gd:153) or 600 (the valley number in D105), or another value? Also: which damage-taken rules stay? Parts: humanoid health multiplier 1.5, enemy damage scale 0.7 (enemy_damage_scale), fall damage (fall_damage 6 at 12 m/s), and the held-minion rule (audit B5).

## Facts it rests on
- base_health 400 (combat_tuning.gd:153); humanoid_health_mult 1.5 (T:146); enemy_damage_scale 0.7 (T:514); fall_safe_speed 12, fall_damage 6 (T:621-622).
- Ledger D105 says health tripled to 600 (valley, 2026-10-22). Arena health is its own number (D105 status).
- take_hit player.gd:1424; _on_died 1474; is_invulnerable 207.
- Health tests: none named by grep (E1 1.12).

## Resolution
Closed 2026-12-21 (D286). "Take both". The player's base health stays 400 (combat_tuning.gd), and the damage-taken rules stay: humanoid health x1.5, enemy damage x0.7, fall damage, the held-minion rule.
