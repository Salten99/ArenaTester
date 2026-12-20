# Performance budgets: measure the known per-frame hot spots
Type: task
Branch: 31 Performance budgets
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-state/N-bugs.md rows SCALE-3, SCALE-5, SCALE-6 (UNCHECKED: allocation per call and per frame); 00-state/N-bugs.md "Unchecked list"

## Question
Measure the three known allocation and lookup hot spots and report the cost per frame: the ring, burst, bolt, blood and blood-pool mesh builds in `combat/vfx.gd`; the `_snake_tube` arrays during Ice Snake; the `find_bone("upperarm.l")` call per frame per model. Output is numbers, not a fix.

## Facts it rests on
- SCALE-3 build a new mesh each call; SCALE-5 about 2,300 arrays per frame during Ice Snake; SCALE-6 a bone lookup per frame per model (00-state/N-bugs.md; all UNCHECKED).
- Headless frame tests exist for 40 enemies and field battles (00-state/I-performance.md).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.

## Findings
Measured 2026-12-19, Godot 4.7.2 headless on this PC (RTX 5060 Ti machine, but no rendering in headless: times below are the script side only; the GPU cost of drawing is NOT measured). A scratch runner (outside the repo, in `%TEMP%`) built the real arena (`scenes/main.tscn`), then called the real functions in a loop. Warm-up call first; average of 1,000 calls (300 for the snake).

**1. `combat/vfx.gd` effect builds (SCALE-3).** Each call makes a new mesh resource, a new `MeshInstance3D`, a material lookup (`Vfx.material`, cached in `_materials`), a tween and a free callback. Per call, and the new objects left alive per 1,000 calls:
| call | time per call | objects per call | nodes per call |
|---|---|---|---|
| `ring` (`vfx.gd:9`, TorusMesh) | 134.7 us | about 6 | 1 |
| `burst` (`:23`, SphereMesh 12x6) | 16.6 us | about 6 | 1 |
| `bolt` (`:39`, BoxMesh) | 10.4 us | about 5 | 1 |
| `blood_splat` (`:273`, CylinderMesh) | 12.6 us | about 6 | 1 |
| `blood_pool` (`:291`, CylinderMesh) | 15.4 us | about 8 | 1 |
| `blood` with 8 drops (`:78`) | 7.0 us | about 2 | 1 |
New resources per call: 0 (the engine's resource counter did not move; materials are reused). So the confirmed cost is one mesh object, one tween and one node per call, and a ring costs about 8 to 20 times more than the others (the torus is generated at creation). At 60 fps one frame is 16,667 us; ten rings in one frame would be about 1.3 ms. Not measured: how many of these a real fight starts per frame (no counter exists), and what drawing them costs.

**2. `_snake_tube` (`player/spells.gd:1084`, SCALE-5).** With `ice_snake_segments` = 28 (`combat_tuning.gd:465`): **about 980 us per call** (969, 983, 981 us over three runs of 300), and it runs every physics tick while riding (`_update_snake`, `spells.gd:1171`). That is about 6% of a 16.7 ms frame. Counting from the code with 28 spots: 27 gaps x 14 sides x (1 outer array + 6 point arrays) = 2,646 small arrays, plus 56 for the rings = about 2,700 arrays a call (the ticket's 2,300 is nearer the 2,268 vertices the call adds, 27 x 14 x 6, each with a normal, a uv and a vertex call = 6,804 mesh calls). Fewer segments, fewer arrays; cost not measured at other segment counts.

**3. `find_bone("upperarm.l")` per frame per model (`visual/character_model.gd:1192`, SCALE-6).** The call runs in `_process` for every model with a left-hand IK (two-handed grip, `_left_ik`, set at `:481`). In a 40-enemy test (`barb_raider`) plus the player: 41 of 41 models had it. Cost: `find_bone` 0.14 us per call on a 23-bone skeleton; the whole line (find_bone, bone pose, transform) 0.26 us, versus 0.21 us with the bone index cached. 41 models x 0.26 us = about 11 us per frame; caching would save about 2 us per frame. For comparison, the whole headless frame with these 41 models was 2.54 ms.
