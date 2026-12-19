# Lane K: UI and controls

Base commit 8fdcb77 (branch valley-mode). Read-only. Facts carry a file:line source. Anything not read is **unchecked**.

## 1. Summary

- Screens: start menu (`ui/start_menu.gd`), loadout and pause menu (`ui/arena_menu.gd`), controls menu (`ui/controls_menu.gd`), bestiary (`ui/bestiary.gd`), in-fight HUD (`ui/hud.gd`, 587 lines), and styling (`ui/ui_style.gd`). The valley has its own HUD and menu (`scripts/valley/valley_hud.gd`) and run director menus (`flow/run_director.gd`) that were not read in full.
- Input: all actions are registered in code in `scripts/autoload/controls.gd`. `project.godot` has **no** `[input]` section. Keyboard and mouse only. **No gamepad support**: no `JOY_` or `InputEventJoypad` reference anywhere in `game/scripts` or `game/tests`.
- Rebinding: yes, through the controls menu, saved to `user://controls.cfg`. Fixed keys (camera, pause, debug) cannot be taken.
- **Settings: none.** No graphics, audio, display or accessibility settings screen exists. Only Controls and the retro-look toggle (O).
- **Accessibility options: none found** (no subtitles, colour-blind mode, text scale, hold-to-toggle, reduced shake, gore setting or remap for one-handed play).
- Debug keys: F1-F12 are gated by `OS.is_debug_build()` in `arena/debug_tools.gd:15-16`, so a release build ignores them **except P (god mode)** and any run started with `--perf`. **One leak:** F11 (playtest overlay) is not gated at all (`autoload/playtest.gd:47`).
- The F1 help text is out of date and incomplete (section 6).

## 2. Screens and menus

### Start menu (`scripts/ui/start_menu.gd`)
- Title "Pantheon Valley 2.0" (line 12).
- Buttons, in order (line 20): Pantheon Valley (`Flow.DIRECTOR`), Tutorial, Play, Field Battle (opens a map list, lines 21-27, maps from `FieldBattle.MAPS`), Test, Jail.
- Then Controls (line 34), Quit (line 37), and Back (line 31, its place is **unchecked**; probably in a sub-view).
- Note: CLAUDE.md lists the start menu as "Tutorial, Play, Test". The file has six entries. See contradictions.

### Loadout (`scripts/ui/arena_menu.gd:37-46`)
- "Choose your element": Fight!, Tutorial.

### Pause menu (`scripts/ui/arena_menu.gd:50-57`)
- Resume, Restart, Tutorial, Change element, Controls, Main menu, Quit game.
- Esc opens it (`controls.gd` `release_mouse` = Esc).

### Controls menu (`scripts/ui/controls_menu.gd`)
- Title "Controls" (line 40). Note: "Click an action, then press a key or mouse button." (line 45).
- Clicking an action waits for the next key or mouse button; Esc cancels (lines 97, 131).
- Reset to defaults, Done (line 71).
- If the new key was on another action, that action is unbound and the note says so (lines 115-118).
- Keys that belong to fixed actions are refused silently (`controls.gd` `rebind` returns "" for a reserved key).
- Does not offer gamepad or mouse-wheel rebinding for the wheel action, **unchecked** (the wheel action is in `REBINDABLE`).

### Bestiary (`scripts/ui/bestiary.gd`, 190 lines)
- Reached from the run director (`flow/run_director.gd:133`) and the valley HUD (`valley/valley_hud.gd:113, 137`).
- It has a 3D preview with a light and environment (lane H). Contents not read in full.

### In-fight HUD (`scripts/ui/hud.gd`, 587 lines)

