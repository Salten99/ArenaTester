# Tools: the Sculta scripts and review scripts
Type: grilling
Branch: 32 Tools
Status: closed
Blocked by: Tools: the Sculta compiler
Needs from other branches: 09-10 Weapon look: size, god-colour glow and which models stay (which weapon classes need Sculta restyles)
Sources: 00-state/M-branches-tools.md section 4 (`tools/sculta/`, `mockups/sculta/scripts/`); 00-state/F-art.md section 8

## Question
What happens to the Sculta source scripts (about 68 `.sculta` files), `render_glbs.py`, `review2.py`, `review3.py`, and `fit_polyfork.py` (which fits the Polyfork picks to the game's weapon convention)? Choices: keep all, keep only `fit_polyfork.py`, retire the rest, or retire all. D24 means no deletion unless asked.
Keep as built: every script stays where it is.

## Facts it rests on
- `fit_polyfork.py` reads as working and writes to `game/models/gen/` (00-state/M-branches-tools.md section 4).
- The `.sculta` files cannot be compiled on this PC (00-state/M-branches-tools.md section 4).

## Resolution
Closed 2026-12-21 (D470), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all thirteen". The Sculta scripts and review scripts go with D248.
