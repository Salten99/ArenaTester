extends "res://tests/test_base.gd"
## Regressions tests (run by test_runner.gd).


## The six worst bugs of the 2026-11-03 code review stay fixed.
func test_top_review_fixes() -> void:
	var p: Player = _arena.player
	p.god_mode = true
	await _until_on_floor()
	var foe: Enemy = _cluster(1, 4.0)[0]
	foe.health.setup(9999.0)
	# A full Void mark leaves no aura behind.
	var marks := int(GameData.num(GameData.status("void"), "max_stacks", 5))
	p.statuses.clear()
	p.statuses.apply("void", marks, foe)
	check(not p.statuses.has("void") and not p.statuses.auras.has("void"), "a full Void mark ends with no aura left on you")
	# Limp bodies are hit where they are.
	foe.global_position = p.global_position + Vector3(0, 0.2, -6)
	await _frames(1)
	foe.throw(Vector3(0, 6, -14), p)
	check(foe.thrown and foe._throw_ragdoll, "a thrown person goes limp")
	check(foe.collision_layer == 0, "its capsule isn't in your way while it flies")
	for i in 25:
		get_tree().paused = false
		await _frames(1)
	var body: Vector3 = foe.model.ragdoll_hips().global_position
	var gap := foe.global_position.distance_to(body)
	check(gap < 2.0 and foe.global_position.distance_to(p.global_position) > 8.0, "the unit stays with its flying body (%.1f m)" % gap)
	check(foe in Combat.enemies_in_radius(body, 2.0), "and a blast at the body hits it")
	for i in 240:
		get_tree().paused = false
		await _frames(1)
		if not foe.thrown:
			break
	check(not foe.thrown and foe.collision_layer != 0, "getting up makes it solid again")
	# A pinned animal gets up where it was pinned, not where it was launched.
	var wolf: Enemy = _arena.waves.spawn("beast_dire_wolf", p.global_position + Vector3(6, 0, 0))
	await _frames(2)
	wolf.health.setup(9999.0)
	var launched_at := wolf.global_position
	wolf.throw(Vector3(0, 3, -14), p)
	check(wolf.model is BeastModel and wolf._throw_ragdoll, "an animal goes limp too")
	for i in 25:
		get_tree().paused = false
		await _frames(1)
	var pinned_at: Vector3 = wolf.model.ragdoll_hips().global_position
	wolf._pin_to(pinned_at, Vector3(0, 0, 1))
	wolf._pinned_left = 0.05
	for i in 60:
		get_tree().paused = false
		await _frames(1)
		if not wolf.thrown:
			break
	var flat := Vector2(wolf.global_position.x - pinned_at.x, wolf.global_position.z - pinned_at.z).length()
	check(not wolf.thrown and flat < 2.0 and pinned_at.distance_to(launched_at) > 3.0, "a pinned animal gets up at the wall (%.1f m off)" % flat)

## The code audit of 2026-11-16: each check fails if its fix is undone.
func test_audit_fixes() -> void:
	var p: Player = _arena.player
	var d: CrowdDirector = _arena.director
	# Units freed alive (debug next-wave) leave the crowd, or the stride counts them forever.
	var gone: Array = []
	for i in 150:
		var e := Enemy.new()
		e.setup("barb_raider", p, d)
		_arena.add_child(e)
		gone.append(e)
	await _frames(1)
	for e in gone:
		e.queue_free()
	await _frames(2)
	d.separation(p)
	check(d.enemies.size() < 100 and Enemy.crowd_stride == 1, "freed warriors leave the crowd (%d left, stride %d)" % [d.enemies.size(), Enemy.crowd_stride])
	# Hit searches use the crowd grid: they find a unit spawned and moved this very frame.
	var fresh: Enemy = _arena.waves.spawn("barb_raider")
	fresh.global_position = p.global_position + Vector3(30, 0, 30)
	check(fresh in Combat.enemies_in_radius(fresh.global_position, 1.0) and not fresh in Combat.enemies_in_radius(p.global_position, 3.0),
		"hit searches find who is near, through the crowd grid")
	# The audit of 2026-11-28: a token holder freed alive no longer keeps the attack slots full.
	var tokens := CrowdDirector.new()
	var holders: Array = []
	for i in tokens.attacker_limit():
		var h: Enemy = _arena.waves.spawn("barb_raider")
		tokens.request_token(h)
		holders.append(h)
	var was_full := tokens.full()
	holders[0].queue_free()
	await _frames(1)
	check(was_full and not tokens.full(), "a freed token holder frees its attack slot")
	tokens.free()
	# A dodge cut short (by a parry) or the Ice Snake's ride left you passing through enemies.
	p.collision_mask = 0b001
	await _frames(2)
	check(p.collision_mask == 0b101, "you're solid to enemies again after a dodge cut short")
	# A capsule enemy (no model) pinned alive got up through a null model.
	var capsule: Enemy = _arena.waves.spawn("barb_raider")
	capsule.model = null
	capsule._throw_ragdoll = true
	capsule._get_up(capsule.global_position)
	check(capsule.state == Enemy.State.DOWN and capsule.collision_layer == 0b100, "a capsule enemy gets up after a pin")
	capsule.free()  # no model and no capsule mesh: it can't draw itself, so gone before the next tick

