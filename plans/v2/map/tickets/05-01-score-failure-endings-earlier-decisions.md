# Score, failure and endings: earlier decisions
Type: grilling
Branch: 05 Score, failure and endings
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 02-breadth.md (branch 5: "Rework. Every mode gets a clear end, a recap, and a record of how you did."); ledger rows below; 00-state/D-modes.md sections 3-4

## Question
Keep as built (first option): each ledger row stays as it is today.

Re-confirm, keep, change or drop each earlier decision about how runs end.

Ledger rows:
- D75: run length 2 to 4 hours from arrival to the final battle. (HOLDS for the valley; UNCLEAR for 2.0; see the run-length ticket in branch 3)
- D76: runs reset; deaths do not end them. (HOLDS for the valley)
- D77: falling wakes you at the last shrine, at full health; a fight in progress starts over. (HOLDS)
- D80: solo until the final battle; allies arrive for the final battle. (HOLDS)
- D84: a short run of 20-30 minutes. (OVERTAKEN by D75 and by the Council XI change)

## Facts it rests on
- Valley victory: the final battle won (Run.end(true)); the run ends, the save is deleted and the profile is updated (D-modes.md section 3).
- Valley loss: only the custom battle's loss ends the run (valley.gd:1074). Falls do not (valley.gd:1063-1064 comment: "Falling doesn't end the run").
- Arena: death shows "You fell." and Try again; clearing the waves shows "The arena is cleared!" (arena.gd:249-253, 536-540).
- Ticket 06 (plans/wayfinder/tickets/06-run-loop.md) asked the same question for the demo: how a run goes from start to death, what the score counts, what the death screen shows, how restart works. Its questions are asked in the tickets below.

## Resolution
Closed 2026-12-20 (D169). "Keep as built": D75, D76, D77 and D80 hold; D84 stays overtaken. The same day 05-02 (D170) overtook the death part of D76 and D77.
Fact update: since D167 deleted Custom battle, nothing in the valley calls Run.end(false) except a fall with no shrine rested at (valley.gd `_on_player_died` falls back to the base arena's death).
