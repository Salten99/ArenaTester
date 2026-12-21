# Look prototype: the same scene in 2-3 looks
Type: prototype
Branch: 20 Art direction and style guide
Status: closed
Blocked by: 20-02 Which looks the look prototype builds
Needs from other branches: 28: Asset production plan: licence check for models already on disk (28-06); Asset production plan: licence check for Polyfork picks and new sources (28-07)
Sources: 2026-12-19 brief ("the look is picked from a prototype"); lane F sections 7 and 8; lane H; old ticket 11 (effects look, closed, taken over); plans/v2/01-brief.md

## Question
Build the same scene in 2-3 looks, made from real free and Polyfork models, for the user to pick from screenshots. Open choices the user must set first:
- Which 2-3 looks. Candidates already in the repo: the three reference pictures in `mockups/sculta/style_ref/` (ref1 warm low-poly, ref2 clean medieval, ref3 dark fantasy). The user may name others.
- Which scene: the Colosseum arena fight, or a smaller test scene.
- Which sources for the models: free online models (licence checked, see 20-05) and the Polyfork catalogue.
- Whether the current stand-in look goes in as a control picture.

## Facts it rests on
- 1,208 `.glb` files; 1,092 are script-made stand-ins in `game/models/gen/` (lane F section 1).
- Stand-ins measured in renders: small, blocky people; flat colour (lane F section 7, `plans/v2/00-state/renders/contact_sheet.png`).
- Polyfork catalogue: 4,303 models in `mockups/polyfork_catalog/catalog.json`; licence per model unchecked (lane F section 5).
- Free set `game/models/free/` has no licence file on disk (lane F section 5; see 20-05).
- Style references: `mockups/sculta/style_ref/STYLE.md` names the three pictures and a 60-400 face budget for most weapons.

## Resolution
Final 2026-12-21 (D483): "Keep it smooth". Look A's colours and the warm grade, without the pixel filter.
Correction 2026-12-21: the game does not have the pixel filter today. It was removed on purpose on 2026-11-19 (commit 07ed4f9, "full-resolution, smooth textures"); `retro_look.gd` came back with the valley code but nothing loads it, and `test_arena_look` checks it stays out. The prototype's look A turned it on, and its "today" label was wrong. It stays out (D483).
Settled 2026-12-21 (D481): "Look A", crisp pixel, picked from `shots/look/compare_looks.png` and `compare_warm.png` (local only; remake them with the command at the top of `game/prototypes/look/look_prototype.gd`).
Closed 2026-12-21 (D416), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". The look prototype builds looks A and B (D223) from Polyfork and free models, first when building starts.
 The user's pick, with the date and the screenshots chosen.
