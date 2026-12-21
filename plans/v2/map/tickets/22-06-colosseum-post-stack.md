# Colosseum post stack: which passes stay
Type: grilling
Branch: 22 Materials, shaders, lighting and atmosphere
Status: closed
Blocked by: 22-05 Warm grade and arena lighting: before and after
Needs from other branches: 31-03 Performance budgets: a frame budget for each mode (the frame budget for each mode)
Sources: lane H section 3 (cost notes); lane I (frame times, headless only); ticket 25 and 26

## Question
In the Colosseum, SSAO, glow, fog, colour adjustment and the shadowed sun are all on at once. Which stay in 2.0? For each: Keep as built: all four on at once, as today; ; keep, lower, or drop.

## Facts it rests on
- SSAO radius 1.5, intensity 1.6; glow 0.7 with bloom 0.06; fog density 0.0012; adjustments contrast 1.1, saturation 1.05 (`gladiator_arena.tscn`, lane H section 3).
- These are full-screen passes and the likely frame cost; measured cost is unchecked (lane H section 3).
- Headless frame times only, no rendered numbers. The figures 40 enemies about 2.5 ms and 498 soldiers about 6.3 ms come from the branch 31 question text; they are not found in `plans/v2/00-state/I-performance.md` (unchecked).

## Resolution
Closed 2026-12-21 (D430), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". All four Colosseum post passes stay.
