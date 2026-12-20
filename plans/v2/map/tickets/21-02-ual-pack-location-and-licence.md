# Where the UAL animation packs are, and their licence
Type: research
Branch: 21 Characters, creatures and animation
Status: closed
Blocked by: none
Needs from other branches: none
Sources: lane G sections 1, 4, 12 (question 3), unchecked item 9; lane F section 5; `docs/wayfinder/tickets/12-animation-sources.md`

## Question
The UAL source packs (Quaternius Universal Animation Library 1 and 2) are named in the retarget tools, but the folders `asset_library/itch/quaternius-ual1` and `-ual2` are not in this repo. Find: (a) whether they exist in Pantheon Valley or elsewhere on this PC, (b) the licence stated on the pack page and its date, (c) whether the clip names in `game/tests/retarget_ual.gd` match the pack's clip list. Nothing is downloaded by this ticket; the user is asked before any download (download rule).

## Facts it rests on
- The packs are absent from `asset_library/` here (lane G section 1; `asset_library/` holds only `human-throwing/`).
- The baked `game/models/quaternius/ual_rig_medium.res` exists and is loaded only by tests (lane G section 3).
- Ticket 12 says CC0 for UAL 2 (research, 2026-11-25, page not re-read here).

## Findings
Checked 2026-12-19. Nothing downloaded.

**(a) Where the UAL packs are.** Not in `ArenaGame/asset_library/` (holds only `human-throwing/`). They are in Pantheon Valley: `GodsGame/asset_library/itch/quaternius-ual1/` and `GodsGame/asset_library/itch/quaternius-ual2/`, each with `LICENSE.json` and the full pack folder. The `Unreal-Godot/` subfolder holds `UAL1_Standard.glb` / `UAL2_Standard.glb` (plus `_RM` root-motion variants), the two files `game/tests/retarget_ual.gd` lines 9-10 expect.
- Downloads zip: `Downloads/Universal Animation Library 2[Standard].zip` (19 files). No UAL 1 zip was seen in Downloads (listing of "Universal"/"ual" names shows only the UAL 2 zip).
- The `tools/retarget_ual.bat` named in `retarget_ual.gd` exists in GodsGame (`GodsGame/tools/retarget_ual.bat`), not in ArenaGame. Its contents call `game/tests/retarget_ual.tscn` through Godot.

**(b) Licence and date.**
- `License.txt` in both packs: "CC0 1.0 Universal (CC0 1.0) Public Domain Dedication", "Models by @Quaternius". No credit requirement in the text.
- `README.txt`: the `_RM` file has root motion baked in, the other has root motion disabled. Points to `https://quaternius.com/animviewer.html`.
- Official page `https://quaternius.com/packs/universalanimationlibrary.html` (read 2026-12-19): "Free to use in personal, educational and commercial projects. (CC0 License)"; release "March 2025"; "120+ Animations". Official page for UAL 2 was not re-read (its zip licence text matches, see 28-06).
- `GodsGame/CREDITS.md` does not list either UAL pack. The wayfinder ticket 12 CC0 claim is consistent with this.

**(c) Clip names.** `retarget_ual.gd` names no clips. It uses only the pack paths and the prefixes `UAL1_` and `UAL2_` (lines 4, 9-10), and copies every clip with `lib.get_animation_list()` (lines 30-31). Clip lists from the GLB JSON headers: UAL1 has 43 clips, UAL2 has 43 clips (both include A_TPose). So nothing in the script can fail on a name mismatch. Whether the wayfinder ticket's UAL 2 clip names match: **not checked** (ticket 12 is in `GodsGame/docs/wayfinder/tickets/12-animation-sources.md`, not read here).

**Runtime use:** `ArenaGame/plans/v2/00-state/G-animation.md` section 3: `models/quaternius/ual_rig_medium.res` is loaded only by tests. Not part of this ticket's question.

Sources: `GodsGame/asset_library/itch/quaternius-ual1/Universal Animation Library[Standard]/License.txt`, `.../README.txt`; `GodsGame/asset_library/itch/quaternius-ual2/Universal Animation Library 2[Standard]/License.txt`; https://quaternius.com/packs/universalanimationlibrary.html (read 2026-12-19).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.
