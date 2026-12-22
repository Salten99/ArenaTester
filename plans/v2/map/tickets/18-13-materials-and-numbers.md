# Materials and their numbers
Type: grilling
Branch: 18 Destruction and modular building
Status: closed
Blocked by: Structure file format
Needs from other branches: none
Sources: plans/wayfinder/tickets/18-structure-format.md (materials: density, toughness, sound, dust colour); modular-destruction PLAN.md section 1 point 3 and section 4.4 (materials table)

## Question
Which materials exist in 2.0 (stone, brick, timber, plaster, tile, others), and for each: density, toughness, sound, dust colour. Are the numbers in a data file (game/data/materials.json, as the plan says) or in code?

## Facts it rests on
- Stone is heavy and snaps; timber bends and holds; tiles slide off (PLAN section 1 point 3).
- The materials table is in PLAN section 4.4 (the plan's list, not a decision).
- Material numbers for the feel are feel numbers, so they go into combat_tuning.tres by project rule (ArenaGame CLAUDE.md).

## Resolution
Closed 2026-12-21 (D347). "Take all three". Materials: stone, brick, timber, plaster and tile, each with density, toughness, sound and dust colour, in game/data/materials.json; Claude sets starting numbers and the user tunes them (D144).
