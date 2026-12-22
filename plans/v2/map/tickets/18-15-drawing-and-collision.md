# Drawing and collision of pieces
Type: grilling
Branch: 18 Destruction and modular building
Status: closed
Blocked by: Support graph and course patterns
Needs from other branches: 31-03 Performance budgets: a frame budget for each mode (the piece count and draw budget)
Sources: plans/wayfinder/tickets/18-structure-format.md (drawing: one MultiMesh per material?; collision: one box per piece?); plans/wayfinder/tickets/16-jolt-destruction-facts.md (MultiMesh vs nodes); plans/wayfinder/tickets/17-destruction-bench.md

## Question
How are pieces drawn and how do they collide?
- Drawing: one MultiMesh per material, or nodes for each piece?
- Collision: one box per piece, or one body per structure?
Both choices are measured in the destruction bench (ticket "Destruction bench: measured budget") before one is picked.

## Facts it rests on
- MultiMesh draws thousands of instances in one call, but culling is all-or-nothing (ticket 16, Answer "Bodies and sleep").
- No published benchmark gives Jolt body counts at 60 fps; the number must be measured (ticket 16, caveat).
- Each released piece is a Jolt body with a MultiMesh for its visuals is the research's recommendation, unverified (ticket 16).

## Resolution
Closed 2026-12-21 (D398), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Starting guess: one MultiMesh per material and one box per piece, confirmed by the bench.
