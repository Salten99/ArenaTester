# Find the death and end screens
Type: task
Branch: 26 UI, HUD and menus
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/K-ui-controls.md section 9 (unchecked list); 03-council.md (seat 6, UI)

## Question
Find every death screen and every end-of-run screen in the game, for each mode, with the file and line. Say which of them the screen list ("Which screens 2.0 has") must include. Output is a list, not a decision.

## Facts it rests on
- The state report leaves death and end-of-run screens unchecked (K-ui-controls.md section 9).
- The screen list in "Which screens 2.0 has" does not locate them (26-02, Question).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.

## Findings
Checked 2026-12-19 by reading `game/scripts`. All "screens" below are messages plus one button (`hud.show_message` + `hud.show_action`, `hud.gd:244` and `:261`) unless stated.

**Death (player dies)**
1. Base arena, covers Field battle (`FieldBattle extends Arena`): `arena.gd:249-252`, "You fell." + button "Try again" (restart). Also the base for any encounter in `Arena`.
2. Endless arena (Play), and so Test (`TestArena`), Tutorial (`TutorialArena`), Jail museum (`MuseumArena extends TestArena`): `endless_arena.gd:768-772`, "You fell on wave N with K kills." + "Try again". Stops wave spawning first. No recap, no best-wave record on this screen.
3. Valley (Pantheon Valley mode, `valley.tscn`): `valley.gd:1062-1076`. With a shrine rest: "You fell..." then auto return to valley after 2 s (`:1070`); no shrine: falls to the base arena message (#1). Custom battle (`battle` set): "You fell. The battle is lost." + "Back to the start screen" and `Run.end(false)` (`:1073-1075`).

**End of a run or fight (win or other end)**
4. Arena cleared: `arena.gd:534-538` "The arena is cleared!  F9 to play again." (F9 is a debug key, see 27-07); calls `Run.end(true)`.
5. Field battle won: `field_battle.gd:515-516` "Victory! Their army breaks and runs." + "Fight again".
6. Final-battle win: `arena.gd:431-439` "...You won the run!" + unlock announcements + "Back to the start screen" (goes to run director).
7. Custom battle end: `valley.gd:1051-1058` "Victory! Their army is broken." / "Your army is broken." + "Back to the start screen".
8. Other encounter ends return to the valley with a "Return to the valley" button (`arena.gd:442-445`).
9. Tutorial finished: `tutorial_arena.gd:73-74` "Tutorial done..." + "Fight the waves".
10. The one real full screen: the **run recap** sheet, `run_director.gd:441-` (`_show_recap`): title "Victory!" or "Your run is over", race, god, level, gifts, stats grid (`RECAP`). Shown on the run director's start page when `Run.last_result.fresh` (`run_director.gd:85-88`); the page also shows "Last run: Victory/Defeat" (`:91`). Reached only through `Run.end` (callers: `arena.gd:540`, `valley.gd:1056`, `:1074`).

**Which belong in the screen list (facts for 26-02, not a choice)**
- Play/Test/Tutorial/Jail (all `EndlessArena` descendants) use only #2: its in-game "You fell on wave N" text and Try again button.
- #10 is reachable from the arena modes only through #4 (`Run.end(true)` in `Arena._on_victory`); endless Play never calls `Run.end`. #1, #3, #6-8 and the director belong to the valley/run flow.
- The start menu (`start_menu.gd:3`) lists Pantheon Valley, Tutorial, Play, Test and Jail, so the valley flow is still reachable.
- Not checked: whether the endless arena has any other end (no win condition found; `_on_player_died` is the only end in `endless_arena.gd`).
