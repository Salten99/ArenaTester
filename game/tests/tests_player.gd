extends "res://tests/test_base.gd"
## Player tests (run by test_runner.gd).


func test_dodge_iframes() -> void:
	var p: Player = _arena.player
	var e: Enemy = _cluster(1, 2.0)[0]
	var far: Enemy = _cluster(1, 8.0)[0]
	var shot := Projectile.fire(p.global_position + Vector3(2, 1, 0), Vector3.RIGHT, 10.0, DamageInfo.make(1.0, "Physical", DamageInfo.Kind.ENEMY, null), Color.WHITE)
	shot.hostile = true
	var s := _scripted()
	s.press("dodge")
	await _frames(2)
	check(p.state == Player.State.DODGE, "dodge started")
	check(e._dash_slowed and not far._dash_slowed, "your dash slows the enemies within dash_slow_radius, not those further off")
	check(shot.dash_slow_until > Engine.get_physics_frames(), "and enemy shots near you")
	var hit := DamageInfo.make(50.0, "Physical", DamageInfo.Kind.ENEMY, null)
	check(p.take_hit(hit) == 0.0, "no damage during i-frames")
	await _frames(30)
	check(p.state == Player.State.FREE, "dodge ended")
	await _frames(6)
	check(not e._dash_slowed, "half a second later they run at full speed again")

## Move freely (combat feel step 1, user 2026-11-25): you keep moving while you swing, a heavy slows you
## instead of rooting you, and a dodge cuts any attack short.
func test_move_freely() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	check(t.attack_move_factor >= 0.6 and t.heavy_move_factor > 0.0 and t.dodge_stamina_cost <= 15.0, "swings keep most of your speed, heavies some, dodges are cheap")
	var s := _scripted()
	p.stamina = p.max_stamina
	p._start_heavy(0.0)
	var start := p.global_position
	s.hold({"move": Vector2.UP, "heavy_held": true}, 10)
	await _frames(10)
	check(p.state == Player.State.HEAVY and p.global_position.distance_to(start) > 0.2, "you walk while winding up a heavy (%.2f m)" % p.global_position.distance_to(start))
	s.press("dodge")
	await _frames(2)
	check(p.state == Player.State.DODGE, "a dodge cuts the heavy short")
	await _frames(30)
	p._start_light(0.0)
	s.press("dodge")
	await _frames(2)
	check(p.state == Player.State.DODGE, "and a light swing")

## Stamina (user, 2026-10-29): sprinting, charging a heavy attack and casting spend it; it comes back.
func test_stamina() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	var man: Enemy = _cluster(1, 8.0, "barb_raider")[0]
	var wolf: Enemy = _cluster(1, 8.0, "beast_dire_wolf")[0]
	var lord: Enemy = _cluster(1, 8.0, "barb_warlord")[0]
	check(is_equal_approx(man.health.max_hp, 25.0) and is_equal_approx(wolf.health.max_hp, 45.0) and is_equal_approx(lord.health.max_hp, 400.0 * t.humanoid_health_mult),
		"minions keep their sheet health (%.0f, %.0f); a hostile leader gets %d%% more (%.0f)" % [man.health.max_hp, wolf.health.max_hp, roundi(t.humanoid_health_mult * 100 - 100), lord.health.max_hp])
	check(man.health.max_hp <= GameData.num(GameData.row("weapons", "warhammer"), "weapon_base_damage") * 2.0, "a warhammer drops a raider in 1-2 hits")
	man.queue_free()
	lord.queue_free()
	wolf.queue_free()
	var s := _scripted()
	s.hold({"move": Vector2(0, 1), "sprint": true}, 60)
	await _frames(60)
	check(p.stamina < p.max_stamina - t.sprint_stamina * 0.5, "sprinting uses stamina (%.0f left)" % p.stamina)
	await _frames(int((t.stamina_regen_delay + 1.0) * 60))
	check(p.stamina > p.max_stamina * 0.8, "stamina comes back over time (%.0f)" % p.stamina)
	p.stamina = p.max_stamina
	var e: Enemy = _cluster(1, 2.0, "barb_warlord")[0]
	s.press("heavy")
	await _frames(60)
	var quick := e.health.max_hp - e.health.hp
	e.health.hp = e.health.max_hp
	if e.thrown:  # the hammer's launch (combat feel plan) throws it out of reach: stand it back up in front
		e._get_up(e.global_position)
	e.global_position = p.global_position + Vector3(0, 0, -2.0)
	await _frames(2)
	p.stamina = p.max_stamina
	s.hold({"heavy": true, "heavy_held": true}, 1)
	s.hold({"heavy_held": true}, int((t.heavy_windup + t.heavy_charge_time) * 60) + 5)
	await _frames(int((t.heavy_windup + t.heavy_charge_time) * 60) + 40)
	var charged := e.health.max_hp - e.health.hp
	check(charged > quick * 1.5 and p.stamina < p.max_stamina - t.heavy_charge_stamina * 0.5, "a held heavy attack charges: more damage (%.0f vs %.0f), costs stamina" % [charged, quick])
	p.stamina = t.signature_stamina - 1.0
	s.press("signature")
	await _frames(2)
	check(p.state != Player.State.CAST, "too little stamina: the spell doesn't cast")
	p.stamina = p.max_stamina
	s.press("signature")
	await _frames(2)
	check(p.state == Player.State.CAST and p.stamina <= p.max_stamina - t.signature_stamina + 1.0, "casting a spell costs stamina")
	# Out of stamina with Shift held: you walk while it refills, then sprint again.
	await _frames(60)  # the Magma Ball's pull and throw done
	p.stamina = 0.0
	s.hold({"move": Vector2(0, 1), "sprint": true}, 60)
	await _frames(60)
	check(p.winded and p.stamina > 8.0, "holding Shift with no stamina: you walk and it still refills (%.0f)" % p.stamina)

