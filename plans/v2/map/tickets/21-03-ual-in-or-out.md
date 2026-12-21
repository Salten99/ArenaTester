# UAL clips: in the game, or dropped
Type: grilling
Branch: 21 Characters, creatures and animation
Status: closed
Blocked by: 21-02 Where the UAL animation packs are, and their licence
Needs from other branches: none
Sources: lane G sections 3, 10, 12 (question 2); ticket 12 (animation sources); ticket 13 and 14 (blocked by 12)

## Question
The UAL library is baked as `game/models/quaternius/ual_rig_medium.res` but only tests load it. Which should happen for 2.0?
- Keep as built: the UAL library stays baked, and only the tests load it
- A: Wire the UAL clips into the game for combos and kicks.
- B: Drop the UAL library; use KayKit clips and the throws library only.
- C: Use another source for missing clips (Mixamo is the ticket 12 last fallback; it needs a free Adobe account and a bone map).
- D: Something else, named by the user.

## Facts it rests on
- Runtime loads `models/human/throws_rig_medium.res` (character_model.gd line 1235) and the five KayKit files, not UAL (lane G section 3).
- Ticket 12 says "`anim_retarget.gd` handles Quaternius UAL" (implies use); the runtime does not (lane G section 10 contradiction).
- The missing clips: no stagger, knockdown, get-up; one unarmed punch and one kick (lane G section 9).

## Resolution
Closed 2026-12-21 (D266). "Take all four". The baked UAL library stays as it is (only tests load it); whether it is wired in or dropped is decided when animation work starts.
