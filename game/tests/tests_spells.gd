extends "res://tests/test_base.gd"
## Spells tests (run by test_runner.gd).


## Hold the ultimate key to aim (a ring where the camera points), release to cast it there.
func test_aimed_ultimate() -> void:
	var p: Player = _arena.player
	p.abilities.remaining["Ultimate"] = 0.0
	var far := _cluster(3, 14.0, "barb_warlord")   # 14 m ahead: out of reach of a blast around you
	var near := _cluster(3, 2.0, "barb_warlord")
	for e in near:
		e.global_position += Vector3(8, 0, 14)  # off to the side, behind you
	for e in far + near:
		e.freeze(5.0)  # hold still so only the aim decides who is hit
	var target: Vector3 = p.global_position + Vector3(0, 0, -14)
	var s := _scripted()
	s.hold({"ultimate": true, "ultimate_held": true, "aim_point": target}, 1)
	s.hold({"ultimate_held": true, "aim_point": target}, 20)
	await _frames(10)
	check(p._aim_slot == "Ultimate" and p._aim_ring != null and p._aim_ring.global_position.distance_to(target) < 1.0, "holding the ultimate key shows where it will land")
	s.hold({"aim_point": target}, 1)  # let go
	var t: CombatTuning = GameData.tuning
	var lands := maxf(UltimateFx.impact_time(), t.ult_dragon_delay + t.ult_dragon_time)  # the Fire one's dragon takes longer
	await _frames(int(lands * Engine.physics_ticks_per_second) + 15)
	check(p._aim_slot == "" and p.abilities.ready_in("Ultimate") > 0.0, "releasing casts it")
	check(far.all(func(e): return e.health.hp < e.health.max_hp), "the ultimate lands where you aimed")
	check(near.all(func(e): return e.health.hp == e.health.max_hp), "and not around you")
	var way_off := p.aim_target(p.global_position + Vector3(0, 0, -200))
	check(Vector2(way_off.x - p.global_position.x, way_off.z - p.global_position.z).length() <= p.abilities.aim_range() + 0.1, "you can't aim past the ultimate's range")

## Every element's Ultimate (user, 2026-11-10): a magic circle opens over the aimed spot, and the
## element falls from it and deals the ultimate's damage there, not before.
func test_ultimate_circles() -> void:
	var p: Player = _arena.player
	var kept: Dictionary = p.abilities.defs
	for god in ["sun_god"]:  # the plain kind; Fire has its own (test_fire_ultimate), the rest are spells (test_spells)
		p.abilities.load_for(god)
		if god == "sun_god":  # shelved (GameData.SHELVED_GODS): its sheet row by hand
			p.abilities.defs = {"Ultimate": {"ability_id": "sun_high_noon", "slot": "Ultimate", "damage_type": "Light", "base_damage": 120, "radius_m": 8, "status_effect": "light"}}
		var a: Dictionary = p.abilities.defs.Ultimate
		var element := GameData.text(a, "damage_type")
		var enemies := _cluster(3, 12.0, "barb_warlord")
		for e in enemies:
			e.freeze(5.0)
		var spot: Vector3 = p.global_position + Vector3(0, 0, -12)
		check(p.abilities.cast("Ultimate", p, Vector3.FORWARD, spot), "%s ultimate casts" % element)
		await _frames(3)
		var circles := get_tree().get_nodes_in_group("magic_circle")
		check(circles.any(func(c): return Vector2(c.global_position.x - spot.x, c.global_position.z - spot.z).length() < 0.1 and c.global_position.y > spot.y + 3.0),
			"%s ultimate opens a magic circle in the sky over the aimed spot" % element)
		var hurt := func(): return enemies.filter(func(e): return e.health.hp < e.health.max_hp or e.statuses.has(GameData.text(a, "status_effect"))).size()
		check(hurt.call() == 0, "%s ultimate hasn't struck yet while the circle opens" % element)
		await _frames(int(UltimateFx.impact_time() * Engine.physics_ticks_per_second) + 6)
		check(hurt.call() > 0, "%s ultimate strikes the aimed spot (%d of 3 hit)" % [element, hurt.call()])
		for e in enemies:
			e.queue_free()
	p.abilities.defs = kept
	await _frames(int(GameData.tuning.ult_tail_time * Engine.physics_ticks_per_second) + 30)
	check(get_tree().get_nodes_in_group("magic_circle").is_empty(), "the circles close afterwards")

## The Fire ultimate (user, 2026-11-20): five magic circles open in an arc over your head, a flame
## dragon pours out of them, snakes through the air and dives into the aimed spot; the ground burns.
func test_fire_ultimate() -> void:
	var p: Player = _arena.player
	var kept: Dictionary = p.abilities.defs
	var hz := Engine.physics_ticks_per_second
	p.abilities.load_for("forge_god")
	p.abilities.remaining["Ultimate"] = 0.0
	var enemies := _cluster(3, 12.0, "barb_warlord")
	for e in enemies:
		e.freeze(8.0)
	var t: CombatTuning = GameData.tuning
	var spot: Vector3 = p.global_position + Vector3(0, 0, -12)
	var lifted: Vector3 = p.global_position + Vector3.UP * t.ult_lift_height  # where you'll hang
	# The dragons' ways are random (visual only, the global RNG): seeded, the test sees the same five
	# flights every run. Unseeded, a fast one (ult_dragon_land_spread) could already be diving low.
	seed(7)
	check(p.abilities.cast("Ultimate", p, Vector3.FORWARD, spot), "the Fire ultimate casts")
	randomize()
	await _frames(int(t.ult_arc_gap * 2.0 * hz) + 4)
	var over := get_tree().get_nodes_in_group("magic_circle").filter(func(c):
		var to: Vector3 = c.global_position - lifted
		return to.y > -0.5 and to.length() < 7.0)  # the outer two sit out beside you (user, 2026-11-20)
	check(over.size() == 5, "five magic circles open in an arc round your head (%d)" % over.size())
	var heights: Array = over.map(func(c): return c.global_position.y - lifted.y)
	heights.sort()
	check(heights.size() == 5 and heights[4] > 3.0 and heights[0] < heights[4] - 1.0, "arching up over it, the middle one highest")
	check(enemies.all(func(e): return e.health.hp == e.health.max_hp), "nothing is hit yet")
	await _frames(int(t.ult_lift_time * hz) + 2)
	check(p.global_position.y > lifted.y - 0.5 and p.abilities.levitating(), "you rise %.0f m off the ground (%.1f)" % [t.ult_lift_height, p.global_position.y - spot.y])
	await _frames(int((t.ult_dragon_delay + t.ult_dragon_time * 0.5 - t.ult_lift_time) * hz))
	var dragons: Array = get_tree().get_nodes_in_group("fire_dragons")
	check(dragons.size() == 5, "a flame dragon out of each circle (%d)" % dragons.size())
	var flying := dragons.filter(func(d): return d.pieces[0].visible and d.pieces[0].global_position.y > spot.y + 1.0)  # each at its own pace
	check(flying.size() == 5, "all five snake through the air (%d)" % flying.size())
	check(dragons.all(func(d): return d.pieces.size() == t.ult_dragon_segments), "each with a long body behind its head")
	var lands: Array = dragons.map(func(d): return d.p3)
	check(lands.count(spot) == 1 and lands.all(func(l): return Vector2(l.x - spot.x, l.z - spot.z).length() <= p.abilities.ultimate_radius() * t.ult_dragon_land_scatter + 0.01) and lands[0] != lands[1],
		"the middle one dives into the aimed spot, the others scatter round it")
	var pushes: Array = range(20).map(func(_n): return p.abilities._wander(t.ult_dragon_wander))
	check(pushes.all(func(v): return absf(v.x) <= t.ult_dragon_wander and v.y >= -t.ult_dragon_wander * 0.4) and pushes[0] != pushes[1], "each dragon's way there is random, within ult_dragon_wander")
	var ways: Array = range(200).map(func(_n): return p.abilities._any_way(-1.0))
	check(ways.all(func(v): return is_equal_approx(v.length(), 1.0)) and ways.any(func(v): return v.y < -0.5) and ways.any(func(v): return v.x < -0.5) and ways.any(func(v): return v.z > 0.5),
		"a dragon can leave its circle any way at all, not just up")
	check(dragons.all(func(d): return d.p1.y >= spot.y + t.ult_dragon_floor - 0.01 and d.p2.y >= spot.y + t.ult_dragon_floor - 0.01), "and its path stays off the ground")
	check(dragons.all(func(d): return d.duration <= t.ult_lift_time + t.ult_dragon_time + 0.3) and dragons.any(func(d): return not is_equal_approx(d.duration, t.ult_dragon_time)),
		"they land at different times, all before the spell ends")
	var paces: Array = range(11).map(func(j): return dragons[0].u_for(j / 10.0))
	check(paces[0] == 0.0 and paces[10] == 1.0 and range(10).all(func(j): return paces[j + 1] > paces[j]) and paces != range(11).map(func(j): return j / 10.0),
		"its pace changes with the bends of its curve, still from the circle to the ground (%s)" % str(paces))
	await _frames(int(t.ult_dragon_time * 0.6 * hz) + 4)
	check(enemies.all(func(e): return e.health.hp < e.health.max_hp), "it dives into the aimed spot, hitting everything there")
	var fires := get_tree().get_nodes_in_group("hazards").filter(func(h): return Vector2(h.global_position.x - spot.x, h.global_position.z - spot.z).length() < 1.0)
	check(fires.size() == 1, "and the ground burns there")
	await _frames(int(t.ult_dragon_time * hz) + 40)
	check(get_tree().get_nodes_in_group("fire_dragons").is_empty(), "then their tails pour into the ground and they're gone")
	check(not p.abilities.levitating() and p.global_position.y < spot.y + 0.5, "and you come back down")
	for e in enemies:
		e.queue_free()
	p.abilities.defs = kept
	await _frames(int(t.ult_dragon_time * hz) + 40)
	check(get_tree().get_nodes_in_group("magic_circle").is_empty(), "the circles close afterwards")