| Element | What it shows | Source | Update |
|---|---|---|---|
| God name and HP | "name  hp / max" | `hud.gd:198` | written in the update function (frequency **unchecked**) |
| Abilities | signature, special, ultimate labels joined | `hud.gd:208` | update function |
| Wave and enemy count | "Wave N · M enemies" or idle text | `hud.gd:211-213` | update function; calls `waves.alive()` |
| Level, XP, potions, supplies | "Level N · x / y XP · n potions [H] · n supplies" | `hud.gd:184` | update function |
| Godly gifts | list | `hud.gd:189` | update function |
| Boss bar | boss name and bar | `hud.gd:136, 177` | when a boss is present |
| Aim reticle and charge bar | reticle with shades; charge fill | `hud.gd:88-113` | per frame (**unchecked**) |
| Spyglass identify | names the creature looked at, or "Look at a creature to identify it" | `hud.gd:420` | while spying |
| Message line | short timed messages | `hud.gd:245-253` | timed |
| Choice panel | up to 3 options (for example befriend or attack) with buttons | `hud.gd:481-586` | opens on a choice; answers through `choice_made` |
| Stats (FPS, attackers, seed) | three lines | `hud.gd:215`, hidden at `hud.gd:119` | written every update; shown only with F1 help or god mode |
| Screen flash | full-screen flash | `hud.gd:230` | event |
| Help | the key list | `hud.gd:35-41` (`HELP`), toggled by F1 `hud.gd:256` | F1 |

Notes:
- The audit's "formats hidden stats every frame" claim: the text is written at `hud.gd:215` whether or not the label is visible (`hud.gd:119`). Whether the update runs every frame is **unchecked**.
- Health, stamina and XP are shown as text and bars. No colour-blind or pattern alternative was found.
- "Died" and game-over screens: **unchecked** (not located in this lane).

## 3. Input actions (from `scripts/autoload/controls.gd`)

Keyboard (`KEYS`, lines 7-17), default key in brackets:

| Action | Key | Action | Key |
|---|---|---|---|
| move_forward | W | ability_ultimate | R |
| move_back | S | throw_weapon | G (hold for force) |
| move_left | A | throw_knife | V |
| move_right | D | drink_potion | H |
| jump | Space | sidearm | C |
| sprint | Shift | spyglass | Z (hold) |
| dodge | Ctrl | god_mode | P |
| ability_signature | Q | camera_view | T |
| ability_special | E | interact | F |
| choose_1 / 2 / 3 | 1 / 2 / 3 | mount | X |
| release_mouse | Esc | valley_map | M and Tab |
| retro_look | O | | |

Mouse (`MOUSE`, lines 18-21): attack_light = left button, attack_heavy = right button, slide = Mouse Back (side button).
Wheel (`WHEEL`, line 23): switch_weapon = wheel up or down.

Debug (`KEYS`, lines 12-15): F1 debug_help, F2 debug_spawn (10 units), F3 debug_spawn_large, F6 debug_god_mode, F7 debug_kill_all, F8 debug_next_wave, F9 debug_restart, F10 debug_teleport (valley), F11 playtest_overlay, F12 debug_final_battle (valley).

Rebindable list (`REBINDABLE`, lines 26-32): all of the above except the debug keys and release_mouse, plus slide, attack_light, attack_heavy, switch_weapon, and the labels shown in the menu.

Gamepad: none. Rebinding for the wheel: **unchecked**.

Settings that exist: the key bindings and the retro-look toggle. Stored in `user://controls.cfg` (bindings) and `user://profile.json` (retro, through `Meta`).

## 4. Debug keys and release builds

- `arena/debug_tools.gd:15-16`: when not a debug build, only the `god_mode` action (P) and any run with `--perf` pass. All F-key cheats and F1 help are blocked in a release build.
- `autoload/playtest.gd:47`: F11 toggles the playtest overlay with **no build check**. In a release build it works. It also writes `playtest_log.txt` (help text, `hud.gd:36`; logging code **unchecked**). Its header label "debug" or "release" is written at `playtest.gd:241`.
- `P` god mode works in a release build (`debug_tools.gd:15`). The help lists P as "God mode" (`hud.gd:33`).
- `--perf` on a command line re-enables all F-keys in a release build (`debug_tools.gd:15`). This is a switch the user could leave on, **unchecked** whether it is documented.
- `export_presets.cfg`: one preset, "Windows Desktop" (lines 3-16). `custom_features` is empty. No feature tag or debug-only exclude is set. `exclude_filter` is `tests/*`. Whether the shipped build is a debug or release export depends on the export command: **unchecked**.

