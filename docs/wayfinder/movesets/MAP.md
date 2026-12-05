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

- [Dash and double-jump input](tickets/03-input-plumbing.md) *(Claude's pick)*: the dash keys stay as they are; the double jump fires once per airtime from any airborne state, as an instant tap that cancels swings; it is always the god move.
- [Dash specs per god](tickets/04-dash-specs.md) *(Claude's pick)*: Forge burning patches, Ice Slide, Storm 5 m teleport, Earth trailing spikes, Sand quicksand (stuck and sinking); all keep the dodge's i-frames.
- [Double-jump specs per god](tickets/05-double-jump-specs.md) *(Claude's pick)*: once per airtime keeps spam down; Rocket Jump, Ice Jump, a lightning bolt, the Stone Pillar under you, a sand blast.
- [E Special specs per god](tickets/06-special-specs.md) *(Claude's pick)*: one press each; Flame Lance beam, icicle barrage, Thunder Clap with 5 locking bolts, an aimed stone pillar, 3 sand waves.
- [Signature and Ultimate adjustments](tickets/07-signature-ultimate-adjustments.md) *(Claude's pick)*: mostly renames; Forge gets 5 dragons, Ice Q becomes a 90° icicle fan, Sand Q is a 6 s sand-fist buff.
- [Ride ultimates](tickets/08-ride-ultimates.md) *(Claude's pick)*: WASD steers relative to the camera; the Serpent at 14 m/s, the Demon tornado at 10 m/s with a snapping crocodile head; the steerable snake is built first as a prototype.

## Built (2026-12-05)

All five slots are built for all five gods (commits 326872c to the ride ultimates), tests pass. Starting numbers are guesses to tune in the sheet. Differences from the tickets: Forge's ultimate already sent a dragon from each circle (renamed only); the Flame Lance took the `forge_fire_lance` id so your fx scene plays, and Rocket Jump became `forge_rocket_jump`; Rock Armor stays on Earth's dash and Earth Surf is kept in the data with slot `Unslotted` until you decide.

## Not yet specified

*All tickets are closed. The last items below need the user's own call: they are names or the removal of a mechanic.*

- **Animations:** the sheet's names exist on the rig. Ice's double jump and others name none yet.
- **Rock Armor and Earth Surf:** they have no slot in the new layout. Drop them, or move them to the finisher or heavy?
- **Earth's double jump:** the sheet calls it "Earth Surf" but describes a pillar under you, and the Earth Special is an aimed pillar. The two may need telling apart.
- **The duplicate name:** Ice's Signature and Special are both called "Icicle Spears".

## Out of scope

- The other shelved gods (nature, war, …) stay shelved.