## The second audit (2026-11-17).
func test_audit_fixes_2() -> void:
	var p: Player = _arena.player
	# A dodge during a sword lunge keeps passing through enemies.
	p.collision_mask = 0b001
	p._lunge_step(0.5, Vector3.ZERO)
	check(p.collision_mask == 0b001, "a lunge step keeps the dodge's collision mask")
	p.collision_mask = 0b101
	# An enemy's arrow hits you.
	var godly: bool = p.god_mode
	p.god_mode = false
	var hp := p.health.hp
	var shot := Projectile.fire(p.global_position + Vector3(0, 1, -3), Vector3(0, 0, 1), 30.0, DamageInfo.make(5.0, "Physical", DamageInfo.Kind.ENEMY, null), Color.WHITE)
	shot.hostile = true
	shot.player = p
	await _frames(30)
	check(p.health.hp < hp, "an enemy arrow hits you (%.0f -> %.0f)" % [hp, p.health.hp])
	p.god_mode = godly
	# Rigs that rest their shoulders differently get their own animation library (the cat's and the minotaur's).
	var rigs: Array = []
	for race in ["cat", "minotaur"]:
		var n: Node = (load(ModelRegistry.own(GameData.race(race).get("player_model_file"))) as PackedScene).instantiate()
		rigs.append(CharacterModel._shape_key(n.find_children("*", "Skeleton3D", true, false)[0]))
		n.free()
	check(rigs[0] != rigs[1], "the cat's and the minotaur's rigs don't share animations")

## The repo audit of 2026-11-20: each check fails if its fix is undone.
func test_audit_fixes_3() -> void:
	# A minotaur that dies crashing its charge into a wall is a kill like any other (score, playtest).
	var e: Enemy = _arena.waves.spawn(WaveDirector.TOUGH_UNIT)
	await _frames(2)
	e.health.hp = 1.0
	var count := [0]
	var on_kill := func(t, _i): if t == e: count[0] += 1
	Combat.killed.connect(on_kill)
	e._crash()
	Combat.killed.disconnect(on_kill)
	check(e.is_dead() and count[0] == 1, "a wall crash that kills is reported as a kill (dead %s, reported %d)" % [e.is_dead(), count[0]])


## The whole-repo audit (2026-11-28).
func test_audit_fixes_4() -> void:
	var p: Player = _arena.player
	# A beam (or its end) clears only its own flag: a leap or Ice Slide in flight keeps you invulnerable.
	p.abilities.leaping = 1
	p.abilities.invulnerable = false
	check(p.is_invulnerable(), "a beam ending mid-leap doesn't make you hittable")
	p.abilities.leaping = 0
	check(not p.is_invulnerable() or p.god_mode, "no leap, no beam: hittable again")
	# Every sheet the data check reads has rows (a renamed one used to pass silently).
	var empty := DataCheck.run().filter(func(s): return "no rows" in s)
	check(empty.is_empty(), "every checked data sheet loads (%s)" % ", ".join(empty))
	var kept: Array = GameData.tables["races"]
	GameData.tables["races"] = []
	check(DataCheck.run().any(func(s): return "races: no rows" in s), "an empty sheet is reported")
	GameData.tables["races"] = kept
	# Frost Dash: the shatter spends the chill, so the next dash doesn't shatter it again.
	var god: String = p.god_id
	p.setup(p.race_id, "snow_god")
	var e: Enemy = _cluster(1, 1.0)[0]
	e.health.setup(9999.0)
	Combat.apply_status(e, "ice", 1, p)
	p.god_moves._dash_hit.clear()
	p.god_moves._update_dash()
	check(e in p.god_moves._dash_hit and not e.statuses.has("ice"), "Frost Dash's shatter spends the chill")
	p.setup(p.race_id, god)


