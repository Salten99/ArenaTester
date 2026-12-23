extends "res://tests/test_base.gd"
## Battle objects (user, 2026-12-05): ballista, oil barrels, rally banner, weapon rack (run by test_runner.gd).


## A foe standing at `at` in the arena (the same set-up FieldBattle uses for its soldiers).
func _foe(at: Vector3) -> Enemy:
	var e := Enemy.new()
	e.team = 0
	e.setup("horde_skeleton_warrior", _arena.player, _arena.director)
	_arena.add_child(e)
	e.global_position = at
	return e


func test_ballista() -> void:
	# A ballista: walk up and man it, the camera aims it, a bolt pierces everything in its line, then reloads.
	var p: Player = _arena.player
	var b := Ballista.new()
	_arena.add_child(b)
	b.global_position = Vector3.ZERO
	var first := _foe(Vector3(0.0, 0.0, -15.0))
	var second := _foe(Vector3(0.0, 0.0, -30.0))
	var aside := _foe(Vector3(9.0, 0.0, -20.0))
	await _frames(1)
	var before := [first.health.hp, second.health.hp, aside.health.hp]
	b.mount(p)
	check(not p.is_physics_processing() and not p.visible, "the gunner is pinned in place while manning it")
	var hits := b.fire(Vector3(0.0, 0.0, -1.0))
	check(hits == 2 and first.health.hp < before[0] and second.health.hp < before[1], "a bolt pierces the two foes in its line (%d hit)" % hits)
	check(aside.health.hp == before[2], "and misses the one off to the side")
	check(b.fire(Vector3(0.0, 0.0, -1.0)) == 0, "it reloads before the next bolt")
	b.dismount()
	check(p.is_physics_processing() and p.visible, "climbing off gives the player back")


func test_oil_barrel() -> void:
	# An oil barrel bursts into a fire blast when it breaks, whether a swing breaks it or a throw does.
	var barrel := (load(Breakable.PROPS + "barrel.glb") as PackedScene).instantiate() as Node3D
	_arena.add_child(barrel)
	barrel.global_position = Vector3(0.0, 0.0, -20.0)
	Breakable.attach(barrel, "barrel", true)
	var bystander := _foe(Vector3(1.5, 0.0, -20.0))
	var hp := bystander.health.hp
	for b: Breakable in barrel.get_children().filter(func(c): return c is Breakable):
		b.smash(Vector3.ZERO)
	check(barrel.is_queued_for_deletion() and bystander.health.hp < hp, "an oil barrel that breaks burns whoever is beside it")
	var thrown := Throwable.make("oil_barrel", _arena, Vector3(0.0, 0.0, -40.0))
	var near := _foe(Vector3(1.0, 0.0, -40.0))
	var hp2 := near.health.hp
	thrown._shatter()
	check(thrown.is_dead() and near.health.hp < hp2, "a thrown oil barrel bursts into fire where it lands")


func test_rally_banner() -> void:
	# A rally banner: planted, it buffs your soldiers near it and pushes the foes nearby toward routing.
	_arena.queue_free()
	await _frames(1)
	_arena = load(FieldBattle.SCENE).instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	var f: FieldBattle = _arena
	var banner: RallyBanner = get_tree().get_nodes_in_group("rally_banners")[0]
	var ally: Enemy = f.armies[1][0]
	var foe: Enemy = f.armies[0][0]
	ally.global_position = banner.global_position + Vector3(2.0, 0.0, 0.0)
	foe.global_position = banner.global_position + Vector3(0.0, 0.0, -2.0)
	check(banner.plant() and not banner.plant(), "a banner is planted once")
	await _frames(2)
	check(ally.damage_mult == GameData.tuning.banner_damage_mult and ally.speed_mult == GameData.tuning.banner_speed_mult, "your soldiers near it hit harder and march faster")
	check(f.morale > 0.0, "foes near it are pushed toward routing (morale %.3f)" % f.morale)
	banner.planted_left = 0.01
	await _frames(3)
	check(banner.spent and ally.damage_mult == 1.0 and ally.speed_mult == 1.0, "when its time is up the buff ends")


func test_weapon_rack() -> void:
	# A weapon rack: interact takes a throwing spear into your hand, until the rack is bare.
	var p: Player = _arena.player
	var rack := WeaponRack.new()
	_arena.add_child(rack)
	rack.global_position = p.global_position + p.facing * 1.5
	var n := GameData.tuning.rack_spears
	check(rack._spears.size() == n, "a rack holds %d spears" % n)
	check(rack.take(p) and p.grabber.held is Throwable and (p.grabber.held as Throwable).kind == "spear", "taking one puts a spear in your hand")
	var taken := 1
	while rack.take(p):
		taken += 1
	check(taken == n and rack._spears.is_empty(), "the rack gives up every spear, then is bare")