## Enemies go limp when they die (user, 2026-10-29): physics bones take over and fall.
func test_ragdoll_death() -> void:
	var e: Enemy = _cluster(1, 4.0)[0]
	await _frames(5)
	check(e.model != null, "the raider has a model")
	if e.model == null:
		return
	var info := DamageInfo.make(99999.0, "Physical", DamageInfo.Kind.GODLY_GIFT, _arena.player)
	info.knockback = 8.0
	info.knockback_dir = Vector3(0, 0, -1)
	Combat.deal(e, info)
	await _frames(2)
	check(e.model.is_ragdoll(), "a killed enemy becomes a ragdoll")
	# The skeleton takes the bodies' pose while drawing; check the physics bodies themselves.
	var head: PhysicalBone3D = e.model._ragdoll.get_children().filter(func(pb): return pb.bone_name == "head")[0]
	var start_y := head.global_position.y
	await _frames(60)
	check(head.global_position.y < start_y - 0.5, "its head falls to the ground (%.2f -> %.2f m)" % [start_y, head.global_position.y])

func test_sprint_and_jump() -> void:
	var p: Player = _arena.player
	var s := _scripted()
	var race_mult := p.stats.mult("move_speed_pct")
	s.hold({"move": Vector2.UP}, 20)
	await _frames(20)
	check(absf(_horizontal_speed() - GameData.tuning.move_speed * race_mult) < 0.3, "walk speed is %.2f (got %.2f)" % [GameData.tuning.move_speed * race_mult, _horizontal_speed()])
	s.hold({"move": Vector2.UP, "sprint": true}, 20)
	await _frames(20)
	var sprint := _horizontal_speed()
	check(absf(sprint - GameData.tuning.sprint_speed * race_mult) < 0.5, "sprint speed is %.2f (got %.2f)" % [GameData.tuning.sprint_speed * race_mult, sprint])
	var floor_y := p.global_position.y
	s.hold({"move": Vector2.UP, "sprint": true, "jump": true}, 1)
	s.hold({"move": Vector2.UP, "sprint": true}, 19)
	await _frames(20)  # the knees bend a moment first
	check(p.global_position.y > floor_y + 1.0, "a sprinting jump leaves the ground (rose %.2f m)" % (p.global_position.y - floor_y))
	check(_horizontal_speed() > sprint - 1.0, "momentum carries through the jump")

## The god's double jump (2026-12-05): Space in the air throws you up and hits what's below, once until you land.
func test_double_jump() -> void:
	var p: Player = _arena.player
	var kept: Dictionary = p.abilities.defs
	p.abilities.load_for("storm_god")
	p.setup(p.race_id, "storm_god", p.weapon_id)
	await _until_on_floor()
	var s := _scripted()
	s.hold({"jump": true}, 1)
	s.hold({}, 14)
	await _frames(15)
	var below := _dummy(Vector3(0, 0, -1))
	s.hold({"jump": true}, 1)
	await _frames(2)
	check(p.velocity.y > GameData.tuning.double_jump_up - 2.0, "Space in the air jumps again (%.1f m/s up)" % p.velocity.y)
	check(below.health.hp < below.health.max_hp, "and the bolt from your feet hits what's below")
	await _frames(6)
	s.hold({"jump": true}, 1)
	await _frames(2)
	check(p.velocity.y < GameData.tuning.double_jump_up - 2.0, "only once until you land")
	await _until_on_floor()
	await _frames(2)
	check(not p._double_jumped, "landing gives it back")
	_free_all([below])
	p.abilities.defs = kept