## The Stone special (user, 2026-11-16): a circle on the aimed ground, then spikes erupt there:
## the ones they kill hang impaled, the rest fly outward.
func test_stone_eruption() -> void:
	var p: Player = _arena.player
	var kept: Dictionary = p.abilities.defs
	p.abilities.load_for("animal_god")
	check(GameData.text(p.abilities.defs.Signature, "shape") == "Spikes", "the Stone special is a Spikes ability")
	var weak: Enemy = _cluster(1, 10.0)[0]
	var tough: Enemy = _cluster(1, 10.0, "barb_warlord")[0]
	var bystander: Enemy = _cluster(1, 3.0)[0]
	var spot: Vector3 = p.global_position + Vector3(0, 0, -10)
	weak.global_position = spot + Vector3(1.0, 0, 0)
	tough.global_position = spot + Vector3(-1.5, 0, 0)
	for e in [weak, tough, bystander]:
		e.freeze(5.0)
	weak.health.hp = 1.0
	tough.health.hp = tough.health.max_hp
	var tough_from: Vector3 = tough.global_position
	check(p.abilities.cast("Signature", p, Vector3.FORWARD, spot), "the Stone special casts")
	await _frames(3)
	check(get_tree().get_nodes_in_group("magic_circle").any(func(c): return c.global_position.distance_to(spot) < 0.5), "a magic circle opens on the aimed ground")
	check(tough.health.hp == tough.health.max_hp, "nothing is hit before the spikes come up")
	await _frames(int(GameData.tuning.erupt_delay * Engine.physics_ticks_per_second) + 10)
	check(weak.is_dead() and weak._pinned and weak.global_position.y > spot.y + 0.5, "an enemy it kills hangs up on a spike")
	check(tough.health.hp < tough.health.max_hp, "the spikes hurt the others")
	await _frames(20)
	var out := Vector2(tough.global_position.x - spot.x, tough.global_position.z - spot.z).length()
	check(out > Vector2(tough_from.x - spot.x, tough_from.z - spot.z).length() + 0.5, "and hurl them outward (%.1f m from the middle)" % out)
	check(bystander.health.hp == bystander.health.max_hp, "it erupts where you aimed, not around you")
	var far := p.abilities._erupt_spot(p, Vector3.FORWARD, p.global_position + Vector3(0, 0, -200), 14.0)
	check(Vector2(far.x - p.global_position.x, far.z - p.global_position.z).length() <= 14.1, "you can't aim it past its range")
	for e in [weak, tough, bystander]:
		if is_instance_valid(e):
			e.queue_free()
	p.abilities.defs = kept

## The arena's spells (Arena Magic Attacks sheet, user 2026-11-20; spells.gd): each one hits where
## its design says and not elsewhere.
## Casts the Fireball at `at` and waits for it to burst; the ball that burst.
func _throw_fireball(p: Player, at: Vector3) -> PyroluxFireball3D:
	while p.state != Player.State.FREE:
		await _frames(1)
	p.abilities.remaining["Signature"] = 0.0
	p.stamina = p.max_stamina
	p._cast("Signature", 0.0, at)
	await _frames(1)
	var ball: PyroluxFireball3D = p.abilities.spells._magma_balls[0].ball
	await _frames(60)
	return ball


