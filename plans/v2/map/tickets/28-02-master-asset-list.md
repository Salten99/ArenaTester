# Asset production plan: master asset list
Type: task
Branch: 28 Asset production plan
Status: closed
Blocked by: Asset production plan: earlier decisions
Needs from other branches: 20-04 Style guide: what it must fix (the chosen style guide); 16-03 What each 2.0 map is for, and its size and layout (the levels and map pieces each level needs); 18-15 Drawing and collision of pieces (the destruction piece list); 19-02 Terrain and plants: what stays (nature and plant models); 21-06 Creature clip names and rigs (characters, creatures and clip needs); 23-03 Placeholder effects: which are replaced first (effect needs); 24-04 Which events get a sound in 2.0 (sound effect list); 26-03 One look for every screen (prototype) (UI art)
Informs: 25-05 Where the music comes from (the master asset list can be decided before where the music comes from)
Sources: 01-brief.md "Who does what" (the plan must list every model, piece, texture and sound); 00-state/F-art.md sections 1, 6; 00-state/L-paper-trail.md section 1.1 (Sculta and Polyfork rows); 02-breadth.md row 28

## Question
Build the master list of every model, modular piece, texture and sound 2.0 needs, one row per asset, filled from the decisions the other branches make. Each row gets: name, kind, which branch needs it, its source today (gen, free, kaykit, own, fx, sound), and the status (keep, replace, new). The list is a draft until the style guide is approved. Nothing is decided here; the list only records what other branches decide.

## Facts it rests on
- Stand-in count: 1,092 of 1,208 `.glb` files are in `gen/` (00-state/F-art.md section 1).
- 18 names in `data/*.json` have no file on disk (all `shrine_*_god.glb` but one, `corruption_set.glb`, `villain_avatar.glb`); whether they load is unchecked (00-state/F-art.md section 1).
- 54 Kenney sounds are played from 5 places in code; spells, footsteps, crowd, destruction and UI are silent (Stage 2 question text for branch 24; not checked against code).
- The asset folders live in `game/models/` (00-state/F-art.md section 2).

## Resolution
Closed 2026-12-21 (D457), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all eleven". Claude builds the master asset list from the decisions when building starts.
