# Enemy roles in a fight
Type: grilling
Branch: 13 Enemies and AI
Status: closed
Blocked by: Enemy roster for 2.0; Enemy data columns: check what reads them
Needs from other branches: none
Sources: 02-breadth.md (13: "a clear role and real reactions per enemy"); 00-state/E2-world.md sections 1 and 2; 00-state/C-data.md section 3

## Question
For each enemy type kept in the roster, what is its role in a fight, and which roles does 2.0 have? Today the arena picks each slot by a rule in the wave formula (for example, every third enemy shoots). The unit rows also carry a `role` column. The choice is: Keep as built: the wave-slot roles the arena picks today (every third enemy shoots); keep the wave-slot roles as they are; rename or regroup them; or give each row a role that the code reads.

## Facts it rests on
- Unit rows have hp, damage, damage_type, attacks_per_sec, move_speed, attack_range_m, role, behavior, group_size_min and group_size_max (E2 section 1).
- The `behavior` column is text. No code reads it, checked on one row only (E2 section 1, C-data section 3). The check is in the data-columns task ticket.
- Today's wave slot rules (E2 section 2, `scripts/arena/endless_arena.gd:97-123`): every third enemy shoots (`i % 3 == 2`); caster from wave index 2; tough from index 3; brute from index 1 (`i % 6 == 3`); darter from index 1 (`i % 4 == 3`); shield from index 1 (`i % 4 == 1`); the rest are basic or basic_alt.
- The role values used in the data are not listed here (unchecked; the data task counts them).
- Enemy AI constants (for example `POISE_BY_KIND`, `SHIELD_ARC`) are in `scripts/enemies/enemy.gd:97-100` (E2 section 1).

## Resolution
Closed 2026-12-20 (D181). The user: "Keep as built". Enemy roles kept as built: Play's wave-slot roles (basic, shooter, caster, brute, darter, shield, tough, large) picked by the wave rule; the unit rows' role column stays unread for this. 14-03 retunes the counts.