func test_spells() -> void:
	var p: Player = _arena.player
	var kept: Dictionary = p.abilities.defs
	var t: CombatTuning = GameData.tuning
	var hz := Engine.physics_ticks_per_second
	var home: Vector3 = p.global_position
	var saved := [t.cage_time, t.ice_snake_time]
	t.cage_time = 1.5
	t.ice_snake_time = 1.0

	# Magma Ball (Fire Q, user 2026-11-20): hold Q to aim, let go: you pull a ball of magma out of the
	# ground and hurl it at the aimed spot.
	p.abilities.load_for("forge_god")
	var aimed: Vector3 = home + Vector3(4, 0, -10)
	var hit_one := _dummy(aimed - home)
	var missed := _dummy(Vector3(0, 0, -4))
	var s := _scripted()
	s.hold({"signature": true, "signature_held": true, "aim_point": aimed}, 1)
	s.hold({"signature_held": true, "aim_point": aimed}, 30)
	s.hold({"aim_point": aimed}, 1)
	await _frames(20)
	check(p._aim_slot == "Signature" and p._aim_ring == null and p.crosshair_shown(),
		"holding Q shows the crosshair and no ground circle")
	check(p.state == Player.State.FREE and p.abilities.ready_in("Signature") == 0.0, "nothing is cast while you aim")
	await _frames(int((t.magma_pull_time * 0.8) * hz) + 8)
	check(p.state == Player.State.CAST and p.abilities.spells.holding_magma(), "letting go: you reach down and pull out a ball of magma")
	check(p.crosshair_shown(), "the crosshair shows while you hold it")
	var ball: PyroluxFireball3D = p.abilities.spells._magma_balls[0].ball
	check(ball.is_playing() and ball.head_position().distance_to(p.global_position) < 2.5, "the ball in your hand is the Pyrolux fireball")
	await _frames(int((t.magma_pull_time + t.magma_hold_time + t.magma_throw_windup + 0.6) * hz))
	check(hit_one.health.hp < hit_one.health.max_hp and missed.health.hp == missed.health.max_hp, "and hurl it where you aimed: it bursts there")
	check(not p.abilities.spells.holding_magma(), "and it's gone")
	check(ball._hit_age >= 0.0 and ball._hit_point.distance_to(aimed) < 2.5, "the same ball bursts where the damage lands")
	check(hit_one.statuses.has("fire") and not hit_one.statuses.shown("fire") and hit_one.statuses.auras.is_empty(), "the enemy burns, but only the Pyrolux fireball is drawn")
	hit_one.statuses.remove("fire")
	hit_one.statuses.apply("fire")
	ElementFx.bare = true
	hit_one.statuses.apply("fire")
	ElementFx.bare = false
	check(hit_one.statuses.shown("fire"), "an enemy already seen burning keeps its look when a Fireball hits it")
	_free_all([hit_one, missed])
	p.input_source = null
	p.global_position = home
	# On a wall it bursts where it hit, not on the ground below; high in the air it leaves no scorch mark.
	var block := StaticBody3D.new()
	var block_shape := CollisionShape3D.new()
	block_shape.shape = BoxShape3D.new()
	(block_shape.shape as BoxShape3D).size = Vector3(8, 8, 0.5)
	block.collision_layer = 1
	block.add_child(block_shape)
	p.get_parent().add_child(block)
	block.global_position = home + Vector3(0, 3, -6)
	await _frames(2)
	ball = await _throw_fireball(p, home + Vector3(0, 2, -6))
	check(ball._hit_normal.z > 0.9 and ball._hit_point.y > home.y + 1.0, "on a wall it bursts on the wall")
	block.free()
	var high := _dummy(Vector3(0, 6, -8))
	high.set_physics_process(false)
	await _frames(2)
	ball = await _throw_fireball(p, home + Vector3(0, 7, -8))
	check(ball._hit_point.y > home.y + 4.0 and ball._layers[ball._layer_materials.find(ball._scorch_mat)].get_meta(&"pyrolux_off", false), "high in the air it leaves no scorch mark")
	_free_all([high])
	p.global_position = home
	ball = await _throw_fireball(p, home + Vector3(0, 0, -14))
	check(ball._hit_point.distance_to(home + Vector3(0, 0, -14)) < 0.8, "on open ground it lands where you aimed")
	for h in get_tree().get_nodes_in_group("hazards"):  # their burning ground, or it dies out while the ice trail is counted
		if h is Hazard and h.silent:
			h.free()

	# Avalanche (Ice Q, 2026-12-05): a 90 degree fan of icicles ahead; what they hit is frozen.
	p.abilities.load_for("snow_god")
	var ring := [_dummy(Vector3(0, 0, -2.5), false), _dummy(Vector3(0, 0, 2.5), false)]
	p.abilities.cast("Signature", p, Vector3.FORWARD)
	await _frames(int((t.spell_release_delay + 0.8) * hz) + 6)  # the icicles, then the freeze once they are thrown
	check(_hurt([ring[0]]) == 1 and _hurt([ring[1]]) == 0, "Avalanche hits ahead, not behind")
	check(ring[0].state == Enemy.State.FROZEN, "Avalanche freezes what it hits")
	_free_all(ring)

	# Ice Slide: you slide range_m forward and leave ice that slows.
	var before := get_tree().get_nodes_in_group("hazards").size()
	var start: Vector3 = p.global_position
	p.stamina = p.max_stamina
	p._start_dodge(Vector3.FORWARD)  # Ice Slide is the Warden's dash (2026-12-05)
	await _frames(int(t.slide_time * hz) + 4)
	check(start.z - p.global_position.z > 7.0, "Ice Slide carries you forward (%.1f m)" % (start.z - p.global_position.z))
	check(get_tree().get_nodes_in_group("hazards").size() >= before + 4, "and leaves a trail of ice")
	var skater := _dummy(start - p.global_position + Vector3(0, 0, -4), false)
	await _frames(40)
	check(skater.health.hp < skater.health.max_hp, "the trail chills whoever stands on it (it may freeze and thaw by now)")
	_free_all([skater])
	p.global_position = home

	# Ice Snake: you ride a giant ice snake; what it touches freezes, what it kills shatters.
	p.facing = Vector3.RIGHT  # off the Ice Slide's trail
	var cold := _dummy(Vector3(4, 0, 0), false)
	var weak := _dummy(Vector3(7, 0, 0.5), false)
	weak.health.hp = 1.0
	var lift: float = p.global_position.y
	var steer := _scripted()
	steer.aim_yaw = -PI * 0.5  # looking right: it flies right
	p.abilities.cast("Ultimate", p, Vector3.RIGHT)
	for i in int(0.6 * hz):
		get_tree().paused = false  # a kill can open a level-up choice
		await _frames(1)
	check(p.abilities.spells.riding() and p.is_invulnerable() and p.global_position.y > lift + 1.0, "the Ice Snake lifts you up and carries you")
	p.abilities.invulnerable = false  # what an Ice Slide or leap ending mid-ride does
	check(p.is_invulnerable(), "a slide or leap ending mid-ride doesn't make you hittable on the snake")
	check(p.global_position.x - home.x > 4.0, "it keeps going without input (%.1f m)" % (p.global_position.x - home.x))
	check(cold.state == Enemy.State.FROZEN and cold.health.hp < cold.health.max_hp, "what it touches is hurt and frozen")
	check(weak.is_dead() and not weak.visible, "what it kills shatters")
	var sit = p.visual.get("_sit") if p.visual != null else null
	check(sit != null and sit.active, "you sit cross-legged on its head while riding")
	for i in int(0.6 * hz):
		get_tree().paused = false
		await _frames(1)
	check(not p.abilities.spells.riding() and not p.is_invulnerable(), "after its time it's gone and you drop")
	check(sit == null or not sit.active, "and you stand up again")
	_free_all([cold, weak])
	p.global_position = home
	# A click while riding breathes icicles: what they hit flies back and is pinned to the wall behind.
	var wall := StaticBody3D.new()
	var wall_box := CollisionShape3D.new()
	wall_box.shape = BoxShape3D.new()
	wall_box.shape.size = Vector3(1.0, 12.0, 30.0)
	wall.add_child(wall_box)
	wall.collision_layer = 0b001
	_arena.add_child(wall)
	wall.global_position = home + Vector3(16, 4, 0)
	var target := _dummy(Vector3(10, 0, 0), false)
	target.health.setup(9999.0)
	p.abilities.remaining["Ultimate"] = 0.0
	p.abilities.cast("Ultimate", p, Vector3.RIGHT)
	await _frames(int(0.15 * hz))
	steer.hold({"light": true, "aim_pitch": -0.08}, 1)
	for i in int(0.8 * hz):
		get_tree().paused = false
		await _frames(1)
		if target._pinned:
			break
	check(target._pinned and target.health.hp < 9999.0, "the snake's icicle breath knocks it back and pins it to the wall")
	check(target.global_position.x - home.x > 12.0, "back against the wall (%.1f m)" % (target.global_position.x - home.x))
	for i in int(1.0 * hz):
		get_tree().paused = false
		await _frames(1)
	_free_all([target, wall])
	p.input_source = null
	p.global_position = home

	# Thunder Crash and Bolt Fan: in front, not behind.
	p.abilities.load_for("storm_god")
	var ahead := _dummy(Vector3(0, 0, -4))
	var behind := _dummy(Vector3(0, 0, 5))
	p.abilities.cast("Signature", p, Vector3.FORWARD)
	await _frames(int(t.spell_release_delay * hz) + 6)
	check(ahead.health.hp < ahead.health.max_hp and behind.health.hp == behind.health.max_hp, "Thunder Crash strikes ahead of you")
	_free_all([ahead, behind])
	# Thunder Clap (E, 2026-12-05): bolts lock onto the nearest enemies ahead, then each jumps on once.
	var ahead_foes := [_dummy(Vector3(0, 0, -5)), _dummy(Vector3(2, 0, -9))]
	var behind_foe := _dummy(Vector3(0, 0, 6))
	p.abilities.cast("Special", p, Vector3.FORWARD)
	await _frames(int(t.spell_release_delay * hz) + 4)
	check(_hurt(ahead_foes) == 2 and _hurt([behind_foe]) == 0, "Thunder Clap strikes the enemies ahead, not behind (%d of 2)" % _hurt(ahead_foes))
	_free_all(ahead_foes + [behind_foe])
	await _frames(int(1.0 * hz))

	# Kaminari (user, 2026-11-20): press R once and you fly up; click to place its pillars (large
	# lightning bolts) where you aim, within cage_place_time; then bolts bounce between them, each
	# carried by a lightning hawk, and who's inside is caught.
	var spot: Vector3 = p.global_position + Vector3(0, 0, -12)
	var caged := [_dummy(Vector3(0, 0, -12)), _dummy(Vector3(1, 0, -13))]
	var y0: float = p.global_position.y
	var def: Dictionary = p.abilities.defs.Ultimate
	var places: Array = []
	for i in t.cage_pillars:
		places.append(spot + UltimateFx._around(i, t.cage_pillars, 5.0))
	var keys := _scripted()
	keys.hold({"ultimate": true, "ultimate_held": true, "aim_point": places[0]}, 1)
	keys.hold({"aim_point": places[0]}, 4)
	keys.hold({"light": true, "light_held": true, "aim_point": places[0]}, 1)
	keys.hold({"aim_point": places[1]}, 4)
	keys.hold({"light": true, "light_held": true, "aim_point": places[1]}, 1)
	keys.hold({"aim_point": places[1]}, 30)
	await _frames(14)
	check(p.abilities.spells.placing() and p.abilities.spells.pillars_placed() == 2 and p.abilities.ready_in("Ultimate") == 0.0,
		"press R once, then each click places a pillar where you aim, not an attack (%d)" % p.abilities.spells.pillars_placed())
	check(p.state == Player.State.CAST and p._cast_clip == "Throw" and p.facing.dot((places[1] - p.global_position) * Vector3(1, 0, 1)) > 0.0,
		"each click throws the bolt, turned toward it")
	check(p._aim_ring != null, "a ring shows where the next goes")
	await _frames(20)
	check(p.global_position.y > y0 + 1.0, "you fly up while you place them")
	var pillar: MeshInstance3D = p.abilities.spells._placing.glows[0]
	check(pillar.mesh is QuadMesh and (pillar.mesh as QuadMesh).size.y == t.cage_pillar_height and (pillar.material_override as StandardMaterial3D).albedo_texture != null,
		"each pillar is a large lightning bolt, your bolt pictures")
	p.input_source = null
	for i in range(2, t.cage_pillars - 1):
		check(p.abilities.spells.place_pillar(places[i]), "pillar %d placed" % (i + 1))
	check(not p.abilities.spells.place_pillar(places[-1]), "the last one casts it")
	p.abilities.cast("Ultimate", p, Vector3.FORWARD, places[-1])
	await _frames(3)
	check(p.abilities.spells.caging() and not p.abilities.spells.placing() and p.abilities.ready_in("Ultimate") > 0.0, "then Kaminari starts, and its cooldown")
	var cage: Dictionary = p.abilities.spells._cages[0]
	check(cage.pillars.size() == t.cage_pillars and cage.pillars.all(func(q: Vector3) -> bool: return places.any(func(w: Vector3) -> bool: return w.distance_to(q) < 0.1)),
		"its pillars stand where you placed them")
	check(caged.all(func(e): return cage.trapped.has(e)) and cage.bolts.size() >= t.cage_pillars, "who's inside is caught, and bolts already bounce off every pillar (%d)" % cage.bolts.size())
	check(cage.bolts.all(func(b): return b.hawk != null), "each bolt is carried by a lightning hawk, %.0f m across" % t.cage_hawk_size)
	await _frames(10)
	var flier: Dictionary = cage.bolts[1]
	var headed: Vector3 = (cage.pillars[flier.to] as Vector3) + Vector3.UP * float(flier.h) - flier.hawk.global_position
	check((-flier.hawk.global_basis.z).normalized().dot(headed.normalized()) > 0.5, "the hawk flies at the pillar it's headed for")
	caged[0].global_position = spot + Vector3(0, 0, -15)  # knocked out of it
	await _frames(2)
	check(Vector2(caged[0].global_position.x - spot.x, caged[0].global_position.z - spot.z).length() < 6.0, "a caught one can't leave the pillars")
	check(cage.bolts.size() == 3 and t.cage_max_bolts == 3, "three hawks in all, however often they bounce (%d)" % cage.bolts.size())
	var flung: Enemy = caged[1]
	var was: Vector3 = flung.global_position
	await _frames(6)
	var moved: float = flung.global_position.distance_to(was) / (6.0 / hz)
	check(flung.held_by == cage.hold and moved > t.cage_fling_speed * 0.5, "a caught one is flung round at %.0f m/s (%.0f)" % [t.cage_fling_speed, moved])
	var flung_off: Vector3 = flung.global_position - cage.spot
	check(Vector2(flung_off.x, flung_off.z).length() <= cage.radius and flung_off.y >= -0.1 and flung_off.y <= t.cage_bolt_top + 0.1, "bouncing inside the pillars' bounds")
	var heights: Array = cage.bolts.map(func(b): return b.h)
	check(heights.all(func(h): return h >= 1.0 and h <= t.cage_bolt_top) and heights.max() - heights.min() > 0.1, "the bolts climb and dive between the pillars (%s)" % [heights])
	var up: float = p.global_position.y
	check(up > y0 + 1.0, "you're still up just after the last pillar (%.1f)" % (up - y0))
	await _frames(int((t.cage_fall_delay + 0.6) * hz))
	check(p.global_position.y < up - 1.0 and p.abilities.spells.caging(), "you fall %.1f s after the last pillar, while the hawks still fly (%.1f)" % [t.cage_fall_delay, p.global_position.y - y0])
	var after_first: float = caged[1].health.hp
	await _frames(int(t.cage_time * hz) + 6)
	check(not p.abilities.spells.caging() and _hurt(caged) == 2, "Kaminari strikes what's inside, then collapses (%d of 2)" % _hurt(caged))
	check(caged[1].health.hp < after_first, "caught ones are struck again and again")
	_free_all(caged)
	await _frames(int(2.0 * hz))  # back down
	# Out of time (cage_place_time): the rest stand at random round the ones placed, and it starts.
	var place_time := t.cage_place_time
	t.cage_place_time = 0.5
	p.abilities.remaining.erase("Ultimate")
	p.abilities.spells.begin_placing(def, p)
	p.abilities.spells.place_pillar(places[0])
	p.abilities.spells.place_pillar(places[2])
	p.stamina = p.max_stamina  # full: it cannot refill while the time runs out
	var before_cage := p.stamina
	await _frames(int(0.5 * hz) + 5)
	check(p.stamina < before_cage - t.ultimate_stamina * 0.5, "a cage that starts on its own is paid for (%.0f -> %.0f)" % [before_cage, p.stamina])
	var filled: Array = p.abilities.spells._cages[0].pillars if p.abilities.spells.caging() else []
	var mid: Vector3 = (places[0] + places[2]) * 0.5
	var radius := GameData.num(def, "radius_m")
	check(filled.size() == t.cage_pillars and p.abilities.ready_in("Ultimate") > 0.0
		and filled.slice(2).all(func(q: Vector3) -> bool: return absf(Vector2(q.x - mid.x, q.z - mid.z).length() - radius) <= radius * 0.35),
		"out of time, the rest stand round a circle about the placed ones, and it starts")
	await _frames(int(t.cage_time * hz) + 6)
	t.cage_place_time = place_time
	p.abilities.remaining.erase("Ultimate")
	p.abilities.cast("Ultimate", p, Vector3.FORWARD, spot)  # not aimed (scripted): they stand round the spot
	await _frames(2)
	check(p.abilities.spells.caging() and p.abilities.spells._cages[0].pillars.size() == t.cage_pillars, "cast without placing, its pillars stand round the spot")
	await _frames(int(t.cage_time * hz) + 6)
	await _frames(int(2.0 * hz))  # back down before the next spell

	p.abilities.load_for("animal_god")
	# Earth's E (2026-12-05): a stone pillar bursts up where you aim, launching what's on it.
	var on_pillar := _dummy(Vector3(0, 0, -8))
	p.abilities.remaining["Special"] = 0.0
	p.abilities.cast("Special", p, Vector3.FORWARD, p.global_position + Vector3(0, 0, -8))
	await _frames(3)
	check(on_pillar.health.hp < on_pillar.health.max_hp, "the aimed stone pillar launches what's on it")
	_free_all([on_pillar])

	# Crushing Pillars: two circles, then the pillars meet on the aimed spot.
	var crushed := _dummy(Vector3(0, 0, -12))
	var away := _dummy(Vector3(0, 0, -24))
	p.abilities.cast("Ultimate", p, Vector3.FORWARD, spot)
	await _frames(3)
	check(get_tree().get_nodes_in_group("magic_circle").filter(func(c): return c.global_position.distance_to(spot) < 2.0 * t.ram_size + 3.0).size() >= 2, "Crushing Pillars opens two circles at the aimed spot")
	check(crushed.health.hp == crushed.health.max_hp, "and nothing is crushed before the pillars meet")
	check(get_tree().get_nodes_in_group("stone_ram").size() == 2, "two stone rams come out of the circles")
	check((get_tree().get_nodes_in_group("stone_ram")[0].find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).material_override.cull_mode == BaseMaterial3D.CULL_DISABLED, "stone on both sides, so no holes")
	var ram_start: Vector3 = get_tree().get_nodes_in_group("stone_ram")[0].global_position
	await _frames(int((t.pillar_delay + t.ram_rear_time * 0.6) * hz))
	var reared: Node3D = get_tree().get_nodes_in_group("stone_ram")[0]
	var rskel := reared.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var shin := rskel.find_bone("FrontLowerLeg.L")
	check(rskel.get_bone_global_pose(shin).basis.y.normalized().angle_to(rskel.get_bone_global_rest(shin).basis.y.normalized()) > deg_to_rad(30.0), "their front legs curl up as they rear")
	check(Vector2(reared.global_position.x - spot.x, reared.global_position.z - spot.z).length() > Vector2(ram_start.x - spot.x, ram_start.z - spot.z).length() - 0.6 * t.ram_size, "they rear where they rose, without charging first")
	check(reared.basis.z.normalized().y > 0.7 and crushed.health.hp == crushed.health.max_hp, "the rams rear up on their hind legs before they collide (%.2f)" % reared.basis.z.normalized().y)
	await _frames(int((t.ram_rear_time * 0.4 + t.ram_lunge_time) * hz) + 6)
	check(crushed.health.hp < crushed.health.max_hp and away.health.hp == away.health.max_hp, "the pillars crush what's between them")
	var ram: Node3D = get_tree().get_nodes_in_group("stone_ram")[0]
	var anims := ram.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	check(is_equal_approx(anims.get_animation("Attack_Headbutt").length, 24.0 / 24.0), "the ram's animations run 24 frames a second, as the clash pose expects")
	var skel := ram.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var head := skel.find_bone("Head")
	check(head >= 0 and not anims.active and ram.basis.z.normalized().y > 0.2, "the rams end front up, legs still, the player stopped (%.2f)" % ram.basis.z.normalized().y)
	await _frames(int(0.8 * hz))
	check(get_tree().get_nodes_in_group("stone_ram").is_empty(), "then they shrink away like the pillars did")
	_free_all([crushed, away])

	t.cage_time = saved[0]
	t.ice_snake_time = saved[1]
	p.global_position = home
	p.abilities.defs = kept

