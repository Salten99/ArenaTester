# Support graph and course patterns
Type: grilling
Branch: 18 Destruction and modular building
Status: open
Blocked by: Structure file format
Needs from other branches: none
Sources: docs/wayfinder/tickets/18-structure-format.md (course and offset patterns, support graph detection, ground); modular-destruction PLAN.md section 5.2; docs/wayfinder/tickets/16-jolt-destruction-facts.md

## Question
How is the support graph found, and how are the blocks laid out?
- Two blocks are joined when their faces touch within what tolerance (for example, 0.01 m)?
- What counts as ground: the floor under the bottom row only, or any floor contact?
- Which course and offset pattern makes a wall look built, not stacked (the brick bond)?

## Facts it rests on
- The support graph is our own code, not Jolt joints (ticket 16; PLAN section 1).
- The graph runs on events (a piece removed or dug under), never every tick (old ticket 18, council notes).
- The plan's block size is 0.5 m on a 0.25 m grid (PLAN section 9 #10, decided).

## Resolution
(empty until closed)
