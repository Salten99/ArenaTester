# Arena Game: systems inventory (read-only)

Scope: `C:/Users/samue/Desktop/ArenaGame/game`, Godot 4.7, third-person gladiator horde fighter. Line numbers are from the current `main` working tree (clean at start). Nothing was changed.

## 1. Arena and world

**Base class and build path.** `scripts/arena/arena.gd` defines `class_name Arena extends Node3D` (line 1). It is the fight scene base. `_ready` (line 40) runs `_begin` (124), `_prepare_run` (131) and `_build_level` (137). `_build_level` uses a world scene if `world_scene` is set, otherwise `_build_world` (258). `_build_world` builds a flat 60 m floor (`ARENA_SIZE := 60.0`, line 6) and four 3 m walls, plus four 2x4x2 pillars at (±12, ±12). Everything goes through `_box` (295), which makes a `StaticBody3D` on layer `0b001` with a `BoxShape3D` and a `StandardMaterial3D`. `_build_sky` (272) makes the sky, ambient light and sun.

**Endless arena.** `scripts/arena/endless_arena.gd` (774 lines) extends `Arena`. It holds a `SETTINGS` array (line 68) of four themed arenas: Colosseum, Western Town, Fantasy Forest and Medieval Castle. Each sets light, fog, a stone colour and an `obstacles` key, and some add their own `ground` size. `_build_level` (214) applies the setting (light colour and energy, fog, and a duplicated `Environment`), then dispatches on `look.obstacles` to:
- `_build_colosseum` (250): sand pit, gates cut through stands.
- `_build_town` (287).
- `_build_forest` (328).
- `_build_castle` (371): one corner tower is "crumbled into a rubble ramp" (line 389, rubble at 394). This is a baked prop, not a physics effect.

Building helpers, all `StaticBody3D` on layer `0b001`:
- `_ring_wall` (460): a ring of blocks with four gates, built with a `SurfaceTool` merge and one `BoxShape3D` per block. It can be marked `climbable` (group "climbable").
- `_fence` (494), `_ramp` (501), `_slab` (508), `_hill` (515), `_deco` (538), `_swing_column` (565) returns a `LedgeAnchor`.
- `_obstacle` (574) and `_paint` (580).
- `_scenery` (421) places imported `.glb` models.
- `_house` (448) and `_tower_merlons` (438).

Other endless-arena pieces: `ON_FIELD := 8` (line 47), `WAVE_GAP := 5.0`, `HAZARD_RING := 15.0 * ARENA_SCALE`, and `ARENA_SCALE := 1.25` (line 19). `_build_hazards` (600) places traps. `open_gate` (657) makes the exit gate, an `Area3D` with `collision_mask = 0b010` (player only). `spawn_points` (712) and `go_through_gate` (755) also live here.

**Wave sizing.** `wave_units` (104) gives `count = ceil((START_SIZE + GROWTH * index) * COUNT_MULT)`, with `START_SIZE := 4`, `GROWTH := 1`, `COUNT_MULT := 3.3` (lines 9-15). Every third unit is a shooter or caster from `CASTER_FROM := 2`. Units walk in `ON_FIELD` at a time as reinforcements (`_queue_wave`, 638).

**Test arena.** `scripts/arena/test_arena.gd` (106 lines, `class_name TestArena`) extends `EndlessArena`. It is the Test scene.

**Tutorial, museum, field battle.**
- `tutorial_arena.gd` (99 lines).
- `museum_arena.gd` (103 lines).
- `field_battle.gd` (517 lines, `class_name FieldBattle extends Arena`, scene `res://scenes/field_battle.tscn`). It has five maps: river, plain, pass, village and beach. The river is a plane mesh (line 279). Armies are regiments (`Enemy.team`). Its ground is a `PlaneMesh` at layer `0b001` (line 271).

**Other arena props.**
- `arena_course.gd` (42 lines): a course, layer `0b001` at line 13.
- `arena_hazard.gd` (165 lines, `class_name ArenaHazard`): spike walls and fire pits. Throwing an enemy into spikes kills it. Layer `0b001` at line 62. `ArenaHazard.fire_blast` is called by breakables.
- `ballista.gd` (92), `rally_banner.gd` (93), `weapon_rack.gd` (46), `weapon_pickup.gd` (110), `arena_pickup.gd` (49), `jail.gd` (24), `wave_director.gd` (138, `WaveDirector.BASIC_UNIT`), `debug_tools.gd` (38, F1 list).