func test_ability_cast() -> void:
	var p: Player = _arena.player
	var enemies := _cluster(4, 20.0, "barb_warlord")  # where the Magma Ball lands, unaimed: range_m ahead
	for e in enemies:
		e.freeze(5.0)
	var s := _scripted()
	s.press("signature")
	var went_on := false
	for i in 110:  # reach down, pull the ball out, hurl it (the cooldown is short now, so watch for it)
		await _frames(1)
		went_on = went_on or p.abilities.ready_in("Signature") > 0.0
	check(went_on, "the Fire Special went on cooldown")
	var hurt := enemies.filter(func(e): return e.health.hp < e.health.max_hp).size()
	check(hurt == 4, "the Fire Special hit all 4 nearby enemies (got %d)" % hurt)
	var burning := enemies.filter(func(e): return e.statuses.has("fire")).size()
	check(burning == 4, "the Fire Special set them on fire (got %d)" % burning)

## Your own effect scenes (models/own/fx) win over the code's, and only where you've made one.
func test_own_effects() -> void:
	var folder := "user://test_fx/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	for element in ["fire", "lightning"]:
		var real := ElementFx.find_own(ElementFx.impact(element) + ".tscn", ElementFx.OWN_FX)
		check(ResourceLoader.exists(real) and (load(real) as PackedScene).instantiate().find_children("*", "GPUParticles3D").size() > 0, "your %s explosion loads from its folder in models/own/fx" % element)
	var me: Player = _arena.player
	var arcs := Combat.effects_root.get_child_count()
	check(ElementFx.bolt_arc(me.global_position + Vector3(0, 1, -3), me.global_position + Vector3(4, 1, -7)) and Combat.effects_root.get_child_count() == arcs + ElementFx.ARC_SEGMENTS,
		"lightning jumping to the next enemy is an arc of your bolt pictures (user, 2026-11-08)")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder + "fire/deeper"))
	for file in ["fire_hit", "fire/deeper/" + ElementFx.impact("fire"), "fire_aura", "forge_eruption"]:  # one sorted into a folder
		var root := Node3D.new()
		root.name = "Mine_" + file.get_file()
		var sparks := CPUParticles3D.new()
		sparks.one_shot = true
		sparks.lifetime = 0.3
		root.add_child(sparks)
		sparks.owner = root
		var packed := PackedScene.new()
		packed.pack(root)
		ResourceSaver.save(packed, folder + file + ".tscn")
		root.free()
	var saved_path := ElementFx.OWN_FX
	ElementFx.OWN_FX = folder
	ElementFx._own = {}
	var p: Player = _arena.player
	var mine := func(name: String) -> int:
		return Combat.effects_root.find_children(name, "", false, false).size()
	ElementFx._budget_left = 99
	ElementFx.hit("Fire", p.global_position + Vector3(0, 1, -3))
	check(mine.call("Mine_fire_hit") == 1, "your fire hit plays in place of the code's")
	ElementFx.hit("Fire", p.global_position + Vector3(0, 1, -3), 1.6, Vector3.INF, true)
	check(mine.call("Mine_fire_explosion") == 1 and mine.call("Mine_fire_hit") == 1, "a fire heavy hit plays your heavy explosion")
	var before := Combat.effects_root.get_child_count()
	check(ElementFx.area("Fire", p.global_position + Vector3(0, 0, -6), 3.0) and Combat.effects_root.get_child_count() == before + 1, "every fire explosion plays it too (one scene, none of the code's)")
	var god := p.god_id
	p.setup(p.race_id, "forge_god")
	var explosions := func() -> int:
		return Combat.effects_root.get_children().filter(func(n): return n.scene_file_path.ends_with("fire_explosion.tscn")).size()
	var booms: int = explosions.call()
	p.hit_targets([], 10.0, DamageInfo.Kind.HEAVY, 1.0, false, 0.0, 0.0, p.global_position + p.facing * 2.0)
	check(explosions.call() == booms + 1, "a weapon heavy plays your god's explosion where it lands, even on a miss (user, 2026-11-08)")
	p.setup(p.race_id, god)
	before = Combat.effects_root.get_child_count()
	ElementFx.hit("Ice", p.global_position + Vector3(0, 1, -3))
	check(Combat.effects_root.get_child_count() == before + 1 and mine.call("Mine_*") == 2, "one you haven't made keeps the code effect")
	before = Combat.effects_root.get_child_count()
	ElementFx.hit("Ice", p.global_position + Vector3(0, 1, -3), 1.6, Vector3.INF, true)
	var spray: CPUParticles3D = Combat.effects_root.get_child(-1) as CPUParticles3D
	check(Combat.effects_root.get_child_count() == before + 1 and spray != null and spray.scale_amount_max < 1.0 		and (spray.mesh.surface_get_material(0) as BaseMaterial3D).distance_fade_mode != BaseMaterial3D.DISTANCE_FADE_DISABLED, "a heavy hit's particles are small, fade by the lens, and no ball covers the fight (user, 2026-12-03)")
	var aura := ElementFx.aura("Fire", 1.0)
	check(aura is CPUParticles3D and aura.find_child("Mine_fire_aura", false, false) != null, "your aura rides along like the code's (start and stop work the same)")
	aura.free()
	p.setup("dwarf", "forge_god", "warhammer")
	p.abilities.remaining["Signature"] = 0.0
	var code_before: int = Combat.effects_root.get_children().filter(func(n): return n is CPUParticles3D).size()
	p.abilities.cast("Signature", p, p.facing)
	check(mine.call("Mine_forge_eruption") == 1, "a god ability plays your scene for it (%s)" % GameData.text(p.abilities.defs.Signature, "ability_id"))
	check(Combat.effects_root.get_children().filter(func(n): return n is CPUParticles3D).size() == code_before and not ElementFx.quiet, "and the code's element particles stay quiet while it does")
	await _frames(60)
	check(mine.call("Mine_*") == 0, "your effects free themselves when they're done")
	ElementFx.OWN_FX = saved_path
	ElementFx._own = {}