func test_slide_boost_and_crouch() -> void:
	var p: Player = _arena.player
	var s := _scripted()
	s.hold({"move": Vector2.UP}, 20)
	await _frames(20)
	var walk := _horizontal_speed()
	s.hold({"move": Vector2.UP, "slide": true, "slide_held": true}, 1)
	await _frames(1)
	check(p.is_sliding, "slide started")
	check(_horizontal_speed() > walk + GameData.tuning.slide_speed_gain - 0.3, "slide adds speed (walk %.2f -> %.2f)" % [walk, _horizontal_speed()])
	check(p.is_low(), "camera drops while sliding")
	s.hold({"move": Vector2.UP}, 60)
	await _frames(60)
	check(not p.is_sliding, "slide ends after its duration")
	# Slide with no movement key = crouch while held.
	s.hold({}, 30)
	await _frames(30)
	s.hold({"slide": true, "slide_held": true}, 1)
	s.hold({"slide_held": true}, 10)
	await _frames(5)
	check(p.is_crouching and _horizontal_speed() < 0.01, "stationary slide = crouch")
	await _frames(10)
	check(not p.is_crouching, "releasing slide stands up")

func test_wings() -> void:
	var p: Player = _arena.player
	p.god_mode = true
	p.setup("dwarf", "forge_god", "warhammer")
	var input := _scripted()
	# Birds beat their wings with the little demon's wing beat.
	var eagle: Enemy = _arena.waves.spawn("animal_eagle", p.global_position + Vector3(0, 6, -8))
	await _frames(2)
	var bird := eagle.model as BeastModel
	check(bird != null and bird._bird_skeleton != null and bird._wings.size() == 2, "an eagle's wings are found")
	if bird != null and bird._bird_skeleton != null:
		var i: int = bird._wings[0][0]
		var a := bird._bird_skeleton.get_bone_pose_rotation(i)
		await _frames(10)
		check(not bird._bird_skeleton.get_bone_pose_rotation(i).is_equal_approx(a), "and they beat")
	eagle.queue_free()
	# The minigun demon (the user's model): a flyer of the horde that fires bursts.
	var demon: Enemy = _arena.waves.spawn("horde_minigun_demon", p.global_position + Vector3(0, 0, -12))
	await _frames(2)
	check(demon.model is BeastModel and demon.flying and demon.is_ranged(), "the minigun demon flies with Count Fuckula's horde")
	check(demon.model.find_child("barrels", true, false) != null, "its minigun barrels are on its arm")
	demon.queue_free()
	input.hold({}, 1)

func test_element_head() -> void:
	var p: Player = _arena.player
	check(ModelRegistry.for_race("dwarf").get_file() == ModelRegistry.PLAYER_BODY, "every race plays the user's base body")
	check(p.visual != null and p.visual.head_ball != null and p.visual.anim.has_animation("Running_A"), "it's rigged, animated, with an element for a head")
	var balls := func() -> int:
		return p.visual.find_children("HeadBall", "BoneAttachment3D", true, false).size()
	p.setup(p.race_id, "forge_god")
	var fire := p.visual.head_ball.find_children("*", "CPUParticles3D", true, false).size()
	var skinned: Array = p.visual.model.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.material_override is ShaderMaterial and m.material_override.shader.resource_path.ends_with("element_skin.gdshader"))
	check(not skinned.is_empty(), "the fire god's avatar has a magma skin")
	p.visual.set_head_ball("Stone")
	check(balls.call() == 1 and fire > 0 and p.visual.head_ball.find_children("*", "CPUParticles3D", true, false).is_empty(),
		"the fire god's head burns, the boulder doesn't, and a new god swaps it (%d heads)" % balls.call())
	p.visual.set_weapon(ModelRegistry.own("weapon_mace.glb"))
	await _frames(1)
	check(is_instance_valid(p.visual.head_ball), "picking up a weapon keeps the head")
	var bone: Transform3D = p.visual._skeleton.global_transform * p.visual._skeleton.get_bone_global_pose(p.visual._skeleton.find_bone("head"))
	check(p.visual.head_ball.global_position.distance_to(bone.origin) < 0.05, "the ball sits on the head bone")

