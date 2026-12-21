# The level planner: keep it, replace it, or retire it
Type: grilling
Branch: 16 Levels and maps
Status: closed
Blocked by: What each 2.0 map is for, and its size and layout
Needs from other branches: 32-06 Tools: the level planner + 18-22 Sketch tool and map tool: one editor plugin or two (the map tool's save format and the one-editor-plugin question)
Sources: 00-state/M-branches-tools.md line 84 and docs/level_planner.html (tool, 2026-11-22); 00-plan-for-the-plan.md Part 5.1 item 32 (tools); 00-state/L-paper-trail.md line 49 (level planner, branches 16 and 32)

## Question
docs/level_planner.html is a browser sheet with one set of labelled fields per arena level. The map tool (modular-destruction PLAN.md section 4.7) places terrain, structures, scatter and water and saves one map file. Which of these is true for 2.0?
- Keep as built: the level planner stays as it is today, a sheet with one set of fields per arena level, next to the map tool.
- The level planner stays as the place where level settings are written down, next to the map tool.
- The level planner's fields move into the map file, and the planner is retired.
- The level planner stays unchanged and the map tool reads only the terrain.

## Facts it rests on
- The planner saves each field on its own, and has tabs for each level (docs/level_planner.html, lines 1-12, unchecked against all fields).
- The map tool would save one map file: height grid, ground types, structures and scatter (PLAN.md section 4.7).
- The tools list in M-branches-tools.md is the source for what exists (M-branches-tools.md line 84).

## Resolution
Closed 2026-12-21 (D392), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The level planner stays as it is (D345).
