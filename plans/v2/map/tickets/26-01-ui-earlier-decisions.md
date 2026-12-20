# UI, HUD and menus: earlier decisions
Type: grilling
Branch: 26 UI, HUD and menus
Status: closed
Blocked by: none
Needs from other branches: none
Sources: ticket rule 1; 02-breadth.md branch 26 answer (Rebuild); 01-brief.md (friends and family; Windows with gamepad); ledger D130 and D1 (menu list); ledger D39 (retro toggle); 00-state/K-ui-controls.md section 2

## Question
Go through each earlier decision about the UI and keep, change or drop it:
Keep as built: the start menu as the code has it today (six mode buttons, Controls, Quit), and O keeps toggling the retro look.
- The menu list. D130 (2026-11-24) said "a menu with Tutorial and Play" for the demo; it is stale. D1 (2026-12-18) named the menu Endless, Tutorial, Field Battle, Test, Jail, Valley. 2.0 has no Jail, Practice or Custom battle screens (2c conflict ruling, the user, 2026-12-19); the modes are Pantheon Valley, Play with Tutorial, Field Battle, and Test for the developer (R2-5). Confirm the 2.0 menu list.
- D39: the retro filter. O toggles it (valley, 2026-11-09); the arena dropped it (2026-12-18). Its look is decided in branch 22; this ticket only covers the on/off setting.
- Breadth answer: one UI design for every screen, settings, accessibility basics, gamepad-ready.
- Brief: friends and family are the audience.

## Facts it rests on
- The start menu has six mode buttons plus Controls and Quit (`scripts/ui/start_menu.gd:20-37`).
- The ledger's D130 (demo menu) is marked OVERTAKEN by D1 (ledger row D130).
- The retro toggle is on O and stored in the profile (`retro_look.gd:57, 68`; K-ui-controls.md section 5).

## Resolution
Closed 2026-12-20 (D188). "Keep as built". UI earlier decisions kept as built: the 2.0 start menu is Pantheon Valley, Tutorial, Play, Field Battle and Test, plus Controls and Quit; O keeps toggling the retro look (its look is branch 22's); the breadth answer stands (one UI design for every screen, settings, accessibility basics, gamepad-ready).