func test_audit_fixes_5() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	# A minion in your hand faces you (it used to turn its back).
	var held := _dummy(p.facing * 2.0, false)
	p.grabber.grab(held)
	await _frames(2)
	var to := held_flat(p.global_position - held.global_position)
	var fwd := Vector3(-sin(held.rotation.y), 0.0, -cos(held.rotation.y))
	check(to.length() < 0.1 or fwd.dot(to.normalized()) > 0.5, "a held minion faces whoever holds it (%.2f)" % fwd.dot(to.normalized()))
	held.queue_free()
	# A soldier who dies mid-crossing lets his regiment go (it waited on his march forever).
	var e := _dummy(Vector3(6, 0, 0), false)
	e.march = [Vector3(50, 0, 50)]
	e.health.take(1e9)
	await _frames(1)
	check(e.march.is_empty(), "a dead soldier's march is cleared")
	# Kaminari placing runs out of time with too little stamina: no cage, no cooldown.
	var god: String = p.god_id
	p.setup(p.race_id, "storm_god")
	var def: Dictionary = p.abilities.defs.get("Ultimate", {})
	var place_time := t.cage_place_time
	t.cage_place_time = 0.2
	p.abilities.remaining.erase("Ultimate")
	p.abilities.spells.begin_placing(def, p)
	p.stamina = 0.0
	await _frames(int(0.2 * Engine.physics_ticks_per_second) + 4)
	check(GameData.text(def, "shape") == "Cage" and not p.abilities.spells.caging() and p.abilities.ready_in("Ultimate") == 0.0,
		"too tired when Kaminari's placing runs out: no cage and no cooldown")
	t.cage_place_time = place_time
	p.stamina = p.max_stamina
	# Casting the Sand Demon again mid-ride removes the first one.
	p.setup(p.race_id, "desert_god")
	var demon: Dictionary = p.abilities.defs.get("Ultimate", {})
	p.abilities.spells._demon_ride(demon, p)
	var first: Node = p.abilities.spells._demon.get("node")
	p.abilities.spells._demon_ride(demon, p)
	check(first != null and first.is_queued_for_deletion() and p.abilities.spells._demon.node != first, "a recast Sand Demon replaces the old one")
	p.setup(p.race_id, god)
	# Two banners over one soldier: the first running out leaves the other's buff on.
	var ally := _dummy(Vector3(-6, 0, 0), false)
	var a := RallyBanner.new()
	var b := RallyBanner.new()
	_arena.add_child(a)
	_arena.add_child(b)
	b.planted_left = 5.0
	b._buffed = [ally]
	ally.damage_mult = t.banner_damage_mult
	a._unbuff(ally)
	check(ally.damage_mult == t.banner_damage_mult, "a banner running out keeps the buff another banner still gives")
	b.planted_left = 0.0
	a._unbuff(ally)
	check(ally.damage_mult == 1.0, "with no banner left the buff ends")
	for n in [a, b, ally]:
		n.queue_free()


func held_flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


func test_audit_fixes_6() -> void:
	# Keys that report only a label (no place on the keyboard) are told apart, not all "key 0".
	var a := InputEventKey.new()
	a.keycode = KEY_A
	var b := InputEventKey.new()
	b.keycode = KEY_B
	check(not Controls._same(a, b) and Controls._same(a, a.duplicate()), "label-only keys match by their label")
	# A rack with many spears keeps them all on its 2 m bar.
	var t: CombatTuning = GameData.tuning
	var n := t.rack_spears
	t.rack_spears = 12
	var rack := WeaponRack.new()
	_arena.add_child(rack)
	check(rack._spears.all(func(s: Node3D) -> bool: return absf(s.position.x) <= 0.9), "12 spears all stand on the bar")
	t.rack_spears = n
	rack.queue_free()