func test_breakable_pillar() -> void:
	# One breakable pillar in the Test arena: a hit takes a bite, the blocks around it hold firm, then the rest can fall.
	_arena.queue_free()
	await _frames(1)
	TestArena.layout = 0
	_arena = load(TestArena.SCENE).instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	_arena.start_test()
	var t: CombatTuning = GameData.tuning
	var s: Structure = get_tree().get_first_node_in_group("structures")
	var d := s._debris
	var all := s.standing()
	check(all == s._at.size() and all > 50, "the pillar stands, %d stones" % all)
	await _frames(30)
	check(s.standing() == all and d._moving.is_empty(), "nothing falls until it's hit")
	var inside := PhysicsPointQueryParameters3D.new()
	inside.position = s.global_position + Vector3.DOWN * 0.5
	inside.collision_mask = 0b001
	check(not _arena.get_world_3d().direct_space_state.intersect_point(inside).is_empty(), "the ground under it is solid, not a thin sheet stones get pressed through")
	var front := s.global_position + Vector3(0.0, 0.0, -0.75)
	var from := front + Vector3(0.0, 0.0, -1.5)
	check(Breakable.smash_near(get_tree(), front, 2.0, from, false) == 0 and s.standing() == all, "a light swing doesn't break stone")
	check(not s.strike(front + Vector3(0.0, 0.0, -5.0), from, 2.0, t.structure_force_heavy), "a hit that doesn't reach it does nothing")
	check(s.strike(s.global_position + Vector3.UP * 5.0, from, 0.6, t.structure_force_heavy) and s.standing() < all and s._at.size() - s.standing() <= 12,
		"a hit on the top only takes blocks off the top (%d left)" % s.standing())
	s._held_until.fill(0)
	var before := s.standing()
	s.strike(front, from, 4.0, t.structure_force_heavy)
	var bitten := s.standing()
	check(bitten < before and bitten > before / 2, "a heavy hit at the foot takes a bite, not the pillar (%d of %d left)" % [bitten, before])
	s.strike(front, from, 4.0, t.structure_force_heavy)
	check(s.standing() == bitten, "the blocks around a break hold firm")
	await _frames(int(t.structure_hold * 60.0) + 5)
	var hits := 1
	while s.standing() > 9 and hits < 6:
		s.strike(front, from, 4.0, t.structure_force_heavy)
		s._held_until.fill(0)
		hits += 1
	check(s.standing() <= 9 and hits in [2, 3], "cut through at the foot, what it held up falls (%d hits, %d left)" % [hits, s.standing()])
	var worst := 0
	for f in 900:
		await _frames(1)
		worst = maxi(worst, d._moving.size())
		if s._queue.is_empty() and d._moving.is_empty():
			break
	var high := 0.0
	for b in d._resting:
		high = maxf(high, b.position.y)
		check(b.position.y > 0.0, "rubble lies on the ground, not under it (%s)" % b.position)
	check(d._moving.is_empty(), "the rubble comes to rest and freezes (%d still moving, %d at most)" % [d._moving.size(), worst])
	check(high < 4.0, "it lies in a heap (%.1f m high)" % high)
	# Blocks knocked onto an enemy hurt it and put it on its back; you only feel bigger ones.
	var p: Player = _arena.player
	p.god_mode = false
	var place := s.global_position
	s.queue_free()
	await _frames(1)
	s = Structure.make(_arena, "pillar", place)
	var e: Enemy = _arena.waves.spawn("barb_raider")
	e.global_position = s.global_position + Vector3(0.0, 0.05, -1.4)
	e.freeze(5.0)
	await _frames(2)
	var hp := e.health.hp
	s.strike(front + Vector3.UP, s.global_position + Vector3.UP + Vector3(0.0, 0.0, 3.0), 4.0, t.structure_force_heavy)
	for f in 60:
		await _frames(1)
		if e.health.hp < hp:
			break
	check(e.health.hp < hp, "a block that hits an enemy hurts it (%.0f of %.0f)" % [e.health.hp, hp])
	hp = p.health.hp
	var block: RigidBody3D = d._resting[0]
	block.mass = 300.0
	d.hurt(block, p, 10.0)
	check(p.health.hp == hp, "an ordinary block doesn't hurt you")
	block.mass = t.debris_player_mass
	d.hurt(block, p, 10.0)
	check(p.health.hp < hp, "a big one does")
	# An enemy thrown into it breaks stone.
	s._held_until.fill(0)
	before = s.standing()
	var thrown: Enemy = _arena.waves.spawn("barb_raider")
	thrown.global_position = s.global_position + Vector3(-3.5, 0.3, 0.5)  # at the side still whole
	await _frames(2)
	thrown.hurl(Vector3(t.hurl_speed, 2.0, 0.0), p)
	await _frames(60)
	check(s.standing() < before, "an enemy hurled into it breaks stone (%d of %d left)" % [s.standing(), before])


