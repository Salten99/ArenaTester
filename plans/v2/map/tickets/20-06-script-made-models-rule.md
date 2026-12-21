# Script-made models: which files count as generated
Type: grilling
Branch: 20 Art direction and style guide
Status: closed
Blocked by: 20-01 Art direction: earlier decisions
Needs from other branches: none
Sources: lane F sections 6, 8, 12 (question 8); ledger D23, D24; `mockups/sculta/scripts/` (68 `.sculta` sources)

## Question
The rule is fixed: no generated assets of any kind in the finished game (2c conflict ruling, the user, 2026-12-19). Which of these three groups count as generated (and so must be replaced in time), and which count as made by hand?
- A: The 1,092 `game/models/gen/` stand-ins (their generators are absent from this repo). Their replacement is 20-09.
- B: The 68 Sculta restyles in `mockups/sculta/new_glb/` (made from `.sculta` scripts).
- C: `game/models/own/` files that some tools built (`own/barb_berserker.glb`, `own/player_body.glb` from `make_player_body.py`; which other `own/` files are script-made is unchecked).

## Facts it rests on
- D23 (2026-12-19): "no script-generated assets in the finished game, for every kind of model."
- D24: today's generated models stay until each is replaced.
- Lane F section 6: `own/` files that come from scripts are not listed in `own/README.txt`.
- Sculta `.glb` outputs exist, but the compiler from `.sculta` is not in this repo (lane F section 8).

## Resolution
Closed 2026-12-21 (D265). "Take all four". All three groups count as generated and are replaced: the gen/ stand-ins, the 68 Sculta models, and the own/ files a script built (such as player_body.glb and barb_berserker.glb).