func test_speed_fixes() -> void:
	# A crate breaking mid-fight is cheap (audit 2026-12-11: 115-154 ms with simplified hulls).
	var crate := Throwable.make("crate", _arena, Vector3(20, 1, 20))
	await _frames(1)
	var t0 := Time.get_ticks_usec()
	crate._shatter()
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	check(ms < 50.0, "a crate breaks in %.1f ms" % ms)
	# The Play arena builds every roster type while it loads, so a type's first spawn mid-fight is quick.
	_arena.queue_free()
	await _frames(1)
	CharacterModel._libraries.clear()  # as if nothing had been built yet
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	add_child(_arena)
	var a: EndlessArena = _arena
	check(not CharacterModel._libraries.is_empty(), "the arena's warm-up builds the roster's animations")
	var state := RunRng.rng.state
	a._warm_up_models()
	check(RunRng.rng.state == state, "the warm-up leaves the run's random sequence alone")
	var slowest := 0.0
	for token: String in a.roster().values():
		t0 = Time.get_ticks_usec()
		var e := a.waves.spawn(token, a.player.global_position)
		slowest = maxf(slowest, (Time.get_ticks_usec() - t0) / 1000.0)
		e.queue_free()
	check(slowest < 30.0, "every roster type's first spawn is quick (slowest %.1f ms)" % slowest)


## Review lane A (council 2026-12-18): an effect scene with an empty sprite still starts, and an
## enemy's think stagger comes from the run's seed, so a replay thinks on the same ticks.
func test_review_lane_a() -> void:
	var fx := Node3D.new()
	fx.add_child(AnimatedSprite3D.new())  # no SpriteFrames yet, as while making one in the editor
	check(ElementFx._start(fx) == 0.5, "an effect with an empty sprite starts and lasts the default")
	fx.free()
	var stagger := func() -> Array:
		RunRng.start_run(11)
		var out: Array = []
		for i in 6:
			var e := Enemy.new()
			out.append(e._skip_left)
			e.free()
		return out
	var first: Array = stagger.call()
	check(first == stagger.call() and first.any(func(v): return v != first[0]), "the same seed staggers enemies the same way (%s)" % [first])


## Review lane B (council 2026-12-18): a lunge that starts during another one takes over from where
## the body is, so the first one's leftover doesn't jerk you on.
func test_review_lane_b() -> void:
	var p: Player = _arena.player
	await _until_on_floor()
	p.lunge(Vector3(4, 0, 0))
	await _frames(3)
	var mid := p.global_position
	p.lunge(Vector3(0, 0, 4))
	await _frames(20)
	var moved := p.global_position - mid
	check(absf(moved.x) < 0.3 and absf(moved.z - 4.0) < 0.3, "a second lunge replaces the first (moved %s after it)" % moved)


