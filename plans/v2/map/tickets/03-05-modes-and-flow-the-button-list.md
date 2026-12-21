# Modes and flow: the button list
Type: grilling
Branch: 03 Modes and flow
Status: closed
Blocked by: Modes and flow: which modes stay and what happens to the rest
Needs from other branches: none
Sources: 03-council.md (fix: split 03-03 into what a first-time player sees and the button list); 00-state/D-modes.md section 1; 00-state/K-ui-controls.md (help and menus; unchecked here)

## Question
Keep as built (first option): the start screen keeps the buttons it has today, in the same order.

Choose the buttons and their order: Pantheon Valley, Play, Tutorial (as a button, or only inside Play), Field Battle, Controls, Quit.

## Facts it rests on
- Start menu buttons and what each opens (D-modes.md section 1 table; start_menu.gd:14-16 and 52-58).
- Test is reached from the start menu (test_arena.tscn; D-modes.md section 2). Whether Test stays on the list is in 03-03.

## Resolution
Closed 2026-12-21 (D252). "Keep as built". The start screen keeps its buttons and order as built: Pantheon Valley, Tutorial, Play, Field Battle, Test, then Controls and Quit.
