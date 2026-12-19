# Stage 0: where the game stands (2026-12-19)

**Confirmed by the user, 2026-12-19:** "Yes, it's right." Lane P part 2 (the user plays) is still to do.

Checked on `valley-mode` at commit 8fdcb77. Nine read-only agents wrote the lane reports in this folder; Claude spot-checked the riskiest claims (marked **spot-checked**). Every line below points to its lane report, where each fact has its source. Nothing in here is a decision: questions are collected at the end for Stage 1 and the map, and **none has been asked yet.**

| Lane | Report |
|---|---|
| A Build and tests | [A-build-tests.md](A-build-tests.md) |
| B Code | [B-code.md](B-code.md) |
| C Data | [C-data.md](C-data.md) |
| D Modes and flow | [D-modes.md](D-modes.md) |
| E Player systems | [E1-player.md](E1-player.md) |
| E World systems, O playtest log | [E2-world.md](E2-world.md) |
| F Art and assets | [F-art.md](F-art.md), renders in [renders/](renders/contact_sheet.png) |
| G Animation | [G-animation.md](G-animation.md) |
| H Look (shaders, light, effects) | [H-look.md](H-look.md) |
| I Performance | [I-performance.md](I-performance.md) |
| J Audio | [J-audio.md](J-audio.md) |
| K UI and controls | [K-ui-controls.md](K-ui-controls.md) |
| L Paper trail | [L-paper-trail.md](L-paper-trail.md), and the [decisions ledger](../00-decisions-ledger.md) |
| M Branches and tools | [M-branches-tools.md](M-branches-tools.md) |
| N Bugs | [N-bugs.md](N-bugs.md) |
| P part 1 Modes seen | [P1-modes-seen.md](P1-modes-seen.md); screenshots in `shots/` (local only: `.gitignore` excludes `shots/`) |
| P part 2 The user plays | **not done**: the user's call when |

---

## 1. The game in one page

- **It builds, passes and exports.** Both test suites pass twice from a clean import: arena 119 tests / 1,134 checks, valley 70 tests / 1,001 checks, 0 failures; together about 10 minutes. A Windows export works (178 MB, not launched). All 7 menu-reachable scenes load in a window with no script errors. (A)
- **Speed is unchanged.** On a quiet machine: 40 enemies 2.4-2.5 ms a frame, field battle 498 soldiers 6.2-6.5 ms (baseline 2.4-2.8 and 6.1-7.5). **Spot-checked:** lane I's slower numbers (40-60% up) came from the other agents loading the machine at the same time. Machine: Ryzen 7 7700X, RTX 5060 Ti, 32 GB. No valley frame-time test and no rendered (windowed) numbers exist. (I)
- **Code:** 103 scripts, 30,629 lines in `game/scripts`. The valley adds about 8,000 lines; 17 shared scripts carry "from Pantheon Valley" sections (~2,230 lines). Biggest: player.gd 2,172, enemy.gd 2,052, spells.gd 1,393, character_model.gd 1,336, valley_world.gd 1,268. About 3,100 lines of valley generation have never been audited. (B, E2)
- **Tuning:** `combat_tuning.tres` holds no values (**spot-checked**: 6 lines). All 583 settings take their defaults from `combat_tuning.gd`; many more numbers are typed in scripts (most in enemy.gd, player.gd, endless_arena.gd, element_reactions.gd). (B, E1)
- **Modes:** start menu has Pantheon Valley, Tutorial, Play, Field Battle, Test, Jail, Controls, Quit. Arena modes never save. The Practice weapon pick is ignored (always fists). Play keeps no best score. (D)
- **Playtest log:** 55 runs started, **0 deaths** (17 "left", the rest have no end line). **Spot-checked.** The Council XI gate (three runs to death) is not met. Arena deaths never reach the profile. (E2/O)
- **Bugs:** 74 known items: 27 fixed, 13 refuted, 2 decided, 7 confirmed open (uncapped damage numbers, three tests with waits, an unused jump clip pick, the recap with no deaths, the flaky tutorial test), 12 waiting on the user, 10 unchecked. (N)

## 2. Area by area

**Player** (E1): walk, run, jump, double jump (`double_jump_up` 13), dash, dodge, slide (two slide-time fields, which one is used is unchecked), vault (no test), climb, swim, glide, mount, spyglass, homing knife, bow/staff sidearm. **No lock-on.** Potion key (H) bound, nothing handles it. Parry exists for the Guardian only (`parry_for_all` flag). Element reaction numbers are typed in code.

