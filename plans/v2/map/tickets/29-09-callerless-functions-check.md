# Code architecture and health: check the whole game for functions with no caller
Type: task
Branch: 29 Code architecture and health
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/N-bugs.md "Unchecked list" (callerless-function check, only `_air_clip` checked); 00-state/B-code.md "Unchecked list"

## Question
Run a search across `game/` for every `func` with no caller and every constant with no reader, and list the results with the file and line. Output is a list for the code-health tickets, not a decision.

## Facts it rests on
- Only `_air_clip` has been checked for callers (00-state/N-bugs.md notes).
- Grep is the method used by lanes B and N; no full search exists (00-state/B-code.md).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.

## Findings
Method (2026-12-19, read only): a script listed every `func` and `const` in `game/**/*.gd` (about 1,680 funcs and 590 top-level consts under `game/scripts`; Godot's own callbacks such as `_ready` skipped) and counted whole-word matches of each name in every `.gd`, `.tscn`, `.tres`, `.json`, `.cfg`, `.godot` and `.gdshader` file under `game/`, tests included. Script: `%TEMP%\...\scratchpad\callers.py` (not in the repo). Limits: it matches by name only, so a function that shares its name with another class's function, or that is named in a comment or a string, counts as "has a caller" (misses are possible, false alarms are not); signal handlers connected by string and `call("name")` count as callers.

**No reference anywhere (1):**
- `player.gd:2115` `_air_clip()`. Same as 00-state/B-code.md line 12 and line 239. Nothing else under `game/` mentions the name.

**Only referenced from `game/tests` (13). The game's own code never calls or reads them:**
| file:line | name | kind | test references |
|---|---|---|---|
| `scripts/arena/debug_tools.gd:45` | `COMBO_KIT` | const | 1 |
| `scripts/combat/vfx.gd:160` | `stain_count()` | func | 7 |
| `scripts/player/spells.gd:972` | `caging()` | func | 6 |
| `scripts/ui/arena_menu.gd:26` | `is_open()` | func | 4 |
| `scripts/valley/grass_field.gd:55` | `cell_count()` | func | 2 |
| `scripts/valley/valley_terrain.gd:591` | `river_center()` | func | 2 |
| `scripts/visual/anim_retarget.gd:20` | `HUMAN_MAP` | const | 1 |
| `scripts/visual/anim_retarget.gd:90` | `bake_all()` | func | 2 |
| `scripts/visual/anim_retarget.gd:150` | `load_library_glb()` | func | 6 |
| `scripts/visual/character_model.gd:555` | `head_popped()` | func | 1 |
| `scripts/visual/character_model.gd:799` | `is_split()` | func | 3 |
| `scripts/visual/character_model.gd:803` | `upper_clip()` | func | 3 |
| `scripts/visual/model_registry.gd:81` | `rescan()` | func | 1 |

**Only a test and a comment (1):** `scripts/combat/godly_gift_manager.gd:188` `unbuilt()` (the name appears in a doc comment at line 161 and in `tests/valley/valley_runner.gd:202`).

Not counted as findings: callbacks Godot calls itself, and names read only inside their own file are counted as read (a function called only by itself, or a const used only inside a dead function, would show as read).
