# Godot and Jolt facts for mass destruction
Type: wayfinder:research (AFK) · Status: closed · Assignee: — · Blocked by: —

Part of the [Small Magic overhaul](../../../plans/small-magic-overhaul/PLAN.md). Background: [analysis](../../../plans/small-magic-overhaul/00-analysis.md), [brief](../../../plans/small-magic-overhaul/01-brief.md).

## Question

Find the facts the destruction decisions wait on, for Godot 4.7 with Jolt:
- How many RigidBody3D (frozen, sleeping, active) Jolt holds at 60 fps; whether PhysicsServer3D bodies drawn by one MultiMesh beat nodes.
- Freeze modes (static vs kinematic) and the cost of switching thousands at once.
- How to detect a heavy piece hitting an enemy (contact monitor, body_entered, speed checks).
- HeightMapShape3D: the cost of updating map_data at runtime for a 60 m pit at 0.5 m cells.
- A full-screen spell pass: a quad with hint_screen_texture and hint_depth_texture vs a CompositorEffect; cost and Forward+ limits.
- GPUParticles3D vs a MultiMesh particle pool for 5-10k particles.
Write the findings under Answer, with sources.

## Answer (2026-12-18, research)

Caveat: no published benchmark gives Jolt body counts at 60 fps, heightfield update timings, or particle-count limits. Those numbers must be measured in this project (see ticket 17).

**Bodies and sleep**
- No official number for RigidBody3D count at 60 fps. Measure with ticket 17. Sleep thresholds exist as `simulation/allow_sleep`, `simulation/sleep_velocity_threshold`, `simulation/sleep_time_threshold` (renamed from `sleep/...`); no docs give their default values. Recommendation: keep `can_sleep` on, and set `sleeping` on frozen pieces.
- MultiMesh vs nodes: the docs say MultiMesh draws thousands of instances in one call, but culling is all-or-nothing. Recommendation: keep the destruction pieces as Jolt bodies with a single MultiMesh for the visuals, and use PhysicsServer3D bodies only if node overhead shows in the profiler.

**Freeze modes**
- FREEZE_MODE_STATIC (default) does not collide with bodies along its path. FREEZE_MODE_KINEMATIC does. Jolt does not report contacts for a kinematic-frozen body unless "Report All Kinematic Contacts" is on, and that setting is costly. No number exists for switching thousands at once. Recommendation: freeze with STATIC; unfreeze by changing `freeze` only for pieces being released, in one frame batch, and measure.

**Hit detection**
- Set `contact_monitor = true` and `max_contacts_reported` above 0 on a RigidBody3D. `body_entered` needs both. `get_colliding_bodies()` refreshes once per frame. Recommendation: use `body_entered` on heavy pieces and check `linear_velocity.length()` in the handler for impact speed. Keep `max_contacts_reported` low (4 to 8) on many pieces.

**Joint forces**
- Jolt joints in the built-in module are partly supported: soft-limit properties (for example PinJoint3D `bias`, `damping`, `impulse_clamp`) warn when set. Found no statement that joint reaction forces or impulses are reported. Recommendation: this confirms the support-graph choice. Do not rely on joint forces.

**HeightMapShape3D (60 m pit, 0.5 m cells)**
- A 60 m pit at 0.5 m cells is 121 x 121 vertices (about 14.6k floats). map_data is a PackedFloat32Array and the getter returns a copy, so each edit must set the whole array back. Size must equal map_width times map_depth. Holes use NAN, supported by Jolt. No timing exists for a runtime update. get_max_height/get_min_height recalculate only when map_data changes. Recommendation: update the shape once per cut or dig event, not per frame; batch the edits; measure the reassign cost in ticket 17. Use a uniform scale on the node only if needed, since Jolt handles scaled dynamic bodies.

**Spell post pass**
- CompositorEffect is supported in Forward+ and Mobile, not Compatibility. It runs on the render thread and gives full-screen passes. hint_screen_texture is copied after the opaque pass, so transparent objects are not captured. hint_depth_texture is non-linear and needs the inverse projection. Recommendation: use a CompositorEffect for the spell pass, since the quad-based approach is less accurate for full-screen work. Keep the Forward+ renderer.

**Particles**
- GPUParticles3D: `amount` has no documented maximum (the only hard limit found is 4 draw passes). Changing `amount` restarts the system. `emit_particle()` works in Forward+ and Mobile only. Collision uses spherical shapes and needs `collision_mode` set to rigid or hide-on-contact. `amount_ratio` saves nothing. `preprocess` can crash the GPU at high counts. Recommendation: use a MultiMesh pool with `visible_instance_count` for 5k to 10k custom-driven particles, and GPUParticles3D only for effects that need built-in collision or draw sorting. Profile both.

**Settings**
- Temporary Memory Buffer Size is fixed up front (Limits). Max Bodies is a hard cap; exceeding it gives undefined behaviour. Check the defaults in the project settings before the bench.

Sources:
- https://docs.godotengine.org/en/4.7/tutorials/physics/using_jolt_physics.html
- https://github.com/godot-jolt/godot-jolt/blob/master/docs/settings.md
- https://docs.godotengine.org/en/4.7/classes/class_rigidbody3d.html
- https://docs.godotengine.org/en/4.7/classes/class_heightmapshape3d.html
- https://docs.godotengine.org/en/4.7/classes/class_gpuparticles3d.html
- https://docs.godotengine.org/en/4.7/tutorials/rendering/compositor.html
- https://docs.godotengine.org/en/4.4/tutorials/shaders/screen-reading_shaders.html
- https://docs.godotengine.org/en/4.4/tutorials/performance/using_multimesh.html
