# The name of the evil tribe settings file
Type: grilling
Branch: 17 Valley mode content
Status: closed
Blocked by: What tribes do in 2.0
Needs from other branches: none
Sources: 00-state/E2-world.md lines 15, 186 (evil_tribe.json name mismatch, open item 10); 00-state/L-paper-trail.md line 265 (C3)

## Question
data/evil_tribe.json holds the dark god's settings table (21 rows) and no tribe units. Keep as built: the file keeps its current name, data/evil_tribe.json. . Keep the file name, or rename the file to match its contents? If renamed, the new name is the user's to give (names are not invented by Claude).

## Facts it rests on
- The file has 21 settings rows, all with setting_id, and no unit rows (E2-world.md line 15).
- The name says tribe, but the content is the dark god's settings (E2-world.md line 15; C3 in L-paper-trail.md).
- The clock and diplomacy code reads this file (world/evil_tribe.gd lines 25-93; E2-world.md line 167).

## Resolution
Closed 2026-12-21 (D259). "Keep the name". data/evil_tribe.json keeps its name.
