# Code architecture and health: data formats for 2.0
Type: grilling
Branch: 29 Code architecture and health
Status: closed
Blocked by: Code architecture and health: unread data columns and tables
Needs from other branches: 04-02 save system and Quit (the save system's shape)
Sources: 00-state/L-paper-trail.md section 1.1 (save state "to be decided", branch 4); 00-state/B-code.md "Autoloads" (Meta, Run, GameData); 02-breadth.md row 29

## Question
Do the JSON data formats and the save formats stay as they are for 2.0, or does 2.0 change them? Two parts: (a) the `game/data/*.json` format (one file per kind, read through GameData), and (b) the save and profile files (`user://` profile, run save). The save design is open in branch 4; this ticket covers only the format and where the code reads it.
Keep as built: the JSON formats and the save and profile formats stay as they are.

## Facts it rests on
- Game data is `game/data/*.json`, edited directly; GameData loads them and runs a data check at start (CLAUDE.md; 00-state/B-code.md autoloads table).
- The save state for 2.0 is "to be decided" (00-state/L-paper-trail.md section 1.1).

## Resolution
Closed 2026-12-21 (D333). "Take all four". The JSON data formats and the save and profile formats stay as they are.