func test_block_structures() -> void:
	# The block framework: every structure file stands up by itself, and timber gives where stone doesn't.
	var made := {}
	var pieces := {}
	for file in DirAccess.get_files_at("res://data/structures"):
		var id := file.get_basename()
		var s := Structure.make(_arena, id, Vector3(0.0, 0.0, 200.0))
		made[id] = s
		for g: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://data/structures/" + file)).groups:
			pieces[g.piece] = true
		check(s.unsupported().is_empty(), "%s: every block is held up" % id)
		var clash := 0
		for i in s._at.size():
			for j in range(i + 1, s._at.size()):
				var gap := (s._at[i] - s._at[j]).abs() - s._half[i] - s._half[j]
				if maxf(gap.x, maxf(gap.y, gap.z)) < -Structure.TOUCH:
					clash += 1
		check(clash == 0, "%s: no blocks overlap (%d)" % [id, clash])
		check(s._bounds.position.y >= -Structure.TOUCH, "%s: it stands on the ground" % id)
	var t: CombatTuning = GameData.tuning
	check(pieces.keys().filter(func(n): return n.begins_with("stone_")).size() == 5, "stone needs five kit models, one for each row of the picture (%s)" % [pieces.keys()])
	var model := BoxMesh.new()
	model.size = Vector3(2.0, 0.5, 1.0)
	var fit := Basis(Vector3.UP, -PI / 2.0) * Structure._fit(model, Basis(Vector3.UP, PI / 2.0) * Vector3(0.5, 0.25, 0.75))
	check((fit * model.size).abs().is_equal_approx(Vector3(0.5, 0.25, 0.75)), "and a kit model is stretched to its block (%s)" % (fit * model.size))
	var place := Vector3(0.0, 0.0, 200.0)
	check(not made.wall.strike(place, place + Vector3(0.0, 0.0, -2.0), 2.0, t.structure_force_light), "a light swing doesn't break a stone wall")
	check(made.tree.strike(place, place + Vector3(0.0, 0.0, -2.0), 2.0, t.structure_force_light) and made.tree.standing() == 0, "a light swing fells a small tree (%d left)" % made.tree.standing())
	var side := place + Vector3(4.0, 1.0, -0.5)
	check(made.gate.strike(side, side + Vector3(0.0, 0.0, -2.0), 2.0, t.structure_force_heavy) and made.gate.standing() < made.gate._at.size(), "a heavy breaks the gate")
	check(made.wall.standing() == made.wall._at.size(), "hitting one leaves the others alone, even in the same place")
	# The pool: past its cap the oldest rubble makes room, and nothing new is made.
	var d := Debris.of(_arena)
	check(d == made.wall._debris and d.get_child_count() == t.debris_max, "one pool of %d for the level" % t.debris_max)
	await _frames(5)
	for b: RigidBody3D in d._moving.keys():
		b.sleeping = true
		d._on_block_rests(b)
	var oldest := d._resting[0]
	var kind: Dictionary = made.wall._kinds[0]
	for i in d._free.size() + 1:
		d.drop(kind.mesh, kind.turn, kind.box, kind.mass, Transform3D(Basis.IDENTITY, Vector3(i * 2.0, 300.0, 0.0)), Vector3.ZERO)
	check(d._moving.has(oldest) and d.get_child_count() == t.debris_max, "when the pool runs out the oldest rubble is used again")
	oldest.global_position = Vector3(5000.0, -200.0, 5000.0)
	oldest.linear_velocity = Vector3.DOWN * (Debris.FELL_OFF + 20.0)
	await _frames(3)
	check(d._free.has(oldest) and not d._moving.has(oldest), "a block that fell off the map goes back in the pool")


func test_block_yard() -> void:
	# Test's last layout: one of each structure on open ground, and L goes back to the first.
	_arena.queue_free()
	await _frames(1)
	TestArena.layout = EndlessArena.SETTINGS.size()
	_arena = load(TestArena.SCENE).instantiate()
	_arena.auto_start = false
	add_child(_arena)
	TestArena.layout = 0
	await _frames(2)
	_arena.start_test()
	var yard := get_tree().get_nodes_in_group("structures")
	check(yard.size() == TestArena.YARD.size(), "the block yard stands (%d structures)" % yard.size())
	await _frames(30)
	check(yard.all(func(s): return s.standing() == s._at.size()), "and nothing falls by itself")


