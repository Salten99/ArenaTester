# Lane G: animation (state at 8fdcb77, 2026-12-19)

Read-only audit. Nothing in the repo was changed. Godot was not run. Facts are marked with their source. Anything not checked is marked **unchecked**.

## 1. Summary

- One humanoid rig is used for every person: KayKit **Rig_Medium**, 23 bones (verified in all five `kaykit/animations/*.glb` files).
- Five KayKit animation files give 76 real clips (plus 5 T-Poses): General 14, CombatMelee 21, CombatRanged 19, MovementAdvanced 12, MovementBasic 10 (counted from the GLB JSON, not from the game).
- Retargeting: a live retarget tool exists (`scripts/visual/anim_retarget.gd`) that copies world-space bone rotations from a source rig (UAL or Human pack) to Rig_Medium. Its outputs are baked as `.res` libraries. The UAL library is **only loaded by tests**, not at runtime. The throws library (`models/human/throws_rig_medium.res`) **is** loaded at runtime.
- The UAL source packs needed to rebake the UAL library are **not in this repo**. Only `asset_library/human-throwing/` exists.
- Missing clips (from the wayfinder research, confirmed against the KayKit file list): no stagger, no knockdown, no get-up, only one unarmed punch and one kick, and enemy reactions are only `Hit_A`, `Hit_B`, `Death_A`, `Death_B`.
- Stretch fix: `_no_zero_scale` (character_model.gd line 1281) turns zero-size scale keys into full size on load. It is needed because KayKit's `Spawn_*` clips begin at zero scale.
- IK: one TwoBoneIK3D (left hand to a two-handed weapon's grip, character_model.gd line 468). Head and spine aim and hit-lean are done by code modifiers.
- Ragdolls: humanoids use a PhysicalBoneSimulator3D on 12 Rig_Medium bones (character_model.gd lines 30 to 37). Animals and monsters do not use bones: `beast_model.gd` tumbles the whole body as one solid.
- Non-human rigs: beasts use their own clip names through a role map (`beast_model.gd` lines 11 to 28). Four-legged characters (centaurs) get extra leg bones and a gait (character_model.gd lines 10 to 24). The Colossus's model file **does not exist** under that name (section 6).

## 2. Rigs in use

| Rig | Used by | Bones | Source | Verified |
|---|---|---|---|---|
| KayKit Rig_Medium | every person (`gen/race_*`, `gen/<race>/`, `own/barb_*`, `own/player_body`, `free/` people, `gen/barb_*`) | 23 | `kaykit/animations/Rig_Medium_General.glb` (all five files share the same 23 joints) | yes (GLB JSON) |
| Free animals (Quaternius) | `free/animal_*` (64 rigged free files) | 28 (horse), 46 (bighorn), other values per model | `free/` | yes for the samples checked (horse, bighorn). The others: **unchecked** |
| Beast rigs (gen) | `gen/beast_*`, `gen/animal_*`, `gen/barb_*` animal variants | 11 (hawk, as sampled) | `gen/` | sample only: hawk 11 bones. The rest: **unchecked** |
| Own mounts | `own/mount_war_ram.glb` | 30 | user | yes |
| Own horde slime | `own/horde_slime.glb` | none (no skin, 3 clips) | user | yes |
| Gen people (static) | `gen/race_human.glb`, `own/barb_berserker.glb` | 23 (Rig_Medium) with no clips of their own | | yes |

Note: the 355 rigged `gen/` files are mostly people (Rig_Medium) and beasts. This table covers samples. A full per-file bone count is **unchecked**.

## 3. Animation libraries and every clip (from the GLB files)

Loaded by `ModelRegistry.animation_files()` (`scripts/visual/model_registry.gd` lines 17 to 38). The own folder `models/own/animations/` is read first (it does not exist here), then these five:

| File | Clips (real, excluding T-Pose) | Count | Used for |
|---|---|---|---|
| `Rig_Medium_General.glb` | Death_A, Death_A_Pose, Death_B, Death_B_Pose, Hit_A, Hit_B, Idle_A, Idle_B, Interact, PickUp, Spawn_Air, Spawn_Ground, Throw, Use_Item | 14 | idle, death, hit, spawn (Spawn_Ground is the get-up, per character_model.gd line 1277), pick up, throw, use |
| `Rig_Medium_CombatMelee.glb` | Melee_1H_Attack_Chop, _Jump_Chop, _Slice_Diagonal, _Slice_Horizontal, _Stab; Melee_2H_Attack_Chop, _Slice, _Spin, _Spinning, _Stab; Melee_2H_Idle; Melee_Block, _Block_Attack, _Block_Hit, _Blocking; Melee_Dualwield_Attack_Chop, _Slice, _Stab; Melee_Unarmed_Attack_Kick, _Punch_A; Melee_Unarmed_Idle | 21 | all melee (STRIKES table, character_model.gd lines 681 to 690) |
| `Rig_Medium_CombatRanged.glb` | Ranged_1H_Aiming, _Reload, _Shoot, _Shooting; Ranged_2H_Aiming, _Reload, _Shoot, _Shooting; Ranged_Bow_Aiming_Idle, _Draw, _Draw_Up, _Idle, _Release, _Release_Up; Ranged_Magic_Raise, _Shoot, _Spellcasting, _Spellcasting_Long, _Summon | 19 | bows, guns, spells |
| `Rig_Medium_MovementAdvanced.glb` | Crawling, Crouching, Dodge_Backward, Dodge_Forward, Dodge_Left, Dodge_Right, Running_HoldingBow, Running_HoldingRifle, Running_Strafe_Left, Running_Strafe_Right, Sneaking, Walking_Backwards | 12 | dodge, strafe, crouch |
| `Rig_Medium_MovementBasic.glb` | Jump_Full_Long, Jump_Full_Short, Jump_Idle, Jump_Land, Jump_Start, Running_A, Running_B, Walking_A, Walking_B, Walking_C | 10 | move and jump |

Total: 76 clips (plus 5 T-Pose clips, which are skipped by name in `character_model.gd` line 1262).

Other libraries (`.res`, not `.glb`):

| Library | Loaded at runtime? | Clips | Notes |
|---|---|---|---|
| `models/human/throws_rig_medium.res` | **yes** (`character_model.gd` line 1235, `HUMAN_CLIPS`) | **unchecked** count (`.res` not parsed) | created by `tests/retarget_human.gd` from `asset_library/human-throwing/*.fbx` (Human Throwing pack). Clips: `Human_ThrowBall`, `Human_ThrowWeapon`, `Human_ThrowSpear`, `Human_ThrowBoomerang` (from STRIKES and HOLD_AT) |
| `models/quaternius/ual_rig_medium.res` | **no** (tests only: `tests/anim_library.gd` line 13, `tests/tests_arena.gd` line 259) | **unchecked** count | created by `tests/retarget_ual.gd` from UAL1 and UAL2 (prefixes `UAL1_`, `UAL2_`). **Contradiction**: the wayfinder ticket (12) says UAL is in use. It is not in runtime code. |

Beast clips (per model, from the GLB JSON):

| Model | Clips |
|---|---|
| `free/animal_horse.glb` | Death, Gallop, Idle, Jump, Walk (5) |
| `free/animal_bighorn.glb` | Attack_Headbutt, Death, Gallop, Gallop_Jump, HitReact, Idle, Walk (7) |
| `gen/beast_hawk.glb` | Attack, Death, Gallop, HitReact, Idle, Jump, Walk (7) |
| `own/mount_war_ram.glb` | same 7 names as bighorn (7) |
| `own/horde_slime.glb` | Attack, Idle, Walk (3) |

The `free/` animal files have 5 or 7 clips. The beast map (section 4) reads these names by role.

## 4. Retargeting

Tools (verified):

- `scripts/visual/anim_retarget.gd` (class `AnimRetarget`): copies each source bone's world rotation change from its reference T-pose onto the partner bone of the target (`solve_frame`, line 43). The hips move too (position). It runs at 30 fps (`FPS := 30.0`, line 27).
- Bone maps: `UAL_MAP` (line 12) and `HUMAN_MAP` (line 20). Missing bones (clavicles, neck, spine_02, fingers) are skipped.
- `load_library_glb` (line 150) finds source packs in `res://../asset_library/`, which is the repo root `asset_library/`. Verified: only `human-throwing/` is there.
- `tests/retarget_ual.gd` and `tests/retarget_human.gd` run as scenes (`*.tscn`). They are not run by `tools/run_tests.py` (checked: the runner only starts `tests/test_main.tscn` and `tests/valley/valley_main.tscn`). Whether `test_main` covers the library tests is **unchecked**.
- Other test scenes: `anim_library`, `clip_probe`, `clip_shots`, `retarget_human`, `retarget_ual` (all `tests/*.tscn`).
- `tools\retarget_ual.bat` is named in the header of `retarget_ual.gd`. The `.bat` is **not in this repo** (`tools/` has `open_editor.bat`, `play.bat`, `run_tests.bat`, not `retarget_ual.bat`; verified by listing).

Status: the throws retarget is done and shipped as a `.res`. The UAL retarget is done (baked `.res` exists), but not used at runtime. Rebaking the UAL library is blocked here (missing source packs).

## 5. The stretch fix (`_no_zero_scale`)

- Location: `scripts/visual/character_model.gd` lines 1276 to 1287. Called in the library build loop at line 1264 for every KayKit clip.
- What it does: any `TYPE_SCALE_3D` key whose value is zero becomes `Vector3.ONE`.
- Why (comment, lines 1276 to 1280): KayKit's `Spawn_*` clips pop the body in from zero size. A zero-size body showed for a frame, or longer in field battles, and the hand IK on zero-length arms threw the mesh across the screen.
- Scope: only scale tracks. Position and rotation are not changed. Clips from the throws library do not pass through this function (`HUMAN_CLIPS` at line 1235 is only `_refit`), so zero-scale keys there would not be fixed. **Unchecked** whether the throws clips contain zero scale keys.
- Test: none found by name in `tests/` (a grep for `zero_scale` returned only the definition and one call). **Unchecked**: whether any test covers it.

## 6. IK, aim, hit-lean and sitting

- Two-handed hold (`_hold_with_both_hands`, character_model.gd lines 456 to 481): a `TwoBoneIK3D` named `LeftHandIK` on `upperarm.l` → `lowerarm.l` → `wrist.l`, aimed at the grip. Two-handed weapons play `TWO_HANDED_ANIMS` (line 79) so the IK only closes the last gap. Walking has no two-handed clip, so the IK alone handles it (comment, line 77).
- IK release: `free_left_hand` (line 604), and `_hand_ik_back` (line 623) returns it after a ragdoll (a zero-size bone can't be bent, line 625).
- Aim: `set_aim_pitch` (line 184), a code modifier that tilts the spine and head (line 277 `_aim`).
- Hit-lean: `set_hit_lean` (line 200). A spring modifier shares the bend over hips (0.15), spine (0.35), chest (0.5) (line 220). Used on hits.
- Sitting: `set_sitting` (line 248).
- Strike timing: `play_strike` (line 699) plays a clip and holds at a strike frame (`STRIKES` table). A held blow waits 0.06 s (`STRIKE_LEAD`) and snaps in 0.033 s (`STRIKE_SNAP`). Spear throws hold at 1.07 s (`HOLD_AT`), when the hand is 1.30 m up.
- Split (upper and lower body): `set_split` (line 767), uses `upper_clip()` and `_upper_body_library` (lines 803 to 845), so a walk can run on the legs while the upper body does an attack.

## 7. Ragdolls

Humanoids (`character_model.gd`):

- `RAGDOLL_BONES` (lines 30 to 37): 12 capsules on `hips`, `spine`, `chest`, `head`, both arms and legs (lower arm and lower leg reach to the wrist and foot).
- `MAX_RAGDOLLS := 10` (line 38). Static count `ragdolls` (line 41).
- Physics layer 6 (`RAGDOLL_LAYER := 1 << 5`, line 40), so ragdolls hit the ground and walls, not other bodies.
- Entry: `ragdoll(impulse)` (line 488). Uses `PhysicalBoneSimulator3D` (`_ragdoll`, line 44).
- The falling bone is heavier than the rising one (`FallBone`-style, line 536).
- Head pop: `pop_head` (line 548) and `head_popped` (line 555). The head is moved after the ragdoll pose so it is not put back (line 529).
- Ragdoll exit: `unragdoll` (line 610) frees the simulator. Comment (lines 616 to 618): stop or free the simulator first, or Jolt gets zero-sized bones.
- Sink: `sink_ragdoll` (line 638) removes the ground contact before the body is freed.

Animals and monsters (`beast_model.gd`):

- Not bones. `ragdoll(impulse)` (line 132) pauses the animation at its speed (`anim.speed_scale = 0.0`, line 158) and tumbles the whole body as one solid (comment: animal skeletons would drop through the ground in their death clip). A limp body class (lines 165 to 172) falls heavier than it rises.
- `freeze_limp` (line 192) and `unragdoll` (line 199) restore the idle role.

## 8. Non-human rigs and role maps

- Beast roles (`beast_model.gd` lines 11 to 28): `idle`, `walk`, `run`, `attack`, `hit`, `death`, `jump`. For each role a list of clip names is tried in order (e.g. `walk`: Walk, Spider_Walk, Run, Gallop; `hit`: Idle_HitReact_Left, HitReact, HitRecieve). The `ROLE_OF` map (line 11) is the KayKit name → role map for people.
- A beast with no matching clip gets code-driven motion (`STEP_RATE` and `BOB`, lines 49 and 50). Models with no animations at all use this path (the header of `beast_model.gd`, lines 6 to 8, names a poly.pizza bear, which is **not** in this repo; unchecked).
- Birds: `_find_bird_wings` (line 254) finds the wing bones on the bird skeleton.
- Quadrupeds with extra legs: `QUAD_LEGS` (`quad_fl`, `quad_fr`, `quad_bl`, `quad_br`), gait tables `QUAD_PHASE` and `QUAD_GAIT` (character_model.gd lines 22 to 24). Used for the centaur's horse half (comment, line 10).
- Shared libraries are keyed by skeleton shape (`_shape_key`, line 1290). Rigs share a library only if the position bones (`POSITION_BONES`, line 1284) agree within a centimetre (audit note, 2026-11-17). A minotaur and a cat once got the same shoulders, 6 cm off.

## 9. Gaps (animation)

From the wayfinder research (tickets 12 and 14), checked against the GLB clip lists above:

- **Stagger**: none in KayKit. The enemy reaction ticket (14) is still `open` (grilling, HITL), so no clip has been chosen. Only `Hit_A` and `Hit_B` exist.
- **Knockdown** and **get-up**: none. `Spawn_Ground` is used as a stand-in for get-up (character_model.gd line 1277).
- **Launched**: none. Uses ragdoll instead (section 7).
- **Unarmed combos**: one punch (`Melee_Unarmed_Attack_Punch_A`) and one kick (`Melee_Unarmed_Attack_Kick`). No combo.
- **Heavy and finisher variety**: 2H has chop, slice, spin, spinning, stab (5). The ticket asked for more.
- **Beasts**: each has 3 to 7 clips. No beast has a stagger or knockdown.
- **Spells**: KayKit has `Ranged_Magic_*` (5 clips). No per-element cast differs.
- **Colossus** (see section 10): no model under its code name.
- **UAL 2** combos and kicks: not in runtime (section 3), and the source packs are not here (section 1).
- **Mixamo**: not used. The ticket lists it as the last fallback.

## 10. Contradictions and risks

- **UAL in use?** Ticket 12 says "`anim_retarget.gd` handles Quaternius UAL" (implying it is used). Runtime code does not load `ual_rig_medium.res`. Only tests do. So UAL clips are **not** in the game.
- **Colossus**: `endless_arena.gd` line 32 says `const COLOSSUS := "monster_colossus"` and calls it a "stand-in model until its own". `find` shows no file named `monster_colossus*` anywhere under `game/models/`. The only colossus model is `gen/unit_angel_marble_colossus.glb`. Whether `monster_colossus` is resolved through the data tables to that file is **unchecked**. If not, the boss has no model.
- **Retarget tests and `tools\retarget_ual.bat`**: the header of `retarget_ual.gd` names `tools\retarget_ual.bat`. That file is absent from this repo.
- **`_no_zero_scale` scope**: applied only to the KayKit clips in the build loop (line 1264). Throws clips use `_refit` only (line 1236 to 1238). If throws contain zero scale keys, the same bug could return (**unchecked**).
- **Animation files in ModelRegistry**: the registry checks `models/own/animations/` (not present), and the throws `.res` is loaded separately in `character_model.gd`. So "every animation library" is spread over two places. This is not a bug, but it is two paths for the same kind of data.
- **Rig note**: `tests/clip_probe.gd` and `tests/anim_library.gd` load the KayKit files directly, so they test the same 76 clips as the game.

## 11. Unchecked list

1. Clip count of `throws_rig_medium.res` and `ual_rig_medium.res` (`.res` not parsed).
2. Whether any throws clip has zero scale keys (does `_no_zero_scale` need to reach it?).
3. Bone counts for every rigged `gen/` and `free/` file (only samples were read).
4. Whether `monster_colossus` resolves to a file through the data tables, and what it shows if not.
5. Whether `test_main.tscn` covers the anim-library and retarget scenes.
6. Whether any test covers `_no_zero_scale`.
7. The poly.pizza bear referred to in `beast_model.gd` header: whether it exists (not in repo).
8. Whether the KayKit files have an external texture (no embedded images in the GLB JSON).
9. Whether the wayfinder research's UAL 2 clip names match the ones the retarget expects (`UAL2_Standard.glb`, path in `retarget_ual.gd`).
10. Exact behaviour of `set_split` on every model (only the code path was read).
11. Whether the ragdoll bone set (12 bones) matches all rigs (beasts do not use it; centaur and other extra-leg rigs were not checked).

## 12. Questions for the user

1. Ticket 14 (enemy reactions) is still open. Do you want to pick the clips for stagger, knockdown and get-up now, or wait until the 2.0 plan?
2. The UAL library is baked but not used at runtime. Do you want it wired into the game for the combos and kicks, or dropped?
3. The UAL source packs are not in this repo. Can you point to where they are (Pantheon Valley `asset_library/`?), so the library can be rebaked?
4. Is `monster_colossus` meant to be a model of its own? Right now there is no file under that name.
5. Are the beasts meant to keep their own clip names (Gallop, HitReact), or should they all use the same role set?
6. Do you want a test that every `Spawn_*` and throws clip is free of zero-scale keys?

## 13. Files read

- `game/scripts/visual/character_model.gd` (lines 1 to 40, 77 to 82, 184 to 300, 456 to 500, 610 to 700, 767 to 850, 1235 to 1300)
- `game/scripts/visual/beast_model.gd` (lines 1 to 60, 100 to 240)
- `game/scripts/visual/anim_retarget.gd` (lines 1 to 160)
- `game/scripts/visual/model_registry.gd` (lines 1 to 60)
- `game/tests/retarget_ual.gd`, `game/tests/anim_library.gd` (headers and paths)
- `docs/wayfinder/tickets/12-animation-sources.md`, `14-enemy-reaction-animations.md`
- GLB JSON chunks of `kaykit/animations/*.glb`, `free/animal_horse.glb`, `free/animal_bighorn.glb`, `gen/beast_hawk.glb`, `own/horde_slime.glb`, `own/mount_war_ram.glb`, `own/barb_berserker.glb`, `gen/race_human.glb`