**Collision on arena geometry.** Every static arena body is on layer 1 (`0b001`). The Arena's own `_catch_chain` (line 90) gives some bodies `Chain.CATCH_LAYER` (1 << 6, mask 0) so the chain hooks branches but bodies pass through. `arena.gd` lines 100-101 do this.

**Summary.** All arena geometry is static and built in code, and it does not change at runtime. Nothing is deformable. The only runtime-changing world geometry is breakable props (section 2).

## 2. Destruction today

**Breakable props.** `scripts/combat/breakable.gd` (133 lines, `class_name Breakable extends Node3D`). `KINDS := ["barrel", "crate", "hay", "cart", "market_stand"]` (line 9). Each kind has a pre-made broken model, `res://models/gen/world/<kind>_broken.glb`, made by Pantheon Valley's `tools/blender/make_props.py`. Constants: `PIECES_LAST := 5.0`, `PUSH := 5.0`, `UP := 3.0`.

- `attach` (static, line 22): adds a `Breakable` child to a placed prop model, only if the kind is in `KINDS` and the broken `.glb` exists.
- `smash_near` (static, line 46): breaks every prop within `radius + reach()` of a point, by looping the `breakables` group. Radius is flat (y ignored).
- `smash_line` (static, line 58): a strip of `smash_near` calls along a line.
- `reach()` (line 84): half the larger flat AABB width, measured once.
- `smash(from)` (line 98): the core. It removes the node from the group, and if `explosive` (oil barrel) calls `ArenaHazard.fire_blast` with `GameData.tuning.barrel_blast_radius`. It loads the broken scene and, for each mesh piece, builds a `RigidBody3D` with a `ConvexPolygonShape3D` from `m.mesh.create_convex_shape(true, false)` (line 111). It sets `collision_layer = CharacterModel.RAGDOLL_LAYER` (1 << 5) and `collision_mask = 0b001` (world and buildings, not feet). It gives each piece an outward linear push of `PUSH` and `UP` with random factors, and random angular velocity. Each piece's tween waits `PIECES_LAST` (5 s, ±20%), shrinks its scale to 0.01 over 0.6 s, then calls `queue_free`.
- Old parent model is freed at the end.

**Who calls the breakables.** `Breakable.smash_near` and `smash_line` are called from hits: your swings, abilities and blasts. `projectile.gd` line 85: "your shots knock chunks out of buildings". `Throwable` (`throwable.gd`) has its own debris (see below).

**Thrown items.** `scripts/combat/throwable.gd`: `DEBRIS_SCALE := 1.33`, `DEBRIS_CHUNKS := 9` (line 194). On break it calls `Vfx.burst` and `Combat.shake(0.12 * DEBRIS_SCALE)` (171-172), then `Vfx.chunk` nine times (174-175). It also breaks into its kind's own broken model. Throwables are seeded by `arena.gd` (`Throwable.make`, line 147-ish, 8 items on a 9 m ring).

**Vfx chunks (the debris pool).** `scripts/combat/vfx.gd` line 239: `CHUNKS_MAX := 80`. `Vfx.chunk` (242) makes a `RigidBody3D` box that is not a real mesh chunk, with collision layer 0 and mask `0b001`, and an `angular_velocity` spin. It is added to group `chunks`. If the group count is at the cap, the new chunk is skipped. After 4 s it freezes, shrinks over 0.5 s, then frees. Callers: `enemy.gd:1137`, `ability_runner.gd:224`, `god_moves.gd:129, 190, 402, 426`, `player.gd:809`, `spells.gd:265, 1198, 1245, 1318`.

**Caps relevant to debris.**
- `Vfx.CHUNKS_MAX = 80` (vfx.gd 239). This is the only cap on boxy debris.
- `Breakable` pieces are not in the `chunks` group, so they are NOT counted by `CHUNKS_MAX`. They are uncapped in count. Each broken prop adds several `RigidBody3D` pieces with convex hulls, each living 5 s plus 0.6 s.
- `CharacterModel.MAX_RAGDOLLS := 10` (character_model.gd line 38) caps humanoid ragdolls. `BeastModel` uses the same cap (beast_model.gd 133). `Breakable` does not use it.

**Hull simplification.** The only hull code is in `Breakable.smash` (line 111). It calls `create_convex_shape(true, false)`, meaning "simplify = true, no clean", and rebuilds the points by applying the basis. Per the last commit (52d2431), breaking props no longer runs the costly simplify path (it went from 115-154 ms to about 1 ms). Keep `create_convex_shape` as the hull source for any new debris.

