# Movement and traversal: earlier decisions
Type: grilling
Branch: 6 Movement and traversal
Status: closed
Blocked by: none
Needs from other branches: none
Sources: brief (re-confirmed in each branch); 00-decisions-ledger.md rows D2, D53, D54, D58, D59, D60, D61, D74, D95, D104, D116; 00-state/E1-player.md sections 1 and 6

## Question
Keep as built (first option): each movement decision stays as the ledger says today.

These earlier decisions touch movement. For each one, keep, change or drop it:
- D2 (kept from the valley): Mount on X, Spyglass on Z, homing knife on V, bow/staff on C and the wheel.
- D53: jump crouches while held (tap bends the knees). Valley decision.
- D54: the mount keeps pace on foot; mount orders (hold X leaves, tap X calls back).
- D58: keys Q, E, Space twice (double jump), side button dash/dodge, R. Note the code uses Ctrl for dodge too.
- D59: dash is the dodge; it replaces the ember, frost and bolt dashes.
- D60: double jump fires once per airtime, no cooldown.
- D61: ride ultimates steered with WASD, attacks locked while riding.
- D74: Rogue roll into stealth (one signature move per class).
- D95: towers are climbs (a lever and a plank, no stairs).
- D104: mounts are in (valley).
- D116: a mount is 25% faster on roads (the 25% was Claude's suggestion inside the row).

## Facts it rests on
- Ledger rows as listed (00-decisions-ledger.md, sections 4 and 5). Status of each row is in the ledger; several are marked UNCLEAR or overtaken.
- D60 says "once per airtime" but the flag name in the old ticket does not exist in code (E1 section 1.3, not confirmed).

## Resolution
Closed 2026-12-20 (D171). "Keep as built": every row listed in the Question holds as the ledger says.
