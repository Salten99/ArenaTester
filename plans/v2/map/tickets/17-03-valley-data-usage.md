# Which valley data rows are read at runtime
Type: task
Branch: 17 Valley mode content
Status: open
Blocked by: none
Needs from other branches: none
Sources: 00-state/C-data.md lines 10, 30, 94, 100, 124, 131 (tables with no reader); 00-state/E2-world.md lines 111, 155-159, 277, 290 (valley data counts and unchecked placements); 02-breadth.md (17: "cut what stays unused")

## Question
For each valley table, find which code reads it at runtime, and which rows are placed or used in a play session. Tables to check, with row counts from the data:
- valley_regions.json (11 rows)
- encounters.json (14 rows)
- champions.json (20 rows)
- barbarian_camps.json (4 rows)
- home_base_buildings.json (9 rows)
- tribe_members.json (80 rows)
- evil_tribe.json (21 settings rows, no unit rows)
- starting_options.json (11 rows)
- mounts (20 rows)
Report: table, reader (file and line), rows used at runtime, rows never used. Do not change anything.

## Facts it rests on
- barbarian_camps, home_base_buildings and starting_options have no code reader at all (C-data.md lines 10, 94).
- home_base_buildings "describes an old design", and barbarian_camps "may be an unbuilt feature" (C-data.md lines 100, 131).
- Which villager rows are placed in villages at runtime is unchecked (E2-world.md line 277).

## Resolution
(empty until closed)
