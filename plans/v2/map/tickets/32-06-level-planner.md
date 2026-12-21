# Tools: the level planner
Type: grilling
Branch: 32 Tools
Status: closed
Blocked by: Tools: which tools 2.0 keeps
Needs from other branches: 16-04 Which map is the first built fully from pieces (how levels are built from modular pieces)
Sources: 00-state/M-branches-tools.md section 4 (`docs/level_planner.html`); 02-breadth.md row 16 ("Maps rebuilt ... with the map tool")

## Question
What does the level planner do in 2.0? Keep as built: the planner stays as it is, one HTML page with level tabs. Choices: keep it as it is, fold its level data into the map tool, or retire it. The user chooses.

## Facts it rests on
- The planner is one HTML page with level tabs and saves each field on its own; it loads a web font from the internet (00-state/M-branches-tools.md section 4).
- Whether its level data matches the game's format is unchecked (00-state/M-branches-tools.md section 4).

## Resolution
Closed 2026-12-21 (D472), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all thirteen". The level planner stays (D392).
