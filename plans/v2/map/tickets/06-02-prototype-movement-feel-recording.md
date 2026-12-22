# Record a movement feel session to react to
Type: prototype
Branch: 6 Movement and traversal
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/L-paper-trail.md ticket 31 (movement feel, OPEN, branch 6); docs/archive/AUDIT_2026-12-19b.md item 6 (air jump pose)

## Question
Nobody has played 2.0 and the movement feel is an open question. Before the feel is discussed, the user plays a fixed set of moves in the arena test scene on the current numbers and says what feels wrong: walk, sprint, jump (short and charged), double jump, dash, dodge, slide, wall run, climb, vault. Question: is this recording (a short screen capture or notes per move) enough to decide the feel, and which moves should be in it?

## Facts it rests on
- Current movement numbers are in game/scripts/player/player.gd and the tuning file game/scripts/combat/combat_tuning.gd (E1 sections 1.1 to 1.11).
- The air jump pose is still a question from the valley audit (docs/archive/AUDIT_2026-12-19b.md item 6).
- Nothing in this ticket has been run. Godot was not run while drafting.

## Resolution
Closed 2026-12-21 (D353), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The movement recording waits for building; until then today's movement numbers stand.
