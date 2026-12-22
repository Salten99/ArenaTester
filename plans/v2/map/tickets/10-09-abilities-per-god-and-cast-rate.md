# Abilities per god and how often you cast
Type: grilling
Branch: 10 Gods and magic
Status: closed
Blocked by: Lord of the Forge's spells on the new systems
Needs from other branches: none
Informs: 27-03 Gamepad action map (the abilities per god can be decided before the gamepad layout of the ability slots)
Sources: plans/wayfinder/tickets/10-magic-redesign.md ("whether there should be more than 3", "cooldowns and how often you cast"); plans/wayfinder/movesets/tickets/02-slot-data-model.md; plans/v2/00-state/E1-player.md 4.3 (cast timing, cooldown scale)

## Question
Keep as built (first option): five abilities per god, with their cooldowns and one press per cast, as built.

Each god has up to five abilities today (Signature Q, Special E, Double Jump, Dash, Ultimate R). Decide:
- How many abilities a god has in 2.0: the five slots as built, or fewer.
- How often a god can cast in a fight: the cooldown rule for each slot.
- Whether the one-press-per-cast rule stays, or a cast can be held or charged.

## Facts it rests on
- Five rows per god in the data for Forge, Ice, Storm, Earth and Sand (plans/v2/00-state/E1-player.md 4.2). The ten shelved gods have rows too.
- The ability runner tracks cooldowns for Signature, Special and Ultimate only; Dash and Double Jump run through god_moves (E1-player.md 4.2).
- spell_cooldown_scale is 0.2 in tuning; whether it scales every cooldown is unchecked (E1-player.md 4.3).
- The built cooldowns: Magma Ball 8 to 5.5 s, Thunder Crash 7 to 5 s, Ring of Ice 7 to 5 s, Stone Special 8 to 5.5 s (plans/wayfinder/tickets/10-magic-redesign.md "Built").

## Resolution
Closed 2026-12-21 (D380), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all nine". Five abilities per god, today's cooldowns, one press per cast.
