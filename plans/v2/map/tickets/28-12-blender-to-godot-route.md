# Asset production plan: the route from Blender to Godot
Type: grilling
Branch: 28 Asset production plan
Status: closed
Blocked by: Asset production plan: who makes each asset
Needs from other branches: none
Informs: 32-08 Tools: the Blender helper scripts for the user's own models (the route from Blender to Godot can be decided before which Blender scripts stay)
Sources: 00-plan-for-the-plan.md section 5.1 branch 28 ("the Blender-to-Godot route"); 00-state/M-branches-tools.md section 4 (Blender 5.2 present; `tools/blender/` scripts); 00-state/F-art.md section 6

## Question
For the models the user makes: which program does the user model in, which export format and settings go into Godot, and which of the Blender helper scripts (`make_player_body.py`, `make_rigged_player_body.py`, `render_turnaround.py`) are part of that route? Options are each route the user has used; the user names them.
Keep as built: the route as it stands today (Blender 5.2 with the helper scripts in `tools/blender/`).

## Facts it rests on
- Blender 5.2 is installed at `C:\Program Files\Blender Foundation\Blender 5.2` (00-state/M-branches-tools.md section 4).
- `make_player_body.py` rigs the user's base `models/humanoid_base.glb` to the game skeleton; the base file was not checked (00-state/M-branches-tools.md section 4).

## Resolution
Closed 2026-12-21 (D462), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all eleven". The Blender-to-Godot route stays as it is.
