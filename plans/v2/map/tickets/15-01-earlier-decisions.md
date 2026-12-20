# Allies, factions and armies: earlier decisions
Type: grilling
Branch: 15 Allies, factions and armies
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 02-breadth.md (branch 15 answer, 2026-12-19); 00-decisions-ledger.md D80, D81, D90, D91, D92, D93; memory field-battle-vision.md; 00-state/N-bugs.md row A19-2; 01-brief.md (scope out)

## Question
Re-confirm each earlier decision that touches allies, factions and armies. For each: keep, change, or drop. The breadth answer for this branch is "Rework: keep the battle system and vision; settle paper fights, formations and ally behaviour."

Decisions to re-confirm:
- Breadth answer (2026-12-19): keep the battle system and vision; settle paper fights, formations and ally behaviour.
- D92 (2026-11-28, from the field battle memory): the field battle should feel like a big army battle (Total War scale), played from the ground as one soldier, not commanded from above. Holds.
- D91 (2026-11-28): the field battle has 400 enemy soldiers with archers, mages and large units, and your side is a battle line. Holds for the arena field battle. It replaces D90 (500 at once), which is overtaken. The 500-soldier budget is a performance number (branch 31), not this decision.
- D80 (2026-11-18): solo until the final battle; only the people an event is about join; allies ride in for the final battle. Holds.
- D81 (2026-11-16): tribes are never conquered; they join through events (raid, siege, evil camp, champion challenge). Holds.

Out of scope, not a question here: D93 (custom battle). The brief puts Custom battle out of 2.0 (01-brief.md scope out). Note this line so it is not re-asked.

Fixed bug, not a decision: A19-2, a tribe you wronged never became an ally, is fixed (N row A19-2, commit 6c4b096).

## Facts it rests on
- Breadth answer for 15 (02-breadth.md, table row 15).
- D80, D81, D90, D91, D92, D93 (ledger sections 5 and 7; GodsGame DECISIONS lines 13-14, 404-410, 375; ArenaGame field_battle.gd:27; memory field-battle-vision.md, 2026-11-28).
- Brief scope out line for Custom battle (01-brief.md).

## Resolution
Closed 2026-12-20 (D196). "Keep as built". Earlier ally decisions kept as built: the breadth answer for branch 15, D92, D91, D80, D81; D93 stays dropped.
