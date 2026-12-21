# Tone mapping: which curve for 2.0
Type: grilling
Branch: 22 Materials, shaders, lighting and atmosphere
Status: closed
Blocked by: 22-03 The sky and fog: one set for all modes, or three
Needs from other branches: none
Sources: lane H section 3 and section 8 (contradiction 3); ticket 26 council (custom curve pass only if the look falls short)

## Question
Which tone curve does 2.0 use? The Colosseum scene uses tone mode 4 with white 6.0; the valley and the arena use linear ("plain colours"). The valley comment says linear fits only if the retro filter is on. Choose:
- Keep as built: the Colosseum's curve in its scene, and linear in the valley and arena, as today
- A: The Colosseum's curve for all modes.
- B: Linear for all modes.
- C: A custom tone-curve pass (ticket 26 fallback), named by the user.
- D: Something else, named by the user.

## Facts it rests on
- Colosseum tonemap: mode 4, white 6.0, in the scene file. The mode's name is unchecked (lane H section 9).
- `valley_world.gd` line 211 and `arena.gd` line 296: linear.
- The valley comment "Retro look: plain colors, no film curve" (lane H section 8).

## Resolution
Closed 2026-12-21 (D428), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Tone mapping stays as today (the Colosseum's curve in its scene, linear in the valley and arena).
