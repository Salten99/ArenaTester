# Eighteen data names with no model file
Type: grilling
Branch: 20 Art direction and style guide
Status: closed
Blocked by: none
Needs from other branches: 17-14 Valley mode content: shrines in 2.0, valley only or any mode (whether the god shrines stay in valley mode, shrine_* rows); 12-06 The elemental avatar: the Fire skin in play + 12-07 The other three elemental skins: colours and bodies (whether the element avatars keep a body slot per god); 12: The elemental avatar: the Fire skin in play (12-06); The other three elemental skins: colours and bodies (12-07); 17: Valley mode content: shrines in 2.0, valley only or any mode (17-14)
Sources: lane F sections 4, 12 (question 5), unchecked item 3; ticket 08 resolution (body slot `body_<god>.glb` is not built)

## Question
Eighteen model names in `game/data/*.json` have no file on disk: 15 `shrine_*_god` and `shrine_void`, plus `corruption_set` and `villain_avatar`. For each group, which should happen?
- Keep as built: the 18 names stay in the data with no model file
- A: Remove the name from the data.
- B: Keep the name; a model will be made for it (by whom: see 20-08).
- C: Something else, named by the user.

## Facts it rests on
- The list of 18 names and their absence on disk: lane F section 4.
- Whether the game loads them at runtime is unchecked (lane F section 4 and 11, item 3).
- The arena uses no god shrines (lane F section 4 note: the names look like Pantheon Valley leftovers).

## Resolution
Closed 2026-12-21 (D420), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". The 18 data names with no model are filled from Polyfork or free sources when their system is built.
