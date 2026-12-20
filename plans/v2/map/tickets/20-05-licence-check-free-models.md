# Licence and source of the free and KayKit models
Type: research
Branch: 20 Art direction and style guide
Status: closed
Blocked by: none
Needs from other branches: none
Sources: lane F sections 5, 9, 12 (question 2) and unchecked items 4, 5; ledger D25; `docs/wayfinder/tickets/12-animation-sources.md`; CREDITS.md (GodsGame)

## Question
For each model source the 2.0 game would ship, find its licence, the download source and the date, and whether a credit line is needed. Output is a table the user can read; nothing is changed in the repo by this ticket. Sources to check:
- `game/models/free/` animals and other non-animal files (no licence file on disk).
- KayKit weapons in `game/models/free/weapon_*`, `gear_*` (README names a script that is absent).
- `asset_library/human-throwing/` (no licence file).
- Polyfork picks: CC BY 4.0 or the Polyfork licence, per model (`mockups/sculta/polyfork/SOURCE.md`).
- KayKit (CC0) and Quaternius (CC0) are stated in the repo; the stated licence is checked only by the code comment for Quaternius.

## Facts it rests on
- No LICENSE or CREDITS file in `game/models/free/` (lane F section 5).
- Quaternius CC0 is stated only in `game/scripts/visual/model_registry.gd` line 10 (lane F section 5).
- Polyfork SOURCE.md: CC BY 4.0 with credit line, or the Polyfork licence (no credit, no resale).
- Polyfork catalogue: 4,303 models, licence per model unchecked (`mockups/polyfork_catalog/catalog.json`).

## Findings
Checked 2026-12-19. Full findings are in `plans/v2/map/tickets/28-06-licence-check-on-disk-sources.md` (Findings) and `28-07-licence-check-new-sources.md` (Findings). Short pointer:

- `game/models/free/` animals and dinosaurs: CC0 (Quaternius), per `GodsGame/CREDITS.md` and `GodsGame/asset_library/itch/quaternius-farm-animals/LICENSE.json` and `quaternius-dinosaurs/LICENSE.json`. No licence file in `ArenaGame`.
- KayKit weapons `free/weapon_*`, `gear_*`: CC0 per `GodsGame/CREDITS.md`; the weapons pack page could not be confirmed.
- `asset_library/human-throwing/`: licence **not found** (no file in the folder; its Downloads zip PDF has no licence text).
- Polyfork picks: CC BY 4.0 (credit "<name> by Polyfork, CC BY 4.0") or the Polyfork licence (no credit; no resale or re-upload), per `mockups/sculta/polyfork/SOURCE.md` and `https://polyfork.dev/licensing` (read 2026-12-19).
- KayKit Rig_Medium animations: CC0, "no attribution required" per `https://kaylousberg.itch.io/kaykit-character-animations`.

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.
(empty until closed) The licence table, with each source checked.
