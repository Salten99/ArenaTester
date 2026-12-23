# Lane H: materials, shaders, lighting, effects

Base commit 8fdcb77 (branch valley-mode). Read-only. Facts carry a file:line source; anything not read is marked **unchecked**. Cost notes come from reading the code only. No frame times were measured here (that is Lane I).

Note on the working tree: at the start the git snapshot said clean. When this lane ran, `git status` showed modified `game/models/gen/*.png.import` files. This lane changed nothing. The cause is **unchecked**.

## 1. Summary

- 10 shader files in `game/shaders` (469 lines in total) and 2 material files in `game/materials`. Every shader has a user, except `laid.gdshaderinc`, which is an include.
- Lighting and sky are set in three places: the Colosseum scene file, `arena.gd` (code-built sky), and `valley_world.gd` (code-built valley sky). `endless_arena.gd` swaps the light colour, fog colour and fog density for four named looks.
- The post-processing stack on the arena scene is the heaviest part we can see from reading: SSAO, glow, volumetric-style fog, colour adjustment and a tonemapper, all on at once.
- The retro filter (`autoload/retro_look.gd`) is **on by default in code**, which contradicts the brief's "off". See contradictions.
- Effects are mostly placeholder meshes built per call (`vfx.gd`). The 2026-12-18 audit's cost claims are still in the code (damage numbers and blood still have no cap; several effect meshes are still built per call).
- Many new effect ideas are still open tickets (25-29, 30, 40). Ticket 11 is closed and handed over to the Small Magic overhaul.

## 2. Shaders

Each row: what it does (from its header comment), who uses it (grep of `game/`, excluding `.godot/`), and a cost note from reading.

| Shader | What it does | Used by | Cost note (from reading) |
|---|---|---|---|
| `arena_ground.gdshader` | Arena model: grass picture on sand-painted vertices, stone picture on grey stone, plain vertex colour elsewhere (header lines 1-4). Includes `laid.gdshaderinc`. | `materials/arena_ground.tres`, `scripts/arena/arena.gd` | Samples 2 textures and does world-space tile rotation (`laid.gdshaderinc`). Moderate, per pixel. |
| `blood_overlay.gdshader` | Second pass over a character model: blood patches that spread with hurts, plus flash/tint. `unshaded`, `depth_draw_never`. | `scripts/visual/character_model.gd` (`_overlay`) | An extra full draw per overlaid model. Cost scales with the number of models carrying it. **Unchecked:** whether every enemy gets this pass. |
| `cleave_half.gdshader` | Hides everything on one side of a cut plane; back faces glow as a cut face (`cull_disabled`). | `scripts/combat/cleave.gd`, `scripts/combat/combat_tuning.gd` | Cheap: a plane test and a discard per pixel. Its glow is set and tweened in `cleave.gd:194, 228`. |
| `element_skin.gdshader` | Elemental avatar body: crust colour with glowing cracks. Header says "Rough placeholder: Fire first." | `scripts/player/player.gd`, `scripts/visual/character_model.gd`, `tests/tests_player.gd` | **Heavy.** A 3x3x3 = 27-cell 3D Voronoi per pixel (`element_skin.gdshader` line 24 loop). The audit's claim (Fire avatar only) is still true in the header, but the code path that picks it is **unchecked**. |
| `far_crowd.gdshader` | Distant soldiers: one draw per kind, skinned on the GPU from a bone-texture and a per-soldier row texture (header lines 1-6). | `scripts/enemies/far_crowd.gd`, `scripts/enemies/enemy.gd` | Cheap per draw (one draw for many soldiers). Cost is texture fetches per vertex for the bone matrices. |
| `ground.gdshader` | Valley ground: biome vertex colour, a world-space grit or the grass picture where vertex alpha says grass. | `scripts/valley/valley_world.gd` etc. (grep also matched a generic word, so the list is approximate) | Samples grit and grass textures per pixel. Moderate. |
| `ice_snake_skin.gdshader` | Ice Snake skin: bevelled overlapping scales, a diamond pattern, icy rim and shimmer. | `materials/ice_snake_skin.tres`, `scripts/player/spells.gd` | Per-pixel pattern math, no textures in the header. **Cost unchecked** beyond that. |
| `laid.gdshaderinc` | Include: tiles pictures in world space with a cell-based rotation so grass does not repeat in a grid. | `arena_ground.gdshader`, `ground.gdshader` | Adds a few maths ops per pixel. |
| `quicksand.gdshader` | Sunken sand disc with a spiral turning in. `unshaded`, `cull_disabled`. | `scripts/combat/hazard.gd`, `scripts/player/god_moves.gd`, `scripts/combat/combat_tuning.gd` | Cheap (one spiral maths per pixel). |
| `retro_screen.gdshader` | Canvas-item pass: redraws the 3D world at low resolution with square pixels, fewer shades and a dot pattern. HUD drawn after it. | `scripts/autoload/retro_look.gd`, `tuning/retro_screen.tres` | Reads the whole screen (`hint_screen_texture`) every frame. `retro_look.gd` header says the full-size world is still drawn first, so it is not faster. |

