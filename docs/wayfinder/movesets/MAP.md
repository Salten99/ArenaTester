# Wayfinder map: God movesets

Label: `wayfinder:map`. Tracker: local markdown. Each ticket is a file in `docs/wayfinder/movesets/tickets/`.
A ticket's header lists its type, status (open/closed), assignee (the claim) and blocked-by.
**Frontier** = open tickets with no assignee whose blockers are all closed.

## Destination

A build-ready spec for all 25 moves on the moves sheet (`god_abilities.xlsx`): Forge, Ice, Storm, Earth and Sand (the Desert god), each with Q Signature, E Special, Double Jump, Dash and R Ultimate. For every move it names the existing code it reuses, what it adds, and its starting numbers, all in build order (one slot at a time). The map is done when nothing is left to decide before building.

## Notes

- Grilling (2026-12-05) settled the base rules. Each ticket refines them and does not reopen them.
- Answers follow CLAUDE.md: Ponytail style, numbers in combat_tuning.tres or the JSON, a test for each new system.
- The user is new to Godot, so explain in plain words.

## Decisions so far

- [Charting grilling](MAP.md) (2026-12-05):
  - **Keys.** The sheet's 5 keys replace today's layout: Q, E, Space twice, mouse side button, R. The finisher and heavy elemental extras in GodMoves stay.
  - **Dash.** The sheet's dash *is* the dodge. It replaces Ember Dash, Frost Dash, Bolt Step, and the Stone Pillar with Rock Armor.
  - **Double jump.** It fires once per airtime, with no cooldown.
  - **Sand.** Sand is the Desert god (`desert_god`), built now alongside the others. Its status is the existing `sand` one: slow plus misses.
  - **Existing moves.** Moves that already work are adjusted, not rebuilt.
  - **Ride ultimates.** The Frost Serpent and the Sand Demon are steered with WASD, and attacks are locked while you ride.
  - **Build order and looks.** Build one slot at a time. Effects are code placeholders until `models/own/fx/<ability_id>.tscn` exists.
  - **Numbers.** Claude guesses the blank numbers and the user tunes them.

- [Infrastructure inventory](tickets/01-infrastructure-inventory.md): the side button already dashes and runs the god dodge; there is no air jump; the sheet's ids don't match the game's (saving it would duplicate rows); Sand is shelved with empty rows. Of the 25 moves, 7 exist, 13 reuse existing parts, 5 are new.
- [Slot data model](tickets/02-slot-data-model.md): the game's ids win (the sheet is mapped back onto them); five JSON rows per god (Signature, Special, Double Jump, Dash, Ultimate); Special uses the sheet's cooldown, Double Jump has none, Dash keeps the dodge's; E becomes `ability_special`; the Desert god is unshelved.

## Not yet specified

- **Ultimate polish:** Forge's five-circle dragons on Bézier paths and Storm's hawks. These depend on what the infrastructure inventory finds is already there.
- **Animations:** the sheet's names exist on the rig. Ice's double jump and others name none yet.
- **Rock Armor and Earth Surf:** they have no slot in the new layout. Drop them, or move them to the finisher or heavy?
- **Earth's double jump:** the sheet calls it "Earth Surf" but describes a pillar under you, and the Earth Special is an aimed pillar. The two may need telling apart.
- **The duplicate name:** Ice's Signature and Special are both called "Icicle Spears".

## Out of scope

- The other shelved gods (nature, war, …) stay shelved.
