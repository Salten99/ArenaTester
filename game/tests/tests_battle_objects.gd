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
