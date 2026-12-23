# Asset production plan: check the missing model and data files
Type: task
Branch: 28 Asset production plan
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/F-art.md sections 1, 6 and 11 (unchecked list); 00-state/L-paper-trail.md section 5 (gaps: `docs/archive/MAGIC_ANIMATIONS.md`, the generator scripts)

## Question
For each name the code or data loads and that has no file on disk, check whether it is loaded at runtime, and list it with its owner branch. Known cases: the 18 names with no file, the UAL folders, the generator scripts named in `game/models/README.md`, and `tools/sculta/` outputs compiled outside this repo. Output: a list, not a decision.

## Facts it rests on
- 18 names in `data/*.json` have no file on disk; whether they load is unchecked (00-state/F-art.md section 1).
- The game loads 16 `.glb` paths directly from code (00-state/F-art.md section 1).
- The generator scripts (`make_characters.py` and others) are not in this repo (00-state/F-art.md section 6).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.

## Findings
Checked 2026-12-19 by grep and listing; no game run.

**A. The 18 data names with no file: none is loaded at runtime.**
- Where they sit: `shrine_*_god.glb` x16 in `data/gods.json` key `shrine_model_file` (e.g. `gods.json:18`), `shrine_void.glb` at `data/evil_tribe.json:104`, `corruption_set.glb` at `:99`, `villain_avatar.glb` at `:94`.
- No `.gd` file in `game/scripts` or `game/tests` reads `shrine_model_file`, `void_shrine_model_file`, `corruption_set_file` or `villain_avatar`. `model_registry.gd` reads only `player_model_file`, `weapon_model_file`, `model_file` (lines 119-232); `art_checklist.gd:123-130` reads the same keys. The gods table is read for ids and elements only (`run.gd:100`, `arena_menu.gd:32`, `data_check.gd`).
- Owner branch: the 16 gods rows are the shelved gods (out of 2.0 scope); the three `evil_tribe` rows are valley/Pantheon content. Suggested owner = the data/asset cleanup of branch 28 (list only; not a decision).
- Not a missing file: `unit_macaque_shrine_maiden.glb` exists (`game/models/gen/`).

**B. UAL folders**
- `asset_library/itch/quaternius-ual1` and `-ual2` are not in this repo; they do exist in Pantheon Valley (`C:\Users\samue\Desktop\GodsGame\asset_library\itch\quaternius-ual1`, `-ual2`).
- Used only by `game/dev/retarget_ual.gd:4-12` (tool run, output `models/quaternius/ual_rig_medium.res`) and its path in `tools/run_tests.py`. The output `.res` is in the repo (`game/models/quaternius/ual_rig_medium.res`). Nothing in `game/scripts` loads `ual_rig_medium.res`; runtime loads `models/human/throws_rig_medium.res` (`character_model.gd:1235`). So the UAL source packs are not needed at runtime. Owner: animation branch.

**C. Generator scripts named in `game/models/README.md` (lines 3-6)**
- `make_characters.py`, `make_weapons.py`, `make_creatures.py`, `make_trees.py`, `make_props.py`, `make_free_animals.py`, `make_pack_animals.py`, `make_kaykit_weapons.py` are not in this repo. `make_weapons.py` is in Pantheon Valley `tools/blender/` (checked by listing); the others were seen in the same listing except as noted unchecked. Build-time only; no runtime load. Owner: asset production plan (28).

**D. `tools/sculta/` outputs**
- `tools/sculta/` has `render_glbs.py`, `fit_polyfork.py`, `review2.py`, `review3.py`, `amphora*.sculta`. No `.sculta` to `.glb` compiler. The 68 outputs are in `mockups/sculta/new_glb/` (not under `game/`), so they are not loaded by the game as they stand. Where they were compiled is still unchecked. Owner: asset production plan (28).

**E. `docs/archive/MAGIC_ANIMATIONS.md`**
- Not in the ArenaGame repo; a name search of GodsGame found no file of that name either. Mentioned only in plan files (`00-plan-for-the-plan.md`, `00-sources.md`, `L-paper-trail.md:48,210`, `02-coverage.md`). Not loaded by any code.