Materials:
- `materials/arena_ground.tres` uses `arena_ground.gdshader`; used by `scripts/arena/arena.gd`.
- `materials/ice_snake_skin.tres` uses `ice_snake_skin.gdshader`; used by `scripts/player/spells.gd`.
- Inline materials (not in `.tres`): `scripts/combat/vfx.gd:321` builds a `StandardMaterial3D` through a helper `material(color)`. Whether it is cached or built per call is **unchecked**. Other inline materials in effect scripts were not counted (**unchecked**).

## 3. Lighting, sky and environment, per scene

| Where | Sky | Ambient | Tonemap | Glow | Fog | SSAO | Adjust | Sun |
|---|---|---|---|---|---|---|---|---|
| `scenes/gladiator_arena.tscn` (the Colosseum model, used by `arena.gd:14` `world_scene`) | ProceduralSky, sky/horizon warm | source sky, 0.9 | mode 4, white 6.0 (**mode name unchecked**; 4 is AgX in Godot 4.4+ by my memory, verify) | on, 0.7 intensity, bloom 0.06, blend 1 | on, density 0.0012, sky affect 0 | on, radius 1.5, intensity 1.6 | on, contrast 1.1, saturation 1.05 | DirectionalLight3D, energy 1.6, shadows on, max distance 140 m |
| `scripts/arena/arena.gd:284-300` (`_build_sky`, code-built base) | ProceduralSky (top blue, horizon warm) | source sky, 0.8 | linear | not set | not set | not set | not set | DirectionalLight3D created at line 300 |
| `scripts/valley/valley_world.gd:199-232` | ProceduralSky | source sky, 0.9 | linear ("plain colours") | on, 0.6, bloom 0.08, soft light blend | on, density 0.004, aerial perspective 0.5 | not set | not set | DirectionalLight3D at line 219 |
| `scripts/arena/endless_arena.gd:62-75, 222-229` | (inherits) | (inherits) | (inherits) | (inherits) | colour + density swapped per look | (inherits) | (inherits) | colour and energy of each DirectionalLight3D multiplied per look |
| `scripts/flow/race_preview.gd:36-43`, `scripts/ui/bestiary.gd:102-109` | no sky set | colour 0.8/0.8/0.85, energy 0.7 | default | default | default | default | default | DirectionalLight3D (preview only) |

Per-look table in `endless_arena.gd:62-75`: four named looks (The Colosseum, The Western Town, The Fantasy Forest, The Medieval Castle), each with light colour, energy, fog colour and fog density. Fog density range is 0.0012 to 0.02.

Other lights: OmniLight3D in pickups, hazards, lanterns, shrines, loot spots, the encounter fire and the lightning explosion scene (`arena_hazard.gd:99`, `arena_pickup.gd:34`, `endless_arena.gd:695`, `weapon_pickup.gd:87`, `encounter_site.gd:127, 141`, `loot_spots.gd:84, 159`, `shrines.gd:55`, `valley.gd:304`, `valley_world.gd:926`, `character_model.gd:343`, `models/own/fx/lightning/lightning_explosion.tscn`). **Unchecked:** how many can be lit at the same time in one fight.

