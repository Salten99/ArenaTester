# Camera shake and kick
Type: grilling
Branch: 7 Camera
Status: closed
Blocked by: none
Needs from other branches: 23-10 Feedback kit: hit-stop, squash, shake and jolt (separate shake and jolt channels (the feedback kit decision)); 08-07 Hit-stop: keep, change or drop (hit-stop)
Sources: E1-player.md 1.13; L-paper-trail ticket 24 (feedback kit, branches 23 and 8); small-magic-overhaul brief (separate shake and jolt channels)

## Question
Keep as built (first option): shake and kick stay with today's values.

Which shake parts stay, change or go? Parts: light, heavy, explosion, player-hit shake; decay rate; maximum offset; camera kick. Also: do shake and jolt use separate channels? That is the feedback kit question owned by branch 23; this ticket only decides the camera side.

## Facts it rests on
- shake_light 0.16, shake_heavy 0.45, shake_explosion 0.25, shake_player_hit 0.3, shake_decay 2.2, shake_max_offset 0.35 (combat_tuning.gd 26-32). add_trauma (camera_rig.gd:98), kick (107).
- Small Magic brief asks for separate shake and jolt channels (L-paper-trail).

## Resolution
Closed 2026-12-21 (D365), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Camera shake and kick keep today's values.
