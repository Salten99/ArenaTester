# Asset production plan: licence check for models already on disk
Type: research
Branch: 28 Asset production plan
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/F-art.md section 5 (rows KayKit weapons, free/ non-animal files, human-throwing pack, UAL); 00-state/L-paper-trail.md section 1.1 (credits and licence rows); 00-decisions-ledger.md D25 (licence check per model, unchecked)

## Question
For each model source already in the repo whose licence is unchecked or missing, find the source, the licence and the credit wording, and report them. The question this settles: can each one stay in the 2.0 game? Sources to check: `game/models/free/` (non-animal files, the 14 KayKit weapon files), `asset_library/human-throwing/` (no licence file), and the Quaternius UAL packs (folders missing from this repo).

## Facts it rests on
- KayKit (CC0) and Quaternius animals (CC0, stated in a code comment only) are the two sources with a stated licence (00-state/F-art.md section 5).
- No LICENSE or CREDITS file exists in `game/models/free/` (00-state/F-art.md section 5).
- `asset_library/` holds only `human-throwing/`; the UAL folders named by `retarget_ual.gd` are not in this repo (00-state/F-art.md section 5).

## Findings
Checked 2026-12-19. Paths are repo-relative to `ArenaGame` unless marked `GodsGame` (Pantheon Valley repo, sibling folder `Desktop/GodsGame`).

**1. Quaternius UAL packs (the ticket's "folders missing from this repo" point): present in GodsGame, not in ArenaGame.**
- `ArenaGame/asset_library/` holds only `human-throwing/` (verified by listing).
- `GodsGame/asset_library/itch/quaternius-ual1/` and `quaternius-ual2/` exist, each with `LICENSE.json`, `Universal Animation Library[Standard]/` (UAL1) and `Universal Animation Library 2[Standard]/` (UAL2), each with `License.txt`, `README.txt` and `Unreal-Godot/UAL*_Standard.glb` (plus `_RM` variants).
- `License.txt` in both: "CC0 1.0 Universal (CC0 1.0) Public Domain Dedication", "Models by @Quaternius". No credit requirement in the text.
- `GodsGame/asset_library/itch/quaternius-ual1/LICENSE.json` and `quaternius-ual2/LICENSE.json`: license "CC0", page `quaternius.com/packs/universalanimationlibrary.html` and `...universalanimationlibrary2.html`.
- Official page (read 2026-12-19), `https://quaternius.com/packs/universalanimationlibrary.html`: "Free to use in personal, educational and commercial projects. (CC0 License)"; no credit requirement stated; release "March 2025"; "120+ Animations".
- Pack zip in the user's Downloads: `Universal Animation Library 2[Standard].zip` (19 files). Its `License.txt` says CC0 1.0 the same way.
- Note: `GodsGame/CREDITS.md` lists neither UAL pack; it lists only the KayKit and Farm/Dinosaur packs.

**2. `ArenaGame/game/tests/retarget_ual.gd` clip names: the script names no clips.** It names only the packs and prefixes: `UAL1_` -> `itch/quaternius-ual1/Universal Animation Library[Standard]/Unreal-Godot/UAL1_Standard.glb`, `UAL2_` -> `itch/quaternius-ual2/Universal Animation Library 2[Standard]/Unreal-Godot/UAL2_Standard.glb` (lines 9-10). The paths match the folders in GodsGame, so the packs' file names are right.
- Clip lists read from the GLB JSON headers (`UAL1_Standard.glb`: 43 clips, `UAL2_Standard.glb`: 43 clips), e.g. UAL1 has `Idle_Loop`, `Walk_Loop`, `Sword_Attack`, `Punch_Jab`; UAL2 has `Sword_Regular_A`, `Sword_Heavy_Combo`, `Slide_Start`, `Hit_Knockback`.

**3. `ArenaGame/game/models/free/` and KayKit weapons: licence source found in GodsGame, not in ArenaGame.**
- `GodsGame/CREDITS.md` row "KayKit Fantasy Weapons Bits (`game/models/free/weapon_*.glb`, `gear_*.glb`)": source `kaylousberg.itch.io`, author Kay Lousberg, licence CC0, used for "Most weapons".
- Same file, row "Farm Animals Animated and Animated LowPoly Dinosaurs (`game/models/free/`)": source `quaternius.itch.io / opengameart.org`, author Quaternius, licence CC0. Covers livestock, wild herds, dinosaurs, and the animated animals pack behind mounts and beasts (`tools/blender/make_pack_animals.py`).
- Source LICENSE files for these packs in GodsGame: `asset_library/itch/quaternius-farm-animals/LICENSE.json` (CC0, `opengameart.org/content/lowpoly-animated-farm-animal-pack`), `quaternius-dinosaurs/LICENSE.json` (CC0, `quaternius.itch.io/animated-lowpoly-dinosaurs`), `kaykit-animations/LICENSE.json` (CC0, `kaylousberg.itch.io/kaykit-character-animations`).
- Downloads zips that match: `Farm Animals Animated  by Quaternius.zip` (32 files, no licence text file inside), `Animal Pack Vol.2 by @Quaternius.zip` (25 files, no licence text file inside), `Dinosaur Animated Pack - Dec 2018.zip` (30 files; `License.txt` inside says CC0 1.0).
- The KayKit weapons pack page could not be confirmed. A search (2026-12-19) found no "KayKit Fantasy Weapons Bits" page; `kaylousberg.itch.io/kaykit-game-assets` returned 404. The CC0 for the weapons rests on `GodsGame/CREDITS.md` only.
- `ArenaGame/game/models/README.md` line 3 still names the absent generator scripts `make_kaykit_weapons.py` and `make_free_animals.py`.

**4. `ArenaGame/asset_library/human-throwing/` (no licence file).**
- No LICENSE, README or CREDITS file in the folder (verified by listing: FBX files plus `HumanM_Model.fbx`).
- Likely source zip: `Downloads/Human Throwing Animations FREE.zip` (148 files; top folders `Animations`, `Models`, `Textures`, plus `Human Throwing Animations 2.0 FREE.pdf`). Its PDF text (about 95 KB, decompressed locally) contains none of the words "licen", "credit", "CC", "commercial", "attribution" or "Quaternius" or "KayKit". So the PDF does not state the licence.
- The zip has no licence file. The seller page is not identified in any repo file, so the licence is **unconfirmed**.
- The sibling zips `Human Melee Animations FREE.zip` and `Human Archer` / `Human Basic Motions` / `Human Spellcasting` (all in Downloads) have the same naming and were not checked for text (not needed for this ticket).

**Summary for the questions this ticket asks:** UAL 1 and UAL 2: CC0, no credit, packs present in GodsGame. Quaternius animals and dinosaurs (`free/`): CC0 per GodsGame CREDITS and LICENSE.json. KayKit weapons (`free/weapon_*`, `gear_*`): CC0 per GodsGame CREDITS only, page not confirmed. Human-throwing pack: licence **not found**.

Sources: https://quaternius.com/packs/universalanimationlibrary.html (read 2026-12-19); https://kaylousberg.itch.io/kaykit-character-animations (read 2026-12-19, "CC0 ... no attribution required"; it also asks that unmodified copies not be resold or claimed as one's own); Dinosaur, UAL 2 and Human Throwing zips in Downloads (read locally).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.
