# Destruction and modular building: earlier decisions
Type: grilling
Branch: 18 Destruction and modular building
Status: closed
Blocked by: none
Needs from other branches: none
Sources: modular-destruction PLAN.md 'End goal' and section 9 #10, #11, #12; 00-decisions-ledger.md D20, D21, D22, D23, D85, D86, D134; 01-brief.md 'Scope in' and 'Scope out'; 02-breadth.md (18: Keep the plan); 00-state/L-paper-trail.md (fixed-point rows)

## Question
Go through each earlier decision that touches destruction. Keep, change or drop each. The destruction plan (d98ac82) is the base for this branch (breadth answer 18: Keep the plan).

Fixed points to re-confirm here:
- D20: whole maps built from modular pieces; environment and terrain destructible like Small Magic.
- D21: physics piece is a 0.5 m block showing 4 to 8 bricks; grid is 0.25 m.
- D22: the sketch tool and the map tool are both part of this plan and of 2.0 (map tool not split out).
- D23: no script-generated assets in the finished game; the user makes the modular pieces by hand; tools only place them.
- Support graph instead of joint forces (PLAN section 1; ticket 16 fact: Jolt joints report no reaction forces).
- Small Magic gate (D85, D86): Council XI gate dropped by the 2.0 brief, so the destruction plan's "Gate" line no longer holds. Confirm the drop.
- D134: the destructible Colosseum is part of the demo. The demo destination is stale (D130); confirm it is part of 2.0.

## Facts it rests on
- Breadth answer 18: "Keep the plan. The destruction plan is the branch's base; its open questions become tickets." (02-breadth.md)
- The brief drops the Council XI gate (01-brief.md "Consequence" under Scope out).
- Support graph chosen because Jolt joints do not report forces (ticket 16, closed; plans/wayfinder/tickets/16-jolt-destruction-facts.md "Joint forces").

## Resolution
Closed 2026-12-21 (D228). "Keep as built". Earlier destruction decisions kept as built: D20, D21, D22, D23, the support graph instead of joint forces, the Small Magic gate stays dropped, and the destructible Colosseum is part of 2.0.
