# 2.0 Stage 0: branches, worktrees, tools and GodsGame (Lane M)

Read-only pass, 2026-12-19. Method: `git branch`, `git worktree list`, `git rev-list` and `git cherry` for patch identity, `git diff --stat`, then reading the files. Nothing was run in Godot. No branch, stash, checkout or worktree was changed.

Key: "ahead 0" means every commit on the branch is already an ancestor of valley-mode (same hash). "Unique patches" comes from `git cherry` (commits whose patch is not in valley-mode under any hash).

---

## 1. Local branches against valley-mode

| Branch | Ahead of valley-mode | Behind | Unique patches | Content in valley-mode? | What it holds |
|---|---|---|---|---|---|
| `valley-mode` | 0 | 0 | 0 | (is valley-mode) | Current work. Head 8fdcb77 (the 2.0 approval). `origin/valley-mode` is at 0ec2280 (see X1 in the paper trail) |
| `main` | 0 | 18 | 0 | Yes, ancestor | Base of the arena game (59634dc, the model-routing setup) |
| `claude/audit-2-dd6ae0` | 0 | 11 | 0 | Yes | Ancestor. Nothing unique |
| `claude/battle-objects-eedbc2` | 0 | 90 | 0 | Yes | Ancestor. Nothing unique |
| `claude/cli-anything-arena-5d563b` | 0 | 65 | 0 | Yes | Ancestor. The harness hand-over is in `agent-harness/` on valley-mode |
| `claude/destruction-council-5ebeb3` | 1 | 11 | 1 | **No** (one commit) | d1220ee: "Split the map tool into its own plan (plans/map-tool)". 2 files, +59/-14: creates `plans/map-tool/PLAN.md`, and edits `plans/modular-destruction/PLAN.md`. The split is OVERTAKEN by the user's 12-19 decision to keep the map tool in the plan (ledger D22). Map-tool questions still need tickets (paper trail 1.2) |
| `claude/festive-meitner-b5a1be` | 7 | 144 | 6 | **Partly** (see section 2) | 7 commits, 6 unique patches (11 files, +435/-11 vs its merge base). Field battle work: far crowd, paper fights, regiments, open ground, crowd re-rank. The far crowd exists in valley-mode in another form; paper fights and regiments do not |
| `claude/field-battle-maps-353a4e` | 0 | 90 | 0 | Yes | Ancestor (worktree is detached at eabcdda) |
| `claude/friendly-wilbur-b56020` | 0 | 145 | 0 | Yes | Ancestor. Merged into festive-meitner (93f0006) |
| `claude/giant-boss-79acc3` | 0 | 90 | 0 | Yes | Ancestor |
| `claude/intelligent-roentgen-d3cefb` | 0 | 48 | 0 | Yes | Ancestor. Also on `origin/claude/intelligent-roentgen-d3cefb`. Holds the Round 2 Polyfork picks (4df3777) and the weapon rebuild (53bbc32), all in valley-mode |
| `claude/large-throw-1fe8e0` | 0 | 90 | 0 | Yes | Ancestor. Its worktree sits on branch `claude/destruction-council-5ebeb3` (see section 3) |
| `worktree-agent-a0ff05e75727a2b60`, `-a561ef84bf59c8aad`, `-a816757422929a1d3`, `-a8b2f42ac27a95f75`, `-abd39c0ca43406045`, `-abeefeb9962a49abc`, `-ac16d7b104cba5174`, `-ae03f06a6ac4e9f48` (8 branches) | 0 | 40 each | 0 | Yes | Agent worktree branches, all ancestors of valley-mode. Safe to remove after the user's pick (H3) |

Remote-only: `origin/main`, `origin/valley-mode` (0ec2280), `origin/claude/intelligent-roentgen-d3cefb`, `origin/HEAD` -> main.

**Branch rule that holds:** 18 of the 20 local branches (valley-mode and main included) are ancestors of valley-mode, so their commits are already in valley-mode by hash. Only `claude/destruction-council-5ebeb3` and `claude/festive-meitner-b5a1be` hold commits that are not in valley-mode.

