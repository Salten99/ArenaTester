# Warm grade and arena lighting: before and after
Type: prototype
Branch: 22 Materials, shaders, lighting and atmosphere
Status: closed
Blocked by: 22-03 The sky and fog: one set for all modes, or three
Needs from other branches: 20-03 Look prototype: the same scene in 2-3 looks (the look chosen in 20-03); 23-02 Effect look: follows the style guide (the readability rule (the cut glow and the hit flash must read with 40 enemies and the grade on))
Sources: old ticket 26 (warm grade and arena lighting, open, phase 1); small-magic PLAN; lane H section 6

## Question
Build a before and after of the Colosseum with the warm grade, plus one fire spell and one hit, for the user to react to by screenshot. Settled by the council (2026-12-18): WorldEnvironment first. Open for the user to decide from the pictures:
- The sun colour, sky fill, haze that glows toward the sun, bloom, and the tone curve (22-04).
- Whether the grade follows each god's element colours.
- How much screen the effects may take in a crowd of 40 (frame-time share from 31).

## Facts it rests on
- Lighting today: sun, sky, fog, glow, SSAO, adjustments, tonemap all on in the Colosseum (lane H section 3).
- Measured frame cost: unchecked here; Lane I does not measure rendered frames (lane H, section 9).
- Ticket 26 decision (2026-12-18), `plans/wayfinder/tickets/26-warm-grade.md`.

## Resolution
Settled 2026-12-21 (D482): "Warm grade", on look A, as pictured. Numbers, from `apply()` in `game/prototypes/look/look_prototype.gd`: sun colour (1, 0.78, 0.5) at energy 2.0 (1.6 x 1.25); ambient light a flat colour (0.5, 0.47, 0.72); fog colour (0.9, 0.66, 0.42), density 0.008, sun scatter 0.5; glow bloom 0.12. The tone curve is unchanged. In the game since 2026-12-21, on the Colosseum only (`SETTINGS` in `endless_arena.gd`).
Changed 2026-12-21 (D484): "Half the haze". Density 0.004.
Settled 2026-12-21 (D485): "No, keep warm". The grade does not follow each god's colours.
Still open: the effects' share of the screen in a crowd of 40.
Closed 2026-12-21 (D429), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The warm grade before-and-after is built with the look prototype.
