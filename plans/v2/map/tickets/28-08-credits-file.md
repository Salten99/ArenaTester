# Asset production plan: where credits and licences are kept
Type: grilling
Branch: 28 Asset production plan
Status: closed
Blocked by: Asset production plan: licence check for models already on disk; Asset production plan: licence check for Polyfork picks and new sources
Needs from other branches: none
Sources: 00-state/L-paper-trail.md section 1.1 (row `CREDITS.md`: "Credits and licences", open, branch 35 (release) and 28); 00-state/F-art.md section 5 (no CREDITS file in the repo); 01-brief.md ("Release-standard work stays in: credits and licences, export, stability")

## Question
Where do the credits and licence texts live, and when is the file written? Options: a `CREDITS.md` in the repo written now and kept up to date as each asset is added, or written once at the end of 2.0. The release branch (35) is out of scope, so this ticket stands in for it.

## Facts it rests on
- No CREDITS file exists in the repo (00-state/F-art.md section 5).
- The PixelFX licence (MIT) is kept as `game/models/own/fx/PIXELFX_LICENSE.txt`, and Kenney licence files are in `game/sounds/kenney/` (00-state/F-art.md section 5).
- The brief keeps credits and licences in 2.0 (01-brief.md).

## Resolution
Closed 2026-12-21 (D272). "Take all four". A CREDITS.md file in the repo holds credits and licences, kept up to date as each free asset comes in.
