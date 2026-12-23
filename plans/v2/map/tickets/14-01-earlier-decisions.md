# Waves, encounters and bosses: earlier decisions
Type: grilling
Branch: 14 Waves, encounters and bosses
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 02-breadth.md (branch 14 answer, 2026-12-19); 00-decisions-ledger.md rows D80, D88, D89, D115; 00-state/N-bugs.md rows B1 and A19b-3; 00-state/E2-world.md section 2

## Question
Re-confirm each earlier decision that touches waves, encounters and bosses. For each: keep, change, or drop. The breadth answer for this branch is "Rework: keep the wave system; retune the mix; clear encounters per mode; settle the bosses."

Decisions to re-confirm:
- Breadth answer (2026-12-19): keep the wave system; retune the mix; give each mode clear encounters; settle the bosses.
- B1 (2026-12-18): the wave mix stays as it is today (1-2 beast-men and 2-4 shields a wave), with the comments updated (N row B1; decision in `docs/archive/council/audit-swarm-2026-12-18.md`). The breadth answer asks for a retune, so this decision is reopened only if the user says so.
- D88: valley enemies hit at 70% of sheet damage; fights are sized from measured enemy HP per second cleared. Holds for the valley.
- D89: a valley fight is 3 waves, each 1.5 times the one before, then a mini boss. Ledger status: UNCLEAR for 2.0 (the arena's wave ramp is a different system).
- D115: giant animals are mini bosses, about one pack in six. Holds for the valley.
- D80: solo until the final battle; only the people an event is about join; allies ride in for the final battle. (The allies part belongs to branch 15 too.)

Fixed bug, not a decision (for reference): A19b-3, the endless wave ramp ran on drawn frames, is fixed (N row A19b-3, commit eabcdda). The ramp now runs on physics ticks.

## Facts it rests on
- Breadth answer for 14 (02-breadth.md, table row 14).
- B1 decision (N row B1: "DECIDED: user kept today's mix").
- D88, D89, D115, D80 (ledger section 5 and 6; GodsGame DECISIONS lines 442, 258, 349, 13-14).
- A19b-3 fixed (N row A19b-3).

## Resolution
Closed 2026-12-20 (D175). "Keep; reopen B1 for the retune": the breadth answer, D88, D89 (settled for the valley), D115 and D80 hold. B1, today's wave mix, is reopened as the starting point of the wave retune in branch 14.
