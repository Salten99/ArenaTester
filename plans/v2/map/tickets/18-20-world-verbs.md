# World verbs spells call
Type: grilling
Branch: 18 Destruction and modular building
Status: open
Blocked by: Cascade when a support breaks
Needs from other branches: 10: the spell list the verbs serve (blast, fling, heave, hang, cleave, orbit, twist); 08: the world clock and pace (debris runs on world time)
Sources: docs/wayfinder/tickets/21-world-verbs.md (old ticket 21); modular-destruction PLAN.md section 1 point 6 and section 3; 03-council (one master budget)

## Question
Define the one API spells use to touch the world: blast, fling, heave, hang, cleave, orbit (black hole), twist (tornado). For each verb: its parameters, what it does to pieces, enemies, props, ground and fire, and its caps. Decide how Breakable, Vfx.chunk and Throwable debris fold into it, so one budget counts every piece.

## Facts it rests on
- Every spell calls the same few world actions (PLAN section 1 point 6).
- Council: Breakable, Vfx.chunk and Throwable debris all fold into the verbs and draw from one master budget (docs/wayfinder/tickets/21-world-verbs.md, council).
- Rubble sound is one emitter per structure, keyed on impact energy (same ticket, council).

## Resolution
(empty until closed)
