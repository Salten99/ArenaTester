# Slide: which time stays
Type: grilling
Branch: 6 Movement and traversal
Status: closed
Blocked by: 06-02 Record a movement feel session to react to
Needs from other branches: none
Sources: E1-player.md 1.7 (contradiction 5); L-paper-trail (slide is movement, branch 6)

## Question
Keep as built (first option): slide stays with slide_duration 0.6 (combat_tuning.gd:74).

Slide stays, changes or goes? If it stays, which duration is used: slide_duration 0.6 (combat_tuning.gd:74) or slide_time 0.4 (combat_tuning.gd:454)? The user picks one.

## Facts it rests on
- slide_speed_gain 3.3, slide_jump_speed_gain 2.0, slide_duration 0.6, slide_duration_sprint 1.5, slide_friction 4.0, slide_camera_offset -0.6 (combat_tuning.gd 71-111).
- Two slide time values exist: slide_duration (T:74) and slide_time (T:454). Which one code reads is unchecked (E1 1.7).
- Slide is held side button 300 ms (player_input.gd:25-41).
- Slide appears in 8 test files (names not read).

## Resolution
Closed 2026-12-21 (D357), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Slide stays at 0.6 s.