**World** (E2): 112 barbarian/beast rows, 100 army rows, 80 tribe rows. Waves come from a formula in endless_arena.gd (wave 1 = 14, wave 2 = 17, as in the baseline). The Colossus appears only in the Castle setting, and its model `monster_colossus` does not exist (F). Field battle: a 160 x 700 m valley, your line of 5 blocks of 20, 20 enemy regiments, morale, routs and banners. **The festive branch's "paper fights" (far battles decided by numbers) are not in valley-mode**; its other big-battle work is in under other commits. Destruction today: props swap to broken models, buildings slice into 2.4 m cubes, Cleave cuts trees and rocks. Valley data: 11 regions, 14 encounters, 20 champions, 4 camps, 9 buildings, 20 mounts.

**Data** (C): 21 JSON files. Three tables have no reader (barbarian_camps, home_base_buildings, starting_options). Race stat columns only draw the start-screen bars; weapon stat columns have no reader. Race `active_*` columns are still there though race actives were dropped. The data check covers 6 of 20 tables. The dark god's name is typed into 62 lines across 24 scripts rather than read from its table (against the "gods go by titles" rule; the name is the user's, nothing proposed).

**Art** (F): 1,208 models: 1,092 in `gen/` (script-made stand-ins), 78 `free/`, 30 `own/`, 5 KayKit rigs, 3 effects. **The generators that made `gen/` are not in this repo** (they're in Pantheon Valley), so gen/ can't be rebuilt here. KayKit and Quaternius are CC0; **`free/` non-animal models, the KayKit weapons and asset_library/human-throwing have no licence on disk.** Polyfork picks are CC BY 4.0 and only in `mockups/`. 18 names in the data have no model. The renders ([contact sheet](renders/contact_sheet.png)) show no shared style: chunky KayKit people, thin generated people, a detailed own barbarian, a smooth blob slime; swords of three different sizes and detail levels.

**Animation** (G): one rig (KayKit Rig_Medium, 23 bones), 76 clips. The Quaternius UAL library is loaded only by tests, not by the game. No stagger, knockdown, get-up or launched clips; one punch, one kick. The stretch fix covers KayKit clips only. The UAL source packs and the Sculta compiler are missing from this PC, so rebakes and the Round 3 weapon rebuild are blocked (M confirmed).

**Look** (H): 10 shaders, 2 materials. The retro filter is **on** by default in code (`retro_look.gd:57`), against HANDOFF's "off". Damage numbers and blood have no cap; some effects build a new mesh each call.

**Audio** (J): 54 Kenney CC0 sounds, 12 named, played from 5 places. No music, no bus layout, no volume setting, no UI sounds. Spells, footsteps, the crowd and destruction are silent.

**UI and controls** (K): no settings screen, no gamepad, no accessibility options; key rebinding and the retro toggle only. F1 help says "V race skill" (V throws the knife) and omits many keys. Debug F-keys are off in release, but F11 (playtest overlay) and P (god mode) still work there.

**Branches and tools** (M): 18 of 20 branches are fully in valley-mode. Only `claude/destruction-council-5ebeb3` (the overtaken map-tool split) and `claude/festive-meitner-b5a1be` (6 unique patches: paper fights, a GPU-free far crowd, open-ground stepping) hold anything else. `tools/build_monster.py`, `tools/blender/make_arena_monster.py` and the arena_props scripts generate models (the rule: keep what they made until replaced, make no new ones). Demo tickets 37-39 never existed.

## 3. Corrections to earlier documents
- **HANDOFF.md:** the full test run is finished and green; valley tests are 70, not 69; the retro filter is on, not off.
- **CLAUDE.md** (rewrite after Stage 0, per H2): the valley is a mode, not removed; the start menu has 6 modes, not 3; feel numbers sit as defaults in `combat_tuning.gd`, not in the `.tres`.
- **ARCHITECTURE.md / CODE_MAP.md:** say the valley was removed; list DataCheck and RetroLook as autoloads (they aren't); miss 4 scenes; player.gd is 2,172 lines, not ~1,500.
- **Baseline 2026-12-18:** 109 arena tests / 37 s is now 119 arena + 70 valley / ~10 min.
- **Ticket 12** implies the UAL clips are in the game; they're only in tests.
- **Lane L's "backup is wrong" (X1, X19):** not a contradiction. GitHub holds everything up to 0ec2280; only the later commit that records the housekeeping answers is local.

## 4. Contradictions between sources (for Stage 1)
From [L-paper-trail.md](L-paper-trail.md) section 4. Already settled by a later user decision: X2 knife key, X3 map tool, X4 generated art, X7 battle size, X8 tribes, X11 run length, X12 demo vs merge, X17 race starts. **Still open:**
- **X5 Look:** "crisp pixel graphics" (GodsGame DECISIONS, 11-09) vs "more realistic, like an Elder Scrolls game, PS1 era" (GodsGame HANDOFF, undated).
- **X6, X16, X18 Gods:** how many and which (4 in the demo map, 5 in the moveset map incl. "Earth" and "Sand", 8 kept per Council VIII); and the Earth/Sand/Stone slot.
- **X9 Teaching vs doing:** "explain how, don't do it for me" vs "Claude writes all code; user directs".
- **X10 Retro filter:** on in the valley, dropped in the arena, on in today's code.
- **X13 Small Magic gate:** lifted for Cleave only; the rest unclear.
- **X14 Sound:** "sound stays in Milestone 2" vs Council XI "impact sound first".
- **X15 Tower climb gap:** raised 3.6 to 4.3 m with no user line.

## 5. Gaps: things nothing covers today
No lock-on; no settings screen; no gamepad; no accessibility; no music; no sound buses or volume; no UI sounds; no best score; no stagger/knockdown/get-up clips; no Colossus model; no valley frame-time test or rendered frame numbers; no licence files for part of `free/`; no generators for `gen/`; no Sculta compiler; no UAL source packs; no audit of valley generation; arena runs save nothing and log no deaths to the profile; the data check covers 6 of 20 tables.

## 6. Questions collected for later (none asked yet)
Each lane report ends with its own list (about 90 in total). They go into Stage 1 (the ones about what 2.0 is) or become tickets on the 2.0 map (the rest), so each is asked once, in the round where its prerequisites are settled. Grouped by where they'll land:
- **Stage 1 (what 2.0 is):** the contradictions in section 4; the mode list; whether the Council XI gate holds; whether the "left" endings on 12-18 (30:03 with 890 kills, 45:12 with 71 kills) were deaths (this affects the gate).
- **Player and combat:** lock-on; potion; parry for all; double jump height; slide time; cleave ring; jump clips; element numbers into tuning.
- **Gods and magic:** which gods; Sand kept; shelved gods' statuses (B2); the hidden "ultimate lasts 30% longer".
- **Enemies, waves, armies:** paper fights back or dropped; Colossus place and model; cheer clip; evil tribe table name.
- **Progression and modes:** race stats real or removed; weapon stat columns; unread tables; race actives columns; shelved unlocks; Practice weapon; valley death without a shrine; best score; Quit saving; arena results in the profile; shrine wakes in the log; recap numbers; bestiary from arena kills; Fists in the valley pick; "Sturdy (not in the game yet)".
- **Art and animation:** replace gen/ by hand or wait; licence sources for `free/`; Polyfork picks into the game; UAL wired in or dropped; target proportions; which `own/` files are script-made; missing model names; stagger/knockdown clips; beast clip names.
- **Look, audio, UI:** retro default; one sky and grade or three; damage number and blood caps; Fire skin placeholder; music yes or no and from where; buses first; volume settings; UI sounds; which silent event first; F11 and P in release; help contents; gamepad; settings contents; accessibility.
- **Code, tests, tools:** hand-run test scenes; the valley sections merged or kept; doc rewrites; a 10-minute gate or a faster smoke set; leak lines; `.import` files in git; a fixed machine for performance; windowed and valley frame tests; the Sculta compiler; the zero-scale test.

## 7. Still unchecked
Each report lists its own. The largest: valley generation (~3,100 lines); the audit's duplicate and dead-branch claims; the exact count of numbers typed in code; where the 68 Sculta glbs were compiled; whether the throws clips need the stretch fix; GodsGame DECISIONS.md was read by section, not line by line; the 15 destruction questions and council transcripts weren't extracted one by one (they come in as tickets in Stage 2 anyway).

## 8. What Stage 0 still needs
1. **Lane P part 2:** the user plays each mode (suggested: 3 endless runs to death, one tutorial, one valley run, one field battle) and writes what feels good, bad and missing. This also gives the Council XI gate its first deaths.
2. **The user reads this page** and says whether it's right. Corrections go in before Stage 1.