func test_launches_and_ragdolls() -> void:
	var p: Player = _arena.player
	p.god_mode = true
	# Heavy and magic hits launch; light weapon hits don't.
	var foe: Enemy = _cluster(1, 3.0)[0]
	var hard := func(kind: DamageInfo.Kind, category: String) -> DamageInfo:
		var i := DamageInfo.make(1.0, "Physical", kind, p)
		i.category = category
		return i
	Combat.deal(foe, hard.call(DamageInfo.Kind.LIGHT, "Melee"))
	check(not foe.thrown, "a light melee hit doesn't launch")
	Combat.deal(foe, hard.call(DamageInfo.Kind.HEAVY, "Melee"))
	check(foe.thrown and foe.model.is_ragdoll(), "a heavy attack launches, limp")
	var fall_bone: Variant = foe.model.ragdoll_hips()
	check(fall_bone.get("fall_mult") == GameData.tuning.enemy_fall_gravity_mult and foe._fall_mult(-1.0) > 1.0 and foe._fall_mult(1.0) == 1.0,
		"a launched enemy falls harder than it rises")
	var plain_speed := foe._throw_vel.length()
	var blown: Enemy = _cluster(1, 3.0)[0]
	var blast: DamageInfo = hard.call(DamageInfo.Kind.HEAVY, "Melee")
	blast.explosive = true
	Combat.deal(blown, blast)
	check(blown.thrown and is_equal_approx(blown._throw_vel.length(), plain_speed * GameData.tuning.explosion_launch_scale),
		"an explosion launches 33%% faster (%.1f vs %.1f m/s)" % [blown._throw_vel.length(), plain_speed])
	var v: Vector3 = foe._throw_vel
	var t: CombatTuning = GameData.tuning
	check(is_equal_approx(Vector2(v.x, v.z).length(), t.weapon_launch_speed * 1.3 * _arena.player.moveset.launch_scale()), "launched 30%% faster (times the weapon class) (%.1f m/s)" % Vector2(v.x, v.z).length())
	foe.queue_free()
	var mage: Enemy = _cluster(1, 3.0)[0]
	Combat.deal(mage, hard.call(DamageInfo.Kind.ABILITY, "Magic"))
	check(mage.thrown, "a magic ability launches")
	mage.queue_free()
	var bolted: Enemy = _cluster(1, 3.0)[0]
	Combat.deal(bolted, hard.call(DamageInfo.Kind.LIGHT, "Magic"))
	check(bolted.thrown, "a magic bolt launches too")
	bolted.queue_free()
	var chief: Enemy = _cluster(1, 3.0, "horde_evil_dragon")[0]
	Combat.deal(chief, hard.call(DamageInfo.Kind.HEAVY, "Melee"))
	check(not chief.thrown, "bosses stand their ground")
	chief.queue_free()
	await _frames(1)
	# Animals go limp when launched, and their bodies stay near the ground.
	for id in ["animal_cow", "beast_dire_wolf"]:
		var beast: Enemy = _cluster(1, 4.0, id)[0]
		await _frames(1)
		beast.throw(Vector3(0, 3, -8), p)
		check(beast.thrown and beast.model.is_ragdoll() and beast.model.ragdoll_hips() != null, "a launched %s goes limp" % id)
		await _frames(150)
		var limp: PhysicsBody3D = beast.model.ragdoll_hips() if is_instance_valid(beast) and beast.model.is_ragdoll() else null
		if limp != null:
			check(limp.global_position.y - p.global_position.y < 2.5, "and falls to the ground (%.1f m up)" % (limp.global_position.y - p.global_position.y))
		if is_instance_valid(beast):
			beast.queue_free()
		await _frames(1)
	# Blood: drops on a hit, more when slammed.
	var count := func() -> int:
		return Combat.effects_root.find_children("*", "CPUParticles3D", true, false).size()
	var bleeder: Enemy = _cluster(1, 3.0)[0]
	var before: int = count.call()
	Combat.deal(bleeder, hard.call(DamageInfo.Kind.LIGHT, "Melee"))
	check(count.call() > before, "a hit draws blood")
	bleeder.thrown = true
	bleeder._throw_speed = 20.0
	bleeder._throw_ragdoll = false
	bleeder._impact(0.0)
	check(Combat.effects_root.find_children("*", "CPUParticles3D", true, false).any(func(e): return e.amount == t.blood_slam_drops), "being slammed draws much more")
	bleeder.queue_free()
	await _frames(1)
	p.setup("dwarf", "forge_god")

