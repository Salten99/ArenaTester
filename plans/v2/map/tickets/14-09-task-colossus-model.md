# Colossus: check its model name resolves
Type: task
Branch: 14 Waves, encounters and bosses
Status: open
Blocked by: none
Needs from other branches: none
Sources: 00-state/G-animation.md section 10 and section 11 items 4 and 6; 00-state/E2-world.md section 2

## Question
Read-only check (no Godot run, no edits). Record in Resolution:
1. The Colossus row `monster_colossus` in `data/barbarians_beasts.json` (line 1003 per E2): its `model_file` value and its rig value.
2. Whether that model file exists under `game/models/` (G says no file is named `monster_colossus*`; the only colossus model found is `gen/unit_angel_marble_colossus.glb`). Say how the model is resolved, if it is, through the data tables.
3. What the game shows if the file does not resolve (for example a fallback model, or nothing). Read the model loading code path for enemies.
4. Grep `game/tests` for `colossus` and list the tests found (E2 section 2 says test_arena spawns it at `test_arena.gd:86`).

## Facts it rests on
- `COLOSSUS := "monster_colossus"` at `endless_arena.gd:33`; the comment calls it a stand-in model (G section 10).
- The Colossus is in the Medieval Castle setting only (`endless_arena.gd:77`) (E2 section 2).
- The only colossus model file is `gen/unit_angel_marble_colossus.glb`, a generated model (G section 10).

## Resolution
(empty until closed; the resolution path and the fallback go here)
