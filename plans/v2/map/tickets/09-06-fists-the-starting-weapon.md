# Fists and the starting kit
Type: grilling
Branch: 9 Weapon classes and movesets
Status: closed
Blocked by: 09-03 Which classes stay in 2.0 and what each one is
Needs from other branches: 12-05 The character pick at the start (the valley starting pick (HANDOFF open question on fists)); 04-07 Progression and meta: starting options table (starting options)
Sources: E1-player.md 3.1 (FISTS default, game_data.gd:40-41); ticket 05 ("you start with only your fists and the chain"); HANDOFF.md open question (fists in the valley starting pick)

## Question
Keep as built (first option): the starting pick stays as it is today (fists and the chain only, ticket 05).

What does the player start with? Options: fists and the chain only (ticket 05), or a starting weapon. Does fist combat stay as a class of its own (fist kick heavy, 3 combo hits, 3.6 attacks per second)? The user picks.

## Facts it rests on
- D204 (2026-12-20): no classes in 2.0; fists equal every weapon's damage; weapons are mostly cosmetic with their own effects, found in the world and taken from enemies; signature moves dropped. Reread this ticket's question against D204 before asking it.
- FISTS default when no weapon, game_data.gd:40-41 (E1 3.1).
- Fists row: damage 8, 3.6/s, reach 1.6 m, heavy front kick knockback (E1 2.3).
- The valley fists question is open in HANDOFF.md (branch 12 owns the starting pick).

## Resolution
Closed 2026-12-20 (D216). "Fists + spawned weapons". Start kit: fists plus the weapons that spawn at the starting point. Play keeps scattering weapons at the start; the valley drops its start-screen weapon pick and lays weapons at the starting point instead. Built when the valley is built (D187).
