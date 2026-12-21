# Pools for effects, labels, sounds and enemy bodies
Type: grilling
Branch: 23 Visual effects
Status: closed
Blocked by: none
Needs from other branches: 18-21 Destruction bench: measured budget + 31-05 Performance budgets: measure the known per-frame hot spots (the measured budget for effects during a fight (the destruction bench, old ticket 17))
Sources: old ticket 27 (particle pools and a soft cap, open); old ticket 17 (bench evidence: 24-67 ms frames when things are made mid-fight, from the plan's text, unchecked here); lane H section 5 (SCALE items); lane N SCALE-1, SCALE-3, SCALE-6

## Question
How are effects made during a fight from now on? Keep as built: each kind made new per call, as today. . Choose the rule for each kind:
- Particles: GPUParticles3D or a MultiMesh pool (council: MultiMesh), with a soft cap that thins spawns above the budget.
- Damage numbers: a pool of Label3D, or one MultiMesh of digit quads.
- 3D sound voices: a fixed set that sounds borrow and return; when all are busy, steal the quietest or skip (sound plan is branch 24; the rule is decided here).
- Effect meshes (rings, flashes, beams) and debris chunks: pooled, with the debris budget from the bench.
- Enemy bodies: a dead body resets and becomes the next spawn, instead of freeing and creating.
- The one code rule: nothing calls `new()` or `instantiate()` during a fight except through a pool; a test spawns a wave and checks the node count stays flat.

## Facts it rests on
- Ring, burst and bolt meshes are built per call (`vfx.gd` lines 10, 24, 43) (lane H section 5).
- `_snake_tube` rebuilt each frame (`spells.gd` lines 1044, 1084) (lane H section 5).
- `find_bone("upperarm.l")` per frame per model, whether it runs every frame is unchecked (lane H section 5).
- Inline materials at `vfx.gd` line 321: cached or per call is unchecked (lane H section 2).

## Resolution
Closed 2026-12-21 (D437), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all seven". Damage labels, blood and effects are pooled; enemy bodies are still made new.
