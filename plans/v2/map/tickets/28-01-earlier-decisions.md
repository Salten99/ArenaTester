# Asset production plan: earlier decisions
Type: grilling
Branch: 28 Asset production plan
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-decisions-ledger.md section 2 (D20, D22-D25, D28, D31, D32) and section 9; 01-brief.md "Who does what"; 02-breadth.md row 28

## Question
Go through each earlier decision that touches assets. For each one, keep, change or drop it:
Keep as built: D20 to D32 stand as recorded, and the 1,092 stand-ins in `gen/` stay until each is replaced.
- D20: 2.0 maps are built from modular pieces, with terrain destructible.
- D22: the map tool stays in the 2.0 plan.
- D23: no script-generated models in the finished game; the user makes modular pieces by hand; tools only place them.
- D24: today's generated models stay until each one is replaced; do not delete them unless asked.
- D25: Polyfork and free online models are allowed once licences are checked.
- D28: free animals from Quaternius (CC0) are allowed.
- D31: free assets lay the game out; the user replaces them with own models in `models/own/`.
- D32: never touch the user's own art (`game/models/own/`, its `fx/` and `world/` folders).
Overtaken and shown for reference only: D26 (generated art replaces free assets), D27 (KayKit weapons replace generated weapons), D29 (generated race weapon sets).

## Facts it rests on
- D20, D22-D25, D28, D31, D32 and the overtaken rows are in 00-decisions-ledger.md sections 2 and 9 (rows as cited there).
- The user's modelling time is the critical path (00-state/L-paper-trail.md, section 1.1, row "The user's modelling time").
- 1,208 `.glb` files exist: 1,092 in `gen/` (script-made stand-ins), 78 `free/`, 30 `own/`, 5 `kaykit/`, 3 `fx/` (00-state/F-art.md section 1).

## Resolution
Changed 2026-12-21 (D240): "delete all scripts and all generated models. when building the assets comes into play i will find from online free use sources or make them. i would like to use a lot of polyfork their style and animations work well". Generator scripts and generated models are deleted; Polyfork and free-use models or the user's own replace them.
Closed 2026-12-21 (D236). "Keep as built". Earlier asset decisions kept as built: D20, D22, D23, D24, D25, D28, D31, D32; the 1,092 stand-ins in gen/ stay until each is replaced; D26, D27, D29 stay overtaken.
