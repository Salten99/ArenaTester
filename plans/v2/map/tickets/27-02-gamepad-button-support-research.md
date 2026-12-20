# Gamepad button support research
Type: research
Branch: 27 Controls and input
Status: closed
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

## Findings

Checked on 2026-12-19. The official Godot 4.7 docs pages could not be read: every request to docs.godotengine.org returned HTTP 429 (Too Many Requests), so the docs-based questions below are **unchecked**. Facts marked "checked" come from the repo or from Godot's source file on GitHub.

### Checked
- `game/project.godot` has no `[input]` section. A search for `[input]` in the file returned no matches (`game/project.godot`, whole file).
- All actions are registered in code in `game/scripts/autoload/controls.gd`. Gamepad or joypad reference: none (K-ui-controls.md section 3).
- Action count, from `controls.gd`:
  - `KEYS` (lines 6-16): 35 actions.
  - `MOUSE` (lines 17-20): 3 actions (attack_light, attack_heavy, slide).
  - `WHEEL` (line 22): 1 action (switch_weapon).
  - Total: 39 actions in code.
  - Debug actions (F1-F12, `debug_*` and `playtest_overlay`, lines 12-15): 10. These are not player actions.
  - Player actions: 29 (39 minus 10 debug).
  - Of the 29, 27 are in `REBINDABLE` (lines 24-32). The two not in it are `release_mouse` (Esc, a fixed key) and `camera_view` (T, a fixed key). Both are player-facing but fixed.
  - So, if every player action needs a gamepad binding, 29 actions need one. The 27 rebindable ones are the ones a gamepad player would reach through the Controls menu.
- Godot's bundled controller database: `https://raw.githubusercontent.com/godotengine/godot/master/core/input/gamecontrollerdb.txt` (fetched; the file is 589,675 characters). Its header says `# Game Controller DB for SDL in 2.0.16 format` and `# Source: https://github.com/mdqinc/SDL_GameControllerDB`. Every line read ends in `platform:Windows`. Example lines (from the first 100,000 characters, which were read; the rest was not):
  - Xbox type: `030000006f0e00001302000000000000,Afterglow Xbox Controller,a:b0,b:b1,back:b6,...`
  - PlayStation type: `03000000120c0000210e000000000000,Brook Mars PS4 Controller,a:b1,b:b2,back:b8,...`
  - Switch type: `030000000d0f0000c100000000000000,Horipad Nintendo Switch Controller,a:b1,b:b2,back:b8,...`
  - This shows the database has entries for Xbox-style, PS4-style and Switch-style pads. It does not show that Godot reads every one of them correctly; that needs a test with real hardware.
- Community SDK database (the source of the file above): `https://github.com/mdqinc/SDL_GameControllerDB`. A web search found it as the SDL community database for SDL2 and SDL3 (WebSearch, 2026-12-19). A 3.4-era Godot issue says the PS4 touchpad is missing from Windows mappings (`https://github.com/godotengine/godot/issues/55448`, found in search results only; not read, and it predates Godot 4).

### Unchecked (docs needed, rate-limited)
- Which controller families Godot 4.7 reads on Windows out of the box, and which need extra setup. Expected source: `https://docs.godotengine.org/en/stable/tutorials/inputs/controllers_gamepads_joysticks.html`.
- The button, axis and trigger names (`JOY_BUTTON_*`, `JOY_AXIS_*`) and their numbers. Expected source: `https://docs.godotengine.org/en/stable/classes/class_@globalscope.html`.
- Whether Godot's default `ui_accept`, `ui_cancel` and arrow actions already have gamepad events. Expected source: the same controllers page, and the default `ui_*` action list in the Input Map docs. Not checked in this repo either: `controls.gd` only adds actions, it does not read the default `ui_*` actions.
- Stick deadzones: the default value and how to change it. Expected source: `class_inputeventjoypadmotion.html` and `class_inputmap.html`.
- Last-used device detection for button icons. Expected source: `class_input.html` (signals and device events). The Godot docs do not mention an icon helper; this needs checking.
- Rumble: `Input.start_joy_vibration` and `stop_joy_vibration`, with their parameters. Expected source: `class_input.html`.
- Whether PlayStation, Switch Pro and generic pads need extra setup (for example, a Steam Input setting). Expected source: the controllers page above.

### Not checked
- The 589,675-character database beyond its first 100,000 characters.
- Any real controller test. No Godot run was done (ticket rules).

### Addendum 2026-12-19: Godot docs half (rerun)
`docs.godotengine.org` still returned HTTP 429 (WebFetch). Used the docs' own source file instead: `https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/inputs/controllers_gamepads_joysticks.rst` (HTTP 200). **Caveat: this is the `master` docs branch (it mentions Godot 4.8 defaults), not the 4.7 "stable" page.** Engine facts below were also measured in a headless Godot 4.7.2 run (a throwaway script outside the repo; no controller was attached, so no real-pad test).
- **Families on Windows:** the page says "Godot supports hundreds of controller models out of the box"; since 4.5 the engine uses SDL 3 for Windows, macOS and Linux, so the list "should closely match" other SDL 3 games. It names no per-brand setup. Windows supports at most 4 controllers (XInput limit). Mappings come from the SDL database plus Godot's own `godotcontrollerdb.txt`; a wrongly mapped pad needs a custom mapping. Steering wheels, pedals and HOTAS are "less tested". (The page's older text about its own code for pre-4.5 applies to Android and Web only.) Whether PS/Switch pads need Steam Input or the like: not stated on the page.
- **Names (measured, 4.7.2):** buttons 0-20: 0 Bottom Action (Sony Cross, Xbox A, Nintendo B), 1 Right Action (Circle, B, A), 2 Left Action (Square, X, Y), 3 Top Action (Triangle, Y, X), 4 Back/Select, 5 Guide/PS/Home, 6 Start/Menu, 7 Left Stick click (L3), 8 Right Stick click (R3), 9 Left Shoulder (L1/LB), 10 Right Shoulder (R1/RB), 11-14 D-pad Up/Down/Left/Right, 15 Share/Microphone/Capture, 16-19 Paddles 1-4, 20 PS touchpad. Axes 0/1 left stick X/Y, 2/3 right stick X/Y, 4 left trigger (L2/LT), 5 right trigger (R2/RT). Triggers are axes, not buttons.
- **Default UI actions (measured):** D-pad and left stick are on `ui_up/down/left/right`; `ui_select` has Joypad button 3; **`ui_accept` and `ui_cancel` have no gamepad button** (see 27-05). Default deadzone is 0.5 per action; changed per action in the Input Map, or as the 5th parameter of `Input.get_vector()` (page, "Dead zone").
- **Rumble:** `Input.start_joy_vibration` and `stop_joy_vibration`; the page advises an in-game slider to reduce or disable it.
- **Other page notes:** held pad buttons send no echo (repeat) events; pad input reaches the game even when its window is unfocused (`ignore_joypad_on_unfocused_application` setting; default on only for projects created in 4.8+); pad input does not stop screen sleep.
- **Per-controller button icons:** the page has **no** section on icons or detecting which pad type is in use, and no helper. Not found in the docs read; the Input class page (for device-name functions such as `get_joy_name`) was not read, so that part stays unchecked.

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.
