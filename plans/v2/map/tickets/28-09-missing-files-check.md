# Asset production plan: check the missing model and data files
Type: task
Branch: 28 Asset production plan
Status: open
Blocked by: none
Needs from other branches: none
Sources: 00-state/F-art.md sections 1, 6 and 11 (unchecked list); 00-state/L-paper-trail.md section 5 (gaps: `MAGIC_ANIMATIONS.md`, the generator scripts)

## Question
For each name the code or data loads and that has no file on disk, check whether it is loaded at runtime, and list it with its owner branch. Known cases: the 18 names with no file, the UAL folders, the generator scripts named in `game/models/README.md`, and `tools/sculta/` outputs compiled outside this repo. Output: a list, not a decision.

## Facts it rests on
- 18 names in `data/*.json` have no file on disk; whether they load is unchecked (00-state/F-art.md section 1).
- The game loads 16 `.glb` paths directly from code (00-state/F-art.md section 1).
- The generator scripts (`make_characters.py` and others) are not in this repo (00-state/F-art.md section 6).

## Resolution
(empty until closed)