Other branches in GodsGame: see section 6.

---

## 2. `claude/festive-meitner-b5a1be`: commit by commit, checked by content

Its merge base is 93adc4d (git warns of multiple merge bases; the diff used 93adc4d).

| Commit | What it does | Is the content in valley-mode? |
|---|---|---|
| 8be1211 Big battles: crowd re-ranked every 10 frames | Timing change for the crowd | **Not checked by content.** valley-mode `crowd_director.gd` has a different far-query design (`_far` cells, FAR_CELL) from the 11-28 work. Treat as NOT in valley-mode |
| 90aad17 Big battles: fewer nodes per soldier (drops the ragdoll simulator on import; empty status list stops ticking) | Performance | **Not checked by content.** Likely partly in valley-mode via "Audit fixes" commits, unchecked |
| 3c2efd0 Big battles: the far crowd (CPU MultiMesh, `FarCrowd` in `far_crowd.gd`, `crowd_impostor_range` 60 m) | Far soldiers as impostors | **Different implementation in valley-mode.** valley-mode has `game/scripts/enemies/far_crowd.gd` (commit 7bd2f6c, "far soldiers drawn by the GPU (FarCrowd)"). The festive one has no `crowd_impostor_range` constant in valley-mode (grep: 0 matches). Festive's version is NOT in valley-mode as code; valley-mode's GPU version is the one to keep (its own note says it came later, 12-03 user decision) |
| a367937 Big battles: far soldiers on open ground step straight (`FieldBattle.open_height`) | Movement | **Not in valley-mode** (`open_height`: 0 matches; `open_ground`: 1 file, a different helper) |
| f9bab48 Big battles: far fights on paper (two foe regiments locked stand still, losses per second) | Abstract far fights | **Not in valley-mode** (`paper_range`, `paper_contact`, `paper_kill_rate`: 0 matches). This is the one feature that needs a decision (ledger D91 is the 400-soldier number; the paper rule is UNCLEAR) |
| 77d3230 Field battle: your regiments (five blocks of 20 men-at-arms) | Your side in blocks | **Similar idea, not the same code.** valley-mode has `LINE_BLOCKS` (5) blocks of 20 with `LINE_GAP` 14 m, and `LINE_ENGAGE` 25 m (commit 2d77bca, 11-28). The festive commit's numbers and rules differ. Treat as a duplicate idea: keep valley-mode's version unless the user picks festive's rules |

Recommendation for the ticket (not a decision): keep valley-mode's `far_crowd.gd` and `LINE_BLOCKS`; treat festive-meitner's paper-fight rule as a separate design question for branch 15 (armies), since it changes what the player sees. Its CPU crowd (3c2efd0) is superseded by the GPU FarCrowd. Ask the user before taking any of it (memory `ask-before-design-choices`).

---

## 3. Worktrees

| Worktree path (under `.claude/worktrees/`) | Branch or HEAD | Dirty entries (git status) | Notes |
|---|---|---|---|
| (main) `C:/Users/samue/Desktop/ArenaGame` | valley-mode 8fdcb77 | 79 (78 modified `.import` files, plus untracked `plans/v2/`) | The `.import` files are the Godot import churn the HANDOFF warns about |
| `agent-a0ff05e75727a2b60` | ac9fc49 (branch `worktree-agent-a0ff05e75727a2b60`) | 0 | Clean |
| `agent-a561ef84bf59c8aad` | 973b1aa | 1836 | Many dirty entries; unchecked cause (likely generated or import files). Do not delete until checked |
| `agent-a816757422929a1d3` | 5092cf4 | 1 | |
| `agent-a8b2f42ac27a95f75` | 428435d | 1836 | Same as above |
| `agent-abd39c0ca43406045` | c17cce3 | 1836 | Same |
| `agent-abeefeb9962a49abc` | be38d79 | 0 | Clean |
| `agent-ac16d7b104cba5174` | 065db63 | 1 | |
| `agent-ae03f06a6ac4e9f48` | 22ff67a | 1835 | Same |
| `battle-objects-eedbc2` | claude/battle-objects-eedbc2 | 8 | Branch is an ancestor |
| `festive-meitner-b5a1be` | claude/festive-meitner-b5a1be | 1142 | Holds the 6 unique commits (section 2) |
| `field-battle-maps-353a4e` | detached eabcdda | 0 | Ancestor content |
| `friendly-wilbur-b56020` | claude/friendly-wilbur-b56020 | 1142 | Ancestor |
| `giant-boss-79acc3` | claude/giant-boss-79acc3 | 1142 | Ancestor |
| `large-throw-1fe8e0` | claude/destruction-council-5ebeb3 (d1220ee) | 0 | Same branch as the destruction split |
| `weapons-in-game` | main e7bb130 | 0 | Worktree on `main` at e7bb130. Whether e7bb130 is in valley-mode's history: **unchecked** (main is an ancestor of valley-mode, but this commit was not tested) |

