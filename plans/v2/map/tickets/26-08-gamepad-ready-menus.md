# Menus and HUD that work with a gamepad
Type: grilling
Branch: 26 UI, HUD and menus
Status: closed
Blocked by: Which screens 2.0 has
Needs from other branches: 27-03 Gamepad action map (the gamepad button layout); 27-02 Gamepad button support research (the research result)
Sources: 01-brief.md (Windows, keyboard and mouse, full gamepad support); 02-breadth.md branch 26 ("gamepad-ready"); 00-state/K-ui-controls.md section 3 (no gamepad support)

## Question
How do the menus and HUD work with a gamepad, and what do button prompts show?
Decide:
1. How focus moves between buttons (stick, d-pad), and the order on each screen.
2. What button prompts show: keyboard keys, gamepad buttons, or whichever device is used last.
3. Whether the mouse stays fully usable in every menu (yes or no).

## Facts it rests on
- No gamepad support exists: no joypad reference in `game/scripts` or `game/tests` (K-ui-controls.md section 3).
- Whether Godot's default UI actions have leftover gamepad bindings is unchecked (K-ui-controls.md section 9).
- The brief requires full gamepad support (01-brief.md).

## Resolution
Closed 2026-12-21 (D454), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". Gamepad: stick and d-pad move focus; prompts follow the last device used.