func test_new_features_scene() -> void:
	# The start menu's New Features: the yard, with a crowd on N and none on K.
	_arena.queue_free()
	await _frames(1)
	_arena = load(BlockYard.YARD_SCENE).instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	var yard: BlockYard = _arena
	yard.start_test()
	check(get_tree().get_nodes_in_group("structures").size() == TestArena.YARD.size() and yard.player.god_mode, "New Features opens in the yard, and nothing hurts you")
	var press := func(key: Key) -> void:
		var e := InputEventKey.new()
		e.keycode = key
		e.pressed = true
		yard._unhandled_input(e)
	for i in 6:
		press.call(KEY_N)
	check(yard.waves.alive() == BlockYard.CROWD_MAX, "N brings enemies, up to %d (%d)" % [BlockYard.CROWD_MAX, yard.waves.alive()])
	await _frames(30)
	press.call(KEY_K)
	await _frames(2)
	check(get_tree().get_nodes_in_group("enemies").is_empty(), "and K clears them")
	press.call(KEY_N)
	await _frames(2)
	check(yard.waves.alive() == BlockYard.CROWD, "then N brings %d again" % BlockYard.CROWD)


func test_bridge_stairs() -> void:
	# You walk over the bridge, up one stair and down the other, without jumping or sprinting.
	var p: Player = _arena.player
	p.god_mode = true
	var bridge := Structure.make(_arena, "bridge", Vector3(300.0, 50.0, 300.0))
	var ground := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = WorldBoundaryShape3D.new()
	ground.add_child(shape)
	_arena.add_child(ground)
	ground.global_position = bridge.global_position
	p.global_position = bridge.to_global(Vector3(12.0, 0.1, 0.0))
	p.velocity = Vector3.ZERO
	await _frames(20)
	_scripted().hold({"move": Vector2(0, 1), "aim_yaw": PI / 2.0}, 420)
	var top := 0.0
	for i in 420:
		await _frames(1)
		top = maxf(top, bridge.to_local(p.global_position).y)
		if bridge.to_local(p.global_position).x < -11.0:
			break
	var end := bridge.to_local(p.global_position)
	check(top > 2.4 and top < 2.8 and end.x < -11.0 and end.y < 0.2, "you walk over the bridge (highest %.2f, ended at %s)" % [top, end])


func test_stone_bursts() -> void:
	# User, 2026-12-23: a hit shatters stone into flying chunks, and settled rubble answers to hits, running and enemies.
	var t: CombatTuning = GameData.tuning
	var p: Player = _arena.player
	p.god_mode = true
	await _until_on_floor()
	var ahead := p.facing
	var wall := Structure.make(_arena, "wall", p.global_position + ahead * 6.0, atan2(-ahead.x, -ahead.z))
	var d := wall._debris
	var parts := wall._chunks(wall._kinds[0])
	var kind: Dictionary = wall._kinds[0]
	var volume: float = parts.size() * (parts[0][3].size + Vector3.ONE * 0.02).x * (parts[0][3].size + Vector3.ONE * 0.02).y * (parts[0][3].size + Vector3.ONE * 0.02).z
	check(parts.size() > 1 and is_equal_approx(volume, kind.size.x * kind.size.y * kind.size.z), "a stone's %d chunks fill it" % parts.size())
	await _frames(2)
	var at := wall.to_global(Vector3(0.0, 1.0, -0.5))
	Breakable.smash_near(get_tree(), at, 4.0, at - ahead * 2.0)
	var out := wall._at.size() - wall.standing()
	await _frames(12)
	check(d._moving.size() > out * 2, "the stones a heavy hits shatter (%d stones, %d pieces)" % [out, d._moving.size()])
	check(d._moving.values().any(func(v): return v.length() > 8.0), "and burst away fast")
	check(d._moving.size() <= t.structure_chunks + out + 20, "not more than structure_chunks of them")
	for i in 400:
		await _frames(1)
		if d._moving.is_empty() and wall._queue.is_empty():
			break
	check(d._moving.is_empty() and d._blasted.is_empty(), "then they come to rest")
	# A light swing breaks no stone but sends rubble flying.
	var stone: RigidBody3D = d._resting[0]
	Breakable.smash_near(get_tree(), stone.global_position, 1.0, stone.global_position - ahead, false)
	check(d._moving.has(stone) and stone.linear_velocity.length() > 2.0, "a light swing sends settled rubble flying")
	# Run into a small stone and you kick it; walk into it, or run into a big one, and it stays.
	for b: RigidBody3D in d._moving.keys():
		b.sleeping = true
		d._on_block_rests(b)
	stone.freeze = true
	stone.mass = 80.0
	for speed: Array in [[3.0, 80.0, false], [10.0, 900.0, false], [10.0, 80.0, true]]:
		stone.mass = speed[1]
		stone.global_position = p.global_position + p.facing * 0.9 + Vector3.UP * 0.2
		p._was_sprinting = false
		p._kick_rubble(p.facing * float(speed[0]))
		check(d._moving.has(stone) == speed[2], "at %.0f m/s a %.0f kg stone %s" % [speed[0], speed[1], "is kicked aside" if speed[2] else "stays"])
	# A stone a hit sent flying throws the enemy it meets; one that only fell on it doesn't.
	stone.sleeping = true
	d._on_block_rests(stone)  # the kicked one would hit it first
	var foe: Enemy = _cluster(1, 4.0)[0]
	foe.health.setup(9999.0)
	await _frames(2)
	d.hurt(stone, foe, 12.0)
	check(foe.health.hp < 9999.0 and not foe.thrown, "a falling stone hurts and doesn't throw it (%.1f hp, thrown %s, stone %.0f kg)" % [foe.health.hp, foe.thrown, stone.mass])
	d.hurt(stone, foe, 12.0, ahead * 12.0)
	check(foe.thrown and foe._throw_vel.dot(ahead) > 1.0, "a blasted one also throws the enemy it hits")


