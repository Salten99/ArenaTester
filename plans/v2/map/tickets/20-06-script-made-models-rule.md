# Script-made models: in or out of the no-generated-assets rule
Type: grilling
Branch: 20 Art direction and style guide
Status: open
Blocked by: 20-01 Art direction: earlier decisions
Needs from other branches: none
Sources: lane F sections 6, 8, 12 (question 8); ledger D23, D24; `mockups/sculta/scripts/` (68 `.sculta` sources)

## Question
The fixed rule says no script-generated assets in the finished game. Three groups are script-made. Which of them count as script-generated (and so must be replaced) and which count as hand-made?
- A: The 1,092 `game/models/gen/` stand-ins (their generators are absent from this repo). Their replacement is 20-09.
- B: The 68 Sculta restyles in `mockups/sculta/new_glb/` (made from `.sculta` scripts).
- C: `game/models/own/` files that some tools built (`own/barb_berserker.glb`, `own/player_body.glb` from `make_player_body.py`; which other `own/` files are script-made is unchecked).

## Facts it rests on
- D23 (2026-12-19): "no script-generated assets in the finished game, for every kind of model."
- D24: today's generated models stay until each is replaced.
- Lane F section 6: `own/` files that come from scripts are not listed in `own/README.txt`.
- Sculta `.glb` outputs exist, but the compiler from `.sculta` is not in this repo (lane F section 8).

## Resolution
(empty until closed)
