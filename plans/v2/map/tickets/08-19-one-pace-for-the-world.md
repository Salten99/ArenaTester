# One pace for the world: time control
Type: prototype
Branch: 8 Core combat
Status: closed
Blocked by: 08-02 Check which combat feel gaps are built, and whether the Cleave ring is gone
Needs from other branches: 18-19 Debris settling, freezing and fading (how slowed debris behaves)
Informs: 24-10 Does a sound change with size, charge and phase? (the world pace can be decided before which sounds follow it)
Sources: plans/wayfinder/tickets/15-pace-time-control.md (OPEN, council notes 2026-12-18); plans/small-magic-overhaul/03-council.md; L-paper-trail line 33 (tickets 15-36 open); found missing by the Stage 2b coverage check

## Question
Keep as built (first option): hit-stop and the Cleave aim slow-down stay as they are today, with no shared world pace.

Hit-stop, Cleave's aim and big blasts all slow or freeze the world while the player keeps moving. Does 2.0 have one shared "world pace" that every system follows, and if so, how does it work? Prototype first: Cleave's aim slow (the world to about 5% in 0.22 s) in the Test arena, then react to it. Then decide:
- Which slow-downs exist (hit-stop, Cleave aim, Cleave strike, big blasts) and how they combine.
- What keeps real time (the camera, aim, UI, the player's own sounds) and what follows the world (enemies, debris, timers, ambience).
- Keep, change or drop the council's design below.

## Facts it rests on
- Old ticket 15 is open; its council notes (2026-12-18) ask for a world clock with `world_delta` and `real_delta`, the physics step not slowed (debris slowed by scaling its speed, gravity and damping), and tests that the camera turns at pace 0, cooldowns and i-frames hold, and slowed pieces don't hang.
- Decided on 2026-12-18 (old ticket 15): sounds split into real-time (your cut, release, hit, UI) and paced (debris, enemies, ambience, pitched with the world). This is an earlier decision for the user to keep or change.
- 08-07 (hit-stop) and 08-10 (Cleave) both depend on how the pace works.

## Resolution
Closed 2026-12-21 (D371), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". No shared world pace for now; hit-stop and Cleave's slow-down stay separate.
