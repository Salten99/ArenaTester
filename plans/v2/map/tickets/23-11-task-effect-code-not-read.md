# Read the effect code not yet read: cost and state
Type: task
Branch: 23 Visual effects
Status: closed
Blocked by: none
Needs from other branches: none
Sources: lane H section 9 (unchecked list); lane N SCALE-2, SCALE-3

## Question
Some effect code was not read in full. Report, with no changes: (a) `ultimate_fx.gd` (414 lines): what each ultimate builds and how many nodes; (b) `swing_trail.gd` (57 lines); (c) `element_fx.gd`: the per-effect dust puff cap at line 468 and its value; (d) `vfx.gd` `blood_splat` (line 273) and `blood_pool` (line 291): whether each builds a mesh per call; (e) `vfx.gd` line 321 inline material: cached or per call. Output feeds 23-03 and 23-07.

## Facts it rests on
- Lane H section 9 unchecked list.
- Lane N SCALE-2 and SCALE-3 (UNCHECKED).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.


## Findings
Read-only (no Godot run, nothing measured at runtime). Files are in `game/scripts/combat/` (`ultimate_fx.gd`, `swing_trail.gd`, `element_fx.gd`, `vfx.gd`). Numbers are the default tuning values in `combat_tuning.gd` (`ult_*` at lines 319-361, `erupt_*` 392-398, `swing_trail_*` 651-652, blood 642-649). A "node" is a scene-tree object made per call; "mesh/material" means a new resource created by that call.

### (a) `ultimate_fx.gd`: what each ultimate builds
- **The circle** (`circle()`, `:49-82`), made by every ultimate and by many spells (`spells.gd:59,139,183,376,396,1268`, `ability_runner.gd:167,311,430`): 3 nodes (1 `Node3D` + 2 `MeshInstance3D`), **1 new material** (not shared, so it can fade alone, `:55`), **2 new meshes built from scratch each time** (`_lines`, `:124`): the outer layer is 308 line segments = 1,992 vertices (with the glow disc), the inner is 166 segments = 996 vertices, so about 3,000 vertices of fresh geometry per circle. One tween with 4 parallel tracks. Nothing is cached. It lives `impact_time() + ult_tail_time` = 0.7 + 0.4 + 1.6 = 2.7 s plus a 0.4 s fade. One physics ray (`_ground_up`, `:148`) per `play`.
- **What `play()` adds** (`_strike`, `:158-200`), by element:
  - Fire: 1 sphere mesh (new) + a trail `CPUParticles3D` (16 particles) = 2 nodes. **This branch is not reached by the shipped data**: the one Fire ultimate (`forge_star_forge`) is handled earlier by `_fire_ultimate` (`player/ability_runner.gd:114-117`), which builds its own five circles and a dragon.
  - Lightning: `ult_storm_strikes` = 7 timed strikes. Each strike: one bolt (3 `MeshInstance3D` + 3 new quad meshes + **3 new materials**, from your bolt pictures, `element_fx.gd:222-270`; else a zig-zag beam of 8 box nodes), one `ElementFx.hit` (a 14-particle `CPUParticles3D`), one `Vfx.burst` (1 node, new sphere mesh). About 5 nodes and 3 new materials per strike with your bolts, 35 nodes / 21 materials per ultimate.
  - Ice: 5 spike nodes (5 new cylinder meshes, shared colour material).
  - Stone: `ult_shard_count` = 26 shard nodes (26 new meshes) + one `ElementFx.hit` per landing (26 small particle nodes; the effect budget of 14 per physics frame, `element_fx.gd:70,430-438`, drops the extra ones in the same frame).
  - Sand: 3 nodes (pivot + 2 cones, 2 new meshes).
  - Poison: 1 bomb + 7 puff spheres = 8 nodes, 8 new meshes.
  - Light: 3 nodes (pivot + 2 beams) + one `ElementFx.hit` about every 4th frame for 0.8 s (a dozen or so small particle nodes).
  - Thorns, Blood, Death, Turn, Dark, Drain, Water, Air: no branch; only the circle is made.