## The pixelfx sprite-sheet effects (user, 2026-11-20; Stone removed 2026-11-21): two elements, four weapons, and landing.
## Fire's blast is flames built in code since 2026-12-21 (build hub 0.4).
func test_pixelfx_effects() -> void:
	var p: Player = _arena.player
	var at := p.global_position + Vector3(0, 0, -5)
	var played := func(file: String) -> int:
		return Combat.effects_root.get_children().filter(func(n): return n.scene_file_path.ends_with("/" + file + ".tscn")).size()
	for file in ["water_hit", "air_blast", "hammer_slam", "sword_slash", "khopesh_spin", "naginata_sweep", "landing"]:
		var scene := ElementFx.own_scene(file)
		var sprite: AnimatedSprite3D = scene.instantiate().find_child("Sprite") if scene != null else null
		check(sprite != null and sprite.sprite_frames.get_frame_count("default") > 10, "%s is a sprite-sheet effect" % file)
		if sprite != null:
			var lasts := ElementFx._start(sprite)
			check(lasts > 0.7 and lasts < 4.5, "%s lasts one play of its sheet (%.2f s)" % [file, lasts])
			sprite.free()
	for element in ["Fire", "Air"]:
		ElementFx.area(element, at, 3.0)
		check(played.call(element.to_lower() + "_blast") == 1, "a %s blast plays its own effect" % element)
	var blast: Node = Combat.effects_root.get_children().filter(func(n): return n.scene_file_path.ends_with("/fire_blast.tscn"))[0]
	check(blast.find_children("*", "CPUParticles3D", true, false).size() == 4 and blast.find_children("*", "AnimatedSprite3D", true, false).is_empty(),
		"the fire blast is a flash, flames, embers and smoke, no pixel pictures (user, 2026-12-21)")
	ElementFx._budget_left = 99
	ElementFx.hit("Water", at + Vector3.UP)
	check(played.call("water_hit") == 1, "a Water hit splashes")
	var god := p.god_id
	p.setup("dwarf", "forge_god", "warhammer")
	p.moveset.heavy_hit(p)
	check(played.call("hammer_slam") == 0 and played.call("fire_blast") == 2, "a fire warhammer's heavy is the fire blast alone")
	p.setup("dwarf", "storm_god" if god == "forge_god" else god, "warhammer")
	for weapon in [["warhammer", "hammer_slam"], ["twin_khopesh", "khopesh_spin"], ["naginata", "naginata_sweep"]]:
		p.setup("dwarf", p.god_id, weapon[0])
		p.moveset.heavy_hit(p)
		check(played.call(weapon[1]) == 1, "the %s's heavy attack plays %s" % weapon)
	var jolts := []
	for who in ["storm_god", "forge_god"]:
		p.setup("dwarf", who, "warhammer")
		var foe := _dummy(p.facing * 1.5)
		Combat.camera_rig._trauma = 0.0
		p.moveset.heavy_hit(p)
		jolts.append(Combat.camera_rig._trauma)
		foe.queue_free()
	check(jolts[0] > 0.0 and jolts[1] > jolts[0], "and it shakes harder than another god's (user, 2026-12-21: more punch) (%s)" % [jolts])
	p.setup("dwarf", p.god_id, "greatsword")
	p.moveset.light_hit(p, false)
	check(played.call("sword_slash") == 1, "a greatsword swing plays the sword slash")
	p.global_position += Vector3.UP * 6.0  # a fall from 6 m lands at about 13 m/s
	for i in 120:
		await _frames(1)
		if played.call("landing") > 0:
			break
	check(played.call("landing") == 1, "a hard landing kicks up dust")
	var ghosts := func() -> int:
		return Combat.effects_root.find_children("*Ghost*", "MeshInstance3D", false, false).size()
	p._start_dodge(p.facing)
	await _frames(10)
	var left: int = ghosts.call()
	check(left >= 2, "a dash leaves after-images of your body (%d)" % left)
	await _frames(60)
	check(ghosts.call() == 0, "and they fade away")

