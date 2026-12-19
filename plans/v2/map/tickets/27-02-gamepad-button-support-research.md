# Gamepad button support research
Type: research
Branch: 27 Controls and input
Status: open
Blocked by: none
Needs from other branches: none
Sources: 01-brief.md (full gamepad support); 00-state/K-ui-controls.md section 3 and section 9 (gamepad confirmed absent by grep; Godot default UI actions not checked)

## Question
What does Godot 4.7 read from gamepads on Windows, and how are the buttons and sticks named? Report:
- Which controller families Godot 4.7 reads on Windows (for example Xbox-style controllers and PlayStation controllers), and any that need extra setup.
- The button, stick and trigger names Godot uses for each action type.
- Whether Godot's default UI actions (`ui_accept`, `ui_cancel`, the arrow actions) already map gamepad buttons (unchecked today).
- Whether a game can show different button icons per controller (checked from Godot's documentation, with the page cited).

## Facts it rests on
- No `JOY_` or `InputEventJoypad` reference in `game/scripts` or `game/tests` (K-ui-controls.md section 3).
- The project's `project.godot` has no `[input]` section (K-ui-controls.md section 1).
- The research must cite Godot's own documentation for 4.7; it is not checked yet.

## Resolution
(empty until closed)