func test_aiming() -> void:
	var p: Player = _arena.player
	p.god_mode = true
	p.setup("human", "forge_god", "warhammer")
	await _until_on_floor()
	var t: CombatTuning = GameData.tuning
	var throw := func() -> Projectile:  # a tap of G with the warhammer
		p.equip("warhammer")
		p.throw_charge = 0.0
		return p.throw_weapon(p.rotation.y)
	# Straight ahead with nothing to aim at: it still drops a little.
	p._crosshair = Vector3.INF
	var flat: Projectile = throw.call()
	check(flat != null and flat.drop == t.weapon_throw_drop and flat.aimed, "a thrown weapon drops a little")
	var y0: float = flat.velocity.y
	await _frames(20)
	check(is_instance_valid(flat) and flat.velocity.y < y0 - 1.0 and flat.velocity.y > -8.0, "it falls as it flies, not much (%.1f m/s)" % flat.velocity.y)
	# Up and down, at whatever the crosshair is on.
	var muzzle: Vector3 = p.global_position + Vector3.UP * 1.3
	p._crosshair = muzzle + p.facing * 20.0 + Vector3.UP * 12.0
	check(throw.call().velocity.y > 15.0, "aiming up throws up")
	p._crosshair = muzzle + p.facing * 10.0 + Vector3.DOWN * 6.0
	check(throw.call().velocity.y < -15.0, "aiming down throws down")
	p._crosshair = muzzle - p.facing * 3.0
	check(throw.call().velocity.normalized().dot(p.facing) > 0.9, "a crosshair behind you doesn't throw backwards")
	# Aimed a little high so it drops onto the point you picked (user, 2026-11-05).
	var far_at := muzzle + p.facing * 30.0
	p._crosshair = far_at
	var speed := t.weapon_throw_speed
	var aimed := p.aim_direction(muzzle + p.facing * 0.6, speed, t.weapon_throw_drop)
	var t_fly := 30.0 / speed
	var lands := muzzle + p.facing * 0.6 + aimed * speed * t_fly + Vector3.DOWN * 0.5 * t.weapon_throw_drop * t_fly * t_fly
	check(aimed.y > 0.0 and lands.distance_to(far_at) < 1.0, "a far throw is aimed high and lands on the crosshair (%.2f m off)" % lands.distance_to(far_at))
	# A throw over someone's head misses; one at them hits.
	await _frames(100)  # the throws above have landed
	var foe: Enemy = _cluster(1, 8.0)[0]
	foe.global_position = p.global_position + p.facing * 8.0
	foe.health.setup(99999.0)
	await _frames(1)
	var hp: float = foe.health.hp
	p._crosshair = foe.global_position + Vector3.UP * 14.0
	throw.call()
	await _frames(20)
	check(foe.health.hp == hp, "a throw over their head misses")
	p._crosshair = foe.global_position + Vector3.UP
	throw.call()
	await _frames(20)
	check(foe.health.hp < hp, "a throw at them hits")
	foe.queue_free()
	# Throws stop at the ground.
	p._crosshair = muzzle + p.facing * 3.0 + Vector3.DOWN * 3.0
	var low: Projectile = throw.call()
	await _frames(15)
	check(not is_instance_valid(low), "a throw into the ground stops there")
	# The camera looks nearly straight up and down, and the crosshair is on screen.
	check(_arena.camera_rig.max_pitch > 1.0 and _arena.camera_rig.min_pitch < -1.3, "you can look almost straight up and down")
	p._crosshair = Vector3.INF
	for w in get_tree().get_nodes_in_group("weapon_pickups"):
		w.queue_free()
	p.setup("dwarf", "forge_god", "warhammer")