**Other destruction and rubble.**
- Enemy death: `enemy.gd` 1137 spawns chunks by kill intensity.
- The ram: `spells.gd:1317` (`ram_shed_chunks := 2` in tuning, combat_tuning.gd 455) sheds chunks from the Crush ram.
- Launch and ragdoll: `enemy.gd` `launch_from_hit` (575), and the ram-knocks-into-enemies path (`_ram_left`, 73, 888-914).
- Castle rubble (endless_arena.gd 389-394) is baked, not physics.
- No plane slicing, no voxel or CSG carving, no terrain digging. Grep for "slice", "cut", "plane" finds only the weapon anims and the `PlaneMesh` water.

## 3. Physics

**Engine.** `game/project.godot` line: `3d/physics_engine="Jolt Physics"`. Jolt is the 3D engine.

**Layers (bit masks, from the code):**
- bit 1, `0b001` = world (arena geometry, props, ground, chunks' mask).
- bit 2, `0b010` = player (player.gd 91: `collision_layer = 0b10`; the gate's mask uses it too).
- bit 3, `0b100` = enemies (enemy.gd 141: `collision_layer = 0b100`; enemies' mask is `0b001`, world only, 139, with crowding done by separation code).
- bit 6, `1 << 5` = ragdoll layer (`CharacterModel.RAGDOLL_LAYER`, character_model.gd 40). Ragdolls and Breakable pieces are on it and hit only the world.
- bit 7, `1 << 6` = `Chain.CATCH_LAYER`: only the chain catches on it (branches). Bodies and camera pass through.
- Player mask is `0b101` (world and enemies, player.gd 92). The dodge and some chain states drop it to `0b001`.
- Camera arm mask is `1` (camera_rig.gd 47): the arm stops at world geometry.

**Ragdolls.** `character_model.gd`:
- `ragdolls` static counter (line 41), `MAX_RAGDOLLS := 10` (line 38).
- `ragdoll(impulse)` (489) builds a `PhysicalBoneSimulator3D` on the skeleton, keyed on the "hips" bone.
- `beast_model.gd` has a limp variant (`_limp.collision_layer = RAGDOLL_LAYER`, line 140, `ragdoll` at 133).

**Knockback and launch.** `enemy.gd`:
- `_knock` vector (48) is added to walking velocity (542-544), decaying by `knockback_friction`.
- Hit knockback is set at lines 1249-1250 (`info.knockback = 6.0 if is_large else 3.0`), then `_knock = knockback_dir * knockback * resist` (1294). Knockdown state is `State.DOWN` (1309-1311).
- Killing blow launch: `launch_from_hit` (575), which launches harder ("launched", 571).
- Lean spring: `_kick_lean` (364).
- Tuning: `knockback_light := 5.5` (combat_tuning.gd 35), `knockback_heavy`, `knockback_friction`.
- The player's throw/yank: `chain.gd`, `_hurl_damage`, `knockback_heavy * k` (807).
- Thrown body hits: `enemy.gd` 815 ("knocked flat and stunned, posture broken").

**Physics bodies you can spawn right now:** `RigidBody3D` for chunks, Breakable pieces, Throwables (`throwable.gd`), and enemy ragdolls. `CharacterBody3D` for the player and enemies.

## 4. Spells and abilities

**Data.** `game/data/god_abilities.json`: 55 abilities, 14 gods (`god_id` values include forge_god, storm_god, snow_god, desert_god, animal_god, sun_god, war_god, moon_god, death_god, sea_god, wind_god, chaos_god, disease_god, nature_god, harvest_god). Columns per row (all 55 rows have them):
`ability_id, god_id, slot, display_name, description, damage_type, base_damage, cooldown_s, radius_m, range_m, hits_or_projectiles, status_effect, status_chance_pct, animation_name, shape, vfx_sfx_notes`.

Slots: `Signature` (Q), `Special` (E), `Ultimate` (R), `Double Jump`, and others (Movement etc). `shape` values in use: Magma, Rocket, Beam, Cage, Clap, Crush, Demon, Fists, IceFan, Pillar, Slide, Snake, Spikes, Strike, Waves, Barrage. A blank shape is a plain blast or multi-hit. `data/god_abilities.xlsx` also exists, but CLAUDE.md says the JSON is the source.

**Load path.** `GameData.abilities_for(god_id)` (game_data.gd) gives rows keyed by slot. `AbilityRunner.load_for` (ability_runner.gd 34) copies them into `defs` and zeroes `remaining` (cooldowns).

**Cast flow.** Input goes to `player_input.gd` / `player.gd` and calls `AbilityRunner.cast(slot, player, dir, at)` (ability_runner.gd 86):
1. Reject if the row is empty or on cooldown.
2. `Spikes` shape gets an erupt spot (`_erupt_spot`, 413).
3. If the ability has its own scene (`ElementFx.own_scene(id)`, from `models/own/fx/<ability_id>.tscn`), play it at the aimed spot (Ultimate or Spikes) or on the player. `ElementFx.quiet` silences the code particles.
4. `_cast_now` (105): sets `remaining[slot] = cooldown_of(...)` (`cooldown_s * spell_cooldown_scale`, line 52). Then:
   - Ultimate (line 108+): aim spot defaults to `dir * reach` or the player. `Spells.cast` gets first chance. A Fire ultimate with radius goes to `_fire_ultimate` (146). Otherwise `UltimateFx.play`, wait `UltimateFx.impact_time()`, then `_blast` if there's a radius or `_multi_hit`.
   - Otherwise: `spells.cast` first (spells.gd 50). Then, by shape: `_erupt` (Spikes), `_lance` (Beam), `_leap` (Special with reach), `_blast` (reach and radius, or radius only), or `_multi_hit` (no radius, repeated hits on nearest).

**Generic executors** (ability_runner.gd):
- `_blast` (264) and `_blast_now` (270): blast in a radius.
- `_strike` (284): single target.
- `_lance` (298) and `_update_beam` (362): the Lightning beam, lunges then holds for `lightning_beam_time`. `_beam_hits` (395).
- `_leap` (240) and `_leap_step` (249): leap with invulnerability via `leaping` counter.
- `_fire_ultimate` (146) and `_dragon_lands` (211): Fire ultimate with dragon.
- `_burn_ground` (228).
- `_erupt` (425) and `_erupt_now` (434).
- `_multi_hit` (450).
- `_add_status` (469): status effects from the row's `status_effect` and `status_chance_pct`.

**spells.gd** (`class_name Spells`, 1395 lines): every non-plain shape. `cast` (50) dispatches. Main functions:
- Rings (`_rings` 130, `_ring_hit` 158, `_freeze_one` 166). Ice Strike and Ice Fan (`_ice_fan` 310, `_icicles` 277).
- Magma: `_magma` 178, `_update_magma` 204, `_magma_burst` 258.
- Strike down (334), Fan (348), Barrage (373), Clap (390), Waves (421, `_update_wave` 426).
- Demon ride (454, `_update_demon` 547, `_croc_head` 514).
- Lunge and bite (584, 602).
- Kaminari cage: pillars placed via `begin_placing` (621), `place_pillar` (637), `_add_pillar` (657), `_cage` (700), `_start_cage` (758), bolts `_add_bolt` (790), `_update_cage` (863), `_hold_trapped` (911), `_end_cage` (956). Uses `cage_hold.gd`.
- Slide (980, `_slide_step` 994, `_ice_patch` 1002).
- Ice Snake (1018): `_snake_ride`, `_snake_body`, `_snake_tube`, `_update_snake`, `snake_breath` (1205). Uses `res://models/fx/ice_snake_head.glb`.
- Crush (1261): stone ram via `_stone_ram` (1300), `_shed` (1315, chunks), pose helpers (1322-1378), `_slam` (1378). Model is `res://models/own/mount_war_ram.glb`.

**god_moves.gd** (`class_name GodMoves`, 476 lines, owned by Player): god-specific passives and moves keyed by element. Dash and quicksand (`_update_dash` 179, `_update_quicksand` 215, `_sink` 234, quicksand look 250). Sand Fists (`start_fists` 300, `_sand_fist` 323). Hits: `on_weapon_hit` (355), `on_finisher` (377), `on_heavy` (411), `rocket_jump` (434). Double jump (73), dodge (141), teleport (162), pillar (128). Storm builds `_static` by sprinting, spent by the next hit.

**chain.gd** (`class_name Chain`, 772 lines): the grapple/hook. Modes via `mode` enum (`Mode.OFF`). Catches branches on `CATCH_LAYER`. `find_target` picks ring or minion (`RING_CONE_DEG := 5.0`). `YANK_TIME := 0.6`. Windup `_wind` (chain_windup), swinging from surfaces (`_pv`, `_anchor_len`, `_orbit_r`), kick finisher (`_kick_started`). Hooked enemies can be hurled (`_hurl_damage`, line 807).

**Aiming and cooldowns.** `aim_range()` (ability_runner 56) is `max(ultimate_aim_range, row range)`. `aim_reach(slot)` (68) and `aim_radius(slot)` (76) feed the aim ring. `ready_in(slot)` (47) gives the HUD cooldown. Cooldowns tick in `_physics_process` (39).

**Input mapping.** Q, E and R map to Signature, Special and Ultimate. Ultimates are in the R slot. Movement abilities use the Double Jump and Dodge slots through `god_moves`.

**Damage.** `Combat.deal` (combat.gd 30) takes a `DamageInfo` (damage_info.gd: kind, element, knockback, knockback_dir, knockdown). `Combat.area` (67) and `enemies_in_radius` (80) are the radius queries. `nearest_enemies` (94). `Combat.apply_status` (57). Element reactions in `element_reactions.gd`. Status definitions in `data/status_effects.json`.

## 5. VFX, shaders, camera, feel, audio

**ElementFx** (`scripts/combat/element_fx.gd`, 621 lines, `class_name ElementFx`). Per-element style table `STYLES` (line 16). Functions:
- `impact` (59), `impact_size` (66), `color` (77).
- `hit` (83): the hit burst, with `toward` and `heavy` options.
- `kill` (106), `area` (125, blast), `dust` (146), `beam` (167), `lightning` (215), `bolt_arc` (222, `ARC_TIME`, `ARC_SEGMENTS`, `ARC_WIDTH`).
- `aura` (272), `trail` (311).
- `own_scene` (327), `play_own` (351): plays the user's own `.tscn` per ability.
- `_particles` (441), `_grains` (473), `_motion` (494), `_mesh` (553): CPU particles only. No GPU particles were found.
- Budget: `HITS_PER_FRAME := 14` (line 70), `_spend` (430). Over budget counts as drawn so beams don't fall back.
- `PUFFS_MAX := 24` (469).

**UltimateFx** (`ultimate_fx.gd`, 414 lines, `class_name UltimateFx`): `impact_time` (26), `play` (33), `circle` (49, magic circle, with `_outer_layer` 86 and `_inner_layer` 94 made of flat ribbon polylines by `_lines` 124), `_strike` (158, sky-to-ground), `erupt` (211), `_cracks` (246), `_tornado` (344), `_cloud` (373), `_laser` (389). `witch_circle.gd` (class WitchCircle) and `fire_dragon.gd` (class FireDragon) are separate scripts.

**Vfx** (`vfx.gd`): `burst`, `chunk` (242), `blood_splat` (275), `material(color)`. Chunks are the debris pool (section 2).

**Shaders** (`game/shaders/`, all `spatial`):
- `arena_ground.gdshader` (36 lines): ground with grass and stone textures, gain per texture (`_average` in arena.gd 317 computes gains).
- `blood_overlay.gdshader` (30): blood decal.
- `element_skin.gdshader` (37): element glow on character skins.
- `far_crowd.gdshader` (99): far crowd (see `far_crowd.gd`).
- `ice_snake_skin.gdshader` (60): Ice Snake body.
- `quicksand.gdshader` (14): sand pit.

**Post-processing.** `game/scenes/gladiator_arena.tscn` has `WorldEnvironment` with glow (`glow_enabled = true`, `glow_intensity = 0.7`, `glow_bloom = 0.06`, `glow_hdr_threshold = 1.1`) and fog. Code-built arenas (`arena.gd` `_build_sky`) use `TONE_MAPPER_LINEAR` and no glow. Endless arena overrides fog per setting. No SSAO, SSR, SDFGI or volumetric fog was found in code.

**Camera.** `scripts/player/camera_rig.gd` (`_arm` SpringArm-like). Trauma shake: `_trauma` (line 26), decays by `shake_decay` (2.2) per second (91). Offset is `_trauma² * shake_max_offset` (0.35) (92). `add_trauma` (97), `kick(dir, amount)` (106), `snap_to_target` (111). Mouse capture is handled in `_unhandled_input` (56-65). `Combat.shake(amount)` (autoload combat.gd 100) feeds `add_trauma`.

**Time scale and hit-stop.** `scripts/autoload/hit_stop.gd` (autoload `HitStop`): `trigger(duration)` (15), `slow(duration, scale)` (24). `_update` (37) sets `Engine.time_scale` to `hitstop_time_scale` (0.05) during hit-stop, or `_slow_scale` during a slow. Tuning: `hitstop_light` 0.055 s, `hitstop_heavy` 0.12 s, `hitstop_enabled` flag. Time-slow exists only as the `slow` API; check callers before using it for a slow-motion mechanic.

**Shake values** (combat_tuning.gd 25-32): `shake_light` 0.16, `shake_heavy` 0.45, `shake_explosion` 0.25, `shake_player_hit` 0.3.

**Audio.** `scripts/combat/sfx.gd` (class `Sfx`). `DIR := "res://sounds/kenney/"`, `OWN_DIR := "res://sounds/own/"`, `PER_FRAME := 6` (a per-frame cap). `SOUNDS` dictionary (line 14). `CLASS_SOUND` maps weapon class to sound (Fists, Heavy, Blade, Twin, Polearm). `Sfx.play(name, at, louder)` (40) with 3D position. `hit_name(weapon_class, heavy)` (69). Called from about 7 sites (`Sfx.play` grep). Recent commit b1aa44a added Kenney CC0 impact sounds, swing whooshes, chain clank and the parry ring. Tuning: `sfx_volume_db` -4.0 and `sfx_pitch_jitter`. There is no procedural audio; all sound is sampled.

Hits play sound via `Combat._hit_sound` (combat.gd 157).

## 6. Tuning and tests

**Tuning resource.** `game/tuning/combat_tuning.tres`, script `scripts/combat/combat_tuning.gd` (`class_name CombatTuning`, a Resource). `GameData.tuning` returns it. Groups (`@export_group`), with line numbers:
- Hit-stop (6), Camera shake (25), Knockback (34), Player movement (48), Player attacks (155), God moves (192), Abilities (258), Ultimate magic circle (288), Stone eruption (362), Spells (373), Enemies (461), Weapons, shots and launches (519), Feedback (573), Battles (577), Gore and hit effects (583), Grab, crush and hurl (611), Colossus (692), Throwable items (700), Crowd split (713), Arena look (722), Field battle formations (728), Battle objects (736), Sound (763).

Spell-specific values include `spell_cooldown_scale`, `ultimate_aim_range` (20), `barrel_blast_radius`, `ram_shed_chunks` (2), `lightning_beam_time`.

**Tests.** `game/tests/`: 109 `func test_` functions across six files:
- `tests_arena.gd` (33), `tests_combat.gd` (33), `tests_spells.gd` (17), `tests_player.gd` (14), `tests_battle_objects.gd` (4), `tests_regressions.gd` (8).
- `test_runner.gd` and `test_base.gd` (the harness), `test_main.tscn`.
- Art and tool scenes (anim_library, clip_shots, fx_preview, move_shots, retarget_human, retarget_ual, setting_shots, art_checklist, _probe_bench) are not game tests.

**Runner.** `tools/run_tests.bat` calls `tools/run_tests.py` with the Godot console exe and `game`. The Python script fails on any `ERROR:` line not in `EXPECTED` (only asset-library and exit-leak messages are allowed). Godot is at `%USERPROFILE%\Downloads\Godot_v4.7.2-stable_win64.exe\...console.exe`.

## 7. Performance notes and budgets

| Budget | Value | Where |
|---|---|---|
| Enemies on field at once | `ON_FIELD = 8` | endless_arena.gd 47 (was 4 until 2026-11-22) |
| Wave size | ceil((4 + index) * 3.3) | endless_arena.gd 9-15, 104 |
| Crowd touching | `MAX_TOUCHING = 6` | crowd_director.gd 86 |
| Crowd stride | `MAX_STRIDE = 6` | crowd_director.gd 90 |
| Humanoid ragdolls | `MAX_RAGDOLLS = 10` | character_model.gd 38 |
| Debris boxes | `CHUNKS_MAX = 80` | vfx.gd 239 |
| Breakable pieces | uncapped | breakable.gd |
| Effect hits per frame | `HITS_PER_FRAME = 14` | element_fx.gd 70 |
| SFX per frame | `PER_FRAME = 6` | sfx.gd 11 |
| Puffs | `PUFFS_MAX = 24` | element_fx.gd 469 |
| Playtest log | `MAX_LOG_BYTES = 1_000_000` | playtest.gd 7 |

Recent speed work (commit 52d2431): breaking props no longer runs the costly hull simplify (115-154 ms down to about 1 ms). The Play arena prebuilds each roster type during load (55-85 ms each), so a new type's first spawn does not stall. The chunk cap counts the group without building a list.

Watch items:
- `Breakable` pieces are not counted by `CHUNKS_MAX`. A breaking spree with many props could exceed the chunk budget. Add a cap or route them through `Vfx.chunk`-style pooling before scaling destruction.
- Each `Breakable.smash` calls `load()` on the broken `.glb` (line 104) and runs `instantiate()` synchronously. Preloading would avoid a hitch on the first break of each kind.
- `ElementFx` budget and `Vfx.CHUNKS_MAX` are the existing guards for particle and debris spikes.

## 8. Gaps for the target feature set

Compared with a sandbox that has fully destructible buildings, terrain deformation, time-slow, screen-space spell effects and procedural audio:

1. **Destructible buildings.** Missing. Arena walls and houses are static boxes built in code (`_box`, `_ring_wall`, `_house`). Only five prop kinds break, and each break is a fixed pre-made broken model. A box-structure system with breakable joints would need: a building as bodies joined by `PinJoint3D` / `Generic6DOFJoint3D`, a joint-break threshold, and a way to swap the static `_box` for dynamic bodies. The existing `Breakable.smash` pattern (RigidBody per piece, convex hull from the mesh, ragdoll layer, tween cleanup) is the closest reusable template.
2. **Plane cutting.** Missing. No slicing code exists. A cut would need mesh splitting (SurfaceTool or `ArrayMesh` cut against a plane) and convex hull rebuild per half. The hull code in `Breakable.smash` is reusable for the halves.
3. **Terrain digging.** Missing. Ground is a flat `StaticBody3D` box (`_box` at arena.gd 260) and a `PlaneMesh` (field battle). There is no heightfield, no `HeightMapShape3D`, no voxel or runtime collision rebuild. Ground collision is `ArenaCourse`, `_hill` (mounds, static), and `_slab` ramps.
4. **Time-slow.** Partly present. `HitStop.slow(duration, scale)` exists and `Engine.time_scale` is already driven. Gap: no player-facing time-slow ability, and `slow` is not wired to any spell. Check that `Chain`, `Player` and `Vfx` timers use scaled time where they should.
5. **Screen-space spell effects.** Missing. The post stack is glow and fog only (`gladiator_arena.tscn` WorldEnvironment). No screen-space distortion, heat haze, chromatic or shockwave post pass. The closest things are `blood_overlay.gdshader` (30 lines, a screen overlay) and camera trauma shake. A full-screen `ShaderMaterial` on a `CanvasLayer` quad, or a `Compositor` effect, would be new work.
6. **Procedural audio.** Missing. All sound is sampled Kenney files (`sounds/kenney`) plus `sounds/own`. `Sfx` picks files and adds pitch jitter (`sfx_pitch_jitter`). No synthesis, no `AudioStreamGenerator`. A procedural layer would be new.
7. **Spell feel.** Strong existing base: 16 shapes, 14 gods, own-scene per ability (`models/own/fx/`), hit-stop, trauma shake and CPU particles. Gaps: no GPU particles and no screen-space shockwave. Element looks are split between code particles and shaders on ability meshes.
8. **Physics-driven spells.** Only chunks, Breakables, Throwables and ragdolls are physics bodies. Spell effects are tweens and direct damage, not impulses into the world.

## Key facts for the plan

- Physics engine is Jolt (project.godot). Layer discipline: world 0b001, player 0b010, enemies 0b100, ragdolls 1<<5, chain catch 1<<6.
- The best template for new destruction is `Breakable.smash` (breakable.gd 98-133): it already does mesh-to-RigidBody with convex hulls, layer and mask setup, outward push and cleanup.
- The debris cap is `Vfx.CHUNKS_MAX` (vfx.gd 239). Breakable pieces are outside it.
- `ElementFx` and `UltimateFx` are the VFX entry points. `AbilityRunner.cast` (ability_runner.gd 86) is the spell entry point. `Spells.cast` (spells.gd 50) is the shape dispatcher.
- Feel numbers live in `combat_tuning.tres` (groups listed above).
- Tests: 109 functions. `tools/run_tests.bat` must pass after each change.