Cost notes from reading:
- Arena scene: SSAO + glow + fog + adjustments + shadowed sun are all on together. These are full-screen passes and are the most likely frame-time cost in the Colosseum. **Measured cost: unchecked** (Lane I).
- Each `OmniLight3D` added per pickup or per fire adds lighting work. No count limit was found.
- The arena and valley skies are code-built; the Colosseum sky is in the scene file. Two sources of truth for "the sky".

## 4. Retro filter

- `scripts/autoload/retro_look.gd`: `CanvasLayer` at layer -1 with a full-screen `ColorRect` that uses `tuning/retro_screen.tres` (line 57 `visible = Meta.data.get("retro_look", true)`).
- Default: **on** when the profile has no `retro_look` key (line 57). Toggle key O (`controls.gd:11`), stored in the profile (line 68).
- `paint(mat)` (lines 24-35): nearest filter with mipmaps and a grit texture on any model without its own texture. This runs for all non-user models.
- **Unchecked:** whether the user's `profile.json` has `retro_look` set. That decides what the user sees now.

## 5. Effects

Files and what they hold (from reading headers and grep; line counts measured):

| File | Lines | What it does | Status |
|---|---|---|---|
| `scripts/combat/vfx.gd` | 384 | Placeholder effects from simple meshes: rings (`ring`, TorusMesh built per call, line 10), bursts (SphereMesh per call, line 24), bolts (BoxMesh per call, line 43), damage numbers (Label3D + tween, line 54), blood (line 78), stains (line 116), sparks (166), armour pieces (196), chunks (242), blood splat (273), blood pool (291), box (310), ghost after-image (342). | Header line 3: "Placeholder effects built from simple meshes." |
| `scripts/combat/element_fx.gd` | 621 | Element effects by style table, e.g. "Sand" at line 24 (`puff`, `billow`), particle sets, dust puffs. Line 468 has a comment about a per-effect limit on dust puffs (value **unchecked**). | Sand overhaul (2026-12-05) is in code. The SAND_FX_PLAN "Today" table describes the old cubes; that is history. |
| `scripts/combat/ultimate_fx.gd` | 414 | Ultimate effects, e.g. an orbital laser sweep for Light (line 199). | Details **unchecked**. |
| `scripts/combat/swing_trail.gd` | 57 | Weapon swing trail. | **Unchecked** in detail. |
| `scripts/combat/sfx.gd` | (lane J) | Sound, not visual. | See Lane J. |

Cost notes from the 2026-12-18 audit, rechecked by reading:
- **Damage numbers, no cap:** `vfx.gd:54-77` creates one `Label3D` and a tween per call. No cap, budget or limit found in `vfx.gd` (grep for cap/budget/limit found only an unrelated line 337). **Still present.**
- **Blood, no per-frame budget:** `vfx.gd:78-82` scales drops by `gore_amount` (a dev tuning value, `combat_tuning.gd:642`, not a player setting). `stain_count()` at `vfx.gd:160-163` only filters dead stains; it does not stop new ones. **Still present.**
- **Meshes built per call:** `ring` (line 10), `burst` (line 24), `bolt` (line 43) create a new mesh per call. `blood` drops and stains use cached meshes (`_drop_mesh` line 74-90, `_stain_mesh` line 113-128). The audit lists `blood_splat` and `blood_pool` too (lines 273, 291); **not re-read in full**. **Still present** for the three verified.
- **`_snake_tube` rebuilt per frame:** `scripts/player/spells.gd:1044, 1084` (comment says "rebuilt each frame"). Present. The "2,300 small arrays per frame" figure is **unchecked**.
- **`find_bone("upperarm.l")` per frame:** `scripts/visual/character_model.gd:457, 1192`. Present. Whether it runs every frame in the IK path is **unchecked**.
- **HUD formats hidden stats:** `scripts/ui/hud.gd:215` writes the stats text; `hud.gd:119` hides the label. Whether the write runs every frame is **unchecked** here (Lane K covers HUD updates).
- **Reinforcement reserve growth:** not checked in this lane.