Facts for H3: 8 agent worktrees and about 9 named worktrees exist. The dirty counts 1142 and 1836 are larger than the repo's own tracked files would explain; the cause is **unchecked**. Do not clean up until the user has picked from this list (H3).

---

## 4. Tools (`tools/`, `tools/blender/`, `tools/sculta/`, `docs/level_planner.html`, `agent-harness/`)

"Works" is read from the code and from which paths and programs it needs. None was run.

| Tool | What it does (from its header or code) | Needs | Reads as working? | Gap or risk |
|---|---|---|---|---|
| `tools/run_tests.bat` + `run_tests.py` | Runs the game's tests headless with the Godot console exe; fails on unexpected ERROR lines (EXPECTED list) | Godot at `%USERPROFILE%\Downloads\Godot_v4.7.2-stable_win64.exe\...console.exe` (**present**, checked); anaconda python at `C:/ProgramData/anaconda3/python.exe` (**present**) | Yes (by reading). Running it is Lane A | The valley and arena suites: HANDOFF says a full run was not finished |
| `tools/play.bat`, `tools/open_editor.bat` | Start the game (endless arena) and open the editor | Same Godot GUI exe (**present**) | Yes | None found |
| `tools/build_model.py` | Runs a Blender builder script and renders a review sheet | Blender 5.2 (**present**: `C:\Program Files\Blender Foundation\Blender 5.2`), and a builder script | Yes by reading. It builds a model for the review sheet | Builds generated props or weapons: D23 means new builders should not be written for the game's models. Existing scripts remain |
| `tools/build_monster.py` | Builds an arena enemy through `tools/blender/make_arena_monster.py` (Pantheon Valley's people generator) and renders a sheet | Blender, python | Yes by reading | **Conflicts with D23 (no generated assets)**: it generates arena enemy models. Keep until replaced, do not extend (memory `no-generated-assets`) |
| `tools/pixelfx_scene.py` | Turns a pixelfx sprite sheet (MIT library) into an AnimatedSprite3D scene in `models/own/fx` | A rendered pixelfx sheet (`node tools/render.mjs ...`, needs the pixelfx folder, **not checked** on this PC) | Yes by reading; depends on pixelfx being installed | pixelfx is an outside library, licence MIT per its header. Not a generated model: allowed under D25 |
| `tools/blender/make_arena_monster.py` | Builds one arena enemy from Pantheon Valley's people generator | Blender | Yes by reading | Generated model: under D23 it stays until replaced; no new ones |
| `tools/blender/make_player_body.py` | Rigs the user's own humanoid base (`models/humanoid_base.glb`) onto the game's skeleton; saves `models/own/player_body.glb` | Blender, the user's base file (**not checked** that it exists in the repo) | Yes by reading | Uses the user's model: allowed. Check the base file exists |
| `tools/blender/make_rigged_player_body.py` | Puts an already rigged character on the skeleton; no head (the element is added by code) | Blender | Yes by reading | Same as above |
| `tools/blender/render_turnaround.py` | Renders front, 3/4, side, a running pose and a head close-up for review | Blender | Yes by reading | None |
| `tools/blender/arena_monsters/*.py` (9 files: arcadian_beastman, barb_berserker, helmets, horde_goblin_archer, horde_goblin_warrior, horde_skeleton_warrior, horde_troll, monster_cyclops, monster_gorgon) | Generate arena enemy models | Blender | Yes by reading | Generated models: D23 applies |
| `tools/blender/arena_props/*.py` (about 20 files: arena, barrel, barrel_broken, beast_hawk, cart, crate, crate_broken, gear_club, gear_lance, gear_saber, gear_shield, gear_skull_staff, hay, market_stand, rock_b, _common, _props) | Generate props and weapons | Blender | Yes by reading | Generated: D23 applies. `gear_*` weapons were replaced by Polyfork picks (Round 2) |
| `tools/sculta/` (`amphora.sculta`, `amphora_broken.sculta`, `fit_polyfork.py`, `render_glbs.py`, `review2.py`, `review3.py`) | Sculta scripts compiled to .glb; `fit_polyfork.py` fits four Polyfork picks to the game's weapon convention and writes them to `game/models/gen/` | Blender; **the Sculta compiler is missing** (see section 5) | `fit_polyfork.py` reads as working (needs `mockups/sculta/polyfork/` files, present). `render_glbs.py` works by reading. The `.sculta` files cannot be compiled here | Blocked: the Sculta compiler is missing. Polyfork picks are allowed under D25 |
| `mockups/sculta/scripts/*.sculta` (about 24 weapon scripts, plus `barrel_broken.sculta`, `gear_fan.sculta` ...) | The restyled weapon scripts; they use `extrude2d`, `loft`, `rot`, `bevel`, `mat`, `flat` | The compiler (missing) | Cannot run here | Round 3 weapon rebuild is blocked by the missing compiler and 9 weapons that do not match their references (review.md) |
| `docs/level_planner.html` | Arena Level Planner: level tabs, labelled fields per level, every field saves on its own; uses Google Fonts | A browser | Yes by reading (a single HTML page) | Loads a web font from the internet (`fonts.googleapis.com`). Its level data format is not checked against the game |
| `agent-harness/` (`cli_anything/arena`, `skills/cli-anything-arena`, `ARENA.md`, `setup.py`) | A command-line harness to drive the arena's tuning and tests. Uses the Godot console exe as the backend (no GUI) | Python, the Godot exe | Partly by reading: `ARENA.md` describes `tuning check` and a SOP. Not run | Depends on `cli-anything-godot` (a CLI-Hub package, **not checked** if installed). Not run |

Missing from `tools/` compared with the plan's list: `fit_polyfork.py` is in `tools/sculta/`, not `tools/`. The plan's "Blender scripts" are in `tools/blender/` (listed above).

---

## 5. The Sculta compiler: search results

Searched by the Lane M agent with `grep` for `extrude2d`, `def loft`, `function loft`, `sculta_compile` and `\.sculta` across `C:\Users\samue\Desktop` (all folders, excluding `node_modules`, `site-packages`, `.git`), filtered to the three likely folders plus everything else.

- Result: **no definition** of `extrude2d`, `loft`, or a `.sculta` reader was found outside the `.sculta` scripts themselves. Searched: `3d modeler`, `GodsGame`, `ArenaGame` (including worktrees, minus those hits), and the other Desktop folders.
- Only uses were found: the `.sculta` scripts in `mockups/sculta/` and the `.claude/worktrees/` copies (valley-mode, `mockups/sculta/scripts/*.sculta`), and `loft`/`sculta` words in `tools/blender/*.py` of GodsGame (hits for the word "loft" in `lowpoly.py`, a different function, and in `make_*.py` generator code). Those are Blender-side helpers, not the Sculta compiler (the word match is `loft` as text).
- The `3d modeler/lowpoly-asset-generator` hits were `loft` inside `site-packages` (transformers, sympy): not Sculta.
- **Conclusion (fact, search done):** the Sculta compiler is not on this PC under the names searched. It needs either a copy from the user's other machine or a rewrite; that is a Stage 1 question (branch 32).

---

## 6. GodsGame repo (`C:\Users\samue\Desktop\GodsGame`)

| Item | Fact |
|---|---|
| Current branch | `arena-merge` (HEAD 58decbd, "Arena merge step 1: the arena's player, combat, effects and sound run in Pantheon Valley") |
| Other local branches | `main` (59634dc), `crowd-split` (081da7d, "needs approval to merge", 14 behind main), `version-1` (2169eca, dwarf lancer), `version-2` (efaeded, "Merge the crowd split (user approved, 2026-11-18)") |
| Remote | `origin/main`, `origin/version-1`, `origin/version-2` (plus HEAD) |
| Working tree | **Dirty**: 102 entries, 15 modified (`game/data/*.json`: army_units, barbarians_beasts, god_abilities, gods, races and others; and `game/materials`, `game/models`, `game/scenes`, `game/scripts`, `game/shaders`), 87 untracked (mainly `game/models/fx/*.blend`, `*.glb` and `.import` files and `game/materials/`). Not committed. HANDOFF (GodsGame) says uncommitted files from another session exist and must not be committed unless asked |
| Scripts not in ArenaGame | 4 `.gd` files: `scripts/arena/mode_arena.gd`, `scripts/arena/mode_wave_director.gd`, `scripts/ui/mode_hud.gd`, `scripts/valley/breakable.gd`. ArenaGame's `scripts/combat/breakable.gd` is the arena version |
| Data not in ArenaGame | None by name: all 20 files in `game/data` exist in both (checked with `ls`). Content differs (GodsGame data is the valley's; the merge rule is arena wins) |
| Models not in ArenaGame | `game/models/picked` (a folder with no counterpart in ArenaGame) |
| Docs not in ArenaGame | Root docs: `DECISIONS.md`, `HANDOFF.md`, `GETTING_STARTED.md`, `CREDITS.md`, `README.md`, `CLAUDE.md`, `Game_Data_Template.xlsx`, `animation_notes.json`, `art_checklist.json`, `art_src/`, `asset_library/`, `build/`, `mockups/`. In `docs/`: `ART_SWAP.md`, `CLAUDE_SETUP.md`, `COMBAT_FEEL_PLAN.md`, `EXPANSION_PROPOSAL.md`, `MAGIC_EFFECTS.md`, `PERFORMANCE_PLAN.md`, `PLAYTEST.md`, `Pantheon Valley Code Map.html`, `RACE_REFERENCES.md`, `RACE_UPGRADES_PLAN.md`, `RACE_WEAPONS.md`, `TEXTURES.md`, `WEAPON_PROMPTS.md`, `textures/`, `council/` (not all are in ArenaGame `docs/`) |
| Arena-merge branch vs valley-mode | arena-merge is the earlier merge the other way (PANTHEON_MERGE_PLAN says it stays as a reference). It is 2 commits ahead of GodsGame main and not merged. Its player code is the one reused by valley-mode (per the plan) |
| `crowd-split` | Combat-feel part 8, past 80 units only the 80 nearest fight at full rate. "Needs approval to merge". `version-2` says the user approved the merge on 2026-11-18. **Not checked** whether valley-mode has that behaviour (grep for "80 nearest" was not run) |

**Decision candidate for the ledger (found in Lane M):** `version-2` commit efaeded records "user approved, 2026-11-18" for the crowd split. It is not in the ledger yet; it is a dated user approval in git. Add as a row in the next ledger pass (branch 29 or 31).

---

## 7. Gaps and unchecked items

- Dirty counts for worktrees 1142 and 1836: cause unchecked.
- `game/models/picked`: not checked against the valley's animation picks (HANDOFF open question).
- `cli-anything-godot` install: not checked.
- pixelfx folder and `tools/render.mjs`: not checked on this PC.
- `models/humanoid_base.glb` (used by `make_player_body.py`): not checked that it is in the repo.
- Sculta compiler: not found (section 5).
- `crowd-split`: the 80-nearest rule in valley-mode: not checked.
