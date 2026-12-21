# One look for every screen (prototype)
Type: prototype
Branch: 26 UI, HUD and menus
Status: closed
Blocked by: Which screens 2.0 has
Needs from other branches: 20-03 Look prototype: the same scene in 2-3 looks (the chosen look); 22-05 Warm grade and arena lighting: before and after (materials and grade); 20-04 Art direction and style guide: style guide, what it must fix (also the fonts for the one UI look)
Sources: 02-breadth.md branch 26 ("one UI design for every screen"); 01-brief.md ("the look is settled by a prototype ticket in the art branch"); 00-state/K-ui-controls.md section 1 and section 5 (fonts are set in code in `ui_style.gd`)

## Question
Which look do the menus and HUD share? The user picks from screenshots.
Prototype: the same two screens (the start menu and the in-fight HUD) built in 2-3 looks, using real free or Polyfork assets, not generated ones. The user picks one, or asks for a change.

## Facts it rests on
- Fonts and styling are set in code (`scripts/ui/ui_style.gd`, K-ui-controls.md section 1).
- The brief requires the look to be picked from a prototype (01-brief.md).
- The look of the whole game is open (ledger D38: "retro-but-realistic"; D35 and D37 are the look-level decisions, UNCLEAR).

## Resolution
Closed 2026-12-21 (D450), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". The menus and HUD look is picked from screenshots built with the look prototype.