## 5. Accessibility and settings: what exists

| Option | Exists? | Evidence |
|---|---|---|
| Graphics settings (quality, resolution, vsync) | No | no settings screen; `project.godot` display settings only (1600x900, stretch canvas_items) |
| Audio settings (volume, mute) | No | Lane J |
| Controls rebinding | Yes (keyboard and mouse) | `controls_menu.gd`, `controls.gd` |
| Gamepad | No | grep |
| Retro look on/off | Yes (O key, profile) | `retro_look.gd:57, 68` |
| Camera shake strength | No player setting (tuning only) | `combat_tuning.gd:25-32` |
| Gore amount | No player setting (tuning only) | `combat_tuning.gd:642` |
| Subtitles or captions | No | none |
| Colour-blind mode | No | none |
| Text size | No | fonts are set in code (`ui_style.gd`) |
| Hold-to-toggle options | No | none |
| Reduced flashing | No | `hud.gd:230` screen flash has no toggle |

## 6. Help text and key mismatches

The F1 help (`scripts/ui/hud.gd:28-37`) lists:
- "V race skill". Controls maps **V to throw_knife** (`controls.gd:9`). No race-skill action exists in `controls.gd`. Contradiction.
- Bound but not listed in help: F interact, X mount, M and Tab valley map, O retro look, H potion, C sidearm, Z spyglass, 1 2 3 choices, Ctrl dodge is listed. The help is incomplete.
- "Mouse side button slide", "T first person", "G throw your weapon (hold for force)", "P god mode", "Esc menu" are consistent with `controls.gd`.
- The help says F10 and F12 are valley-only. They are; `debug_tools.gd` checks the arena for `debug_final_battle` (line 27-28).

## 7. Gaps

- No settings screen at all.
- No gamepad.
- No accessibility options.
- No sound settings (Lane J).
- No "new player" help beyond F1. No tutorial prompts on screen were located (tutorial is a mode, `tutorial_arena.gd`, not read in this lane).
- Death and end-of-run screens: not located (**unchecked**).
- Valley menus and run-director menus: only partly read (`valley_hud.gd`, `run_director.gd`).
- Rebinding does not show a conflict before it happens; it just unbinds the other action with a note (`controls_menu.gd:115-118`).

## 8. Contradictions

1. CLAUDE.md "Working rules" lists the start menu as Tutorial, Play, Test. `start_menu.gd:20` has six buttons including Pantheon Valley, Field Battle and Jail.
2. F1 help says "V race skill". `controls.gd:9` binds V to throw_knife. No race-skill action exists.
3. The audit claim that debug keys stay out of a release build is true for F1-F12 but **not for F11**, the playtest overlay (`playtest.gd:47`).
4. The HUD text says "F1 this help" and the help itself is hidden in a release build (`debug_tools.gd:15`). A release player has no help screen at all.

## 9. Unchecked list

- Death and end-of-run screens, and the valley and run-director menus in full.
- Whether the HUD update runs every frame (`hud.gd`, the update function).
- Bestiary contents.
- Whether the wheel binding can be rebound in the menu.
- Whether `--perf` is documented anywhere.
- Shipped export type (debug or release).
- Gamepad: confirmed absent by grep; the Godot default `ui_*` actions were not checked for leftover gamepad bindings.
- Tutorial prompts (`tutorial_arena.gd`).

## 10. Questions for the user (unanswered)

1. Should F11 (playtest numbers) be hidden in release builds, like the other debug keys?
2. Is "V race skill" in the help meant to be a real binding, or is the help out of date? (The code has throw_knife on V.)
3. Should the F1 help show all keys, and should a release player get any help?
4. Is gamepad support wanted in 2.0? (Design call.)
5. Which settings should a 2.0 settings screen hold: audio, display, shake, gore, retro, rebinding? (Design call.)
6. Which accessibility options are wanted (subtitles, colour-blind, reduced shake or flash, text size)?
7. Should the controls menu warn before it takes a key from another action?
