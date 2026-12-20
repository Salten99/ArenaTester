# Enemies and AI: earlier decisions
Type: grilling
Branch: 13 Enemies and AI
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 02-breadth.md (branch 13 answer, 2026-12-19); 00-decisions-ledger.md rows D17, D42, D55, D88, D111, D118, D119; 00-state/N-bugs.md rows B13, B14; 00-plan-for-the-plan.md 1.2 (no design call made for the user)

## Question
Re-confirm each earlier decision that touches enemies, one at a time. For each: keep, change, or drop. The breadth answer for this branch is "Rework: keep the roster and crowd system; trim; a clear role and real reactions per enemy."

Decisions to re-confirm:
- Breadth answer (2026-12-19): rework. Keep the roster and crowd system. Trim. Give each enemy a clear role and real reactions.
- D17: the dark god is the 16th god outside the pantheon, the user's name for him, never pledgeable. (The name itself is the user's; this ticket does not change it.)
- D111: the dark god's tribe is his horde of monsters and skeletons, not one of the races.
- D119: the Minigun Demon (the user's model) is a Large unit of that horde.
- D88: valley enemies hit at 70% of their sheet damage; fights are sized from measured enemy HP per second cleared. Holds for the valley; the arena's status is not checked.
- D55: heavy attacks and magic launch enemies; bosses and champions stand firm.
- D118: a Stone status knocks the enemy down (Ungral's damage type; Radiate is now Stone).
- D42: skeletons, slimes and Treekin do not bleed.
- N row B13: a shooter refused a melee token now holds at range (user decision "hold at range", code commit d1045ed). The code is not re-checked here: see the task ticket on crowd tokens.

## Facts it rests on
- Breadth answer for 13 (02-breadth.md, table row 13).
- D17, D111, D119, D88, D55, D118, D42 (00-decisions-ledger.md sections 1, 4 and 6; GodsGame DECISIONS lines 119, 289, 396, 442, 342, 395, 343).
- B13 decision and code state (00-state/N-bugs.md row B13: "FIXED: d1045ed"; full() still counts melee only).
- Stage 1 rule: no design or balance call is made for the user (00-plan-for-the-plan.md 1.2, D10).

## Resolution
Closed 2026-12-20 (D174). "Keep as built": every row listed holds.
