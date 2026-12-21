# The sky and fog: one set for all modes, or three
Type: grilling
Branch: 22 Materials, shaders, lighting and atmosphere
Status: closed
Blocked by: none
Needs from other branches: 20-03 Look prototype: the same scene in 2-3 looks (the look chosen in the look prototype); 20: Look prototype: the same scene in 2-3 looks (20-03)
Sources: lane H section 3 and section 8 (contradiction 2); L-paper-trail X10 context; `game/scenes/gladiator_arena.tscn`; `game/scripts/arena/arena.gd` lines 284-300; `game/scripts/valley/valley_world.gd` lines 199-232

## Question
Today the sky and light are set in three places: the Colosseum scene file, the arena's code-built sky, and the valley's code-built sky. Keep as built: three sky and fog settings, one each in the Colosseum scene, the arena code and the valley code. . Should 2.0 have one sky and one fog setting shared by all modes, or one per mode? And the four arena looks (The Colosseum, The Western Town, The Fantasy Forest, The Medieval Castle, each with light colour, energy, fog colour and density) — keep, change or drop?

## Facts it rests on
- Colosseum sky: ProceduralSky in `gladiator_arena.tscn` (lane H section 3).
- Arena sky in code: `arena.gd` lines 284-300; valley sky in code: `valley_world.gd` lines 199-232.
- Four named arena looks, fog density 0.0012 to 0.02: `endless_arena.gd` lines 62-75 (lane H section 3).

## Resolution
Closed 2026-12-21 (D427), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Three sky and fog settings, one per mode, as today.
