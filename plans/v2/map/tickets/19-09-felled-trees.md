# Felled trees: the scripted fall
Type: grilling
Branch: 19 Nature and environment
Status: closed
Blocked by: Terrain and plants: what stays
Needs from other branches: 21-06 Creature clip names and rigs (the tree's fall animation is a prop, not a rig)
Sources: modular-destruction PLAN.md section 7 (scripted fall, bounce, dust, log bodies, MultiMesh copy hidden); 00-state/E2-world.md line 140 (Cleave trees)

## Question
Do trees fall in 2.0? If yes, use the scripted fall from Small Magic: a hit or blast tips the tree over with an eased fall and a bounce, dust where it lands, then the trunk becomes one or two log bodies. A felled valley tree hides its MultiMesh copy and becomes a real node. Choose: scripted fall; the current Cleave split only; or a different fall. If the fall: how many log bodies, and how long they stay.

## Facts it rests on
- Cleave splits trees into two halves today, max 6 live halves (E2-world.md line 140; PLAN section 2).
- The scripted fall is a planned cheaper alternative to simulating a fall (PLAN section 7).
- Trees in the valley are MultiMesh copies by chunk (PLAN section 7).

## Resolution
Closed 2026-12-21 (D320). "Take all six". Trees fall in 2.0 with Small Magic's scripted fall: tip with an eased fall and bounce, dust where it lands, then one or two log bodies.
