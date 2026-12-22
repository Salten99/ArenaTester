# Characters, creatures and animation: earlier decisions
Type: grilling
Branch: 21 Characters, creatures and animation
Status: closed
Blocked by: none
Needs from other branches: none
Sources: TICKET-RULES rule 1; ledger D28, D32, D74, D102, D113, D115; ticket 08 resolution (2026-11-24)

## Question
Each earlier decision in this branch, with its date. For each: keep, change or drop.
- D28 Free animals from Quaternius (CC0) are back as an exception to generated art (2026-10-31). Keep?
- D32 Never touch the user's own art in `game/models/own/` (rule). Keep?
- D74 Each class has one signature move: Barbarian shoulder charge, Rogue roll into stealth, Guardian parry on dodge, Lancer lunge (2026-11-16). Keep? These are moves for branch 9; their clips are settled here.
- D102 Same four classes for every race; only the models change (2026-11-17). Keep?
- D113 Each region has its own animals, a monster and myths (2026-11-03). Keep?
- D115 Giant animals are mini bosses, about one pack in six (2026-11-03). Keep?
- Ticket 08 (2026-11-24): the four element avatars share the user's `player_body.glb` on the Rig_Medium skeleton, with a `body_<god>.glb` slot not yet built. Keep? (Branch 12 also asks this.)

## Facts it rests on
- Ledger rows: `plans/v2/00-decisions-ledger.md` section 2, 3 and 4.
- Ticket 08 resolution: `plans/wayfinder/tickets/08-elemental-avatars.md`.

## Resolution
Closed 2026-12-21 (D230). "Keep as built". Earlier character decisions kept as built: D28, D32, D113, D115, and the gods' avatars share player_body.glb with a body_<god> slot; D74 and D102 stay overtaken by D204.
