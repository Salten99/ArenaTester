# Code architecture and health: the "from Pantheon Valley" sections
Type: grilling
Branch: 29 Code architecture and health
Status: closed
Blocked by: Code architecture and health: earlier decisions
Needs from other branches: 17-04 Which of the 11 valley regions stay in 2.0 (which valley systems 2.0 keeps); 03-02 which modes stay and what happens to the rest (the modes that stay)
Sources: 00-state/B-code.md summary item 3 and "Per-folder tables" (Marker column); 00-state/M-branches-tools.md; 02-breadth.md row 29 ("merge the valley sections")

## Question
Seventeen scripts carry a `# ---- from Pantheon Valley (2026-12-18)` marker. For each marked section, choose: merge it into the shared code (and delete the marker), keep it as a separate section, or drop it. The largest are in `hud.gd` (271 lines), `combat_tuning.gd` (399), `enemy.gd` (387), `breakable.gd` (194) and `run.gd` (192). Question: does the merge happen per script or for all at once?
Keep as built: the sections stay separate, with their markers.

## Facts it rests on
- Seventeen scripts have the marker; the marked sections total about 2,230 lines (00-state/B-code.md summary item 3).
- The valley merge is where most open merge damage came from (00-state/N-bugs.md Notes).

## Resolution
Closed 2026-12-21 (D332). "Take all four". The 17 'from Pantheon Valley' code sections are merged into the shared code when each system is built (D191).
