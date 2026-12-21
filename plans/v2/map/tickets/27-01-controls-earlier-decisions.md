# Controls and input: earlier decisions
Type: grilling
Branch: 27 Controls and input
Status: closed
Blocked by: none
Needs from other branches: none
Sources: ticket rule 1; 02-breadth.md branch 27 answer (Rework); 01-brief.md ("Windows; keyboard and mouse, and full gamepad support"); 00-state/K-ui-controls.md section 3; ledger D39 (O toggles retro); ledger D131 (Windows download first, UNCLEAR)

## Question
Go through each earlier decision about controls and keep, change or drop it:
Keep as built: the key map, rebinding through the Controls menu, and O for the retro look stay as they are today.
- Platform: Windows, keyboard and mouse, and full gamepad (Stage 1 round 2 answer R2-11; brief).
- The current key map (the 22 actions in `scripts/autoload/controls.gd`) stays; breadth answer says keep the input map.
- Rebinding through the Controls menu (saved to `user://controls.cfg`).
- D39: O toggles the retro look. Keep the key?
- D131 (2026-11-24): Windows download first for the demo. It is a research answer with no user line and is stale against D130 (UNCLEAR). Keep, or drop?

## Facts it rests on
- Keyboard and mouse only; no gamepad code exists (K-ui-controls.md section 1, 3).
- All actions are registered in code, not in `project.godot`; the file has no `[input]` section (K-ui-controls.md section 1).
- Rebinding exists; fixed keys cannot be taken (K-ui-controls.md section 1).

## Resolution
Closed 2026-12-21 (D235). "Keep; drop D131". Earlier controls decisions kept: Windows, keyboard and mouse plus full gamepad (R2-11); the 22-action key map; rebinding in the Controls menu; O toggles the retro look (D39). D131 is dropped.
