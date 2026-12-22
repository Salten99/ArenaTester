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
