# Which screens 2.0 has
Type: grilling
Branch: 26 UI, HUD and menus
Status: closed
Blocked by: UI, HUD and menus: earlier decisions; Find the death and end screens
Needs from other branches: 03-02 which modes stay and what happens to the rest (which mode screens exist)
Sources: 00-state/K-ui-controls.md section 2 (screens) and section 9 (unchecked); 00-state/D-modes.md section 1 and section 4 (modes and how each ends)

## Question
Each screen below exists today. For each one, keep, merge with another, or cut in 2.0?
Keep as built: every screen below stays as it is today.
- Start menu (six mode buttons today, Jail among them, Controls, Quit).
- Loadout: "Choose your element" (Fight!, Tutorial).
- Pause (arena menu): Resume, Restart, Tutorial, Change element, Controls, Main menu, Quit game.
- Controls menu (rebinding).
- Bestiary (3D preview of creatures).
- In-fight HUD (health, abilities, wave, XP, boss bar, aim, spyglass, messages, choice panel).
- Valley HUD and valley menus (partly read).
- Run director: race and god picker, length, weapon, Continue, Bestiary, Controls, Quit (its Practice arena and Custom battle buttons go with their modes).
- Loading screen (Pantheon Valley).
- Field battle end: Fight again.
- Death and end-of-run screens (located by the task "Find the death and end screens", which this ticket waits on).
- Settings (none exists today; see Settings screen contents).
Fixed: Jail, Practice and Custom battle screens are removed with their modes (2c conflict ruling, the user, 2026-12-19); what happens to their code is 03-02.

## Facts it rests on
- The list above is from K-ui-controls.md section 2 and D-modes.md section 1, both read from code.
- Death and end-of-run screens: unchecked in the state report (K-ui-controls.md section 9).

## Resolution
Closed 2026-12-20 (D189). "Keep all, add Settings". 2.0 screens: every screen today stays (start menu, loadout, pause, controls, bestiary, fight HUD, valley HUD and menus, run director, loading screen, field battle end, the death and end messages, the run recap sheet), and a Settings screen is added; its contents are their own ticket.
