# Progression and meta: starting options table
Type: grilling
Branch: 04 Progression and meta
Status: closed
Blocked by: Progression and meta: earlier decisions
Needs from other branches: none
Sources: 00-state/C-data.md section 4 and question Q5 (starting_options has no reader); meta.gd:3 comment; 00-state/C-data.md section 7 (the Fists question in the valley pick is in branch 9, not here)

## Question
Keep as built (first option): the starting_options table stays as it is today, with no code reader (option c is the delete).

The table starting_options.json (11 rows, 5 columns) has no code reader, and meta.gd line 3 says Meta keeps starting options. Choose one:
- (a) wire the table into the start screen as the source of starting options;
- (b) rebuild the table for 2.0 and wire it (the user's words for what the options are);
- (c) delete the table and the comment in meta.gd.

## Facts it rests on
- starting_options: 11 rows, 5 columns, no reader (C-data.md section 2 and section 4).
- The valley's starting weapon pick reads the weapons table instead (valley.gd and run_director.gd; trace unchecked, C-data.md section 4).
- Q5 in C-data: these tables describe old designs, or are features to rebuild.

## Resolution
Closed 2026-12-20 (D213). "Delete the table". starting_options.json (11 unread rows) and the meta.gd comment about it are deleted when the valley is built (D187).
