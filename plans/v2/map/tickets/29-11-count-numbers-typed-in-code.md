# Count the numbers typed in code
Type: task
Branch: 29 Code architecture and health
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 03-council.md (seat 3, Engine; missing tickets: a count of the numbers typed in code)

## Question
Count the numbers typed directly in `game/scripts` (not in the tuning file). Give a count per file, and split the feel numbers (values that set how things play or look) from the other numbers (for example array sizes, indexes and UI layout). Output is a list, not a decision.

## Facts it rests on
- The 2026-12-18 audit found about 80 bare numbers (00-state/N-bugs.md RULE-1). The 2026-12-19 line count is larger (29-04, Question).
- The number-literal line count is highest in `enemy.gd` (223), `player.gd` (164) and `endless_arena.gd` (148) (00-state/B-code.md "Hard-coded feel numbers").

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.

## Findings
Method (2026-12-19, read only): a script read every `game/scripts/**/*.gd` (103 files), dropped comments and string contents, and counted every number literal (`3`, `0.25`, `.5`). Script: `%TEMP%\...\scratchpad\nums.py` (not in the repo). Split, by a text rule only (not by reading each one), so treat the split as approximate (about plus or minus 10%):
- **const/@export/enum**: literals on a line that starts with `const`, `@export` or `enum` (named already).
- **0 and 1**: the literals 0 and 1 (and 0.0, 1.0) on other lines.
- **index**: a number alone in `[ ]`.
- **ui/color**: other literals on a line that mentions Vector2, Color, Rect, font, margin, anchor, offset, size, position, scale, modulate, alpha, theme, Label, Button and the like (layout, colour and sizing numbers).
- **feel candidate**: all other literals (damage, time, speed, range, chance, counts and the like). This is a candidate list: array sizes and loop counts that sit on plain lines also land here.

`combat_tuning.gd` is left out of the totals: it is the tuning file itself (2,115 literals, mostly its `@export` defaults).

**Total across the other 102 files: 11,164 literals on 5,832 lines.** 703 const/@export/enum, 3,824 zero-or-one, 453 index, 2,687 ui/color, 3,815 feel candidates.

Per folder, feel candidates: valley 1,112; arena 881; combat 619; player 601; enemies 266; visual 127; flow 62; run 54; autoload 46; ui 26; world 17; progression 4.

Top files (all literals | const/export | 0 and 1 | index | ui/color | feel candidate):
| file | all | const | 0/1 | index | ui | feel |
|---|---|---|---|---|---|---|
| arena/endless_arena.gd | 967 | 27 | 204 | 6 | 210 | 523 |
| enemies/enemy.gd | 668 | 23 | 265 | 5 | 176 | 204 |
| valley/valley_terrain.gd | 664 | 64 | 188 | 40 | 220 | 182 |
| valley/valley_world.gd | 599 | 47 | 183 | 20 | 121 | 241 |
| player/player.gd | 513 | 7 | 263 | 5 | 98 | 144 |
| player/spells.gd | 492 | 6 | 151 | 18 | 101 | 229 |
| arena/field_battle.gd | 450 | 71 | 107 | 39 | 63 | 184 |
| valley/wilds.gd | 446 | 45 | 147 | 27 | 0 | 249 |
| visual/character_model.gd | 382 | 40 | 207 | 58 | 23 | 99 |
| combat/element_fx.gd | 335 | 6 | 92 | 8 | 116 | 118 |
| valley/loot_spots.gd | 328 | 46 | 46 | 29 | 30 | 193 |
| combat/ultimate_fx.gd | 324 | 8 | 106 | 12 | 79 | 127 |
| flow/run_director.gd | 304 | 11 | 92 | 27 | 140 | 50 |
| ui/hud.gd | 255 | 1 | 66 | 4 | 176 | 12 |
| combat/homing_knife.gd | 231 | 2 | 69 | 7 | 72 | 84 |
| player/chain.gd | 230 | 22 | 97 | 1 | 51 | 60 |
| valley/valley_map.gd | 216 | 4 | 44 | 1 | 144 | 24 |
| valley/valley.gd | 210 | 10 | 85 | 16 | 33 | 78 |
| valley/world_events.gd | 192 | 33 | 64 | 18 | 24 | 66 |
| combat/vfx.gd | 169 | 1 | 38 | 0 | 55 | 75 |
| player/god_moves.gd | 167 | 0 | 63 | 0 | 32 | 72 |
| ui/ui_style.gd | 167 | 36 | 62 | 0 | 63 | 6 |
| arena/arena.gd | 153 | 5 | 64 | 0 | 23 | 61 |
| player/ability_runner.gd | 136 | 2 | 68 | 2 | 27 | 39 |
| player/mount.gd | 111 | 8 | 51 | 1 | 27 | 25 |

(The rest, 77 files, have 100 literals or fewer each; `run/save_system.gd` has none.) Note: `valley/*` files (about 3,000 literals) belong to Pantheon Valley mode, which the arena-only lines in CLAUDE.md do not cover; the ticket's three named files differ from the 2026-12-19 line counts in 00-state/B-code.md because this counts literals, not lines with a literal (enemy.gd 438 lines, player.gd 373, endless_arena.gd 301 here).
