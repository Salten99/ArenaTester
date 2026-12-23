# Dune Keeper's spells on the new systems
Type: grilling
Branch: 10 Gods and magic
Status: closed
Blocked by: Lord of the Forge's spells on the new systems
Needs from other branches: 19-04 The arena pit as a height grid (the sand floor as a height grid); 19-12 Dug sand and quicksand: effects on enemies (quicksand); 11-04 Stacking, removal and chaining rules (the Sand status rules)
Sources: no Small Magic ticket exists for this god (the breadth answer asks for one ticket per god); plans/wayfinder/movesets/MAP.md (Sand); plans/wayfinder/movesets/tickets/01-infrastructure-inventory.md and 04, 05, 06, 08; plans/v2/00-state/E1-player.md items 3 and 8 in section 9; plans/v2/00-state/L-paper-trail.md (D62 contradicted by D70)

## Question
Keep as built (first option): each of the five slots keeps the spell it has in the game today (the names are listed below).

For Dune Keeper, decide each of its five slots: keep, rework or replace, following the Forge template's choices. The slots, with the names in the data:
- Signature (Q): Sand Fists.
- Double Jump: Sand Double Jump (a sand blast).
- Special (E): Sand Special (three sand waves).
- Dash: Quicksand (enemies that touch it are stuck and sink).
- Ultimate: Sand Demon (a ride, steered with WASD, attacks locked while riding; see the ultimates ticket).

The passive is "after dodging, you leave a decoy that enemies attack for 2 s" (game/data/gods.json). Decide whether the decoy stays, and the world verbs and cast rate for each slot.

## Facts it rests on
- The Dune Keeper is kept in the data and not in the shelved list (game/scripts/autoload/game_data.gd:35-36; E1-player.md 4.1).
- The movesets map says the Sand moves are built; movesets ticket 01 says all five Sand moves need work and the tickets are closed. The map is the later claim, unchecked (E1-player.md item 8).
- Sand status: 4 s, one stack, 15% slow and 40% of attacks missing (game/data/status_effects.json; E1-player.md 5.2).
- Sand is in the phase-two list of the Small Magic map (plans/wayfinder/tickets/36-phase-two-go.md: the sand floor and the other three gods' spells).

## Resolution
Closed 2026-12-21 (D377), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all nine". The Dune Keeper keeps the five spells it has today.