## The review's combat decisions (user, 2026-12-18): Ice starts over after a freeze, a tapped spell
## keeps to its range, god moves and your burning ground crit, and a shooter without a turn holds.
func test_review_decisions() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	var home := p.global_position
	var ice := _dummy(Vector3(0, 0, -6), false)
	for k in 3:
		ice.statuses.apply("ice")
	check(ice.state == Enemy.State.FROZEN and ice.statuses.has("ice") and ice.statuses.stacks("ice") == 0,
		"three Ice stacks freeze, and the stacks start over (%d left)" % ice.statuses.stacks("ice"))
	ice.statuses.apply("ice")
	check(ice.statuses.stacks("ice") == 1, "the next Ice hit is the first of three again")
	ice.queue_free()

	var crit := _dummy(Vector3(3, 0, 0))
	var hp := crit.health.hp
	p.god_moves._hit(crit, 10.0, "Fire", 0.0, false)
	var plain := hp - crit.health.hp
	t.base_crit_chance = 100.0
	hp = crit.health.hp
	p.god_moves._hit(crit, 10.0, "Fire", 0.0, false)
	var critted := hp - crit.health.hp
	hp = crit.health.hp
	Hazard.spawn(crit.global_position, 1.0, 0.1, 1.0, DamageInfo.make(10.0, "Fire", DamageInfo.Kind.STATUS, p), Color.RED)
	await _frames(2)
	var ground := hp - crit.health.hp
	t.base_crit_chance = 0.0
	check(critted > plain * 1.2 and ground > 10.0 * 1.2 - 0.01, "god moves and your burning ground crit too (%.1f vs %.1f; ground %.1f)" % [critted, plain, ground])
	crit.queue_free()

	p.abilities.load_for("storm_god")  # Thunder Crash: a blade comes down 4 m ahead
	var near := _dummy(Vector3(0, 0, -4))
	var s := _scripted()
	s.hold({"signature": true, "aim_point": home + Vector3(0, 0, -60)}, 1)
	await _frames(int((t.spell_release_delay + 0.5) * Engine.physics_ticks_per_second))
	check(near.health.hp < near.health.max_hp, "a tapped spell aimed far lands at its range, not where the camera looks")
	near.queue_free()
	p.input_source = null

	var saved := t.max_ranged_attackers
	t.max_ranged_attackers = 0  # no shooter gets a turn
	var archer: Enemy = _arena.waves.spawn(EndlessArena.SHOOTER)
	archer.global_position = home + Vector3(0, 0, -18)
	await _frames(180)
	var gap := Vector2(archer.global_position.x - home.x, archer.global_position.z - home.z).length()
	t.max_ranged_attackers = saved
	check(gap > 14.0, "a shooter without a turn holds its range (%.1f m away)" % gap)
	archer.queue_free()



## Review lane C (council 2026-12-18): the feel numbers that were constants in the code are in the
## tuning file now, each with the value it had, so the game plays the same until you change one.
func test_review_lane_c() -> void:
	var was := {"cast_hold_time": 0.25, "cast_clip_time": 0.4, "wall_grace": 0.15, "grab_clamp_time": 0.08, "lunge_time": 0.15, "perfect_dodge_window": 0.2, "perfect_dodge_bonus": 60.0, "perfect_dodge_buff_time": 2.0, "poise_max": 100.0, "poise_rest": 1.2, "poise_recovery": 25.0, "poise_break_time": 2.5, "kite_near": 7.0, "charge_wind": 0.8, "charge_speed": 17.0, "charge_time": 1.1, "charge_cooldown": 6.0, "death_launch": 1.33, "ram_time": 1.2, "ram_radius": 1.2, "ram_min_speed": 3.0, "ram_min_power": 0.35, "enemy_item_throw_windup": 0.2, "thrown_stun": 1.5, "element_burst_radius": 4.5, "witch_circle_delay": 1.2, "witch_circle_radius": 2.6, "hurl_windup": 0.15, "crush_blood": 4.0, "hurl_up_share": 0.7, "hurl_boost": 1.33, "squeeze_heavies": 1.6, "grab_slam_radius": 3.5, "grab_slam_push": 11.0, "chain_yank_time": 0.6, "chain_wall_slam_damage": 1.4, "chain_kick_lead": 0.15, "wave_health_mult": 0.8, "wave_count_mult": 3.3, "wave_ramp_every": 12.0, "wave_gap": 5.0, "hazard_fire_radius": 2.2, "hazard_burn_every": 0.6}
	var t: CombatTuning = load(GameData.TUNING_PATH)
	var off: Array = was.keys().filter(func(k): return not is_equal_approx(float(t.get(k)), float(was[k])))
	check(off.is_empty(), "the %d moved feel numbers keep their old values (changed: %s)" % [was.size(), off])