func test_demon_and_wings() -> void:
	# The little demon flies in the ashlands, and its wing beat moves the winged people's wings.
	check(not GameData.unit("beast_little_demon").is_empty() and ResourceLoader.exists(ModelRegistry.own("beast_little_demon.glb")), "the little demon is in the game")
	var curve := CharacterModel.flap_curve()
	check(curve[1].size() == CharacterModel.FLAP_SAMPLES and Array(curve[1]).max() - Array(curve[1]).min() > 0.2, "its wing beat is read from its own animation")
	var m := CharacterModel.new()
	add_child(m)
	check(m.setup(ModelRegistry.GEN + "monster_harpy.glb"), "the harpy loads")
	check(m._wings.size() == 4, "the harpy has wing bones (%d)" % m._wings.size())
	var bone: int = m._wings[0][0]
	var rest := m._skeleton.get_bone_pose_rotation(bone)
	m.flapping = true
	var moved := 0.0
	for i in 20:
		m._beat_wings(0.05)
		moved = maxf(moved, rest.angle_to(m._skeleton.get_bone_pose_rotation(bone)))
	check(moved > 0.1, "and beats them while it flies (%.2f rad)" % moved)
	m.queue_free()

func test_blood_and_falls() -> void:
	var p: Player = _arena.player
	p.god_mode = true
	var foe: Enemy = _cluster(1, 6.0)[0]
	await _frames(2)
	foe.health.setup(1000.0)
	Combat.deal(foe, DamageInfo.make(400.0, "Physical", DamageInfo.Kind.HEAVY, p))
	check(foe.model._blood > 0.3 and foe.model._tinted, "a hurt enemy is bloody (%.2f)" % foe.model._blood)
	Combat.deal(foe, DamageInfo.make(400.0, "Physical", DamageInfo.Kind.HEAVY, p))
	check(foe.model._blood > 0.7, "and bloodier with the next hit (%.2f)" % foe.model._blood)
	# Falling from high up hurts an enemy, more the farther it falls.
	var hp := foe.health.hp
	foe._landed(GameData.tuning.fall_safe_speed - 1.0)
	check(foe.health.hp == hp, "a small drop doesn't hurt")
	foe._landed(GameData.tuning.fall_safe_speed + 10.0)
	var small_fall := hp - foe.health.hp
	hp = foe.health.hp
	foe._landed(GameData.tuning.fall_safe_speed + 20.0)
	check(small_fall > 0.0 and hp - foe.health.hp > small_fall * 1.5, "a big fall hurts, a bigger one more (%.0f, %.0f)" % [small_fall, hp - foe.health.hp])
	var pools := Combat.effects_root.get_children().size()
	Combat.deal(foe, DamageInfo.make(99999.0, "Physical", DamageInfo.Kind.HEAVY, p))
	await _frames(2)
	check(Combat.effects_root.get_children().size() > pools, "it dies in a pool of blood")

## Rocket Jump, then the over-the-shoulder camera.
func test_lance_flight_and_shoulder_camera() -> void:
	# Rocket Jump (2026-11-25, replaced the Fire Lance): flame throws you up and ahead, you land in a fire blast.
	var p: Player = _arena.player
	var kept: Dictionary = p.abilities.defs
	p.abilities.load_for("forge_god")
	p.setup(p.race_id, "forge_god", p.weapon_id)
	await _until_on_floor()
	var below: Enemy = _dummy(p.facing * 5.0)
	p.god_moves.on_double_jump(p.facing)  # Forge's double jump (2026-12-05)
	await _frames(3)
	check(p.velocity.y > 5.0 and not p.is_on_floor(), "Rocket Jump throws you up (%.1f m/s)" % p.velocity.y)
	var ground_y := below.global_position.y
	while p.velocity.y > -2.0 and not p.is_on_floor():  # on the way down: stand it where you'll land
		await _frames(1)
	below.global_position = Vector3(p.global_position.x, ground_y, p.global_position.z) + p.facing * 1.0
	await _until_on_floor()
	await _frames(2)
	check(below.health.hp < below.health.max_hp, "and you land in a fire blast")
	below.queue_free()
	p.abilities.defs = kept
	p.input_source = null
	await _until_on_floor()
	# The camera swings camera_side_deg round to your right, you still in the middle of the screen.
	var rig: CameraRig = _arena.camera_rig
	await _frames(30)
	var to_cam: Vector3 = rig.camera.global_position - p.global_position
	var right := Vector3(cos(rig.yaw), 0.0, -sin(rig.yaw))
	var look: Vector3 = -rig.camera.global_basis.z
	var pivot: Vector3 = p.global_position + Vector3.UP * rig.height
	var off_center := (pivot - rig.camera.global_position).cross(look).length()  # how far you are from the middle of its view
	check(to_cam.dot(right) > 1.0 and off_center < 0.3, "the camera stands off your right side (%.1f m), you in the middle of the screen (%.2f m off)" % [to_cam.dot(right), off_center])