func test_myths() -> void:
	var myths := ["animal_unicorn", "animal_jackalope", "animal_pegasus", "animal_phoenix", "animal_mermaid", "animal_hippocampus", "beast_chimera", "beast_cerberus", "beast_basilisk",
		"beast_feathered_serpent", "beast_leviathan", "monster_cyclops", "monster_frost_giant", "monster_gorgon", "monster_mummy", "monster_harpy"]
	for id in myths:
		var row := GameData.unit(id)
		var look: Dictionary = ModelRegistry.for_beast(id) if str(id).begins_with("beast_") or str(id).begins_with("animal_") else ModelRegistry.for_unit(id)
		check(not row.is_empty(), "%s has a row" % id)
		check(look.has("model") and id in str(look.model), "%s has its own model" % id)
	var p: Player = _arena.player
	p.god_mode = true
	# Harpies fly on two legs; a feathered serpent flies with no rig at all.
	for id in ["monster_harpy", "beast_feathered_serpent", "animal_pegasus"]:
		var e := Enemy.new()
		e.setup(id, p, _arena.director)
		_arena.add_child(e)
		e.global_position = p.global_position + Vector3(60, 0, 0)  # beyond 25 m it stays up, not diving at you
		await _frames(90)
		check(e.flying and e.model != null and e.global_position.y > p.global_position.y + 5.0, "%s takes to the air" % id)
		e.queue_free()

