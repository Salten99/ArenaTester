# What a great fire spell and a great hit look like
Type: prototype
Branch: 23 Visual effects
Status: closed
Blocked by: 23-02 Effect look follows the style guide; 23-04 Three screen effects: shockwave, cut line, flash
Needs from other branches: 10-02 Lord of the Forge's spells on the new systems (the fire spell (Lord of the Forge) and its kit)
Sources: old ticket 11 (effects look, what a great fire spell and a great hit look like); old ticket 26 (before and after of one fire spell and one hit); ticket 26 readability rule

## Question
Make one fire spell and one hit, in the chosen look, for the user to react to. The readability rule (2026-12-18): the cut glow and the hit flash must read with 40 enemies on screen and the grade on, checked by screenshot. The user then says:
- Whether the fire spell and the hit read as great.
- How much screen the effects may take in a crowd of 40.
- The frame-time share allowed for effects (from 31).

## Facts it rests on
- Ticket 11 and ticket 26 questions (wayfinder tickets).
- Rendered frame cost is not measured (lane I, headless only).

## Resolution
Closed 2026-12-21 (D436), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". One great fire spell and one great hit are made after the look prototype.
Built 2026-12-21 (D486), hub part 0.4, commit 6ae59d8: Fireball and fire heavy. Pictures with 40 foes: `game/tests/fire_shots.tscn`. Still open: whether they read as great (the user plays first), and the frame time effects may take.
Played 2026-12-21: the Fireball's effect and size are right; the fire heavy needs more punch. From now on the user makes all effects (D487).
Finished 2026-12-21: "Yes, finish 0.4". The fire heavy has enough punch at `fire_heavy_punch` 1.6. Still open: the frame time effects may take, not measured.
Speed measured 2026-12-22 (session claude/fireball-speed-6e6a4e; `game/tests/fire_cost.tscn`, run by hand in a window with vsync off, 3 runs, RTX 5060 Ti, 40 barb raiders in the Colosseum). Average frame / worst frame, CPU and GPU render time from the three runs:
- no fire: 2.8 ms average (p95 4.7 ms), worst 5.3 ms; CPU 0.56, GPU 1.8 ms.
- first Fireball ever cast: average 2.9 to 3.3 ms, worst 17 to 27 ms (one frame: a first-use hitch).
- later single Fireball: average 3.2 to 3.3 ms, worst 7 to 9 ms; CPU 0.75 ms.
- six Fireballs overlapping (every 0.25 s): average 6.6 to 7.2 ms, p95 about 10 ms, worst 21 to 24 ms (1 to 2 frames over 20 ms); CPU 1.3 ms, GPU 2.1 ms.
- twelve into the crowd (every 0.5 s): average 4.8 to 5.4 ms, worst 16 to 17 ms; CPU 1.2 ms, GPU 2.0 ms.
Reading: steady bursts add about 0.5 to 4 ms average and stay far under a 16.7 ms frame. The stutter is the first Fireball (about 15 to 25 ms, one frame), which is first-use cost; the warm-up question (23-09 / 31-09) is the user's to decide. Caveat: the crowd dies under the fire, so the last two phases end with 0 foes; the numbers are the cost of the fire against a shrinking crowd, not 40 foes burning all the time. CPU particles (CPU 0.6 to 1.3 ms) are the part that grows with bursts; the GPU barely moves.
Fireball swapped to a downloaded effect (2026-12-22, user's request): the Magma Ball (Fireball, forge_eruption) now flies as the PYROLUX "Free Fireball VFX for Godot 4" node (gennai, https://gennai.itch.io/free-fireball-vfx-godot-4, MIT; licence and credits in `game/addons/pyrolux_fx/`), with a red-orange palette (`addons/pyrolux_fx/palettes/fireball_red.tres`). Its own burst plays where it lands. Open: its burst size is the preset's (impact radius not yet matched to the 3.5 m damage radius); the ball does not stop on enemies in the air.
