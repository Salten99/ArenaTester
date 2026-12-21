# Tools: the generator tools
Type: grilling
Branch: 32 Tools
Status: closed
Blocked by: none
Needs from other branches: 28-05 order for replacing stand-in models (which stand-in models are replaced, and in what order)
Sources: 00-state/M-branches-tools.md section 4 (`tools/build_monster.py`, `tools/build_model.py`, `tools/blender/make_arena_monster.py`, `tools/blender/arena_monsters/`, `tools/blender/arena_props/`); 02-breadth.md row 32 ("retire generator tools"); 00-decisions-ledger.md D23, D24

## Question
Which generator tools are retired, and when? The breadth answer says retire them. The lane lists them: `build_monster.py`, `build_model.py`, `make_arena_monster.py`, about 9 files in `arena_monsters/`, about 20 files in `arena_props/`. Under D24 the scripts stay until the models they made are replaced. Choices: move them to an archive folder when their models are replaced, delete them at once, or keep them until 2.0 ends. The user chooses per group.
Keep as built: the tools stay where they are until the models they made are replaced (D24).

## Facts it rests on
- Generator scripts in this repo: `tools/blender/arena_monsters/` (9 or 10 files) and `tools/blender/arena_props/` (about 20) (00-state/M-branches-tools.md section 4; 00-state/F-art.md section 6).
- D24: do not delete unless asked.
- The `gear_*` weapons were replaced by Polyfork picks (M-branches-tools section 4).

## Resolution
Closed 2026-12-21 (D471), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all thirteen". The generator tools are deleted at build start (D240).
