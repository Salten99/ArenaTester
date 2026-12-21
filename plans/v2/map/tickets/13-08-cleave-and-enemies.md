# Cleave and enemies: can an enemy be cut
Type: grilling
Branch: 13 Enemies and AI
Status: closed
Blocked by: Enemies and AI: earlier decisions
Needs from other branches: 08-10 Cleave: keep the freeze and clip-plane split, rebuild the ring question (Cleave's rules as a whole)
Sources: L-paper-trail.md section 2.1 (old ticket 23 "cutting enemies", open, blocked by 22); 00-state/E2-world.md section 5 (`cleave.gd` header lines 3-8); 00-decisions-ledger.md D55

## Question
When Cleave's line passes through an enemy, what happens to that enemy? The choices are: Keep as built: what Cleave does to an enemy in the code today (not checked here); the enemy is cut in two (as props, trees and rocks are); the enemy is hit like any other hit; the enemy is launched; or other.

## Facts it rests on
- `scripts/combat/cleave.gd` (235 lines) cuts props, trees and rocks in two along a line. Its header says it also hits enemies on the line (E2 section 5, header lines 3-8).
- Live halves are capped at 6 (E2 section 5, from the destruction plan).
- Old ticket 23 asks this exact question and is still open (L-paper-trail section 2.1).
- D55: heavy attacks launch enemies (ledger D55).

## Resolution
Closed 2026-12-21 (D386), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all ten". Cleave does to enemies what the code does today; Claude checks it when Cleave is built.
