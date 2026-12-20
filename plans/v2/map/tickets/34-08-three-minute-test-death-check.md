# Three-minute test death check
Type: task
Branch: 34 Playtesting and logging
Status: closed
Blocked by: none
Needs from other branches: none
Sources: STAGE4-RULES.md (branch 34 item); 00-state/P1-modes-seen.md

## Question
For each mode, check whether a death can be reached within three minutes of play, by a timed run. Output: yes or no per mode, with the time taken. Output is a list, not a decision.

## Facts it rests on
- The playtest log has 55 run starts and 0 deaths (34-02, Facts; 00-state/STATE.md section 6).
- Runs are logged to `user://playtest_log.txt` by `autoload/playtest.gd` (00-state/B-code.md autoloads table).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.

## Findings
Run 2026-12-19, headless, `--fixed-fps 60`, read only (scratch runner outside the repo in `%TEMP%`). Each scene from `scripts/ui/start_menu.gd:20` was loaded straight from its `.tscn` with the element menu skipped (`Arena.loadout_picked = true`), then **180 game-seconds** (10,800 physics ticks) were stepped with the player **idle** (no input at all, no dodge, no fighting back). Times are game time, not wall time. An idle player is the worst case for staying alive; it says nothing about whether a person who plays would die.

| mode (scene) | death within 3 min, idle player? | game time | why |
|---|---|---|---|
| Play (`endless_arena.tscn`) | **yes** | 35.2 s (hp 400 to 0; hp 67 at 30 s; 8 foes alive at 30 s) | waves attack |
| Tutorial (`tutorial_arena.tscn`) | **no** | none in 180 s, hp 400 | `god_mode = true` at `tutorial_arena.gd:65`. With god mode forced off the idle player dies at **56.2 s** (the 2 skeleton foes kill them) |
| Test (`test_arena.tscn`) | **no** | none in 180 s, hp 400 | `god_mode = true` (`test_arena.gd:57`) and 0 foes. With god mode off: still no death in 180 s (nothing attacks) |
| Jail (`museum_arena.tscn`) | **no** | none in 180 s, hp 400 | `god_mode = true` (`museum_arena.gd:17`); with it off still no death (8 units stand in cells and did not hurt the idle player) |
| Field Battle (`field_battle.tscn`, default map River Valley) | **no** (not by 180 s) | hp 265.6 left at 180 s, 400 foes alive | the battle takes time to reach the player; 180 game-seconds took 149 s of wall time headless |
| Pantheon Valley (`valley.tscn` loaded directly, not through the run director's start screen) | **no** | none in 180 s, hp 400 | the player stood at the start with 1,142 foes in the world and none reached them; the director's own Start Run path was not driven |

Notes: god mode can be toggled in play with the `god_mode` key (P; `controls.gd:9`, `debug_tools.gd:15,29`), which works in release builds too (the check at `debug_tools.gd:15` lets that action through). The Field Battle and Valley results are idle-player results from scene start only; no moving or fighting player was simulated. Death in Tutorial, Test and Jail is not reachable by design while god mode is on.
