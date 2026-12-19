# Modes and flow: the front door
Type: grilling
Branch: 03 Modes and flow
Status: open
Blocked by: Modes and flow: which modes stay and what happens to the rest
Needs from other branches: 12-05 The character pick at the start (whether the race is picked at the start in 2.0; ledger D72 says the dwarf only, for now)
Sources: 02-breadth.md (branch 3: "one clear front door"); 00-state/D-modes.md sections 1 and 6; 00-state/K-ui-controls.md (help and menus; unchecked here)

## Question
1. What does the start screen show in 2.0? Choose the buttons and their order: Pantheon Valley, Play, Tutorial (as a button, or only inside Play), Field Battle, Controls, Quit.
2. Test: hidden from the release menu, reached by a key, or removed from release builds?
3. When a mode is chosen, does the player pick the element or god first, and where (the start screen or inside the mode)? Today Play, Tutorial, Test and Field Battle ask for the element first, from the start menu.

## Facts it rests on
- Start menu buttons and what each opens (D-modes.md section 1 table; start_menu.gd:14-16 and 52-58).
- start_menu.gd:52-54: open() sets Arena.loadout_picked = false, so Play, Tutorial, Test and Field Battle ask for an element first. Whether this gates Field Battle exactly is unchecked (D-modes.md section 8).
- D72 (ledger): the dwarf is the only playable race for now.
- Test is reached from the start menu (test_arena.tscn; D-modes.md section 2).

## Resolution
(empty until closed)
