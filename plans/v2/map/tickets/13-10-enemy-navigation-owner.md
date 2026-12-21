# Enemies and AI: which branch owns enemy navigation
Type: grilling
Branch: 13 Enemies and AI
Status: closed
Blocked by: Enemies and AI: enemy pathing and movement
Needs from other branches: 18: Navigation rebuild after digging and rubble (18-23)
Sources: 03-council.md (Missing tickets: a navigation owner)

## Question
Which branch owns the enemy navigation work in 2.0: this branch (how enemies choose a route and move around rubble and dug ground), or branch 18 (when and how the walk data is rebuilt after digging and rubble)? The other branch links to the decision.

## Facts it rests on
- 13-09 asks how enemies route and move (map/tickets/13-09-enemy-pathing-and-movement.md).
- 18-23 asks when enemies re-path and how the walk data is rebuilt (map/tickets/18-23-navigation-rebuild.md).
- The two questions overlap; the council seats asked for one owner (03-council.md, Missing tickets).

## Resolution
Closed 2026-12-21 (D387), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Enemy route choice belongs to branch 13; rebuilding the walk data after rubble and digging belongs to branch 18.
