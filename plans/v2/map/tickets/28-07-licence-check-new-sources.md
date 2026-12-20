# Asset production plan: licence check for Polyfork picks and new sources
Type: research
Branch: 28 Asset production plan
Status: closed
Blocked by: none
Needs from other branches: none
Informs: 09-10 Weapon look: size, god-colour glow and which models stay (which Polyfork picks the weapon classes need; the licence check covers every candidate, so it does not wait)
Sources: 00-state/F-art.md section 5 (Polyfork row) and section 8; 00-state/L-paper-trail.md section 1.1 (Polyfork and Sculta rows); 00-decisions-ledger.md D25

## Question
For each Polyfork pick the user chose and each free online model the other branches may use, record the source page, the licence (CC BY 4.0 or the Polyfork licence), and the exact credit line required. The question this settles: which picks can go into the game as they are, and what credit each needs.

## Facts it rests on
- Five Polyfork models were downloaded for comparison; their licence is CC BY 4.0 or the Polyfork licence (`mockups/sculta/polyfork/SOURCE.md`, 00-state/F-art.md section 5).
- The Polyfork picks are not in `game/models/` yet (00-state/F-art.md section 5).

## Findings
Checked 2026-12-19.

**1. Polyfork (5 downloaded models: arming-sword-ab8738, double-bit-greataxe-d4f81b, crossbow-59750a, chakram-fe3ecf, magic-wand-83682a).**
- Local source note: `ArenaGame/mockups/sculta/polyfork/SOURCE.md`: "Licence: free models may be used under CC BY 4.0 (credit: '<name> by Polyfork, CC BY 4.0') or the Polyfork licence (no credit; no reselling or re-uploading the files)."
- Official licensing page, `https://polyfork.dev/licensing` (read 2026-12-19; page says "Last updated November 2026"):
  - Free mesh files (GLB, FBX, USD, OBJ) under CC BY 4.0. Example credit line from the page: "Fox by Polyfork (https://polyfork.dev/asset/fox-base), CC BY 4.0". Each model page has a copy-ready line and asks that the model's page be linked.
  - CC BY allows selling and re-uploading "as long as you credit Polyfork and say if you changed them". Brand use is restricted ("do not use our name or logo in a way that suggests we made or endorse what you built").
  - Not covered by CC BY: ES modules, HD editions, renders and thumbnails, accompanying text and data, and models in private kits.
  - Polyfork licence (all assets, or free meshes if credit is not wanted): "No attribution required, ever." Resale and redistribution of the assets themselves is prohibited; re-uploading to other marketplaces, asset packs or file-sharing sites is prohibited. The page says games can ship the models inside them.
- Official home page `https://polyfork.dev/` (read 2026-12-19) also says the free mesh files are CC BY 4.0 and that commercial use is covered "no attribution required". It also says the .mjs source and HD editions may not be resold, and that the assets may not be used to build a commercial asset generator. The home page wording and the licensing page wording differ on attribution, so the licensing page is the fuller source.
- Pick status: the five models are not in `ArenaGame/game/models/` (see `plans/v2/00-state/F-art.md` section 8). Which credit route each pick would take is not decided here.
- Polyfork catalogue `ArenaGame/mockups/polyfork_catalog/catalog.json` (4,303 models): per-model licence not checked.

**2. KayKit (Kay Lousberg).**
- `GodsGame/CREDITS.md`: "KayKit Character Animations (Rig_Medium)" and "KayKit Fantasy Weapons Bits": CC0.
- `GodsGame/asset_library/itch/kaykit-animations/LICENSE.json`: CC0, page `kaylousberg.itch.io/kaykit-character-animations`.
- Official page `https://kaylousberg.itch.io/kaykit-character-animations` (read 2026-12-19): "Free for personal and commercial use, no attribution required. (CC0 Licensed)". The page asks that unmodified copies not be resold or claimed as one's own. Last development log entry: "Character Animations Update 1.1", dated Dec 10, 2025.
- The weapons pack page could not be confirmed (see 28-06, finding 3).

**3. Quaternius (Animated animals, dinosaurs, UAL 1, UAL 2).**
- `GodsGame/asset_library/itch/*/LICENSE.json` (all CC0; see 28-06 for the pages).
- Official UAL page `https://quaternius.com/packs/universalanimationlibrary.html`: "Free to use in personal, educational and commercial projects. (CC0 License)" with no credit requirement.
- The Quaternius animal and dinosaur pages were not re-read on the web (LICENSE.json copies only).

**4. Kenney.**
- Official support page `https://kenney.nl/support` (read 2026-12-19): "all game assets on the asset pages are public domain licensed (CC0)". "Attribution is not required." The page does not say whether the 3D model packs are included; each pack's page or licence file has to be checked.
- Local: `ArenaGame/game/sounds/kenney/LICENSE_*.txt` is for audio only (see `plans/v2/00-state/F-art.md` section 5).

**5. Poly Pizza.**
- Home page `https://poly.pizza/` (read 2026-12-19) gives no licence wording; the terms are at `poly.pizza/docs/tos` (not opened).
- Search results (2026-12-19) say Poly Pizza hosts "over 7000" CC0 and CC BY models (`https://poly.pizza/docs/press`), and that CC BY models need author, licence and link credit. These are third-party summaries, not Poly Pizza's own terms. **Unconfirmed**: exact per-model licence rules.

**6. Quaternius / Kenney / KayKit / Polyfork in the repo.** No model from Poly Pizza or the other free sources is in `ArenaGame/game/models/` (only Quaternius-derived and KayKit files are, see 28-06).

**Could not confirm:** the Poly Pizza terms text; the KayKit weapons page; per-model licences for the 4,303-model Polyfork catalogue.

Sources: https://polyfork.dev/licensing (read 2026-12-19); https://polyfork.dev/ (read 2026-12-19); https://kaylousberg.itch.io/kaykit-character-animations (read 2026-12-19); https://quaternius.com/packs/universalanimationlibrary.html (read 2026-12-19); https://kenney.nl/support (read 2026-12-19); https://poly.pizza/ (read 2026-12-19); https://poly.pizza/docs/press (search result, not opened).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.
