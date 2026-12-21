# Stamina: one pool, its costs and its regeneration
Type: grilling
Branch: 8 Core combat
Status: closed
Blocked by: none
Needs from other branches: 06-03 Walk, run, sprint and acceleration: keep, rework or rebuild (sprint costs); 06-05 Dash, dodge and the god dash rows (dodge costs); 06-11 Swimming: keep, rework or rebuild (swim costs); 10-09 Abilities per god and how often you cast (spell costs); 04-04 Progression and meta: level-ups and healing per mode (any stamina upgrades)
Sources: E1-player.md 1.11

## Question
Keep as built (first option): one stamina pool stays, with today's costs and regeneration.

Does one stamina pool stay for dodge, sprint, swim sprint, spells, parry and heavy charge? Which costs and regeneration numbers stay? The user picks keep, rework or rebuild for the pool, and for each cost.

## Facts it rests on
- D204 (2026-12-20): no classes in 2.0; fists equal every weapon's damage; weapons are mostly cosmetic with their own effects, found in the world and taken from enemies; signature moves dropped. Reread this ticket's question against D204 before asking it.
- base_stamina 100, stamina_regen 35 per second, stamina_regen_delay 0.6 s (combat_tuning.gd 137-140).
- Costs: signature 20, movement 15, ultimate 35 (T:150-152); heavy charge 30 (T:166); swim sprint 15 (T:1076); parry 15 (T:130); dodge 15 (T:120).
- Rest regen: rest_regen_pct 4, rest_regen_delay 5 (T:542-544).
- spend_stamina at player.gd:1007. Stamina appears in 6 test files.

## Resolution
Closed 2026-12-21 (D366), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". One stamina pool with today's costs and regeneration.
