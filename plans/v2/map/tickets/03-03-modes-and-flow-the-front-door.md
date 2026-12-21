# Modes and flow: what a first-time player sees
Type: grilling
Branch: 03 Modes and flow
Status: closed
Blocked by: Modes and flow: which modes stay and what happens to the rest
Needs from other branches: 12-05 The character pick at the start (whether the race is picked at the start in 2.0; ledger D72 says the dwarf only, for now)
Sources: 03-council.md (fix: split 03-03 into what a first-time player sees and the button list; player seat: a first-time friend meets Test and Jail on the menu); 02-breadth.md (branch 3: "one clear front door"); 00-state/D-modes.md sections 1 and 6; 00-state/K-ui-controls.md (help and menus; unchecked here)

## Question
Keep as built (first option): the first screen shows the same buttons, in the order they have today (the button list is in 03-05).

1. What does a first-time player see first, and what do they pick before a mode starts? Today Play, Tutorial, Test and Field Battle ask for the element first, from the start menu. Choose: (a) the element is picked on the start screen first; (b) the element is picked inside each mode; (c) another rule (the user's words).
2. Test: hidden from the release menu, reached by a key, or removed from release builds? Keep as built (first option): Test is on the start menu, as today.

## Facts it rests on
- Start menu buttons and what each opens (D-modes.md section 1 table; start_menu.gd:14-16 and 52-58).
- start_menu.gd:52-54: open() sets Arena.loadout_picked = false, so Play, Tutorial, Test and Field Battle ask for an element first. Whether this gates Field Battle exactly is unchecked (D-modes.md section 8).
- D72 (ledger): the dwarf is the only playable race for now.
- Test is reached from the start menu (test_arena.tscn; D-modes.md section 2).

## Resolution
Closed 2026-12-21 (D352), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". A first-time player sees the start screen as D252 has it.
