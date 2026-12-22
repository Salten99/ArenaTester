# World verbs spells call
Type: grilling
Branch: 18 Destruction and modular building
Status: closed
Blocked by: Cascade when a support breaks
Needs from other branches: 08-19 One pace for the world: time control (the world clock and pace (debris runs on world time))
Informs: 10-06 Dune Keeper's spells on the new systems (the world verbs can be decided before the spell list that uses them)
Informs: 10-05 Lord of Beasts' spells on the new systems (the world verbs can be decided before the spell list that uses them)
Informs: 10-04 Storm Caller's spells on the new systems (the world verbs can be decided before the spell list that uses them)
Informs: 10-03 Warden of Winter's spells on the new systems (the world verbs can be decided before the spell list that uses them)
Informs: 10-02 Lord of the Forge's spells on the new systems (the world verbs can be decided before the spell list that uses them)
Sources: plans/wayfinder/tickets/21-world-verbs.md (old ticket 21); modular-destruction PLAN.md section 1 point 6 and section 3; 03-council (one master budget)

## Question
Define the one API spells use to touch the world: blast, fling, heave, hang, cleave, orbit (black hole), twist (tornado). For each verb: its parameters, what it does to pieces, enemies, props, ground and fire, and its caps. Decide how Breakable, Vfx.chunk and Throwable debris fold into it, so one budget counts every piece.

## Facts it rests on
- Every spell calls the same few world actions (PLAN section 1 point 6).
- Council: Breakable, Vfx.chunk and Throwable debris all fold into the verbs and draw from one master budget (plans/wayfinder/tickets/21-world-verbs.md, council).
- Rubble sound is one emitter per structure, keyed on impact energy (same ticket, council).

## Resolution
Closed 2026-12-21 (D401), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Spells touch the world through seven verbs: blast, fling, heave, hang, cleave, orbit, twist; parameters are detailed when spells are built.
