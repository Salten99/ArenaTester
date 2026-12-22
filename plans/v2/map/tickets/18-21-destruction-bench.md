# Destruction bench: measured budget
Type: task
Branch: 18 Destruction and modular building
Status: closed
Blocked by: none
Needs from other branches: 31: Performance budgets: the target machine (31-02); Performance budgets: a frame budget for each mode (31-03)
Sources: plans/wayfinder/tickets/17-destruction-bench.md (old ticket 17, open); 00-state/L-paper-trail.md (ticket 17, branches 31 and 18); plans/wayfinder/tickets/16-jolt-destruction-facts.md (no published numbers)

## Question
Build the bench scene: bring down a test structure of N pieces with 8 enemies fighting, and measure frame time at 1080p on the user's PC (the worst case: every piece released, 8 enemies ragdolling, a dig, a particle burst, the screen pass and grade on, a Cleave, and the sound voice and node count). Output: the largest counts of live pieces, debris, particles, ragdolls and voices that still hold 60 fps. Report worst frame and 95th percentile, and log what was created in each spike frame.

## Facts it rests on
- Headless evidence: a worst frame of 47 ms when 8 enemies spawn, 67 ms when spells hit 15 enemies (plans/wayfinder/tickets/17-destruction-bench.md, evidence table).
- No published Jolt body count at 60 fps exists (ticket 16).
- If 60 fps fails at the smallest size, the overhaul shrinks, not the budget (old ticket 17, council).

## Resolution
Closed 2026-12-21 (D402), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The destruction bench is built first when building starts.
