# Statuses of the shelved gods: drop or park
Type: grilling
Branch: 11 Elements and status effects
Status: closed
Blocked by: none
Needs from other branches: 10-01 Gods and magic: earlier decisions (the ten shelved gods stay out of 2.0 (the brief); this ticket asks what happens to their statuses)
Sources: plans/v2/02-breadth.md row 11 ("drop or park the shelved gods' statuses"); plans/v2/00-state/N-bugs.md B2 and its question 2 (line 130: whether the shelved gods come back in 2.0); plans/v2/00-state/E1-player.md 5.2; plans/v2/01-brief.md (the ten shelved gods are out of scope)

## Question
Keep as built (first option): the eleven status rows stay in the data as they are today.

The status table has 16 rows. Five belong to the kept gods: Fire, Ice, Lightning, Stone, Sand. Eleven belong to shelved gods or to no kept god: Thorns, Blood, Poison, Death, Turn, Light, Dark, Drain, Water, Air, Void. For each of the eleven, choose:
- drop: remove the row from the 2.0 data;
- park: keep the row in the data, with no code and no tests, to come back later.

Water and Poison are also used by reactions (Freeze, Arc, Ignite). They are the subject of the next ticket, and the choice here is not final until that ticket is settled.

## Facts it rests on
- Shelved status rows and their effects: Thorns (reflect 20% of melee damage, applied to yourself); Blood (10 stacks, burst at 25% of max health); Poison (weakens and slows); Death, Turn, Light, Dark, Drain, Water, Air, Void (game/data/status_effects.json).
- Air spreads Fire to nearby enemies (combo note in the data), so Air matters to Fire.
- Audit B2 says the eight statuses listed there have no code; the play check says only shelved gods use them (N-bugs B2).
- The brief puts the ten shelved gods out of scope (plans/v2/01-brief.md).

## Resolution
Closed 2026-12-21 (D381), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all five". The eleven status rows of the shelved gods stay in the data, unused.
