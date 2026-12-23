# The pit and the Colosseum set pieces
Type: prototype
Branch: 18 Destruction and modular building
Status: closed
Blocked by: Structure file format
Needs from other branches: none
Sources: modular-destruction PLAN.md section 9 #7; plans/wayfinder/tickets/20-colosseum-breakables.md (old ticket 20: which parts are rebuilt from pieces, what goes in the pit); 00-state/L-paper-trail.md (ticket 20, branches 16 and 18)

## Question
Which Colosseum parts are rebuilt from pieces (podium wall, pillars, gates, props), and which new structures go in the pit (shrine, watchtower, barricades)? For each pit structure: where it stands, and what it is for (cover, crushing enemies, height). Prototype one breakable pillar and one set piece in the Test arena, then react to it.

## Facts it rests on
- Colosseum walls and seats do not break today; each ring is one body and one mesh built in code (PLAN section 2; endless_arena.gd `_ring_wall`).
- The plan's section 9 #7 gives no answer; it points to this ticket.
- Climbable walls, the chain's catch points and hazards depend on what can break (old ticket 20).

## Resolution
Closed 2026-12-21 (D397), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". The Colosseum set pieces and pit structures are decided when it is rebuilt, starting with one breakable pillar.
