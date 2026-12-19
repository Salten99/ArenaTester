# Check the camera's starting view before deciding the default
Type: task
Branch: 7 Camera
Status: open
Blocked by: none
Needs from other branches: none
Sources: E1-player.md 1.13 (default view UNCHECKED; ledger D51 says the arena opens in first person)

## Question
Task (AFK): read the rest of camera_rig.gd _ready (lines after 30-35) and the arena scene setup, and report what view the arena starts in (first or third person) and what the T key does at lines 60-61. Also list every place that sets first_person. The user then decides the default in 07-03.

## Facts it rests on
- first_person default is false at camera_rig.gd:30 (E1 1.13). The rest of _ready was not read.
- The T key toggles first person (camera_rig.gd:60-61).
- Ledger D51 says the arena opens in first person (UNCLEAR for 2.0).

## Resolution
(empty until closed)
