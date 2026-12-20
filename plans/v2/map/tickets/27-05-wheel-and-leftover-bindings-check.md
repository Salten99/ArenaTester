# Check the wheel binding and leftover gamepad bindings
Type: task
Branch: 27 Controls and input
Status: closed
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
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.

## Findings
Checked 2026-12-19; one headless Godot run printed the engine's default `ui_*` actions (a script kept outside the repo; no project file changed).
1. **Wheel: yes, it is rebindable in the menu.** `switch_weapon` is in `REBINDABLE` ("Switch to your bow or staff and back (wheel)", `controls.gd:29-30`), so the menu lists it (`controls_menu.gd:58`). The capture code takes any pressed `InputEventMouseButton` (`controls_menu.gd:88`), and wheel up/down arrive as mouse button events, so scrolling while waiting binds it (the name shows as "Wheel Up"/"Wheel Down", `controls.gd:137-138`). `rebind` replaces the action's whole binding with the one event (`_ensure` erases events first, `controls.gd:164-168`), so after a rebind the action has **one** input: the default two wheel directions become one. Whether a scroll over the menu's own scroll list reaches `_input` first is **unchecked** (needs a played run).
2. **Default `ui_*` actions** (engine defaults; `project.godot` has no `[input]`; measured in 4.7.2, deadzone 0.5 each):
   - `ui_up/down/left/right`: keys plus D-pad buttons 11-14 plus left stick axes 1 and 0.
   - `ui_select`: Joypad button 3 (top face) and Space.
   - `ui_accept`: Enter, Kp Enter, Space: **no gamepad button**. `ui_cancel`: Escape: **no gamepad button**. `ui_focus_next`: Tab only.
   So a pad can move menu focus but has no confirm or back button until bound.
3. **Slide (mouse side button): yes, listed.** `slide` is in `REBINDABLE` ("Slide", `controls.gd:26`); default is `MOUSE_BUTTON_XBUTTON1`, shown as "Mouse Back" (`controls.gd:19`, `:135`).