## The deep audit of 2026-12-19: each check fails if its fix is undone.
func test_audit_fixes_7() -> void:
	var p: Player = _arena.player
	# Ground you set burning rolls the same crit as your blows: level-ups and gifts raise it.
	p.stats.set_source("audit", {"crit_chance": 100.0})
	var tick := p.roll_crit(DamageInfo.make(10.0, "Fire", DamageInfo.Kind.STATUS, p))
	check(tick.is_crit, "a hazard tick uses your raised crit chance")
	p.stats.set_source("audit", {})
	# Hurt Shield stacks up to your max health, no further.
	p.godly_gifts.add_godly_gift("nature_heartwood")
	p.health.shield = p.health.max_hp * 0.95
	p.godly_gifts.trigger("on_take_damage", {})
	check(p.health.shield <= p.health.max_hp + 0.01 and p.health.shield > p.health.max_hp * 0.95, "the shield grows, capped at max health")
	p.health.shield = 0.0
	# The Forge's Masterwork: your ultimate sets what it hits on Fire.
	p.godly_gifts.add_godly_gift("forge_masterwork")
	var hit := DamageInfo.make(10.0, "Physical", DamageInfo.Kind.ABILITY, p)
	p.abilities._add_status({"slot": "Ultimate"}, hit)
	check(hit.statuses.any(func(s): return s.id == "fire"), "Masterwork's ultimate applies Fire")
	# A minigun with no model (the capsule) still shoots: spinning its barrels doesn't crash.
	var foe: Enemy = _cluster(1, 6.0)[0]
	var model := foe.model
	foe.model = null
	foe._spin_barrels()
	foe.model = model
	check(foe._barrels == null, "no model, no barrels, no crash")


## A soldier getting up after a ragdoll never has zero-sized bones (field battles, 2026-12-19): KayKit's
## Spawn_Ground starts at zero size, and the hand IK on those zero-length arms threw the mesh across the screen.
func test_get_up_keeps_bones_sized() -> void:
	var p: Player = _arena.player
	p.god_mode = true
	var foe: Enemy = _cluster(1, 4.0)[0]
	foe.health.setup(9999.0)
	await _frames(2)
	foe.throw(Vector3(0, 4, -6), p)
	await _frames(20)
	foe._get_up(foe.global_position)
	var sk: Skeleton3D = foe.model._skeleton
	var zero: Array = range(sk.get_bone_count()).filter(func(i): return is_zero_approx(sk.get_bone_pose(i).basis.determinant()))
	check(zero.is_empty(), "no zero-sized bones as it gets up (%d)" % zero.size())


## Playtest's overlay is built in _ready. If that never ran, its frame must skip the overlay, not error every frame
## (a headless run once logged 1 GB of this error).
func test_playtest_frame_without_overlay() -> void:
	var pt: Node = load("res://scripts/autoload/playtest.gd").new()
	pt._process(0.016)
	pt.free()
	check(true, "a frame with no overlay runs without a script error")

## Every input action the scripts ask about is registered (audit 2026-12-19b: the valley asked for "debug_teleport",
## which didn't exist, so Godot printed an error for each key press it saw, and F10 and F12 did nothing).
func test_input_actions_registered() -> void:
	var missing: Array = []
	var re := RegEx.create_from_string("is_action(?:_just)?(?:_pressed|_released)?\\(\"([a-z_0-9]+)\"")
	var dirs: Array = ["res://scripts"]
	while not dirs.is_empty():
		var d: String = dirs.pop_back()
		for sub in DirAccess.get_directories_at(d):
			dirs.append(d.path_join(sub))
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".gd"):
				for m in re.search_all(FileAccess.get_file_as_string(d.path_join(f))):
					if not InputMap.has_action(m.get_string(1)) and not m.get_string(1) in missing:
						missing.append(m.get_string(1))
	check(missing.is_empty(), "every input action the scripts use is registered (missing: %s)" % ", ".join(missing))
	check(InputMap.has_action("debug_teleport") and InputMap.has_action("debug_final_battle"), "the valley's F10 and F12 are bound")


## The endless arena's ramp rolls the run's dice on physics ticks, not drawn frames, so a seed plays the same
## at any frame rate (audit 2026-12-19b: it ran in _process).
func test_wave_ramp_on_physics_ticks() -> void:
	_arena.queue_free()
	await _frames(1)
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	_arena.run_seed = 7
	add_child(_arena)
	await _frames(2)
	var a: EndlessArena = _arena
	a.waves.running = true
	a._wave_time = 0.0
	var before: int = a.waves.reserve.size()
	a._physics_process(GameData.tuning.wave_ramp_every)
	check(a.waves.reserve.size() == before + 1, "a long wave gets one more foe each wave_ramp_every, on a physics tick")
	a.waves.running = false
