# The retro screen filter: default on or off, and kept or not
Type: grilling
Branch: 22 Materials, shaders, lighting and atmosphere
Status: closed
Blocked by: none
Needs from other branches: 27-04 Keep the input map and rebinding (the control keys (the O toggle is in the controls)); 20: Look prototype: the same scene in 2-3 looks (20-03)
Sources: L-paper-trail X10 (Not resolved, needs the user, D39); ArenaGame `HANDOFF.md` lines 25-27; GodsGame `HANDOFF.md` lines 33-35; lane H section 4 and 8 (contradiction 1); lane N

## Question
The arena HANDOFF says the retro filter is off; the code says on. Which should the 2.0 default be, and is the filter kept at all?
- Keep as built: on, as the code sets it today (the HANDOFF says off)
- A: On by default; the player can switch it off.
- B: Off by default; the player can switch it on.
- C: Removed from the game.
- D: Something else, named by the user.

Also: the valley ground still uses grit textures made for the filter (HANDOFF open question 4, Lane N HO-4). Do they stay, change with the filter, or go?

## Facts it rests on
- `game/scripts/autoload/retro_look.gd` line 57: `visible = Meta.data.get("retro_look", true)`, so on when the profile has no key.
- Toggle key O (`controls.gd:11`), stored in the profile (line 68).
- The filter reads the full-screen image every frame (`retro_screen.gdshader`); the full-size world is still drawn first (lane H section 2).
- Whether the user's `profile.json` has `retro_look` set is unchecked (lane H section 4).

## Resolution
Final 2026-12-21 (D483): "Keep it smooth". No pixel filter in 2.0. The valley ground's grit texture is not decided here and stays for now.
Correction 2026-12-21: the game does not have the pixel filter today. It was removed on purpose on 2026-11-19 (commit 07ed4f9, "full-resolution, smooth textures"); `retro_look.gd` came back with the valley code but nothing loads it, and `test_arena_look` checks it stays out. The prototype's look A turned it on, and its "today" label was wrong. It stays out (D483).
Closed 2026-12-21 (D426), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The retro filter stays on until the look prototype decides.
