# Asset production plan: master asset list
Type: task
Branch: 28 Asset production plan
Status: open
Blocked by: Asset production plan: earlier decisions
Needs from other branches: 20: the chosen style guide (the list cannot name a look until it exists); 16: the levels and map pieces each level needs; 18: the destruction piece list; 19: nature and plant models; 21: characters, creatures and clip needs; 23: effect needs; 24: sound effect list; 25: music list; 26: UI art
Sources: 01-brief.md "Who does what" (the plan must list every model, piece, texture and sound); 00-state/F-art.md sections 1, 6; 00-state/L-paper-trail.md section 1.1 (Sculta and Polyfork rows); 02-breadth.md row 28

## Question
Build the master list of every model, modular piece, texture and sound 2.0 needs, one row per asset, filled from the decisions the other branches make. Each row gets: name, kind, which branch needs it, its source today (gen, free, kaykit, own, fx, sound), and the status (keep, replace, new). The list is a draft until the style guide is approved. Nothing is decided here; the list only records what other branches decide.

## Facts it rests on
- Stand-in count: 1,092 of 1,208 `.glb` files are in `gen/` (00-state/F-art.md section 1).
- 18 names in `data/*.json` have no file on disk (all `shrine_*_god.glb` but one, `corruption_set.glb`, `villain_avatar.glb`); whether they load is unchecked (00-state/F-art.md section 1).
- 54 Kenney sounds are played from 5 places in code; spells, footsteps, crowd, destruction and UI are silent (Stage 2 question text for branch 24; not checked against code).
- The asset folders live in `game/models/` (00-state/F-art.md section 2).

## Resolution
(empty until closed)