func test_weapons_on_stone() -> void:
	# D396, with the real moves: no weapon's light swing breaks stone, and every weapon's heavy does.
	var p: Player = _arena.player
	p.god_mode = true
	var ahead := p.facing
	var home := p.global_position
	var moves := {}
	for id in ["fists", "warhammer", "greatsword", "twin_khopesh", "naginata"]:
		moves[id] = WeaponMoveset.for_class(GameData.text(GameData.weapon(id), "weapon_class"))
	moves["bow"] = WeaponMoveset.for_class("Ranged")
	moves["staff"] = WeaponMoveset.for_class("Caster")
	for id: String in moves:
		p.global_position = home
		p.facing = ahead
		var wall := Structure.make(_arena, "wall", home + ahead * 1.8, atan2(-ahead.x, -ahead.z))
		await _frames(2)
		var m: WeaponMoveset = moves[id]
		m.light_hit(p, false)
		m.light_hit(p, true)
		await _frames(20)
		check(wall.standing() == wall._at.size(), "%s: light swings leave stone standing" % id)
		p.global_position = home
		p.facing = ahead
		m.heavy_hit(p)
		await _frames(20)
		check(wall.standing() < wall._at.size(), "%s: a heavy breaks it (%d of %d left)" % [id, wall.standing(), wall._at.size()])
		wall.queue_free()
		await _frames(2)


func test_cleave_and_chain_on_blocks() -> void:
	var p: Player = _arena.player
	p.setup(p.race_id, "forge_god", "greatsword")
	p.god_mode = true
	var tree := Structure.make(_arena, "tree_tall", p.global_position + p.facing * 4.0)
	await _frames(2)
	Combat.camera_rig.yaw = p.rotation.y
	p._set_state(Player.State.HEAVY)
	p.heavy_charge = 1.0
	p.cleave.start()
	p.cleave.release()
	HitStop.clear()
	check(tree.standing() < 12, "a Cleave fells a big block tree (%d of %d left)" % [tree.standing(), tree._at.size()])
	tree.queue_free()
	await _frames(2)
	# The chain lets go when the block it bit comes loose, and not before.
	var wall := Structure.make(_arena, "wall", p.global_position + p.facing * 6.0, atan2(-p.facing.x, -p.facing.z))
	await _frames(2)
	var at := wall.to_global(Vector3(0.0, 3.6, -0.5))
	var spot := p.chain._spot(at, wall)
	p._set_state(Player.State.CHAIN)
	p.chain.fire(spot)
	var s := _scripted()
	s.hold({"light_held": true}, 60)
	await _frames(25)
	check(p.chain.active() and not spot.is_dead(), "the chain holds on a standing block")
	wall.strike(at, at + p.facing * -2.0, 2.0, GameData.tuning.structure_force_heavy)
	await _frames(3)
	check(not p.chain.active() and p.state == Player.State.FREE, "and lets go when that block breaks")
