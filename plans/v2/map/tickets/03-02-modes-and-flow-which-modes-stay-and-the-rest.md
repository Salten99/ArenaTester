# Modes and flow: which modes stay and what happens to the rest
Type: grilling
Branch: 03 Modes and flow
Status: closed
Blocked by: Modes and flow: earlier decisions
Needs from other branches: none
Sources: 01-stage1-answers.md R2-5 (modes in 2.0); 02-breadth.md (branch 3); 00-state/D-modes.md sections 2, 4, 9 (Q1, Q3, Q5); 00-state/E2-world.md section 3 (Jail saves to user://jail.cfg)

## Question
Keep as built (first option): the three cut modes stay in the code as they are today (option c below).

The modes in 2.0 are set: Pantheon Valley, Play (with Tutorial), Field Battle, and Test as a developer-only tool. For the three cut modes, choose for each: (a) delete its code and scenes now; (b) keep the code, hidden from the release menu; (c) keep as it is.
- Jail (scene museum_arena, button Jail). Its saved data is user://jail.cfg; it unlocks from Play kills only. Question: what happens to the saved file?
- Practice (scene main.tscn, reached from the director). Its weapon chips are ignored; the arena always starts with fists. If Practice is cut, the question about the weapon goes away with it. Confirm.
- Custom battle (a valley battle with practice flags). Question as above.

Also confirm the Jail name is not kept in 2.0 if Jail is cut. (D-modes Q5: the button, scene and plan use different names.)

## Facts it rests on
- The cut modes are out of 2.0 by R2-5 (01-stage1-answers.md).
- Practice weapon is set in flow.gd:80 and never read (D-modes.md Summary 5; confirmed by grep in that lane).
- Jail keeps `user://jail.cfg` (E2-world.md section 3); museum_arena.gd is the scene.
- Custom battle sets Run.practice = true and has no save or profile (D-modes.md section 3).

## Resolution
Closed 2026-12-20 (D167). "Delete now": Jail (museum_arena, user://jail.cfg), Practice (main.tscn from the director) and Custom battle are deleted, scenes and code. "Yes, both go": the Jail name is not kept, and the Practice weapon question (flow.gd:80) closes with the mode.