func test_element_effects() -> void:
	# Every damage type the data uses: gods' elements, abilities, statuses and units.
	var used := {}
	for g in GameData.rows("gods"):
		used[GameData.text(g, "element")] = true
	for table in ["god_abilities", "status_effects", "army_units", "barbarians_beasts"]:
		for r in GameData.rows(table):
			if GameData.text(r, "damage_type") != "":
				used[GameData.text(r, "damage_type")] = true
	var missing := used.keys().filter(func(e): return not ElementFx.STYLES.has(e))
	check(used.size() >= 4 and missing.is_empty(), "every damage type in the data has its own effect (%d; missing: %s)" % [used.size(), missing])
	var e: Enemy = _cluster(1, 3.0, "barb_warlord")[0]
	var before := _arena.get_children().filter(func(c): return c is CPUParticles3D).size()
	Combat.deal(e, DamageInfo.make(5.0, "Fire", DamageInfo.Kind.LIGHT, _arena.player))
	var after := _arena.get_children().filter(func(c): return c is CPUParticles3D).size()
	check(after > before, "a fire hit makes a burst of embers")
	Combat.apply_status(e, "fire", 1, _arena.player)
	check(e.get_node_or_null("Aura_Fire") != null, "a burning enemy carries flames")
	e.statuses.remove("fire")
	await _frames(2)
	check(not e.statuses.auras.has("fire"), "the flames go when the burning ends")
	check(ElementFx.color("Ice") != ElementFx.color("Fire"), "elements have their own colors")

## Combat feel plan, part 1 (user, 2026-11-18): round blood drops, stains that stay, a kill's cloud,
## the gore slider, armour sparks and pieces, the tumble, the camera kick and the swing trail.
func test_hit_effects() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	await _until_on_floor()
	var foe: Enemy = _cluster(1, 3.0)[0]
	await _frames(2)
	var stains := Vfx.stain_count()
	var hit := DamageInfo.make(5.0, "Physical", DamageInfo.Kind.LIGHT, p)
	Combat.deal(foe, hit)
	var drops: Array = Combat.effects_root.find_children("*", "CPUParticles3D", true, false).filter(func(e): return e.mesh is SphereMesh)
	check(not drops.is_empty(), "blood comes out as round drops")
	check(Vfx.stain_count() > stains, "a hit leaves stains on the ground (%d -> %d)" % [stains, Vfx.stain_count()])
	check(Combat.camera_rig._kick.length() > 0.01, "your blow kicks the camera")
	stains = Vfx.stain_count()
	Combat.deal(foe, DamageInfo.make(9999.0, "Physical", DamageInfo.Kind.LIGHT, p))
	check(Combat.effects_root.find_children("*", "CPUParticles3D", true, false).any(func(e): return e.amount == roundi(t.blood_kill_drops * t.gore_amount)), "a kill throws a cloud of blood")
	check(Vfx.stain_count() > stains, "and more stains")
	# The slider: no gore at 0.
	var gore := t.gore_amount
	t.gore_amount = 0.0
	var parts: int = Combat.effects_root.find_children("*", "CPUParticles3D", true, false).size()
	Vfx.blood(p.global_position + Vector3.UP, Vector3.FORWARD, 30)
	check(Combat.effects_root.find_children("*", "CPUParticles3D", true, false).size() == parts, "the gore slider at 0 turns blood off")
	t.gore_amount = gore
	# The cap: past blood_stain_max the oldest go.
	var cap := t.blood_stain_max
	t.blood_stain_max = 5
	for i in 6:
		Vfx.blood_stains(p.global_position, Vector3.FORWARD, 3)
	check(Vfx.stain_count() <= 5, "stains stop at the cap (%d)" % Vfx.stain_count())
	t.blood_stain_max = cap
	# Armour: a man-at-arms sparks, and a killing blow knocks a piece off.
	var knight: Enemy = _cluster(1, 3.0, "human_man_at_arms")[0]
	await _frames(2)
	check(knight.wears_metal() and not foe.wears_metal(), "a man-at-arms wears metal, a raider doesn't")
	var sparks: int = Combat.effects_root.find_children("*", "CPUParticles3D", true, false).filter(func(e): return e.amount == t.metal_sparks).size()
	Combat.deal(knight, DamageInfo.make(9999.0, "Physical", DamageInfo.Kind.LIGHT, p))
	check(Combat.effects_root.find_children("*", "CPUParticles3D", true, false).filter(func(e): return e.amount == t.metal_sparks).size() > sparks, "a hit on armour sparks")
	check(Combat.effects_root.find_children("*", "RigidBody3D", true, false).size() > 0, "and the killing blow knocks a piece of armour off")
	# The tumble: a launched body turns end over end.
	var flier: Enemy = _cluster(1, 4.0)[0]
	await _frames(2)
	flier.throw(Vector3(9.0, 4.0, 0.0), p)
	var hips: PhysicsBody3D = flier.model.ragdoll_hips() if flier.model != null else null
	if hips != null:
		check((hips as PhysicalBone3D).angular_velocity.length() > 2.0, "a launched body tumbles (%.1f rad/s)" % (hips as PhysicalBone3D).angular_velocity.length())
	# The trail: a swing leaves a ribbon, tinted toward your element.
	p.state = Player.State.LIGHT
	await _frames(6)
	check(p.trail != null and (p.trail.point_count() >= 2 or p.visual.weapon_tip() == null), "a swing leaves a trail (%d points)" % (p.trail.point_count() if p.trail != null else -1))
	check(p.trail.color != Color(0.82, 0.84, 0.88) or p.element() == "Physical", "steel tinged by your element")
	p.state = Player.State.FREE
	await _frames(20)
	check(p.trail.point_count() == 0, "and it fades when the swing ends")

## Combat feel plan, part 3: each weapon class launches its own way; spells land like heavy blows.
func test_weapon_and_spell_feel() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	await _until_on_floor()
	var k := {}
	for c in ["Heavy", "Blade", "Twin", "Polearm"]:
		k[c] = WeaponMoveset.for_class(c).launch_scale()
	check(k["Heavy"] > k["Polearm"] and k["Polearm"] > k["Blade"] and k["Blade"] > k["Twin"], "the hammer throws hardest, twin blades least: %s" % str(k))
	var speeds := {}
	for w in ["warhammer", "twin_khopesh"]:
		p.equip(w)
		var foe: Enemy = _cluster(1, 3.0)[0]
		await _frames(2)
		var info := DamageInfo.make(1.0, "Physical", DamageInfo.Kind.HEAVY, p)
		info.knockback_dir = Vector3.FORWARD
		foe.launch_from_hit(info)
		var hips: PhysicsBody3D = foe.model.ragdoll_hips() if foe.model != null else null
		speeds[w] = Vector2(foe._throw_vel.x, foe._throw_vel.z).length() if hips == null else Vector2((hips as PhysicalBone3D).linear_velocity.x, (hips as PhysicalBone3D).linear_velocity.z).length()
		foe.queue_free()
		await _frames(1)
	check(speeds["warhammer"] > speeds["twin_khopesh"], "a hammer's launch flies farther than a twin blade's (%s)" % str(speeds))
	p.equip("warhammer")

