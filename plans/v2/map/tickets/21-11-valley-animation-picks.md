# Valley animation picks: restore or drop
Type: grilling
Branch: 21 Characters, creatures and animation
Status: closed
Blocked by: none
Needs from other branches: 17-16 Valley mode content: swimming and emotes in valley mode, stay or go (whether swimming and emotes stay in valley mode)
Sources: ArenaGame `HANDOFF.md` line 32 (picks removed); lane N HO-3 (LEFT, play-test needed); lane M line 136

## Question
The valley's own animation picks (POOLS in `character_model.gd`, from `models/picked`) were removed when the arena's clips took over. Swim and emote clips may now show as a plain pose. Which should happen?
- Keep as built: the arena clips everywhere, as today (swim and emote show a plain pose)
- A: Restore the valley picks for valley mode only.
- B: Drop them; use the arena clips everywhere (swim and emote get a plain pose).
- C: Something else, named by the user.
Also (from 15-10): which clip set the villagers use; the cheer clip is missing today.

## Facts it rests on
- `HANDOFF.md` line 32 (ArenaGame) and lane N row HO-3, status LEFT (play-test needed).
- `game/models/picked` was not checked against the valley picks (lane M line 136, unchecked).

## Resolution
Closed 2026-12-21 (D424), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The arena clips are used everywhere, the valley too.
