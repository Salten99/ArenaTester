# Tools: the Blender helper scripts for the user's own models
Type: task
Branch: 32 Tools
Status: closed
Blocked by: none
Needs from other branches: 28-12 the route from Blender to Godot (the route from Blender to Godot)
Sources: 00-state/M-branches-tools.md section 4 (`make_player_body.py` needs `models/humanoid_base.glb`, unchecked); 00-state/F-art.md section 6 (`own/` built by tools, which files unchecked)

## Question
Check whether each helper script for the user's own models still runs: `make_player_body.py` (needs the user's base `models/humanoid_base.glb`), `make_rigged_player_body.py`, `render_turnaround.py`. Also list which `own/` files come from which script. Output is a yes or no for each and the missing files.

## Facts it rests on
- `make_player_body.py` uses the user's base file; whether it exists was not checked (00-state/M-branches-tools.md section 4).
- Which `own/` files came from which script is unchecked (00-state/F-art.md section 6).

## Resolution
Closed 2026-12-21 (D474), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all thirteen". Claude checks the Blender helper scripts at build start.