## Every spell is aimed (user, 2026-11-20): hold its key, a circle on the ground shows where it lands
## (at your feet for one that goes off around you); the crosshair only for one that shoots forward.
## The E Specials not covered elsewhere (2026-12-05): Flame Lance, the icicle barrage, the sand waves.
func test_specials() -> void:
	var p: Player = _arena.player
	var kept: Dictionary = p.abilities.defs
	var hz := 60.0
	_scripted()  # no crosshair: the beam fires the way you face
	await _until_on_floor()
	for c in [["forge_god", 1.2], ["snow_god", 2.0], ["desert_god", 1.5]]:
		p.setup(p.race_id, c[0], p.weapon_id)
		var aim := Vector3.FORWARD
		p.facing = aim
		var front := _dummy(aim * 6.0)
		var back := _dummy(aim * -6.0)
		p.abilities.remaining["Special"] = 0.0
		p.abilities.cast("Special", p, aim)
		await _frames(int(c[1] * hz))
		check(_hurt([front]) == 1 and _hurt([back]) == 0, "%s's Special hits ahead, not behind" % c[0])
		_free_all([front, back])
		await _frames(int(1.0 * hz))
	p.abilities.defs = kept


## The Sand Demon (Sand R, 2026-12-05): a tornado you walk around in; it flings those near, the head bites.
func test_sand_demon() -> void:
	var p: Player = _arena.player
	var kept: Dictionary = p.abilities.defs
	p.setup(p.race_id, "desert_god", p.weapon_id)
	await _until_on_floor()
	var s := _scripted()
	var near := _dummy(Vector3(0, 0, -2))
	var far := _dummy(Vector3(0, 0, -8))
	p.abilities.remaining["Ultimate"] = 0.0
	p.abilities.cast("Ultimate", p, Vector3.FORWARD)
	check(p.abilities.spells.in_demon(), "the Sand Demon rises under you")
	var demon: Dictionary = p.abilities.spells._demon
	check(demon.node.find_children("*", "CPUParticles3D", true, false).size() >= 2, "a funnel of dust (sand overhaul step 7)")
	check((demon.head as Node3D).find_child("Jaw", true, false) != null, "the crocodile head has a jaw")
	var from := p.global_position
	s.hold({"move": Vector2.UP, "light": true}, 60)
	await _frames(60)
	check(_hurt([near]) == 1, "it flings those in it")
	check(p.global_position.distance_to(from) > 2.0 and p.state != Player.State.LIGHT, "you walk it around, and can't swing in it")
	near.queue_free()
	far.global_position = p.global_position + Vector3(0, 0, -7)
	await _frames(int((GameData.tuning.sand_demon_snap + GameData.tuning.sand_demon_bite_lunge) * 60.0) + 5)
	check(_hurt([far]) == 1, "the sand crocodile head lunges and bites the nearest one farther out")
	s.hold({}, 1)
	await _frames(int(GameData.tuning.sand_demon_time * 60.0))
	check(not p.abilities.spells.in_demon(), "and it ends")
	await _frames(2)
	check(not is_instance_valid(demon.head), "the head goes with it")
	_free_all([near, far])
	p.input_source = null
	p.abilities.defs = kept


func test_aim_every_spell() -> void:
	var p: Player = _arena.player
	var kept: Dictionary = p.abilities.defs
	var home: Vector3 = p.global_position
	var s := _scripted()
	var aimed: Vector3 = home + Vector3(0, 0, -8)
	for c in [["forge_god", "special", "Special", true], ["storm_god", "signature", "Signature", false], ["snow_god", "signature", "Signature", false]]:
		p.abilities.load_for(c[0])
		s.hold({c[1]: true, c[1] + "_held": true, "aim_point": aimed}, 1)
		s.hold({c[1] + "_held": true, "aim_point": aimed}, 8)
		await _frames(6)
		var ring: Vector3 = p._aim_ring.global_position if p._aim_ring != null else Vector3.INF
		var reach: float = p.abilities.aim_reach(c[2])
		var want: Vector3 = home + (aimed - home).limit_length(reach)
		check(p._aim_slot == c[2] and Vector2(ring.x - want.x, ring.z - want.z).length() < 0.5, "%s %s: the circle shows where it lands (%.1f m out)" % [c[0], c[2], reach])
		check(p.crosshair_shown() == c[3], "%s %s: the crosshair %s" % [c[0], c[2], "shows: it shoots forward" if c[3] else "stays hidden"])
		p._stop_aiming()  # not cast: these are checked in test_spells
		s.queue.clear()
		await _frames(2)
	p.abilities.defs = kept
	p.input_source = null


## Sand overhaul step 1 (2026-12-05): sand is soft dust puffs with grains falling out, not cubes.
func test_sand_dust() -> void:
	var at: Vector3 = _arena.player.global_position + Vector3(0, 0, -4)
	ElementFx._budget_left = 99
	var before := Combat.effects_root.get_child_count()
	ElementFx.dust(at, 2.0, Vector3.FORWARD)
	check(Combat.effects_root.get_child_count() == before + 1, "dust() makes one cloud")
	var cloud: CPUParticles3D = Combat.effects_root.get_child(Combat.effects_root.get_child_count() - 1)
	check(cloud.mesh is QuadMesh and cloud.amount <= ElementFx.PUFFS_MAX, "the cloud is soft puffs, at most %d" % ElementFx.PUFFS_MAX)
	check(cloud.get_child_count() == 1 and (cloud.get_child(0) as CPUParticles3D).gravity.y < 0.0, "grains fall out of it")
	ElementFx.hit("Sand", at)
	var hit: CPUParticles3D = Combat.effects_root.get_child(Combat.effects_root.get_child_count() - 1)
	check(hit.mesh is QuadMesh, "a sand hit is dust too")
	await get_tree().create_timer(cloud.lifetime + 0.4).timeout
	check(not is_instance_valid(cloud), "the cloud frees itself")
	var haze := ElementFx.aura("Sand", 1.0)
	check(haze.position.y < 0.5 and haze.tangential_accel_min > 0.0 and haze.color_ramp.get_color(0).a < 0.5, "sanded enemies wear a thin dust haze swirling low round the legs")
	haze.free()


## Sand overhaul step 6 (user, 2026-12-05): the Sand Special wave rolls out; a close enemy is hit before a far one.
func test_sand_wave_travels() -> void:
	var p: Player = _arena.player
	var kept: Dictionary = p.abilities.defs
	_scripted()
	await _until_on_floor()
	p.setup(p.race_id, "desert_god", p.weapon_id)
	p.facing = Vector3.FORWARD
	var near := _dummy(Vector3.FORWARD * 2.0)
	var far := _dummy(Vector3.FORWARD * 9.0)
	p.abilities.remaining["Special"] = 0.0
	p.abilities.cast("Special", p, Vector3.FORWARD)
	for i in 120:
		if _hurt([near]) == 1:
			break
		await _frames(1)
	check(_hurt([near]) == 1 and _hurt([far]) == 0, "the wave reaches the close enemy first")
	await _frames(int(2.0 * 60.0))
	check(_hurt([far]) == 1, "then rolls on to the far one")
	check(p.abilities.spells._waves.is_empty(), "and every wave ends at its range")
	p.god_moves.on_double_jump(Vector3.FORWARD)  # sand overhaul step 8
	check(p.find_child("SandColumn", false, false) != null, "the sand double jump leaves a column of dust below you")
	await _until_on_floor()
	_free_all([near, far])
	p.abilities.defs = kept
