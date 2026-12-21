extends Node3D
## The fire explosion (build hub 0.4, user 2026-12-21): a hot flash, chunky flames thrown out and up,
## embers, and dark smoke behind so it stands out in the warm light. Built at 1 m radius; ElementFx
## scales it to the blast. The numbers are in combat_tuning.tres (fire_flames, fire_time, fire_smoke).


func _ready() -> void:
	var t: CombatTuning = GameData.tuning
	_part(1, 0.16, ElementFx._mesh("fireball"), 1.3, 1.3, 0.0, 0.0)  # the flash
	var flames := _part(t.fire_flames, t.fire_time, ElementFx._mesh("flame"), 0.7, 1.5, 1.4, 3.0)
	flames.particle_flag_align_y = true  # each tongue points the way it flies
	flames.gravity = Vector3.UP * 1.5
	var embers := _part(t.fire_flames, t.fire_time * 1.4, ElementFx._mesh("flame"), 0.12, 0.28, 2.5, 4.5)
	embers.gravity = Vector3.DOWN * 5.0
	if t.fire_smoke > 0:
		var smoke := _part(t.fire_smoke, t.fire_time * 1.6, ElementFx._mesh("smoke"), 0.25, 0.6, 0.6, 1.5)
		smoke.explosiveness = 0.8
		smoke.gravity = Vector3.UP * 1.8
		var swell := Curve.new()  # it grows out of the flames, then thins away
		swell.add_point(Vector2(0.0, 0.0))
		swell.add_point(Vector2(0.35, 1.0))
		swell.add_point(Vector2(0.75, 0.45))
		swell.add_point(Vector2(1.0, 0.0))
		smoke.scale_amount_curve = swell


func _part(count: int, time: float, mesh: Mesh, small: float, big: float, slow: float, fast: float) -> CPUParticles3D:
	var p := ElementFx._particles("Fire", count, time)
	p.amount = count
	p.mesh = mesh
	p.one_shot = true
	p.explosiveness = 1.0
	p.local_coords = true  # so the scene's size scales all of it
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.0 if fast == 0.0 else 0.25
	p.direction = Vector3.UP
	p.spread = 80.0
	p.scale_amount_min = small
	p.scale_amount_max = big
	p.initial_velocity_min = slow
	p.initial_velocity_max = fast
	p.damping_min = 2.0
	p.damping_max = 3.0
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.position = Vector3.UP * 0.2
	add_child(p)
	return p
