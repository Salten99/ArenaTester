# Record a hit in a horde to judge the hit-stop freeze
Type: prototype
Branch: 8 Core combat
Status: closed
Blocked by: none
Needs from other branches: 13-05 Crowd touch limit: how many can reach you (horde size in the test scene)
Sources: E1-player.md 2.6; L-paper-trail ticket 22 (whether a 0.1 s freeze reads as lag in a horde)

## Question
Record the arena test scene with a horde of 40 enemies and the player doing light hits, heavies and a cleave, with the hit-stop values as they are now, and once with them off. Does the user think the freeze reads as lag? Is this recording enough for the hit-stop grilling ticket?

## Facts it rests on
- hitstop_light 0.055, hitstop_heavy 0.12, hitstop_time_scale 0.05, hitstop_enabled (combat_tuning.gd 8-12, 631). finisher_slow_time 0.25, finisher_slow_scale 0.25 (T:16-17). cleave_freeze 0.1 (T:173).
- Hit-stop code is in scripts/autoload/combat.gd (242 lines); the file hit_stop.gd does not exist (E1 2.6).
- Performance: 40 enemies about 2.5 ms headless (CLAUDE and branch 31 inputs).

## Resolution
Closed 2026-12-21 (D367), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The hit-stop recording waits for building.
