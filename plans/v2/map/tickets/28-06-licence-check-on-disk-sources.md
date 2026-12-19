# Asset production plan: licence check for models already on disk
Type: research
Branch: 28 Asset production plan
Status: open
Blocked by: none
Needs from other branches: none
Sources: 00-state/F-art.md section 5 (rows KayKit weapons, free/ non-animal files, human-throwing pack, UAL); 00-state/L-paper-trail.md section 1.1 (credits and licence rows); 00-decisions-ledger.md D25 (licence check per model, unchecked)

## Question
For each model source already in the repo whose licence is unchecked or missing, find the source, the licence and the credit wording, and report them. The question this settles: can each one stay in the 2.0 game? Sources to check: `game/models/free/` (non-animal files, the 14 KayKit weapon files), `asset_library/human-throwing/` (no licence file), and the Quaternius UAL packs (folders missing from this repo).

## Facts it rests on
- KayKit (CC0) and Quaternius animals (CC0, stated in a code comment only) are the two sources with a stated licence (00-state/F-art.md section 5).
- No LICENSE or CREDITS file exists in `game/models/free/` (00-state/F-art.md section 5).
- `asset_library/` holds only `human-throwing/`; the UAL folders named by `retarget_ual.gd` are not in this repo (00-state/F-art.md section 5).

## Resolution
(empty until closed)
