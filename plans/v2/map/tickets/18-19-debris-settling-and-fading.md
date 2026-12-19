# Debris settling, freezing and fading
Type: grilling
Branch: 18 Destruction and modular building
Status: open
Blocked by: Debris collision layers
Needs from other branches: none (the debris and rubble caps, merged from 31-11, are asked in this ticket)
Sources: docs/wayfinder/tickets/19-breaking-rules.md (when pieces settle and freeze, when rubble fades, the caps); modular-destruction PLAN.md section 5.5 (one budget)

## Question
When do loose pieces settle and freeze again? When does small rubble fade, and after how long? What is the one rubble cap, and what happens when it is full (oldest fades first, or nothing new spawns)?

Also: which caps does 2.0 set for debris and rubble pieces, and at what numbers? The user gives each cap number (asked here, merged from 31-11).
## Facts it rests on
- Today breakable props fly, lie 5 s, then shrink away (PLAN section 2; breakable.gd PIECES_LAST 5.0).
- Freezing: FREEZE_MODE_STATIC does not collide with bodies on its path (ticket 16, "Freeze modes").
- The council asks for one rubble cap with a fade rule (ticket 19, council).

## Resolution
(empty until closed)
