# Structure file format
Type: grilling
Branch: 18 Destruction and modular building
Status: closed
Blocked by: Destruction and modular building: earlier decisions
Needs from other branches: 29: Code architecture and health: data formats for 2.0 (29-10)
Sources: modular-destruction PLAN.md section 9 #11 and section 4.3; plans/wayfinder/tickets/18-structure-format.md (old ticket 18, data or code builders); 00-state/L-paper-trail.md (ticket 18 open)

## Question
How are destructible structures stored: JSON in game/data (like the rest of the game data), or Godot resources? The plan's suggestion is JSON in `game/data/structures/` (PLAN section 9 #11 and "Gives other systems"). Or: are structures defined by code builders like the current `_ring_wall` and `_house`?

## Facts it rests on
- The project keeps game data as JSON in game/data (ArenaGame CLAUDE.md; "Game data is game/data/*.json").
- Today's Colosseum walls and valley houses are code builders (PLAN section 2).
- The plan puts the materials file at game/data/materials.json (PLAN "Gives other systems").

## Resolution
Closed 2026-12-21 (D342). "Take all three". Destructible structures are stored as JSON in game/data/structures/.
