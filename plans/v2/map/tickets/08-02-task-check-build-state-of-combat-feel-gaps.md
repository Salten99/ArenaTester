# Check which combat feel gaps are built, and whether the Cleave ring is gone
Type: task
Branch: 8 Core combat
Status: open
Blocked by: none
Needs from other branches: none
Sources: L-paper-trail ticket 05 (build state unchecked; four gaps); ticket 22 (Cleave ring dropped); E1-player.md 2.4 (ring code unchecked)

## Question
Task (AFK): for each of the four combat feel gaps from ticket 05 (1 move freely, 2 hit harder, 3 lunge into hits, 4 elemental hits on every weapon), say in code whether it is built, partly built or missing, with file and line. Also check whether cleave.gd (235 lines) still has the ring code that council 2026-12-18 dropped, and list the cleave_* values in use. The user uses this list in the grilling tickets below.

## Facts it rests on
- Ticket 05 lists the four gaps as the build order (L-paper-trail ticket 05, OPEN, build state unchecked).
- cleave.gd exists; cleave_released() at player.gd:985 (E1 2.4).
- element_hit_share 0.3 (combat_tuning.gd:205) suggests gap 4 is partly built (E1 2.12, unchecked).

## Resolution
(empty until closed)
