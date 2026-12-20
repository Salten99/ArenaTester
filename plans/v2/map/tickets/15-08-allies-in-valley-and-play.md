# Allies in valley fights and in Play
Type: grilling
Branch: 15 Allies, factions and armies
Status: closed
Blocked by: Allies, factions and armies: earlier decisions
Needs from other branches: 17-15 Valley mode content: valley events that bring people to a fight (which valley events bring people to a fight)
Informs: 14-12 Final battle of a valley run (allies across valley fights can be decided before the final battle)
Sources: 00-decisions-ledger.md D80; 00-state/E2-world.md section 3; 00-state/N-bugs.md rows A19-4 and TEST-5

## Question
Which fights bring allies to your side in 2.0: the Field Battle only, valley events, Play (the arena), the valley's final battle, or several? The choices are: each option alone, or any mix the user names.

## Facts it rests on
- D80 (holds): solo until the final battle; only the people an event is about join; allies ride in for the final battle (ledger D80; GodsGame DECISIONS lines 13-14).
- Team values: `enum Team { HOSTILE, FRIENDLY, NEUTRAL }` (`enemy.gd:1667`). Arena foes use team -1; field battle sides use 0 and 1 (E2 section 3).
- A 12-19b audit note says friendly units are never counted as foes, because HOSTILE comes first in the enum (E2 section 3, AUDIT_2026-12-19b "Big battles" line; unchecked in code).
- A19-4: the merge lost helper calls, including valley spawns on roofs and water (N row A19-4, fixed in 6c4b096).

## Resolution
Closed 2026-12-20 (D198). "Keep as built". Fights with allies at your side, kept as built: Field Battle (your battle line), the valley's final battle (your tribe and allies), and village and caravan fights (their own people). Play stays solo.
