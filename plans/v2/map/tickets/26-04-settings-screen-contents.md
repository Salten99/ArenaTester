# What the settings screen holds
Type: grilling
Branch: 26 UI, HUD and menus
Status: closed
Blocked by: Which screens 2.0 has
Needs from other branches: 27-04 Keep the input map and rebinding (rebinding keys); 22-02 The retro screen filter: default on or off, and kept or not (retro look on/off)
Informs: 24-08 When sound comes in (X14) (the settings screen can be decided before the sound bus layout)
Informs: 23-08 Damage numbers and blood: cap, pool, setting, or none (the settings screen can be decided before the damage number and blood rules)
Sources: 00-state/K-ui-controls.md section 5 and section 10 question 5; 02-breadth.md branch 26 ("settings")

## Question
Which options does a player-facing settings screen hold in 2.0? For each, yes or no:
- Audio: volume per bus (master, music, sound effects, and any others chosen in branch 24).
- Display: none today. Choose what 2.0 offers (for example resolution, vsync, window mode).
- Camera shake strength.
- Gore amount.
- Retro look on or off.
- Controls and rebinding (keyboard, mouse and, when built, gamepad).
- Accessibility options (ticket "Accessibility basics").

## Facts it rests on
- No settings screen exists today; only the Controls menu and the retro toggle on O (K-ui-controls.md section 1, 5).
- Camera shake and gore are tuning values only, with no player setting (`combat_tuning.gd:25-32`, `combat_tuning.gd:642`).
- Display: 1600x900 with stretch canvas_items in `project.godot` (K-ui-controls.md section 5).
- Volume: one tuning value, `sfx_volume_db` = -4.0 (`combat_tuning.gd:847-848`), no player control.

## Resolution
Changed 2026-12-21 (D483): no retro filter toggle, since the filter stays out.
Closed 2026-12-21 (D451), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". Settings holds volume per bus, resolution, fullscreen, vsync, mouse sensitivity, the damage-numbers toggle and the retro filter toggle.
