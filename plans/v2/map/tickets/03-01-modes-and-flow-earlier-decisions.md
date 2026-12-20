# Modes and flow: earlier decisions
Type: grilling
Branch: 03 Modes and flow
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 02-breadth.md (branch 3: "Rework. Cut modes leave; the 3 modes get one clear front door"); ledger rows below; 00-state/D-modes.md sections 1 and 3; 01-stage1-answers.md R2-5

## Question
Keep as built (first option): each ledger row stays as it is today.

Re-confirm, keep, change or drop each earlier decision about modes and how a run starts.

Ledger rows:
- D1: one game; the valley is one mode. (HOLDS)
- D2: kept from the valley: Mount (X), Spyglass (Z), homing knife (V), sidearm switch (C, wheel). (HOLDS, except the knife key, see D3)
- D3: knife key. The 2026-12-18 merge decision (knife on V, G throws your weapon) overtakes the valley's G key. (OVERTAKEN; the key itself is for branch 8 or 9)
- D72: the dwarf is the one race you can start as while the rest are built out. (HOLDS for the valley build; the 2.0 rule is branch 12's question)
- D73: two picks at the start: race and class; the god is picked in the game. (HOLDS for the valley; arena picks the god in its menu)
- D80: solo until the final battle; allies arrive only for the final battle. (HOLDS)
- D82: the valley stays open; the way north is free. (HOLDS)
- D83: fewer picks before a run; race and class before, build during. (HOLDS)
- D91: field battle: 400 enemy soldiers; your side as a battle line. (HOLDS for the arena field battle)
- D93: custom battle from the start screen (chosen troops, both sides). (UNCLEAR for 2.0; the Stage 2 answer cuts it)

Stage 1 and Stage 2 answers (not ledger rows):
- R2-5: modes are Pantheon Valley, Play (endless arena, with its Tutorial), Field Battle. Out: Jail, Practice, Custom battle. Test stays developer-only.
- Stage 2 answer for branch 3: Rework; cut modes leave; the three modes get one front door; saves and endings made consistent.

## Facts it rests on
- Six start-menu buttons today: Pantheon Valley, Tutorial, Play, Field Battle, Test, Jail, plus Controls and Quit (scripts/ui/start_menu.gd:14-16; D-modes.md section 1).
- Practice and Custom battle are reached from the valley's director screen (scenes/run_director.tscn; run_director.gd:318-327 and 426-434; D-modes.md section 3).

## Resolution
Closed 2026-12-20 (D166). "Keep as built; drop D93": D1, D2, D72, D73, D80, D82, D83 and D91 hold as they are. D3 stays overtaken (its key is for branch 8 or 9). D93 is dropped, because Custom battle is out of 2.0.
