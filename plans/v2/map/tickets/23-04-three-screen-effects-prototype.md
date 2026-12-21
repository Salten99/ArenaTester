# Three screen effects: shockwave, cut line, flash
Type: prototype
Branch: 23 Visual effects
Status: closed
Blocked by: none
Needs from other branches: 22-05 Warm grade and arena lighting: before and after (the warm grade); 31-03 Performance budgets: a frame budget for each mode (the frame cost budget at 1080p)
Sources: old ticket 25 (full-screen spell pass, open, phase 1) and its council note (2026-12-18); lane H section 6; lane H section 2 (`retro_screen` is the only screen pass today)

## Question
One full-screen pass with uniforms that each spell sets (ticket 25). Prototype exactly three effects, and measure each at 1080p before adding more: shockwave ripple, Cleave's cut line (with its colour beats), and flash. The user reacts to screenshots. Decisions to put to the user:
- Build as a CompositorEffect on Forward+ (council), or another route.
- Draw order: particles and the cut glow drawn after the pass, or as opaque. (`hint_screen_texture` misses transparent objects.)

## Facts it rests on
- Council 2026-12-18: pin Forward+ with a CompositorEffect; decide the draw order (old ticket 25).
- The only screen pass in the code is the retro filter (lane H section 6).
- Godot and Jolt facts for mass destruction: ticket 16 closed (FACT, research).

## Resolution
Closed 2026-12-21 (D435), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". The three screen effects (shockwave, Cleave's cut line, flash) are built and measured at 1080p as written.
