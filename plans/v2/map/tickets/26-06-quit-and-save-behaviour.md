# Quit and save behaviour
Type: grilling
Branch: 26 UI, HUD and menus
Status: closed
Blocked by: Which screens 2.0 has
Needs from other branches: 04-02 save system and Quit (the 2.0 save system)
Sources: 00-state/D-modes.md section 6 question Q6; 00-state/D-modes.md section 3 (run save), section 4; 00-state/L-paper-trail.md (branch 4 save state, OPEN)

## Question
When the player quits, should the game save? Today:
- Start menu Quit and run director Quit do not save.
- Closing the window saves the valley run (its checkpoint from the last save).
- Save & quit in the valley HUD saves a checkpoint and returns to the director.
- Abandon deletes the save.
Choose for each exit: save, do not save, or ask first.
Keep as built: each exit does what it does today (listed above).

## Facts it rests on
- `start_menu.gd:37`: Quit calls `get_tree().quit` with no save step (D-modes section 6).
- `valley_hud.gd:205-214`: Save & quit and Abandon (D-modes section 3).
- Arena runs are not saved (`Run.end` returns early when inactive; D-modes section 1, item 3).

## Resolution
Closed 2026-12-21 (D309). "Take all six". Quit and save stay as D253: only closing the window saves a valley run.
