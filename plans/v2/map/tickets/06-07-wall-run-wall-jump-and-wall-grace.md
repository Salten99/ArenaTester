# Wall run, wall jump and wall grace
Type: grilling
Branch: 6 Movement and traversal
Status: closed
Blocked by: 06-02 Record a movement feel session to react to
Needs from other branches: 16-03 What each 2.0 map is for, and its size and layout (which levels have walls to run on)
Sources: E1-player.md 1.8

## Question
Keep as built (first option): wall run, wall jump and wall grace stay with today's numbers.

Keep, rework or rebuild wall run, wall jump and wall grace? Parts: wall run (speed, time, lift, gravity), wall jump (cooldown, up and push), wall grace (0.15 s).

## Facts it rests on
- wall_run_min_speed 5, wall_run_speed 14, wall_run_time 1.2, wall_run_lift 3, wall_run_gravity 0.2 (combat_tuning.gd 91-95).
- wall_jump_cooldown 0.3, wall_jump_up 12, wall_jump_push 7 (combat_tuning.gd 83-87). wall_grace 0.15 (combat_tuning.gd 210).
- Code: _wall_move (player.gd:629), _touch_wall (613).
- Wall appears in 6 test files (names not read).
- Not in the moveset sheet (no old ticket mentions it).

## Resolution
Closed 2026-12-21 (D358), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Wall run, wall jump and wall grace stay with today's numbers.
