# Enemy data columns: check what reads them
Type: task
Branch: 13 Enemies and AI
Status: open
Blocked by: none
Needs from other branches: none
Sources: 00-state/E2-world.md section 1 and section 7 item 7; 00-state/C-data.md section 3 and section 9 ("unchecked" list)

## Question
Read-only check (no Godot run, no edits). Record in Resolution:
1. Does any code read the `behavior` column of the unit rows (in `barbarians_beasts.json` and `army_units.json`)? Grep the scripts for the column name, including quoted and computed keys.
2. Do any reads reach `group_size_min` and `group_size_max`, by literal or by a computed key? (C-data lists them as having no literal reader, unchecked for computed keys.) Check `scripts/arena/wave_director.gd`, `enemy.gd` and `crowd_director.gd`.
3. Count the rows in each `role` value across both tables, and list the role values found.

## Facts it rests on
- The `behavior` column is text and is unread for the one row checked (E2 section 1: "barb_raider" row). (E2 section 1)
- `group_size_min` and `group_size_max` have no literal reader in code (C-data section 3).
- Unit rows each carry a `role` column (E2 section 1).

## Resolution
(empty until closed; the table of role values and the readers go here)
