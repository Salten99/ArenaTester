# Record the camera in first and third person, then react
Type: prototype
Branch: 7 Camera
Status: closed
Blocked by: none
Needs from other branches: none
Sources: E1-player.md 1.13; nothing has been played for 2.0 yet

## Question
Make a short recording in the arena test scene: third person idle, third person aiming a bow, staff and spell circle, first person, and the same with a horde close by. The user watches it and says which camera parts feel right (distance, shoulder, side, field of view, shake, aim pitch). Question: is this recording the right way to judge the camera before the grilling ticket?

## Facts it rests on
- aim_shoulder_offset 0.8, aim_fov 58, camera_side_deg 15, camera_kick 0.2 (combat_tuning.gd 624-656).
- The test scene is test_arena.tscn (CLAUDE.md).

## Resolution
Closed 2026-12-21 (D362), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The camera recording waits for building.