- **Which branches the shipped data reaches.** `play()` runs only when `Spells.cast` declines (`ability_runner.gd:111-119`, `spells.gd:53-92`) and the ability is not Fire. By `god_abilities.json` the Ultimates with `shape` blank (and so reaching it) are: Poison (`disease_toll_of_the_bell`), Light (`sun_high_noon`) and eight with no branch (Thorns, Blood, Death, Turn, Dark, Drain, Water, Air). The Lightning, Ice, Sand and Stone ultimates have a `shape` (Cage, Snake, Demon, Crush), so `Spells` handles them and their `_strike` branches are not reached. Also not reached when you have made your own scene for the ability (`own_scene`).
- **Stone special `erupt()`** (`:211-242`, called from `ability_runner.gd:447`): 1 crack mesh node (9 jagged cracks of 5 steps each, with random forks, so at least 90 triangles) + one spike node per impaled enemy + `erupt_spike_count` = 10 more (each a new 5-sided cylinder mesh) + 1 burst, with a 5 s crack fade (`erupt_crack_time`).
- No ultimate in this file has a cap on how many it makes; only the `ElementFx` hit budget limits the particle bursts.

### (b) `swing_trail.gd` (57 lines)
- One `SwingTrail` node per player (`player/player.gd:1595,1620`), nobody else. One `ImmediateMesh` and one material made once (`:11-23`).
- `_process` runs **every frame, even when you are not swinging**: it ages every point, rebuilds the point list with `Array.filter` and a new closure (`:36`), and calls `clear_surfaces()` (`:41`). It only draws when 2 or more points exist.
- When active it adds one sample (grip, tip, age) per frame (`:37-40`) and keeps it `swing_trail_time` = 0.14 s, so about 8 samples at 60 fps (about 20 at 144 fps) = 2 vertices each in one triangle strip, rebuilt each frame. Colour is steel tinted 25 % toward the god's element (`swing_trail_tint`, `:27-28`).

### (c) `element_fx.gd`: dust puff cap
- `const PUFFS_MAX := 24` is at **line 469** (not 468) and is applied at line 452 (`p.amount = mini(p.amount, PUFFS_MAX)`). It applies only to the "puff" particle shape, which only **Sand** uses (`STYLES`, `:23`). Every Sand effect (`hit`, `dust` and the like) is capped at 24 puff particles.
- `dust()` (`:146-164`) asks for `int(radius * 10)` particles (so radius 2.4 and above hits the cap) and `_place` adds a second child `CPUParticles3D` of grains with half as many (up to 12) that the cap does not touch (`:473-491`, `:610-621`). So one dust effect is 2 particle nodes, up to 36 particles, plus a 0.9+ s timer. Five callers use `ElementFx.dust`.
- Puff and other shape meshes and their materials are made once and cached (`_mesh()`, `:553-608`).

### (d) `vfx.gd` blood
- `blood_splat` (`:273-286`): **builds a new `CylinderMesh` on every call** (`:274`; 9 sides, 0.02 high), 1 `MeshInstance3D` node + 1 tween, material shared per colour. Lives 5 s + 1.5 s fade. Callers: a thrown unit hitting the ground or a wall (`enemies/enemy.gd:1104,1161`), the "gore" ability effect (`combat/homing_knife.gd:167`). No count cap.
- `blood_pool` (`:291-308`): **also builds a new `CylinderMesh` per call** (`:292`, 12 sides), 1 node + 1 tween with 4 tracks, shared material. Lives `grow` 2.0 + (3.5 - 2.0) + 1.4 fade = 4.9 s. One per bleeding death (`enemy.gd:1604`). No count cap.
- By contrast the ground stains (`blood_stains`, `:114-153`) share one mesh (`_stain_mesh`, `:123`), have a cap `blood_stain_max` = 300 and a 20 s life.

### (e) `vfx.gd` line 321
- The inline material is in `Vfx.material(color)` (the `StandardMaterial3D.new()` is at **line 324**; the function starts at 321): it is **cached**, one per colour in the static dictionary `_materials`, keyed by the colour's 8-bit hex (`:322-330`). It is never cleared or capped. The key space is bounded by how many distinct colours callers pass; the blood stains pass `0.42 + randf() * 0.1` for red (`:140`), about 26 distinct values at 8 bits. Callers that pass random colours with many values would grow it.
- The only per-call materials in `vfx.gd` are in `ghost()` (`:346`, one per dash after-image, on purpose so it can fade). Elsewhere: `UltimateFx.circle` (1 per circle) and `ElementFx.bolt_arc` (1 per bolt segment, `element_fx.gd:242`) create their own per call.

### What this gives 23-03 and 23-07
Per-call fresh geometry: the magic circle (about 3,000 vertices, 3 nodes, 1 material, no cache), blood splat and pool (a new cylinder each), Lightning bolt segments (a new quad and material each), erupt spikes. Already shared or capped: effect hits (14 per frame), Sand puffs (24), ground stains (300), meshes and materials per particle shape, materials per colour. The swing trail runs every frame for the player.