Placeholder vs final (from headers and tickets):
- `vfx.gd` is placeholder by its own header.
- `element_skin.gdshader` is "Rough placeholder: Fire first" by its header.
- Ticket 11 (effects look, 2026-11-25) is **closed** on 2026-12-18 and taken over by the Small Magic overhaul (`plans/small-magic-overhaul/PLAN.md`).

## 6. Open tickets and plans that touch this lane

| Item | Status (from file) | Touches |
|---|---|---|
| `plans/wayfinder/tickets/11-effects-style.md` | closed, taken over 2026-12-18 | style decision |
| `25-spell-post-pass.md` | open, phase 1, blocked by "Godot and Jolt facts for mass destruction" | a CompositorEffect post pass (not in code: the only screen pass in code is `retro_screen`) |
| `26-warm-grade.md` | open, phase 1, not blocked | the arena lighting, grade, "WorldEnvironment first" decision recorded |
| `27-particle-pools.md` | open, blocked by ticket 17 (the bench) | particle pools, Label3D pool, 3D sound voice pool, effect mesh pools |
| `28-sand-floor.md` | open, phase 2 | height-map sand, `HeightMapShape3D` rebuild cost (council note) |
| `29-arena-fire.md` | open, phase 2 | fire grid |
| `40-effect-warmup.md` | open, blocked by 27 | warm every effect during loading. Says the Play arena "already builds each roster type while it loads" (**unchecked**). |
| `plans/SAND_FX_PLAN.md` | plan dated 2026-12-05 | sand effects; the code now has the `Sand` style (`element_fx.gd:24`). Implementation completeness **unchecked**. |
| `plans/small-magic-overhaul/` | PLAN.md, analysis, brief, council, research | the umbrella plan for this lane |

## 7. Gaps (nothing covers these today)

- No screen-space pass for the spell look (ticket 25 is open). The only screen-space pass is the retro filter.
- No particle pool, no damage-number pool, no effect-mesh pool. Everything is created per call (see section 5).
- No effect warm-up (ticket 40 open).
- No per-effect budget or soft cap (ticket 27 open).
- No player setting for gore, shake, retro or effect density. Only tuning exports exist.
- No frame-time measurement in this lane.

## 8. Contradictions

1. **Retro filter default.** The lane brief and the task say "off". `retro_look.gd:57` defaults to on (`get("retro_look", true)`). **Which one is right depends on the user's profile.** Unchecked.
2. **Sky source.** The Colosseum sky is in the scene file (`gladiator_arena.tscn`), the valley and arena skies are in code (`valley_world.gd:199`, `arena.gd:284`). Two places to change the look.
3. **Tonemapper.** The Colosseum uses tonemap mode 4 with white 6.0 (scene file). The valley and arena use linear (`valley_world.gd:211`, `arena.gd:296`). The valley comment says "Retro look: plain colors, no film curve", which only fits if the retro filter is meant to be on in the valley. Intent **unchecked**.
4. **Audit "Fire avatar only" for element_skin.** Still true in the header. The code path that selects it is **unchecked**.

## 9. Unchecked list

- Frame cost of each shader and post effect (needs Lane I).
- Whether the user's `profile.json` has `retro_look`.
- Whether `retro_look` is wanted on by default (question below).
- `ultimate_fx.gd`, `element_fx.gd` and `swing_trail.gd` beyond the lines named.
- `blood_splat` and `blood_pool` mesh creation (audit says per call).
- Inline material caching in `vfx.gd:321`.
- Number of OmniLight3D that can be lit in one fight.
- Whether `_overlay` (blood) runs on every enemy.
- Colosseum tonemap mode name (4).
- Whether `find_bone` runs per frame in all paths.
- `element_fx.gd:468` per-effect dust cap value.

## 10. Questions for the user (unanswered)

1. Should the retro filter be on or off for a new player? The code says on, the brief says off.
2. Should the Colosseum, the valley and the arena share one sky and one grade, or keep three?
3. Do the damage numbers and blood need a cap, a player setting, or neither? (Design call. Not decided here.)
4. Is the Fire avatar (`element_skin`) still wanted as a placeholder, or should it wait for ticket 25/26?
