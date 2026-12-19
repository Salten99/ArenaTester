# Check the wheel binding and leftover gamepad bindings
Type: task
Branch: 27 Controls and input
Status: open
Blocked by: none
Needs from other branches: none
Sources: 00-state/K-ui-controls.md section 2 (Controls menu, wheel unchecked), section 3 (wheel binding), section 9 (unchecked list)

## Question
Report, as facts with file and line:
1. Can the mouse wheel action (`switch_weapon`, wheel up and down) be rebound in the Controls menu? Read `scripts/ui/controls_menu.gd` and `scripts/autoload/controls.gd`.
2. Do Godot's default `ui_*` actions (in `project.godot` or the engine default) bind any gamepad button? Report what is bound, if anything.
3. Is the mouse side button (`slide`) listed in the Controls menu?
Do not change any file.

## Facts it rests on
- The wheel action is listed in `REBINDABLE` (K-ui-controls.md section 3); whether the menu can rebind it is unchecked.
- The `[input]` section is missing from `project.godot` (K-ui-controls.md section 1).

## Resolution
(empty until closed)
