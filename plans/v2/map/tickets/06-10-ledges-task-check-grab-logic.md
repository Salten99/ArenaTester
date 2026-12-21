# Ledges: check how the ledge grab works, then decide
Type: task
Branch: 6 Movement and traversal
Status: closed
Blocked by: none
Needs from other branches: 16-03 What each 2.0 map is for, and its size and layout (whether levels place ledge anchors)
Sources: E1-player.md 6.1 (ledge grab unchecked), 6.1 placement in endless_arena.gd:287, 380, 561 and field_battle.gd:350

## Question
Task (AFK): find where the ledge grab itself happens (not found by name in player.gd; possibly _update_state or chain.gd), and report which code path, which numbers, and which tests cover it. Then the user decides in a grilling ticket whether ledges stay in 2.0.

## Facts it rests on
- LedgeAnchor.make (ledge_anchor.gd:12) places grab points in group ledge_anchors (E1 6.1).
- Ledge appears in 3 test files (names not read).
- The grab logic in player.gd was not found by grep (E1 6.1).

## Resolution
Closed 2026-12-21 (D360), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The ledge grab stays; Claude checks how it works when movement is built.
