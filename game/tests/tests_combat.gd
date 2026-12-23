extends "res://tests/test_base.gd"
## Combat tests (run by test_runner.gd).


func test_damage_pipeline() -> void:
	var p: Player = _arena.player
	var e: Enemy = _cluster(1, 2.5, "barb_warlord")[0]
	var cls: Dictionary = p.stats._sources.get("class", {})
	p.stats.set_source("class", {})  # the god only; classes have their own test
	var info := p.make_hit(22.0, "Physical", "Melee", e, DamageInfo.Kind.LIGHT)
	# The Lord of the Forge physical +10% (races give no bonus since 2026-11-24) -> 22 * 1.1
	check(is_equal_approx(info.amount, 24.2), "light hit = 22 x 1.1 (got %.2f)" % info.amount)
	var fire := p.make_hit(40.0, "Fire", "Magic", e, DamageInfo.Kind.ABILITY)
	# The Lord of the Forge fire +20% -> 40 * 1.2
	check(is_equal_approx(fire.amount, 48.0), "fire ability = 40 x 1.2 (got %.2f)" % fire.amount)
	var hp_before := e.health.hp
	Combat.deal(e, info)
	check(is_equal_approx(e.health.hp, hp_before - 24.2), "damage applied to enemy")
	p.stats.set_source("class", cls)

func test_fire_ticks() -> void:
	var e: Enemy = _cluster(1, 8.0, "barb_warlord")[0]
	var hp := e.health.hp
	Combat.apply_status(e, "fire", 1, _arena.player)
	await _frames(70)  # ~1.17 s: fire ticks every 0.5 s for 4 damage
	check(e.health.hp <= hp - 8.0 and e.health.hp >= hp - 12.0, "fire ticked twice (hp %.1f -> %.1f)" % [hp, e.health.hp])
	await _frames(150)
	check(not e.statuses.has("fire"), "fire expired after its duration")

## Hit harder, lunge, elements (combat feel steps 2-4, user 2026-11-25).
func test_hit_harder() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	p.setup(p.race_id, "forge_god", GameData.FISTS)
	# A light swing steps you toward the enemy in its arc.
	var far: Enemy = _cluster(1, 3.4)[0]
	await _frames(1)
	var start := p.global_position
	var gap_before := (far.global_position - start).length()
	p._start_light(0.0)
	await _frames(12)
	check((far.global_position - p.global_position).length() < gap_before - 0.5, "a swing lunges you at the enemy (%.1f m closer)" % (gap_before - (far.global_position - p.global_position).length()))
	far.queue_free()
	await _frames(30)
	# A fist hit does weapon_damage_mult more, plus a share in your element with its status.
	var e: Enemy = _cluster(1, 1.5)[0]
	await _frames(1)
	var hp := e.health.hp
	p.hit_targets([e], 10.0, DamageInfo.Kind.LIGHT, 0.0, false, 0.0, 0.0, e.global_position)
	var lost := hp - e.health.hp
	check(lost >= 10.0 * t.weapon_damage_mult * (1.0 + t.element_hit_share) - 0.01, "fists hit harder and burn: %.1f from a 10 hit" % lost)
	check(e.statuses.has("fire"), "the Lord of the Forge's fists set it on fire")
	e.queue_free()
	await _frames(1)

## Each god's moves built into dodge, finisher, heavy and hits (GodMoves, user 2026-11-25).
func test_god_moves() -> void:
	var p: Player = _arena.player
	var gm: GodMoves = p.god_moves
	var hurt := func(e: Enemy) -> bool: return e.health.hp < e.health.max_hp
	# Lord of the Forge: Ember Dash burns what you dodge through.
	p.setup(p.race_id, "forge_god", p.weapon_id)
	await _frames(20)
	var a: Enemy = _dummy(Vector3(0, 0, -1.2))
	p.stamina = p.max_stamina
	p._start_dodge(Vector3.FORWARD)
	await _frames(4)
	check(hurt.call(a), "Ember Dash burns what you dodge through")
	await _frames(10)
	check(get_tree().get_nodes_in_group("hazards").size() > 0, "and leaves burning ground behind")
	a.queue_free()
	await _frames(30)
	# Warden of Winter: a Frost Dash through a chilled one shatters it, far harder than the chill.
	p.setup(p.race_id, "snow_god", p.weapon_id)
	var plain: Enemy = _dummy(Vector3(-0.8, 0, -1.2))
	var chilled: Enemy = _dummy(Vector3(0.8, 0, -1.2))
	Combat.apply_status(chilled, "ice", 1, p)
	p._start_dodge(Vector3.FORWARD)
	await _frames(4)
	var lost_plain := plain.health.max_hp - plain.health.hp
	var lost_chilled := chilled.health.max_hp - chilled.health.hp
	check(lost_chilled > lost_plain * 2.0 and lost_plain > 0.0, "Frost Dash chills, and shatters the chilled (%.0f vs %.0f)" % [lost_chilled, lost_plain])
	_free_all([plain, chilled])
	await _frames(30)
	# Storm Caller: the dash teleports you ahead, shocking what's on the line; light hits mark, the finisher strikes every mark.
	p.setup(p.race_id, "storm_god", p.weapon_id)
	var on_line: Enemy = _dummy(Vector3(0, 0, -2.5))
	var tp_from := p.global_position
	p._start_dodge(Vector3.FORWARD)
	check(tp_from.distance_to(p.global_position) > 4.0 and hurt.call(on_line), "Bolt Step teleports you %.1f m and shocks what's between" % tp_from.distance_to(p.global_position))
	on_line.queue_free()
	await _frames(30)
	var m: Enemy = _dummy(Vector3(0, 0, -6))
	p.hit_targets([m], 1.0, DamageInfo.Kind.LIGHT, 0.0, false, 0.0, 0.0, m.global_position)
	check(m.has_meta(GodMoves.MARK), "a light hit marks it")
	var before := m.health.hp
	gm.on_finisher()
	check(not m.has_meta(GodMoves.MARK) and m.health.hp < before, "the finisher strikes every marked one")
	m.queue_free()
	# Lord of Beasts: spikes burst up along the dash, then Rock Armor; Fissure Stomp launches a line ahead.
	p.setup(p.race_id, "animal_god", p.weapon_id)
	var near: Enemy = _dummy(Vector3(0, 0, -2.5))
	p._start_dodge(Vector3.FORWARD)
	await _frames(12)
	check(hurt.call(near), "spikes burst up along the dash")
	check(gm.armored(), "Rock Armor after a dodge")
	near.queue_free()
	await _frames(30)
	var line: Enemy = _dummy(p.facing * 5.0)
	var side: Enemy = _dummy(p.facing.cross(Vector3.UP) * 5.0)
	gm.on_finisher()
	check(hurt.call(line) and not hurt.call(side), "Fissure Stomp cracks a line ahead, not beside you")
	_free_all([line, side])
	# The Desert god: quicksand opens where you dashed from and pulls those in it to its middle.
	p.setup(p.race_id, "desert_god", p.weapon_id)
	var sand_at := p.global_position
	var sunk: Enemy = _dummy(Vector3(2, 0, 0))
	var gap := Vector2(sunk.global_position.x - sand_at.x, sunk.global_position.z - sand_at.z).length()
	p._start_dodge(Vector3.FORWARD)
	await _frames(40)
	var now := Vector2(sunk.global_position.x - sand_at.x, sunk.global_position.z - sand_at.z).length()
	check(now < gap - 0.5 and hurt.call(sunk) and sunk.statuses.has("sand"), "quicksand drags it in (%.1f m to %.1f m) and sands it" % [gap, now])
	check(sunk.model.position.y < -0.1, "and it sinks into it (sand overhaul step 9)")
	var pits := get_tree().get_nodes_in_group("hazards").filter(func(h): return h.get_child(0).material_override is ShaderMaterial)
	check(not pits.is_empty() and pits[0].find_children("*", "CPUParticles3D", true, false).size() == 2, "quicksand is a turning spiral with grains sliding in and dust rising")
	gm._quicksand.clear()
	await _frames(2)
	check(is_zero_approx(sunk.model.position.y), "out of it, it comes back up")
	# Sand Fists (Sand Q): your blows land harder for a while, and sand what they hit.
	var fisted: Enemy = _dummy(Vector3(0, 0, -3))
	var hit := DamageInfo.make(20.0, "Physical", DamageInfo.Kind.LIGHT, p)
	gm.on_weapon_hit(fisted, hit)
	var plain_hp := fisted.health.hp
	p.abilities.cast("Signature", p, Vector3.FORWARD)
	check(gm.fists(), "Sand Fists are on after the Desert god's Q")
	gm.on_weapon_hit(fisted, hit)
	check(fisted.health.hp < plain_hp and fisted.statuses.has("sand"), "a blow with Sand Fists hits harder and sands")
	check(Vfx._root().find_child("SandFist", false, false) != null, "a fist of sand punches into it (sand overhaul step 5)")
	check(p.find_child("Aura_Sand", false, false) != null, "dust swirls round you while the fists last")
	fisted.queue_free()
	sunk.queue_free()
	await _frames(30)
	p.setup(p.race_id, "forge_god", p.weapon_id)
	await _frames(1)

func test_charge_throws_you() -> void:
	var p: Player = _arena.player
	var start := p.global_position
	var hit := DamageInfo.make(1.0, "Physical", DamageInfo.Kind.ENEMY, null)
	hit.knockback = 12.0
	hit.knockback_dir = Vector3.RIGHT
	hit.knockdown = true
	check(p.take_hit(hit) > 0.0, "the charge lands")
	check(p.velocity.y > 0.0, "a charge throws you up")
	await _frames(20)
	check(p.global_position.x - start.x > 2.0, "and well along the way it ran")
	check(p._thrown and p.global_position.y - start.y > 1.5, "high into the air, falling")
	if p.visual != null:
		check(p.visual._current == "Death_A", "the fall plays while you're in the air")
	await _frames(150)
	check(not p._thrown, "you land")
	p.global_position = start
	p.velocity = Vector3.ZERO
	p.facing = Vector3.FORWARD
	check(absf(p.global_position.z - start.z) < 0.5, "not off to the side")

func test_guardian_parry() -> void:
	# The Guardian's signature move (DECISIONS 2026-11-16): a parry on the dodge key, a shield in the left hand.
	var p: Player = _arena.player
	check(not p.parries(), "other classes still dodge")
	p.equip("greatsword")
	check(p.parries(), "a Guardian parries on the dodge key")
	if p.visual != null:
		check(not p.visual.find_children("Offhand", "BoneAttachment3D", true, false).is_empty(), "the Guardian holds a shield in the left hand")
	var e: Enemy = _cluster(1, 2.0)[0]
	var front := DamageInfo.make(50.0, "Physical", DamageInfo.Kind.ENEMY, e)
	front.knockback_dir = (p.global_position - e.global_position).normalized()
	var s := _scripted()
	s.press("dodge")
	await _frames(2)
	check(p.state == Player.State.PARRY, "the dodge key raises the shield")
	var speed_before := p.stats.get_stat("attack_speed_pct")
	var arrow := DamageInfo.make(50.0, "Physical", DamageInfo.Kind.ENEMY, e)
	arrow.knockback_dir = front.knockback_dir
	arrow.shot = true
	check(p.take_hit(arrow) == 0.0 and p.state == Player.State.PARRY, "an arrow from the front is blocked, the shield stays up")
	check(e.state != Enemy.State.STAGGER and p.stats.get_stat("attack_speed_pct") == speed_before, "a blocked arrow leaves the shooter alone and gives no follow-up")
	check(p.take_hit(front) == 0.0, "a blow from the front, in time, is parried")
	check(e.state == Enemy.State.STAGGER, "the attacker reels")
	check(p.state == Player.State.FREE and p.stats.get_stat("attack_speed_pct") > speed_before, "you can follow up at once, faster")
	var behind := DamageInfo.make(50.0, "Physical", DamageInfo.Kind.ENEMY, e)
	behind.knockback_dir = -front.knockback_dir
	await _frames(int(GameData.tuning.riposte_time * 60.0) + 2)
	s.press("dodge")
	await _frames(2)
	check(p.state == Player.State.PARRY and p.take_hit(behind) > 0.0, "a blow from behind gets past the shield")
	await _frames(int(GameData.tuning.parry_duration * 60.0) + 2)
	s.press("dodge")
	await _frames(int(GameData.tuning.parry_window * 60.0) + 3)
	check(p.state == Player.State.PARRY and p.take_hit(front) > 0.0, "a late parry doesn't stop the blow")
	e.queue_free()

func test_attack_tokens() -> void:
	var p: Player = _arena.player
	p.god_mode = true
	for i in 12:
		_arena.waves.spawn("barb_raider", p.global_position)
	var most := 0
	for i in 240:
		await get_tree().physics_frame
		most = maxi(most, _arena.director.attackers())
	check(most <= GameData.tuning.max_attackers, "never more than %d attackers (max seen %d)" % [GameData.tuning.max_attackers, most])
	check(most >= 1, "enemies do attack")

## Shooters stop tracking you ranged_aim_lock seconds before they shoot (user,
## 2026-10-29): stand still and you're hit; step aside after the lock and it misses.
func test_ranged_shots_can_be_dodged() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	var out: Array = []
	for step_aside in [false, true]:
		var e: Enemy = _arena.waves.spawn("barb_slinger", p.global_position)
		e.global_position = p.global_position + Vector3(0, 0, -12)
		var start := p.health.hp
		var moved := false
		for i in 360:
			await get_tree().physics_frame
			if step_aside and not moved and e._aim_at != Vector3.INF:
				moved = true
				p.global_position += Vector3(6, 0, 0)
			if p.health.hp < start or (moved and i > 200):
				break
		out.append(p.health.hp < start)
		e.queue_free()
		p.health.heal(99999.0)
		await _frames(2)
	check(out[0], "a slinger's stone hits you when you stand still")
	check(not out[1], "stepping aside after the shooter locks its aim (%.1f s before the shot) makes it miss" % t.ranged_aim_lock)

func test_void_mark() -> void:
	var p: Player = _arena.player
	for i in 5:
		Combat.apply_status(p, "void", 1, null)
	check(not p.statuses.has("void"), "a full Void mark resets")
	Combat.apply_status(p, "void", 2, null)
	var s := _scripted()
	s.press("dodge")
	await _frames(2)
	check(p.statuses.stacks("void") == 1, "dodging removes a Void stack")

func test_all_movesets() -> void:
	var p: Player = _arena.player
	for weapon in ["fists", "warhammer", "greatsword", "twin_khopesh", "naginata"]:
		p.setup("dwarf", "forge_god", weapon)
		var enemies := _cluster(3, 3.0, "barb_warlord")
		var s := _scripted()
		s.press("light")
		await _frames(30)
		s.press("heavy")
		await _frames(50)
		var hurt := enemies.filter(func(e): return is_instance_valid(e) and e.health.hp < e.health.max_hp).size()
		check(hurt >= 1, "%s (%s) hits enemies with light and heavy attacks (%d hurt)" % [weapon, p.weapon_class(), hurt])
		for e in enemies:
			if is_instance_valid(e):
				e.queue_free()
		await _frames(2)

func test_weapon_choice() -> void:
	var p: Player = _arena.player
	p.apply_run_state(Run.start_new("dwarf", "forge_god", 31))
	check(p.weapon_id == GameData.FISTS and p.moveset is WeaponMoveset.Fists, "a fight starts with bare fists (user, 2026-11-20)")
	var s := Run.start_new("dwarf", "forge_god", 31, "naginata")
	p.apply_run_state(s)
	check(p.weapon_id == "naginata" and p.moveset is WeaponMoveset.Polearm, "the weapon picked at the start sets the moveset")
	p.setup("dwarf", "forge_god", "warhammer")

func test_stone_status() -> void:
	check(GameData.text(GameData.god("animal_god"), "element") == "Stone" and not GameData.status("stone").is_empty(), "the Lord of Beasts' damage type is Stone")
	var foes := _cluster(1, 4.0)
	var e: Enemy = foes[0]
	await _frames(2)
	e.statuses.apply("stone", 1, _arena.player)
	await _frames(1)
	check(e.state == Enemy.State.DOWN, "a Stone hit knocks the enemy down")
	check(is_equal_approx(e.statuses.slow_fraction(), 0.3), "and slows it 30%% while it lasts (%.2f)" % e.statuses.slow_fraction())
	var troll: Enemy = _arena.waves.spawn("horde_troll", _arena.player.global_position + Vector3(4, 0, -6))
	await _frames(2)
	troll.statuses.apply("stone", 1, _arena.player)
	await _frames(1)
	check(troll.state != Enemy.State.DOWN and troll.statuses.slow_fraction() > 0.0, "a large one keeps its feet, but is slowed")
	e.queue_free()
	troll.queue_free()

func test_weapons_and_classes() -> void:
	var found := GameData.pickup_weapons()
	check(found.size() == 4 and "naginata" in found and not "revolver" in found and not "bow" in found, "four weapons to find, no guns, no bow (%s)" % ", ".join(found))
	check(GameData.rows("weapons").size() == 7 and GameData.text(GameData.weapon(GameData.FISTS), "weapon_class") == "Fists", "and your fists, seven on the sheet with the valley's bow and staff sidearms (user, 2026-12-18)")
	check(GameData.text(GameData.weapon("twin_khopesh"), "weapon_class") == "Twin" and WeaponMoveset.for_class("Twin") is WeaponMoveset.Twin, "twin blades are their own class")
	check(ModelRegistry.weapon_model("naginata").ends_with("weapon_naginata.glb"), "the naginata has its own model")
	check(ModelRegistry.weapon_model("naginata", "macaque") == ModelRegistry.OWN + "weapon_naginata.glb"
		and ModelRegistry.weapon_model("naginata", "minotaur").ends_with("minotaur/weapon_naginata.glb") and ModelRegistry.weapon_model("naginata", "frog").ends_with("frog/weapon_naginata.glb"),
		"polearms by race: your naginata for the macaques, the minotaurs' and frogfolk's own (user, 2026-11-09; the dwarves' is your lance, below)")
	# Every race has its own set of the weapons (user, 2026-11-09), except the twin khopesh: every race
	# carries the one new khopesh from the Sculta review (user, 2026-12-18).
	var shared: Array = []
	for r in GameData.rows("races"):
		for w in found:
			if w != "twin_khopesh" and not ModelRegistry.weapon_model(w, r.race_id).contains("/%s/" % r.race_id):
				shared.append("%s %s" % [r.race_id, w])
	check(shared == ["macaque naginata"], "every race has its own version of every weapon; only the macaques' polearm is your naginata (%s)" % [shared])
	check(GameData.rows("races").all(func(r): return ModelRegistry.weapon_model("twin_khopesh", r.race_id) == ModelRegistry.GEN + "weapon_twin_khopesh.glb"),
		"every race carries the one new khopesh")
	check(ModelRegistry.weapon_model("naginata", "nobody") == ModelRegistry.weapon_model("naginata"), "and the normal weapon where there is no race version")
	# Each race has the same classes, each with its own look (user, 2026-11-17): own/<race>/<class>/.
	check(ModelRegistry.weapon_model("greatsword", "dwarf") == ModelRegistry.OWN + "dwarf/guardian/weapon.glb"
		and ModelRegistry.weapon_model("warhammer", "dwarf") == ModelRegistry.OWN + "dwarf/barbarian/weapon.glb"
		and ModelRegistry.weapon_model("naginata", "dwarf") == ModelRegistry.OWN + "dwarf/lancer/weapon.glb",
		"a race's class weapons come from its class folders (the user's dwarf axe, warhammer and lance)")
	check(ModelRegistry.for_race("dwarf", "Guardian") == ModelRegistry.for_race("dwarf") and ModelRegistry.class_part("dwarf", "Guardian", "body") == "",
		"a class without its own body for a race wears the race's model")
	var p: Player = _arena.player
	p.god_mode = true
	p.setup("dwarf", "forge_god", "greatsword")
	check(is_equal_approx(p._light_duration() * 1.5 * GameData.num(GameData.weapon("greatsword"), "weapon_attacks_per_sec", 1.2) * p.stats.mult("attack_speed_pct") * GameData.tuning.light_speed_mult, 1.0),
		"sword swings are 50% faster (user, 2026-11-08)")
	var dash_from := p.global_position
	p.moveset.heavy_hit(p)
	await _frames(1)
	var first := p.global_position.distance_to(dash_from)
	await _frames(15)
	check(first < 2.5 and p.global_position.distance_to(dash_from) > 3.0,
		"the sword's heavy dashes forward, not in one jump (%.1f m in a frame, %.1f m after)" % [first, p.global_position.distance_to(dash_from)])
	# Classes (user, 2026-11-09): a weapon's class counts while you hold it.
	check(GameData.text(GameData.weapon("warhammer"), "class_name") == "Barbarian" and GameData.text(GameData.weapon("twin_khopesh"), "class_name") == "Rogue",
		"the warhammer is the Barbarian's, the twin blades the Rogue's")
	# Weapons differ only in damage and attack speed (user, 2026-11-20): holding one changes no stat.
	p.equip(GameData.FISTS)
	var stats := ["max_hp_pct", "damage_pct", "melee_pct", "missile_pct", "magic_pct", "attack_speed_pct", "move_speed_pct",
		"stamina_pct", "stamina_regen_pct"]
	var plain := {}
	for stat in stats:
		plain[stat] = p.stats.get_stat(stat)
	var plain_hp: float = p.health.max_hp
	for w in GameData.pickup_weapons():
		p.equip(w)
		check(p.health.max_hp == plain_hp and stats.all(func(s): return p.stats.get_stat(s) == plain[s]), "holding the %s changes none of your stats" % w)
	check(InputMap.has_action("switch_weapon"), "C and the wheel switch to the valley's bow or staff (kept, user 2026-12-18)")

func test_paired_claws() -> void:
	var m := CharacterModel.new()
	add_child(m)
	m.setup(ModelRegistry.for_race("human"), ModelRegistry.own("weapon_claws.glb"))
	var slots := func() -> int:
		return m.find_children("*", "BoneAttachment3D", true, false).filter(func(s): return not s.is_queued_for_deletion()).size()
	check(slots.call() == 2, "claws go on both hands (%d)" % slots.call())
	m.set_weapon(ModelRegistry.weapon_model("twin_khopesh"))
	await _frames(1)
	check(slots.call() == 2, "and so does the Twin Khopesh (%d)" % slots.call())
	m.set_weapon(ModelRegistry.own("weapon_mace.glb"))
	check(slots.call() == 1, "switching to a mace leaves one (%d)" % slots.call())
	m.queue_free()

func test_throw_key_and_weapon_aura() -> void:
	var p: Player = _arena.player
	p.god_mode = true
	var key := InputEventKey.new()
	key.physical_keycode = KEY_G
	check(InputMap.event_is_action(key, "throw_weapon"), "G throws your weapon")
	var god_key := InputEventKey.new()
	god_key.physical_keycode = KEY_P
	check(InputMap.event_is_action(god_key, "god_mode"), "P is god mode")
	for g in GameData.rows("gods"):
		for a in GameData.abilities_for(g.god_id).values():  # the clips picked in the Arena Magic Attacks sheet
			check(p.visual.anim.has_animation(GameData.text(a, "animation_name")), "%s plays %s" % [a.ability_id, a.animation_name])
	check(p.visual.anim.has_animation("Throw"), "the throw animation exists")
	# The aura around the weapon, in your god's color, through weapon swaps.
	p.setup("human", "forge_god", "warhammer")
	await _frames(1)  # the last weapon goes away at the end of the frame
	var halos := func() -> Array:
		return p.visual.find_children("WeaponAuraShell", "", true, false).filter(func(h): return not h.is_queued_for_deletion())
	check(not halos.call().is_empty(), "the weapon glows")
	check(halos.call()[0].material_override.albedo_color.is_equal_approx(Color(Color.html(GameData.text(GameData.god("forge_god"), "theme_color_hex")), 0.55)), "in the god's color")
	p.visual.set_weapon(ModelRegistry.own("weapon_mace.glb"))
	await _frames(1)
	check(not halos.call().is_empty(), "and keeps glowing with a new weapon")
	var weapon_size: Node3D = p.visual._skeleton.find_children("*", "BoneAttachment3D", false, false)[0].get_child(0)
	check(is_equal_approx(weapon_size.scale.x, GameData.tuning.weapon_scale) and GameData.tuning.weapon_scale == 1.3, "weapons are 30% bigger")
	p.setup("dwarf", "forge_god")

## User, 2026-11-20: a weapon's blow launches back, not up, and the body knocks into whoever is
## behind, launching them the same way; spells still throw high.
func test_weapon_launch_knocks_on() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	p.god_mode = true
	p.equip("warhammer")
	await _until_on_floor()
	var flight := func(e: Enemy) -> Vector3:
		var hips: PhysicsBody3D = e.model.ragdoll_hips() if e.model != null and e.model.is_ragdoll() else null
		return (hips as PhysicalBone3D).linear_velocity if hips is PhysicalBone3D else e._throw_vel
	var line: Array = []
	for d in [2.0, 4.5, 7.0]:
		var e: Enemy = _cluster(1, d)[0]
		e.global_position = p.global_position + p.facing * d
		e.health.setup(99999.0)
		line.append(e)
	await _frames(2)
	var blow := DamageInfo.make(1.0, "Physical", DamageInfo.Kind.HEAVY, p)
	blow.knockback_dir = p.facing
	Combat.deal(line[0], blow)
	var v: Vector3 = flight.call(line[0])
	check(Vector2(v.x, v.z).length() > v.y * 2.0 and v.dot(p.facing) > 0.0, "a weapon blow launches back, not up (%.1f m/s back, %.1f up)" % [Vector2(v.x, v.z).length(), v.y])
	var hp: Array = line.map(func(e): return e.health.hp)
	for i in 90:
		get_tree().paused = false
		await _frames(1)
		if line[1].thrown and line[2].thrown:
			break
	check(line[1].thrown and line[1].health.hp < hp[1], "the body knocks into the one behind it and launches it")
	check(line[2].thrown, "which knocks on into the next")
	check(line[1].global_position.distance_to(p.global_position) > 4.5, "all of them away from you")
	for e in line:
		e.queue_free()
	await _frames(1)
	var foe: Enemy = _cluster(1, 3.0)[0]
	await _frames(2)
	var spell := DamageInfo.make(1.0, "Fire", DamageInfo.Kind.ABILITY, p)
	spell.category = "Magic"
	spell.knockback_dir = p.facing
	Combat.deal(foe, spell)
	v = flight.call(foe)
	check(v.y > Vector2(v.x, v.z).length() * 0.5 and foe._ram_left <= 0.0, "a spell still throws high, and doesn't knock on (%.1f up)" % v.y)
	foe.queue_free()
	check(t.weapon_launch_lift < t.launch_lift, "weapons lift less than spells")

## User, 2026-12-23: blood and fire only on those you hit or threw yourself, and one swing's pile-up hits each enemy once.
func test_knock_on_effects() -> void:
	var p: Player = _arena.player
	p.god_mode = true
	p.equip("warhammer")
	await _until_on_floor()
	var crowd: Array = _cluster(12, 3.0)
	for i in crowd.size():
		var e: Enemy = crowd[i]
		e.global_position = p.global_position + p.facing * (2.0 + 0.9 * (i / 3)) + p.facing.cross(Vector3.UP) * (i % 3 - 1)
		e.health.setup(99999.0)
	await _frames(2)
	var rams := {}
	var bad := [0]
	var seen := func(who: Node, info: DamageInfo, _dealt: float) -> void:
		if info.knock_on:
			rams[who] = rams.get(who, 0) + 1
			bad[0] += int(not info.statuses.is_empty() or not (who as Enemy)._knocked_on)
	Combat.hit_landed.connect(seen)
	for i in 3:  # the front row, in one swing
		var blow := DamageInfo.make(1.0, "Physical", DamageInfo.Kind.HEAVY, p)
		blow.knockback_dir = p.facing
		Combat.deal(crowd[i], blow)
	await _frames(60)
	Combat.hit_landed.disconnect(seen)
	check(rams.size() >= 3 and rams.values().max() == 1, "a swing's pile-up hits each enemy once (%s)" % [rams.values()])
	check(bad[0] == 0 and not rams.has(crowd[0]) and not rams.has(crowd[1]), "never the ones you hit, and no fire on the rest")
	for e in crowd:
		e.queue_free()
	await _frames(2)
	# The effects themselves: a knock-on shows its number and nothing else; your own hit bleeds.
	var drawn := func() -> int: return Combat.effects_root.find_children("*", "CPUParticles3D", false, false).size() + Vfx.stain_count()
	var foe: Enemy = _cluster(1, 3.0)[0]
	foe.health.setup(99999.0)
	await _frames(80)
	var before: int = drawn.call()
	var bump := DamageInfo.make(5.0, "Physical", DamageInfo.Kind.HEAVY, p)
	bump.knock_on = true
	bump.no_launch = true
	Combat.deal(foe, bump)
	check(drawn.call() == before and foe.health.hp < 99999.0, "a body knocked into it hurts, without blood or sparks")
	foe._throw_speed = 20.0
	foe._impact(0.0)
	check(drawn.call() == before, "nor does it bleed on the wall that body sends it into")
	var own := DamageInfo.make(5.0, "Physical", DamageInfo.Kind.HEAVY, p)
	own.no_launch = true
	Combat.deal(foe, own)
	var bled: int = drawn.call()
	check(bled > before, "your own hit bleeds")
	foe._throw_speed = 20.0
	foe._impact(0.0)
	check(drawn.call() > bled, "and so does the wall you send it into")
	Combat.deal(foe, bump)
	Combat.deal(foe, DamageInfo.make(1.0, "Physical", DamageInfo.Kind.ENEMY, null))
	check(not foe._knocked_on, "a soldier's blow after a bump counts as a blow: it bleeds again")
	foe.queue_free()
	# A body you throw: its whole pile-up hits each enemy once, and it carries none of your god's fire.
	p.setup("dwarf", "forge_god", "warhammer")
	p.god_mode = true
	crowd = _cluster(20, 4.0)
	for i in crowd.size():
		crowd[i].global_position = p.global_position + p.facing * (3.0 + 0.8 * (i / 5)) + p.facing.cross(Vector3.UP) * (i % 5 - 2) * 0.8
		crowd[i].health.setup(99999.0)
	var ball: Enemy = _cluster(1, 1.6)[0]
	ball.health.setup(99999.0)
	await _frames(2)
	rams.clear()
	Combat.hit_landed.connect(seen)
	ball.hurl(p.facing * 20.0 + Vector3.UP * 2.0, p)
	await _frames(80)
	Combat.hit_landed.disconnect(seen)
	check(rams.size() >= 5 and rams.values().max() == 1, "a thrown body's pile-up hits each enemy once (%s)" % [rams.values()])
	check(crowd.all(func(e): return not e.statuses.has("fire")), "and sets nobody on fire")
	for e in crowd + [ball]:
		e.queue_free()
	await _frames(2)
	# A reaction hurts those beside the one you hit, without blood.
	crowd = _cluster(3, 4.0)
	for i in 3:
		crowd[i].global_position = p.global_position + p.facing * 4.0 + p.facing.cross(Vector3.UP) * i * 1.3
		crowd[i].health.setup(99999.0)
	await _frames(2)
	var blow := DamageInfo.make(10.0, "Physical", DamageInfo.Kind.HEAVY, p)
	crowd[0].statuses.apply("ice", 1, p)
	var react := {}
	var note := func(who: Node, info: DamageInfo, _dealt: float) -> void: react[crowd.find(who)] = info.knock_on
	Combat.hit_landed.connect(note)
	ElementReactions.react(crowd[0], blow)
	Combat.hit_landed.disconnect(note)
	check(react == {0: false, 1: true, 2: true}, "a Shatter bleeds only the one you hit (%s)" % [react])
	for e in crowd:
		e.queue_free()
	# A big swing's effects are spread over frames, and every one still comes.
	var made := [0]
	for i in GameData.tuning.effects_per_frame * 2:
		Combat._look(func(): made[0] += 1)
	check(made[0] <= GameData.tuning.effects_per_frame, "no more than effects_per_frame at once (%d)" % made[0])
	await _frames(5)
	check(made[0] == GameData.tuning.effects_per_frame * 2, "and the rest follow (%d)" % made[0])


## User, 2026-11-20: you start with your fists and the chain; weapons lie about the arena, are picked
## up by walking over them, and are thrown with G: through every enemy in the path, pinning them to
## walls, landing to be picked up again.
func test_fists_pickups_and_throws() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	p.god_mode = true
	var lying := get_tree().get_nodes_in_group("weapon_pickups")
	check(lying.size() == t.weapon_pickups and lying.all(func(w): return w.weapon_id in GameData.pickup_weapons()), "%d weapons lie about the arena" % lying.size())
	for w in lying:
		w.queue_free()
	await _frames(1)
	var sheet: Array = GameData.tables.weapons
	GameData.tables.weapons = sheet.filter(func(r): return r.weapon_id == GameData.FISTS)  # weapons.json broken by a typo
	_arena.scatter_weapons()
	GameData.tables.weapons = sheet
	check(get_tree().get_nodes_in_group("weapon_pickups").is_empty(), "with no weapons on the sheet, none are laid out (and nothing breaks)")
	_arena.scatter_weapons()
	check(get_tree().get_nodes_in_group("weapon_pickups").size() == t.weapon_pickups, "and more are laid out to make up the count")
	for w in get_tree().get_nodes_in_group("weapon_pickups"):
		w.queue_free()
	# Fists: weaker than any weapon, a punch combo and a kick.
	p.equip(GameData.FISTS)
	check(p.moveset is WeaponMoveset.Fists and p.visual.find_children("*", "BoneAttachment3D", true, false).filter(func(a): return not a.is_queued_for_deletion() and a.get_child_count() > 0 and a != p.visual.head_ball).is_empty(),
		"bare fists: nothing in your hand")
	var fist := GameData.num(GameData.weapon(GameData.FISTS), "weapon_base_damage")
	check(GameData.pickup_weapons().all(func(w): return GameData.num(GameData.weapon(w), "weapon_base_damage") > fist), "every weapon hits harder than your fists")
	check(not p.throw_weapon(0.0), "there's nothing to throw")
	# Walking over a weapon takes it up; with a weapon in hand you walk past the next.
	await _frames(1)
	var hammer := WeaponPickup.make("warhammer", _arena, p.global_position + Vector3(0, 0, -0.5))
	var sword := WeaponPickup.make("greatsword", _arena, p.global_position + Vector3(0, 0, -0.5))
	await _frames(3)
	check(p.weapon_id in ["warhammer", "greatsword"] and (is_instance_valid(hammer) != is_instance_valid(sword)), "walking over a weapon takes it up, and only one (%s)" % p.weapon_id)
	for w in [hammer, sword]:
		if is_instance_valid(w):
			w.queue_free()
	# Throwing: hold G to wind up, let go to throw. It goes through every enemy in a line and pins them.
	p.equip("warhammer")
	var wall := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(30.0, 12.0, 1.0)
	col.shape = box
	wall.add_child(col)
	wall.collision_layer = 0b001
	_arena.add_child(wall)
	wall.global_position = p.global_position + Vector3(0, 4, -14)
	var foes: Array = []
	for d in [4.0, 7.0]:
		var e: Enemy = _cluster(1, d)[0]
		e.global_position = p.global_position + Vector3(0, 0.2, -d)
		e.health.setup(99999.0)
		foes.append(e)
	await _frames(1)
	p._crosshair = p.global_position + Vector3(0, 1.0, -10)
	var s := _scripted()
	s.hold({"throw": true, "throw_held": true, "aim_yaw": 0.0}, 1)
	s.hold({"throw_held": true, "aim_yaw": 0.0}, ceili(t.weapon_throw_charge_time * 60.0) + 5)
	await _frames(10)
	check(p.aiming and p.throw_charge > 0.0 and p.charge_shown() > 0.0, "holding G winds up the throw, the crosshair out and the charge bar filling")
	check(p.visual._strike.get("clip") == "Human_ThrowWeapon", "the hammer winds up on the overhand weapon throw (%s)" % p.visual._strike.get("clip"))
	var shots: Array = []
	var count := func(n: Node) -> void:
		if n is Projectile:
			shots.append(n.velocity)
	get_tree().node_added.connect(count)
	await _frames(ceili(t.weapon_throw_charge_time * 60.0) + 2)
	get_tree().node_added.disconnect(count)
	check(shots.size() == 1 and p.weapon_id == GameData.FISTS and not p.aiming, "letting go throws it: your hands are empty")
	check(p._cast_clip == "Human_ThrowWeapon" and not p.visual.strike_held(), "and the throw clip lets go")
	# Each weapon its own throw (user, 2026-11-20), converted from the Human Throwing pack.
	var throws := {"Heavy": "Human_ThrowWeapon", "Blade": "Human_ThrowWeapon", "Twin": "Human_ThrowBoomerang", "Polearm": "Human_ThrowSpear"}
	check(throws.keys().all(func(c): return WeaponMoveset.for_class(c).throw_anim() == throws[c] and p.visual.anim.has_animation(throws[c]) and CharacterModel.STRIKES.has(throws[c])),
		"hammer and sword throw overhand, the khopesh whips, the polearm goes like a javelin, each on its release frame")
	check(p.visual.anim.has_animation("Human_ThrowBall") and CharacterModel.STRIKES.has("Human_ThrowBall"), "arena items are thrown like a ball")
	# The weapon in your hand is the one that lay on the ground, whatever your race carries.
	var race := p.race_id
	p.race_id = "dwarf"
	check(GameData.pickup_weapons().all(func(w): p.weapon_id = w; return p._hand_model() == ModelRegistry.weapon_model(w)), "you hold the very weapon you picked up")
	p.race_id = race
	p.weapon_id = GameData.FISTS
	check(shots.size() == 1 and is_equal_approx(Vector2(shots[0].x, shots[0].z).length(), t.weapon_throw_speed_max), "wound up all the way, it flies at full force")
	var landed := false
	for i in 120:
		get_tree().paused = false
		await _frames(1)
		landed = landed or _arena.find_children("StuckWeapon", "", false, false).size() > 0
		if landed and foes.all(func(e): return e._pinned):
			break
	check(foes.all(func(e): return e.health.hp < e.health.max_hp), "it went through both enemies")
	check(foes.all(func(e): return e._pinned), "and pinned them to the wall")
	check(foes.all(func(e): return is_instance_valid(e._pin_bolt) and e._pin_weapon == "warhammer"), "the warhammer itself through them")
	check(landed, "the warhammer sticks in the wall it hit")
	check(get_tree().get_nodes_in_group("weapon_pickups").any(func(w): return w.weapon_id == "warhammer"), "and a new warhammer is laid out")
	# Empty hands: the chain grab pulls a weapon out of the wall into your hand (user, 2026-11-20).
	for w in get_tree().get_nodes_in_group("weapon_pickups"):
		w.free()
	for e in foes:
		e.free()
	foes.clear()
	for e in Combat.enemies_in_radius(p.global_position, 60.0):
		e.free()  # the chain goes for enemies first (user, 2026-11-27)
	var stuck: Array = _arena.find_children("StuckWeapon", "", false, false)
	p.equip(GameData.FISTS)
	p._set_state(Player.State.FREE)
	var pull := PlayerIntent.new()
	pull.crosshair = stuck[0].global_position
	pull.light_held = true
	check(p.chain.find_target(pull) == stuck[0] and p._try_grab(pull), "with empty hands the chain takes the weapon stuck in the wall")
	for i in 90:
		await _frames(1)
		if p.weapon_id != GameData.FISTS:
			break
	check(p.weapon_id == "warhammer" and not is_instance_valid(stuck[0]), "and pulls it into your hand (%s)" % p.weapon_id)
	for w in _arena.find_children("StuckWeapon", "", false, false):
		w.queue_free()
	for e in foes:
		e.queue_free()
	for w in get_tree().get_nodes_in_group("weapon_pickups"):
		w.queue_free()
	wall.queue_free()
	p._crosshair = Vector3.INF
	p.equip("warhammer")
	s.hold({}, 1)
	await _frames(1)

func test_pin_to_wall() -> void:
	var p: Player = _arena.player
	p.god_mode = true
	await _until_on_floor()
	var wall := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(30.0, 12.0, 1.0)
	col.shape = box
	wall.add_child(col)
	wall.collision_layer = 0b001
	_arena.add_child(wall)
	wall.global_position = p.global_position + Vector3(0, 4, -12)
	var shot := func(foe: Enemy, amount: float) -> void:
		var info := DamageInfo.make(amount, "Physical", DamageInfo.Kind.HEAVY, p)
		info.category = "Missile"
		info.knockback_dir = Vector3(0, 0, -1)
		Combat.deal(foe, info)
	# Alive: stuck on the wall, feet off the ground, then it drops and gets up.
	var foe: Enemy = _cluster(1, 4.0)[0]
	foe.global_position = p.global_position + Vector3(0, 0.2, -5)
	await _frames(1)
	foe.health.setup(9999.0)
	shot.call(foe, 1.0)
	check(foe.thrown and foe._pinning, "a heavy shot launches it, ready to pin")
	for i in 120:
		get_tree().paused = false
		await _frames(1)
		if foe._pinned:
			break
	check(foe._pinned and absf(foe.global_position.z - wall.global_position.z) < 2.0, "it's pinned to the wall (%.1f m away)" % absf(foe.global_position.z - wall.global_position.z))
	check(is_instance_valid(foe._pin_bolt), "with a bolt through it")
	var y := foe.global_position.y
	await _frames(30)
	check(foe.global_position.is_equal_approx(Vector3(foe.global_position.x, y, foe.global_position.z)) and foe._pinned, "and it stays there")
	foe._pinned_left = 0.02
	await _frames(4)
	check(not foe._pinned and not foe.is_dead() and not is_instance_valid(foe._pin_bolt), "then it drops and gets up")
	foe.queue_free()
	await _frames(1)
	# A melee heavy doesn't pin, and an animal can be pinned too.
	var melee: Enemy = _cluster(1, 4.0)[0]
	var punch := DamageInfo.make(1.0, "Physical", DamageInfo.Kind.HEAVY, p)
	punch.category = "Melee"
	Combat.deal(melee, punch)
	check(melee.thrown and not melee._pinning, "a melee heavy launches but doesn't pin")
	melee.queue_free()
	var cow: Enemy = _cluster(1, 4.0, "animal_cow")[0]
	cow.global_position = p.global_position + Vector3(0, 0.2, -6)
	await _frames(1)
	shot.call(cow, 1.0)
	for i in 120:
		get_tree().paused = false
		await _frames(1)
		if not is_instance_valid(cow) or cow._pinned:
			break
	check(is_instance_valid(cow) and cow._pinned and cow.model.ragdoll_hips().freeze, "an animal gets pinned too")
	if is_instance_valid(cow):
		cow.queue_free()
	# A shot that kills pins the body.
	var doomed: Enemy = _cluster(1, 4.0)[0]
	doomed.global_position = p.global_position + Vector3(0, 0.2, -5)
	await _frames(1)
	shot.call(doomed, 999999.0)
	check(doomed.is_dead(), "a killing shot")
	for i in 120:
		get_tree().paused = false
		await _frames(1)
		if not is_instance_valid(doomed) or doomed._pinned:
			break
	check(is_instance_valid(doomed) and doomed._pinned, "pins the body")
	wall.queue_free()
	await _frames(1)

func test_combat_feel() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	check(is_equal_approx(t.base_health, 400.0), "you have a third less health (400)")
	# Jump: a tap is 100%, held 2 s it's 130%.
	var tap := PlayerIntent.new()
	tap.jump = true
	var crouched := 0
	var up := p._jump_now(tap, 0.016, true)
	tap.jump = false
	while not up and crouched < 100:
		crouched += 1
		up = p._jump_now(tap, 0.016, true)
	check(up and is_equal_approx(p._jump_power, 1.0) and crouched * 0.016 >= t.jump_crouch_min - 0.02, "a tapped jump is a normal jump, after bending the knees a moment (%d frames)" % crouched)
	var hold := PlayerIntent.new()
	hold.jump = true
	hold.jump_held = true
	var jumped := p._jump_now(hold, 0.016, true)
	hold.jump = false
	for i in 200:
		if jumped:
			break
		jumped = p._jump_now(hold, 0.016, true)
	check(jumped and is_equal_approx(p._jump_power, t.jump_charge_max), "held for 2 s it jumps 130%% (%.2f)" % p._jump_power)
	var foe: Enemy = _cluster(1, 20.0, "barb_warlord")[0]
	foe.global_position = p.global_position + p.facing * 20.0
	await _frames(2)
	# Bosses (sheet role Boss or Miniboss) show a health bar when they fight you.
	foe.target = p
	_arena.hud._boss_look = 0.0
	await _frames(2)
	check(_arena.hud._boss_box.visible and _arena.hud.boss == foe, "a boss fighting you shows its health bar")
	foe.queue_free()
	p.setup("human", "forge_god", "warhammer")

## Combat feel plan, part 2: melee light attacks 25% faster (classes keep their order), and the
## charge bar under the crosshair while a heavy charges.
func test_rhythm_and_charge() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	await _until_on_floor()
	var paces := {}
	for w in ["warhammer", "greatsword", "twin_khopesh", "naginata"]:
		p.equip(w)
		paces[w] = p._light_duration()
	check(paces["twin_khopesh"] < paces["greatsword"] and paces["greatsword"] < paces["warhammer"], "Twin is fastest, Heavy slowest: %s" % str(paces))
	var aps := GameData.num(p._weapon, "weapon_attacks_per_sec", 1.2)
	check(is_equal_approx(p._light_duration(), 1.0 / (aps * p.stats.mult("attack_speed_pct") * p.moveset.swing_speed() * t.light_speed_mult)), "a light attack is light_speed_mult faster")
	var s := _scripted()
	s.press("heavy")
	var frames := ceili((t.heavy_windup + t.heavy_charge_time) * 60.0) + 20
	s.hold({"heavy_held": true}, frames)
	p.stamina = 1000.0
	var shown := false
	var visible := true
	var colors := {}
	for i in frames + 1:
		await _frames(1)
		if p.charge_shown() >= 0.0:
			shown = true
			await get_tree().process_frame
			colors[_arena.hud._charge_fill.color.to_html()] = true
			visible = visible and _arena.hud._charge.visible
	check(visible, "the charge bar shows while you charge")
	check(shown, "holding a heavy charges it")
	check(colors.size() >= 2, "the bar changes color as it fills (%d colors)" % colors.size())
	await _frames(60)
	check(p.charge_shown() < 0.0 and not _arena.hud._charge.visible, "and hides when the blow lands")

## Combat feel plan, part 4: hold light attack to grab a minion; keep holding to crush it, right
## click to hurl it (it hits whoever it passes), let go to drop it; it shields you from the front.
func test_grab_crush_hurl() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	p.god_mode = false
	await _until_on_floor()
	var s := _scripted()
	var grab_frames := ceili(t.grab_hold_time * 60.0) + 3
	# A tap still swings at once.
	s.press("light")
	await _frames(2)
	check(p.state == Player.State.LIGHT, "a tap swings right away")
	await _frames(60)
	# Hold: grab and crush.
	var foe: Enemy = _cluster(1, 1.6)[0]
	await _frames(2)
	s.hold({"light": true, "light_held": true}, 1)
	s.hold({"light_held": true}, grab_frames)
	await _frames(grab_frames + 1)
	check(p.state == Player.State.GRAB and p.grabber.held == foe and foe.held_by == p, "holding light attack grabs the minion in reach")
	check(foe.global_position.distance_to(p.grabber.hold_point()) < 0.3, "it hangs in your hand")
	var big: Enemy = _cluster(1, 1.6, "barb_warlord")[0]
	check(not Grabber.grabbable(big) or GameData.text(big.unit, "role") not in ["Boss", "Champion", "Large"], "only minions can be grabbed")
	big.queue_free()
	# The shield: a blow from the front lands on the minion.
	var hp := p.health.hp
	var blow := DamageInfo.make(10.0, "Physical", DamageInfo.Kind.ENEMY, foe)
	blow.knockback_dir = -p.facing
	var minion_hp := foe.health.hp
	Combat.deal(p, blow)
	check(is_equal_approx(p.health.hp, hp) and foe.health.hp < minion_hp, "a blow from the front lands on the minion you hold")
	s.hold({"light_held": true}, ceili(t.crush_time * 60.0) + 5)
	await _frames(ceili(t.crush_time * 60.0) + 6)
	check(foe.is_dead() and p.state != Player.State.GRAB, "keep holding and it's crushed to death")
	await _frames(10)
	# Drop: let go and it stands again.
	var dropped: Enemy = _cluster(1, 1.6)[0]
	await _frames(2)
	s.hold({"light": true, "light_held": true}, 1)
	s.hold({"light_held": true}, grab_frames)
	await _frames(grab_frames + 1)
	check(p.grabber.held == dropped, "grabbed again")
	s.hold({}, 2)
	await _frames(3)
	check(dropped.held_by == null and not dropped.is_dead() and p.state == Player.State.FREE, "let go and it drops")
	await _frames(40)
	# Hurl: right click throws it into the one behind.
	var thrown: Enemy = _cluster(1, 1.6)[0]
	var behind: Enemy = _cluster(1, 5.0)[0]
	behind.global_position = p.global_position + p.facing * 5.0
	thrown.global_position = p.global_position + p.facing * 1.6
	await _frames(2)
	s.hold({"light": true, "light_held": true}, 1)
	s.hold({"light_held": true}, grab_frames)
	await _frames(grab_frames + 1)
	check(p.grabber.held == thrown, "grabbed one to throw")
	var behind_hp := behind.health.hp
	s.hold({"light_held": true, "heavy": true}, 1)
	await _frames(3)
	check(thrown.held_by == p and p.grabber.throwing(), "right click winds up the throw: it's still in your hand")
	s.hold({"light_held": true}, 12)
	await _frames(12)
	check(thrown.held_by == null and thrown.thrown and thrown._hurled, "and lets go on the throw's release frame")
	await _frames(40)
	check(behind.health.hp < behind_hp or behind.is_dead() or behind.thrown, "and it hits the one behind (%.0f -> %.0f)" % [behind_hp, behind.health.hp])
	# Against a wall it bursts, hurting whoever stands by.
	await _frames(60)
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(8, 4, 0.5)
	shape.shape = box
	wall.add_child(shape)
	_arena.add_child(wall)
	wall.global_position = p.global_position + p.facing * 6.0 + Vector3.UP * 2.0
	wall.look_at(wall.global_position + p.facing, Vector3.UP)
	var splat: Enemy = _cluster(1, 1.6)[0]
	splat.global_position = p.global_position + p.facing * 1.6
	var bystander: Enemy = _cluster(1, 5.0)[0]
	bystander.global_position = p.global_position + p.facing * 5.0 + p.facing.cross(Vector3.UP) * 2.0
	await _frames(2)
	var by_hp := bystander.health.hp
	s.hold({"light": true, "light_held": true}, 1)
	s.hold({"light_held": true}, grab_frames)
	s.hold({"light_held": true, "heavy": true}, 1)
	await _frames(grab_frames + 50)
	check(splat.is_dead() and not splat._hurled, "hurled into a wall, it bursts")
	check(bystander.health.hp < by_hp or bystander.is_dead() or bystander.thrown, "and hurts whoever stands by the wall")
	wall.queue_free()


## Large units (user, 2026-12-05): grabbable any time, but carried slower and thrown shorter.
func test_large_grab() -> void:
	var p: Player = _arena.player
	await _until_on_floor()
	var minion: Enemy = _cluster(1, 1.6)[0]
	var bear: Enemy = _cluster(1, 1.6, "beast_cave_bear")[0]
	check(Grabber.grabbable(bear) and Grabber.grabbable(minion), "a Large unit can be grabbed")
	p.grabber.grab(minion)
	p.grabber.hurl()
	var minion_speed := minion._throw_vel.length()
	p.grabber.grab(bear)
	check(p.grabber.carrying_large() and bear.held_by == p, "carrying a Large unit is flagged")
	p.grabber.hurl()
	check(bear._throw_vel.length() < minion_speed * 0.8, "a Large throw flies shorter (%.1f vs %.1f m/s)" % [bear._throw_vel.length(), minion_speed])
	await _frames(30)

## The chain (combat feel plan part 5; the rope, chain rework, user 2026-11-27). A held light attack
## with no minion in reach hooks one in the cone up to chain_range away. It's a limp body on a rope from
## then on: whipping your view hauls it, letting go throws it at the speed it has, and what it hits hurts
## by impact speed; the wheel reels it into your hand; right click yanks it into a kick; a big one pulls
## you in for a drop kick.
func test_chain_grab() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	var crush_was := t.crush_time
	t.crush_time = 1.0  # these checks hold the button longer than a 0.3 s crush
	p.god_mode = true
	await _until_on_floor()
	var s := _scripted()
	var grab_frames := ceili(t.grab_hold_time * 60.0) + 2
	var fly_frames := ceili(10.0 / t.chain_speed * 60.0) + 3
	var hook := func(e: Enemy) -> void:
		if e.health.hp > 1.0:
			e.health.hp = maxf(e.health.hp, 10000.0)
		e.global_position = p.global_position + p.facing * 8.0
		await _frames(2)
		s.hold({"light": true, "light_held": true}, 1)
		s.hold({"light_held": true}, grab_frames + fly_frames)
		await _frames(grab_frames + fly_frames)
	var drop := func(e: Node) -> void:
		s.hold({}, 2)
		await _frames(3)
		if is_instance_valid(e):
			e.queue_free()
		await _frames(2)
	# Hooked: limp on the rope at once, no hang.
	var foe: Enemy = _cluster(1, 8.0)[0]
	await hook.call(foe)
	check(p.state == Player.State.CHAIN and p.chain.mode == Chain.Mode.ROPE and foe.thrown, "a held light attack hooks a minion 8 m away, limp on the rope (mode %d)" % p.chain.mode)
	s.hold({"light_held": true}, 40)
	await _frames(40)
	var aim := PlayerIntent.new()
	aim.aim_yaw = s.aim_yaw
	var held_off: float = p.chain._anchor(aim).distance_to(p.chain._body_pos())
	check(held_off < p.chain._length + 1.0 and foe.thrown, "the rope holds it: no farther than the rope that's out (%.1f of %.1f m), and it doesn't get up" % [held_off, p.chain._length])
	var links: int = p.chain._line.multimesh.visible_instance_count if p.chain._line != null else 0
	check(p.chain._line != null and p.chain._line.visible and links >= 30, "you see the chain: %d links from hand to hook" % links)
	# Whip your view and the rope hauls it round (the spin held off).
	var start_was := t.chain_swing_start_deg
	t.chain_swing_start_deg = 100000.0
	var from: Vector3 = p.chain._body_pos()
	var yaw := s.aim_yaw
	for i in 30:
		yaw += 0.12
		s.hold({"light_held": true, "aim_yaw": yaw}, 1)
	await _frames(30)
	var moved: float = p.chain._body_pos().distance_to(from)
	check(moved > 2.5, "whip your view and the chain hauls it after (%.1f m)" % moved)
	# Exaggerated swings (user, 2026-11-28): it goes round faster than a rigid stick turned by your aim would.
	check(p.chain._wind > 0.5, "turning winds the swing up (%.2f)" % p.chain._wind)
	var around: Vector3 = p.chain._body_pos() - p.global_position
	var rigid := 0.12 * 60.0 * Vector2(around.x, around.z).length()
	var whipped: float = p.chain._body_vel().length()
	check(whipped > rigid, "whipped, it outruns your aim (%.1f m/s vs %.1f)" % [whipped, rigid])
	# Weight (user, 2026-12-03): stop your aim and it carries on past.
	s.hold({"light_held": true, "aim_yaw": yaw}, 6)
	await _frames(6)
	check(p.chain._body_vel().length() > whipped * 0.4, "stop turning and it carries on (%.1f of %.1f m/s)" % [p.chain._body_vel().length(), whipped])
	# Let go: it flies on at the speed it has, and lies until it comes to rest.
	var v: Vector3 = p.chain._body_vel()
	s.hold({}, 2)
	await _frames(3)
	t.chain_swing_start_deg = start_was
	check(p.state == Player.State.FREE and foe.thrown and v.length() > 3.0, "let go and it flies off with its speed (%.1f m/s)" % v.length())
	for i in 300:
		await _frames(1)
		if not foe.thrown:
			break
	check(not foe.thrown, "it gets up once it comes to rest")
	await drop.call(foe)
	# Flung into a wall it's hurt by the speed it loses; flung into another enemy, that one's hurt too.
	var wall := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(30.0, 12.0, 1.0)
	col.shape = box
	wall.add_child(col)
	wall.collision_layer = 0b001
	_arena.add_child(wall)
	wall.global_position = p.global_position + p.facing * 12.0
	var smashed: Enemy = _cluster(1, 8.0)[0]
	await hook.call(smashed)
	var struck: Enemy = _dummy(p.facing * 10.0)  # held still: no walking off or blocking
	struck.health.hp = 10000.0
	struck.global_position = p.global_position + p.facing * 10.0 + Vector3.UP * 0.0
	s.hold({}, 2)
	await _frames(3)  # let go first: on the rope, the rope would stop it flying off
	var smash_hp := smashed.health.hp
	var struck_hp := struck.health.hp
	struck.global_position = Vector3(smashed.global_position.x, struck.global_position.y, smashed.global_position.z) + p.facing * 2.0  # right in its path
	if smashed.model != null and smashed.model.is_ragdoll():
		smashed.model.push_ragdoll(p.facing * 20.0)
	else:
		smashed._throw_vel = p.facing * 20.0
	await _frames(40)
	check(smashed.health.hp < smash_hp, "flung into the wall, it's hurt by the impact (%.0f -> %.0f, at %s, wall at %s)" % [smash_hp, smashed.health.hp, smashed.global_position, wall.global_position])
	check(struck.health.hp < struck_hp or struck.thrown, "and the one in its way is hit too (%.0f hp, body at %s, it at %s)" % [struck.health.hp, smashed.global_position, struck.global_position])
	# Slammed off the chain, the ground breaks up; a soft landing doesn't (user, 2026-12-03).
	for c in get_tree().get_nodes_in_group("chunks"):
		c.remove_from_group("chunks")
	var slammed: Enemy = _dummy(p.facing * -4.0)  # standing on the floor
	slammed._slam_wait = 0
	slammed._slam_vel = Vector3.DOWN * 40.0
	slammed._throw_speed = 5.0
	slammed._chain_slam(Vector3.ZERO)
	check(get_tree().get_nodes_in_group("chunks").is_empty(), "a soft landing breaks nothing")
	slammed._slam_vel = Vector3.DOWN * 40.0
	slammed._throw_speed = 40.0
	slammed._chain_slam(Vector3.ZERO)
	var pieces := get_tree().get_nodes_in_group("chunks").size()
	check(pieces >= 10, "a hard slam breaks up the ground (%d pieces)" % pieces)
	slammed.queue_free()
	wall.queue_free()
	await drop.call(smashed)
	await drop.call(struck)
	# The chain itself deals no damage (user, 2026-12-04): only what the body slams into hurts.
	var unhurt: Enemy = _cluster(1, 8.0)[0]
	await hook.call(unhurt)
	check(unhurt.health.hp == 10000.0 and p.chain.target == unhurt, "the hook and rope deal no damage (%.0f hp)" % unhurt.health.hp)
	await drop.call(unhurt)
	# Reel in: the wheel shortens the rope until it's in your hand.
	var reeled: Enemy = _cluster(1, 8.0)[0]
	await hook.call(reeled)
	s.hold({"light_held": true, "wheel_back": true}, 90)
	for i in 90:
		await _frames(1)
		if p.state == Player.State.GRAB:
			break
	check(p.state == Player.State.GRAB and p.grabber.held == reeled, "the wheel reels it into your hand (state %d)" % p.state)
	s.queue.clear()
	await drop.call(reeled)
	await _frames(30)
	# Right click: a hard yank at you, and a kick when it arrives.
	var kicked: Enemy = _cluster(1, 8.0)[0]
	await hook.call(kicked)
	var kick_hp := kicked.health.hp
	s.hold({"light_held": true, "heavy": true}, 1)
	s.hold({"light_held": true}, 40)
	await _frames(41)
	check(kicked.health.hp < kick_hp and kicked.thrown and p.chain.mode == Chain.Mode.OFF, "right click yanks it in to a kick: hurt and launched (%.0f of %.0f hp, thrown %s, mode %d)" % [kicked.health.hp, kick_hp, kicked.thrown, p.chain.mode])
	await drop.call(kicked)
	await _frames(30)
	# The spin (user, 2026-12-03): keep sweeping and it goes round on its own, faster every turn.
	var swung: Enemy = _cluster(1, 8.0)[0]
	await hook.call(swung)
	var swept: Enemy = _dummy(p.facing * -t.chain_swing_radius)
	swept.health.hp = 10000.0
	yaw = s.aim_yaw
	for i in 30:
		yaw += 0.15
		s.hold({"light_held": true, "aim_yaw": yaw}, 1)
	await _frames(30)
	check(p.chain.mode == Chain.Mode.SWING and swung.held_by == p, "a sideways sweep spins it round you (mode %d)" % p.chain.mode)
	s.hold({"light_held": true, "aim_yaw": yaw}, 30)
	await _frames(30)
	check(swept.health.hp < 10000.0, "it hits what it sweeps")
	var slow_spin: float = p.chain._spin
	s.hold({"light_held": true, "aim_yaw": yaw}, 60)
	await _frames(60)
	check(p.chain._spin > slow_spin and p.chain.swing_power() > 1.0, "every turn is faster, with no more sweeping (%.1f -> %.1f rad/s)" % [slow_spin, p.chain._spin])
	s.hold({"aim_yaw": yaw, "aim_pitch": 1.0}, 2)
	await _frames(3)
	check(swung._hurled and swung.held_by == null and p.state == Player.State.FREE, "let go and it's flung")
	var flung_hips: PhysicsBody3D = swung.model.ragdoll_hips() if swung.model != null else null
	var flung: Vector3 = flung_hips.linear_velocity if flung_hips != null else swung._throw_vel
	check(flung.y > 5.0, "where you look, up too (%.1f m/s up)" % flung.y)
	swept.queue_free()
	await drop.call(swung)
	await _frames(30)
	# Spun into a wall: hurt, limp, and the chain lets go.
	var smacked: Enemy = _cluster(1, 4.0)[0]
	smacked.health.hp = 10000.0
	p.chain.target = smacked
	p.chain._sweep = 1.0
	p.chain._start_swing()
	p.chain._wall_slam(smacked.global_position + Vector3.UP, -p.facing, p.facing)
	check(smacked._hurl_damage == t.chain_damage, "off the chain it hurts and is hurt by chain_damage (x%.2f)" % smacked._hurl_damage)
	check(smacked.thrown and smacked.health.hp < 10000.0 and not p.chain.active(), "spun into a wall: hurt, limp, and the chain lets go")
	await drop.call(smacked)
	await _frames(30)
	# The chain sags under its weight.
	var loose: Enemy = _cluster(1, 8.0)[0]
	await hook.call(loose)
	s.hold({"light_held": true}, 30)
	await _frames(30)
	var mid: Vector3 = p.chain._rope[Chain.ROPE_NODES / 2]
	var straight: Vector3 = (p.chain.hand() + p.chain._target_point()) * 0.5
	check(mid.y < straight.y - 0.1, "the chain sags under its weight (%.2f m)" % (straight.y - mid.y))
	# You can jump with one on the rope.
	s.hold({"light_held": true, "jump": true, "jump_held": true}, 1)
	s.hold({"light_held": true}, 20)
	await _frames(15)
	check(p.state == Player.State.CHAIN and not p.is_on_floor(), "you can jump with a minion on the chain")
	await drop.call(loose)
	await _until_on_floor()
	t.crush_time = crush_was
	# A big one: the chain holds fast, and right click pulls you in for a drop kick.
	var ogre: Enemy = _cluster(1, 8.0, "human_hired_ogre")[0]
	check(Chain.pulls_you(ogre), "an ogre is too big to hook")
	var start := p.global_position
	ogre.health.hp = 10000.0
	var in_the_way: Enemy = _dummy(p.facing * 4.0 + p.facing.cross(Vector3.UP) * 0.7)  # beside the line, but shoulder to shoulder with you
	await hook.call(ogre)
	s.hold({"light_held": true}, 10)
	await _frames(10)
	check(p.chain.mode == Chain.Mode.ANCHOR and p.global_position.distance_to(start) < 1.0, "the chain holds on it and waits")
	ogre.global_position = p.global_position + p.facing * 8.0
	s.hold({"light_held": true, "heavy": true}, 1)
	s.hold({"light_held": true}, 40)
	await _frames(41)
	check(p.global_position.distance_to(start) > 3.0, "the chain pulls you to it (%.1f m)" % p.global_position.distance_to(start))
	check(ogre.health.hp < 10000.0, "and you land a drop kick, through the crowd in the way (user, 2026-11-20)")
	in_the_way.queue_free()
	var gap := ogre.global_position.distance_to(p.global_position)
	check(not ogre.thrown and gap > t.chain_kick_reach + 1.0, "it's driven back on its feet, not launched (%.1f m away)" % gap)
	s.hold({}, 2)
	await _frames(30)
	check(p.state == Player.State.FREE, "and you're free again")
	p.god_mode = false


## The chain (user, 2026-11-27): an enemy in the cone beats an item nearer the crosshair; with nothing
## in the cone it bites into any surface: one above you swings you, one below pulls you there.
func test_chain_surfaces() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	p.god_mode = true
	await _until_on_floor()
	var s := _scripted()
	var right := p.facing.cross(Vector3.UP)
	var aim := PlayerIntent.new()
	var foe: Enemy = _dummy(p.facing * 10.0 + right * 2.0)  # ~11 degrees off your aim
	var rock := Throwable.make("boulder", _arena, p.global_position + p.facing * 5.0)
	await _frames(2)
	check(p.chain.find_target(aim) == foe, "an enemy in the cone beats an item right under the crosshair")
	foe.queue_free()
	for old in get_tree().get_nodes_in_group("throwables") + get_tree().get_nodes_in_group("breakables"):
		old.queue_free()  # items beat a bare surface: the practice arena's own, out of the way
	await _frames(2)
	var wall := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(30.0, 20.0, 1.0)
	col.shape = box
	wall.add_child(col)
	wall.collision_layer = 0b001
	_arena.add_child(wall)
	wall.global_position = p.global_position + p.facing * 10.0
	await _frames(2)  # into the physics world
	var eye := p.global_position + Vector3.UP * 1.4
	aim.crosshair = eye + p.facing * 9.5 + Vector3.UP * 6.0
	var spot: Node3D = p.chain.find_target(aim)
	check(spot is Chain.Spot and spot.global_position.y > p.global_position.y + 4.0, "with nothing in the cone it bites into the wall (%s at %s, you at %s)" % [spot, spot.global_position if spot != null else Vector3.ZERO, p.global_position])
	var start := p.global_position
	p._set_state(Player.State.CHAIN)
	p.chain.fire(spot)
	s.hold({"light_held": true}, 40)
	await _frames(40)
	check(p.chain.mode == Chain.Mode.PENDULUM, "a spot above you: you swing from it (mode %d)" % p.chain.mode)
	check(p.global_position.distance_to(spot.global_position) < p.chain._anchor_len + 0.5, "held on the chain's length")
	s.hold({}, 2)
	await _frames(3)
	check(p.state == Player.State.FREE and not is_instance_valid(spot), "let go and you're off; the spot is gone")
	await _until_on_floor()
	aim.crosshair = p.global_position + p.facing * 6.0  # the floor ahead
	var low: Node3D = p.chain.find_target(aim)
	start = p.global_position
	p._set_state(Player.State.CHAIN)
	p.chain.fire(low)
	p.chain.mode = Chain.Mode.ZIP
	var early := p.chain.pull_velocity().length()
	p.chain._time = t.chain_pull_windup
	check(early < p.chain.pull_velocity().length() * 0.5, "the chain's pull on you starts slow and builds")
	p.chain.mode = Chain.Mode.FLYING
	p.chain._time = 0.0
	s.hold({"light_held": true}, 40)
	await _frames(40)
	check(p.global_position.distance_to(start) > 3.0, "a spot below you pulls you there (%.1f m, spot %s, you %s, mode %d, vel %s)" % [p.global_position.distance_to(start), low.global_position if low != null else Vector3.INF, p.global_position, p.chain.mode, p.velocity])
	s.hold({}, 2)
	await _frames(3)
	wall.queue_free()
	p.god_mode = false


func test_throwable_items() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	p.god_mode = false
	await _until_on_floor()
	for old in get_tree().get_nodes_in_group("throwables"):
		old.queue_free()  # the practice arena's own, out of the way
	await _frames(1)
	var s := _scripted()
	var grab_frames := ceili(t.grab_hold_time * 60.0) + 3
	var rock := Throwable.make("boulder", _arena, p.global_position + p.facing * 1.5)
	await _frames(2)
	s.hold({"light": true, "light_held": true}, 1)
	s.hold({"light_held": true}, grab_frames)
	await _frames(grab_frames + 1)
	check(p.state == Player.State.GRAB and p.grabber.held == rock and rock.held_by == p, "holding light attack picks up a boulder")
	s.hold({"light_held": true}, ceili(t.crush_time * 60.0) + 10)
	await _frames(ceili(t.crush_time * 60.0) + 5)
	check(p.grabber.held == rock and not rock.is_dead(), "an item isn't crushed: you keep holding it")
	var hp := p.health.hp
	var blow := DamageInfo.make(10.0, "Physical", DamageInfo.Kind.ENEMY, null)
	blow.knockback_dir = -p.facing
	Combat.deal(p, blow)
	check(is_equal_approx(p.health.hp, hp), "a held item shields you from the front")
	var foe: Enemy = _cluster(1, 5.0)[0]
	foe.global_position = p.global_position + p.facing * 5.0
	await _frames(2)
	var foe_hp := foe.health.hp
	s.hold({"light_held": true, "heavy": true}, 1)
	await _frames(40)
	check(foe.health.hp < foe_hp or foe.is_dead() or foe.thrown, "a hurled boulder hits like a heavy (%.0f -> %.0f)" % [foe_hp, foe.health.hp])
	check(not is_instance_valid(rock) or rock.is_dead(), "and breaks where it lands")
	foe.queue_free()
	s.hold({}, 2)
	await _frames(20)
	# A village crate becomes one when grabbed.
	var crate_path := Breakable.PROPS + "crate.glb"
	if ResourceLoader.exists(crate_path):
		var crate: Node3D = (load(crate_path) as PackedScene).instantiate()
		_arena.add_child(crate)
		crate.global_position = p.global_position + p.facing * 1.5
		Breakable.attach(crate, "crate")
		await _frames(2)
		p.chain.find_target(PlayerIntent.new())
		check(true, "the chain looks over a crate without crashing")
		s.hold({"light": true, "light_held": true}, 1)
		s.hold({"light_held": true}, grab_frames)
		await _frames(grab_frames + 1)
		check(p.grabber.held is Throwable and p.grabber.held.kind == "crate", "a village crate can be picked up")
		s.hold({}, 2)
		await _frames(3)
		check(p.grabber.held == null and get_tree().get_nodes_in_group("throwables").any(func(i): return i.kind == "crate"), "and put down again")
	# The nearest to the crosshair wins.
	for old in get_tree().get_nodes_in_group("throwables"):
		old.queue_free()
	await _frames(1)
	var side := Throwable.make("branch", _arena, p.global_position + p.facing.rotated(Vector3.UP, 0.8) * 1.4)
	var minion: Enemy = _cluster(1, 1.5)[0]
	minion.global_position = p.global_position + p.facing * 1.5
	await _frames(2)
	check(p.grabber.target() == minion, "the minion right ahead wins over a branch to the side")
	minion.global_position = p.global_position + p.facing.rotated(Vector3.UP, -0.8) * 1.4
	side.global_position = p.global_position + p.facing * 1.4
	await _frames(2)
	check(p.grabber.target() == side, "and the branch right ahead wins over a minion to the side")
	minion.queue_free()
	side.queue_free()
	await _frames(2)
	# A Large enemy picks one up and throws it at you.
	var ogre: Enemy = _cluster(1, 10.0, "human_hired_ogre")[0]
	ogre.global_position = p.global_position + p.facing * 10.0
	var log := Throwable.make("boulder", _arena, ogre.global_position + p.facing * -1.0)
	p.god_mode = false
	hp = p.health.hp
	var lifted := false
	for i in 300:
		await _frames(1)
		lifted = lifted or log.held_by == ogre if is_instance_valid(log) else lifted
		if not is_instance_valid(log) or log.is_dead():
			break
	check(lifted, "a Large enemy picks up the boulder")
	check(not is_instance_valid(log) or log.is_dead() or log._flying, "and throws it")
	ogre.queue_free()
	await _frames(2)

## Combat feel plan, part 7: the body split. Moving during a move, the legs keep running and the
## move plays on the upper body (a second player with spine-up clips); standing, it's whole-body again.
func test_body_split() -> void:
	var p: Player = _arena.player
	p.god_mode = true
	await _until_on_floor()
	for old in get_tree().get_nodes_in_group("throwables"):
		old.queue_free()
	var s := _scripted()
	s.hold({"move": Vector2(0, 1)}, 20)
	await _frames(20)
	s.hold({"move": Vector2(0, 1), "light": true}, 1)
	s.hold({"move": Vector2(0, 1)}, 6)
	await _frames(5)
	var v := p.visual
	check(v.is_split(), "attacking while running splits the body")
	check(v.anim.current_animation.begins_with("Running") or v.anim.current_animation.begins_with("Walking"), "the legs keep running (%s)" % v.anim.current_animation)
	check(v.upper_clip() != "" and not v.upper_clip().begins_with("Running"), "the swing plays on the upper body (%s)" % v.upper_clip())
	var lib := v._upper.get_animation_library("")
	var clip: Animation = lib.get_animation(lib.get_animation_list()[0])
	var legs := false
	for t in clip.get_track_count():
		var bone := String(clip.track_get_path(t).get_concatenated_subnames())
		legs = legs or bone in ["hips", "upperleg.l", "lowerleg.r", "foot.l"]
	check(not legs and clip.get_track_count() > 0, "the upper-body clips key no hips or legs")
	s.hold({}, 60)
	await _frames(60)
	check(not v.is_split(), "standing still, the body is whole again")
	s.press("light")
	await _frames(3)
	check(not v.is_split() and p.state == Player.State.LIGHT, "and a swing standing still is whole-body")
	p.god_mode = false

## The crowd split (on its own branch): past crowd_full_fighters units, only that many nearest
## you fight at full rate; the rest are the crowd and take turns.
func test_crowd_split() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	p.god_mode = true
	var keep := t.crowd_full_fighters
	t.crowd_full_fighters = 10
	var units: Array = []
	for i in 30:
		var e: Enemy = _arena.waves.spawn("barb_raider")
		e.global_position = p.global_position + Vector3(cos(i * 0.7), 0, sin(i * 0.7)) * (3.0 + i)
		units.append(e)
	await _frames(3)
	var d: CrowdDirector = _arena.waves.director
	d._build_grid()
	var crowd: Array = d.enemies.filter(func(u): return is_instance_valid(u) and u.in_crowd)
	check(d.enemies.size() > 10 and crowd.size() == d.enemies.size() - 10, "only the 10 nearest are full fighters (%d in the crowd of %d)" % [crowd.size(), d.enemies.size()])
	check(not units[0].in_crowd and units[29].in_crowd, "the nearest fights, the farthest is in the crowd")
	check(units[29].model == null or units[29].model.in_crowd, "and its model animates like a far one")
	t.crowd_full_fighters = keep
	for e in units:
		e.queue_free()
	await _frames(2)
	p.god_mode = false

## The reels, frame by frame (2026-11-18): every blow lands on its clip's own strike frame, right
## when the hit does; a charged heavy waits drawn back; the crush flashes the screen red.
func test_strike_frames() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	p.god_mode = true
	await _until_on_floor()
	for old in get_tree().get_nodes_in_group("throwables"):
		old.queue_free()
	var v := p.visual
	var s := _scripted()
	# A light swing: at the hit, the clip is at its strike frame.
	s.press("light")
	await _frames(1)
	var clip := v.anim.current_animation
	var windup := p._light_duration() * t.light_windup_fraction
	check(CharacterModel.STRIKES.has(clip), "the swing plays a timed clip (%s)" % clip)
	var hit_frame := -1
	for i in 90:
		await _frames(1)
		if p._hit_done:
			hit_frame = i
			break
	await get_tree().process_frame
	var at := v.anim.current_animation_position
	check(hit_frame >= 0 and absf(at - float(CharacterModel.STRIKES.get(clip, 0.0))) < 0.12, "the hit lands on the clip's strike frame (%.2f s vs %.2f s)" % [at, float(CharacterModel.STRIKES.get(clip, 0.0))])
	await _frames(60)
	# A charged heavy waits drawn back, then lands.
	s.press("heavy")
	s.hold({"heavy_held": true}, 50)
	await _frames(40)
	await get_tree().process_frame
	check(v.strike_held() and not v.anim.is_playing(), "charging, the heavy waits drawn back just before its blow")
	s.hold({}, 30)
	await _frames(30)
	check(not v.strike_held(), "let go and it lands")
	await _frames(60)
	# The crush flashes the screen red.
	var foe: Enemy = _cluster(1, 1.6)[0]
	var crush_was := t.crush_time
	t.crush_time = 1.0  # time to see the hold clip before the crush
	await _frames(2)
	var frames := ceili(t.grab_hold_time * 60.0) + 3
	s.hold({"light": true, "light_held": true}, 1)
	s.hold({"light_held": true}, frames + ceili(t.crush_time * 60.0) + 5)
	await _frames(frames + 1)
	await get_tree().process_frame
	check(v.current() == "Melee_Unarmed_Attack_Punch_A" or v.current() == "Melee_Blocking", "the grab is a lunging clamp (%s)" % v.current())
	await _frames(20)
	await get_tree().process_frame
	check(v.current() == "Melee_Blocking", "then both arms hold it in front (%s)" % v.current())
	var flashed := false
	for i in ceili(t.crush_time * 60.0) + 10:
		await _frames(1)
		flashed = flashed or (_arena.hud._screen_flash != null and _arena.hud._screen_flash.visible)
	check(foe.is_dead() and flashed, "the crush flashes the screen red")
	t.crush_time = crush_was
	p.god_mode = false

func test_grab_aim_and_slams() -> void:
	# User, 2026-11-19: first person shows only the weapon; a held minion is aimed up, down and round
	# and tossed skyward it takes fall damage; a squeeze too weak to kill slams it down instead, a
	# squeeze kill takes the head; a chained minion swung into a wall goes limp.
	_arena.queue_free()
	await _frames(1)
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	await _until_on_floor()
	var a: EndlessArena = _arena
	var p: Player = a.player
	var rig: CameraRig = a.camera_rig
	p.equip("warhammer")  # you start bare-handed: take a weapon to see it
	await _frames(1)
	var body_meshes: Array = p.visual.model.find_children("*", "MeshInstance3D", true, false)
	check(rig.first_person and (rig.camera.cull_mask & CameraRig.BODY_LAYER) == 0, "first person leaves the body's layer out")
	check(body_meshes.any(func(m): return m.layers == CameraRig.BODY_LAYER) and body_meshes.any(func(m): return m.layers & 1),
		"the body is on its own layer, the weapon stays on the seen one")
	rig.first_person = false
	check(rig.camera.cull_mask & CameraRig.BODY_LAYER, "third person shows the body again")
	rig.first_person = true

	var intent := PlayerIntent.new()
	intent.light_held = true
	var grab := func(e: Enemy) -> void:
		e.global_position = p.global_position + p.facing * 1.0
		await _frames(1)
		p.grabber.grab(e)
		p._set_state(Player.State.GRAB)
	# Aimed straight up: held overhead, thrown skyward, it falls back hard.
	var up: Enemy = a.waves.spawn(WaveDirector.BASIC_UNIT)
	up.health.setup(10000.0)
	await grab.call(up)
	intent.aim_yaw = 0.0
	intent.aim_pitch = 1.4
	p.grabber.update(1.0 / 60.0, intent)
	check(p.grabber.hold_point().y > p.global_position.y + 1.2, "looking up holds it overhead")
	p.grabber.hurl()
	p._set_state(Player.State.FREE)
	for i in 60:  # up and back down (a ragdoll falls slower than a capsule)
		await _frames(10)
		if up.health.hp < 10000.0:
			break
	check(up.health.hp < 10000.0, "tossed straight up, it takes fall damage (%.0f)" % (10000.0 - up.health.hp))
	up.queue_free()
	intent.aim_pitch = 0.0

	# Too much health left to squeeze: slammed into the ground, the crowd pushed back.
	var tough: Enemy = a.waves.spawn(WaveDirector.BASIC_UNIT)
	tough.health.setup(10000.0)
	var near: Enemy = a.waves.spawn(WaveDirector.BASIC_UNIT)
	near.health.setup(10000.0)
	await grab.call(tough)
	near.global_position = p.global_position + p.facing * 2.5
	p.grabber._crush = GameData.tuning.crush_time
	p.grabber.update(1.0 / 60.0, intent)
	check(not tough.is_dead() and tough.health.hp < 10000.0 and tough.thrown, "a tough one is slammed down, hurt and limp")
	check(near.state == Enemy.State.DOWN or near._knock.length() > 1.0, "the slam pushes the others back")
	p._set_state(Player.State.FREE)
	tough.queue_free()
	near.queue_free()
	await _frames(2)
	# Weak enough: crushed, and the head goes.
	var weak: Enemy = a.waves.spawn(WaveDirector.BASIC_UNIT)
	await grab.call(weak)
	weak.health.hp = 1.0
	p.grabber._crush = GameData.tuning.crush_time
	p.grabber.update(1.0 / 60.0, intent)
	check(weak.is_dead() and weak.model.head_popped(), "a squeeze kill takes its head")
	p._set_state(Player.State.FREE)
	HitStop.clear()

	check(Chain.LINK_WIDTH <= 0.06, "the chain is thin")
	# Tie-up (rework plan phase 3): swung round twice on the rope, then let go, it's bound and lies longer once down.
	var tied: Enemy = a.waves.spawn(WaveDirector.BASIC_UNIT)
	tied.health.setup(10000.0)
	tied.global_position = p.global_position + p.facing * 4.0
	await _frames(1)
	p.chain.target = tied
	p.chain._hook(PlayerIntent.new())
	check(p.chain._weight() > 0.0 and tied.thrown, "on the rope it's a limp body with a weight")
	p.chain._turned = TAU * GameData.tuning.chain_bind_turns
	var let_go := PlayerIntent.new()
	p.chain.update(0.016, let_go)
	check(tied.bound == GameData.tuning.chain_bind_time and tied.thrown, "swung round twice and let go: it flies tied up")
	tied._get_up(tied.global_position)
	check(tied.state == Enemy.State.DOWN and tied.bound == 0.0 and is_equal_approx(tied._state_len, 1.0 + GameData.tuning.chain_bind_time), "it lies tied up longer before it gets up")
	tied.queue_free()

func test_hitstop_in_slow_motion() -> void:
	GameData.tuning.hitstop_enabled = true  # _setup turns it off for every other test
	HitStop.slow(5.0, 0.3)
	HitStop.trigger(5.0)
	check(is_equal_approx(Engine.time_scale, GameData.tuning.hitstop_time_scale), "a hit during slow motion stops time briefly")
	HitStop._hit_end = 1  # the hit-stop is over (the real clock barely moves in a headless test)
	HitStop._update()
	check(is_equal_approx(Engine.time_scale, 0.3), "then slow motion goes on at its own pace")
	HitStop.clear()

## Enemy hit reactions (user, 2026-11-20): a blow rocks the body back the way it was hit, and for a
## quarter second it can't land a blow of its own, large ones too.
func test_hit_reactions() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	var e: Enemy = _cluster(1, 3.0)[0]
	await _frames(2)
	var blow := DamageInfo.make(1.0, "Physical", DamageInfo.Kind.LIGHT, p)
	blow.knockback_dir = Vector3.RIGHT
	Combat.deal(e, blow)
	await _frames(2)
	await _frames(4)
	check(e._lean.dot(Vector3.RIGHT) > 0.03, "a blow from the left leans it to the right")
	check(e._visual.global_basis.y.dot(Vector3.RIGHT) > 0.0, "the whole body tips with it")
	var x := Vector3.ZERO
	var v := Vector3.RIGHT
	var swung_back := false
	for i in 120:
		var s := Enemy.spring_step(x, v, Vector3.ZERO, t.enemy_hit_lean_spring, t.enemy_hit_lean_damping, 1.0 / 60.0)
		x = s[0]
		v = s[1]
		swung_back = swung_back or x.x < 0.0
	check(swung_back and x.length() < 0.01, "the lean sways past upright, then settles")
	await _frames(120)
	check(e._lean == Vector3.ZERO and e._visual.quaternion.is_equal_approx(Quaternion.IDENTITY), "then it straightens up")
	var sides: Array[float] = []
	for i in 3:
		e._kick_lean(Vector3.BACK, t.knockback_light)
		sides.append(e._lean_vel.x)
		for f in 6:
			e._update_lean(1.0 / 60.0)
	check(sides[1] * sides[2] < 0.0 and absf(sides[1]) > 0.1, "combo hits snap it side to side")
	e.queue_free()
	var ogre: Enemy = _cluster(1, 2.0, "human_hired_ogre")[0]
	await _frames(2)
	var to: Vector3 = p.global_position - ogre.global_position
	ogre.rotation.y = atan2(-to.x, -to.z)
	ogre.target = p
	ogre._enter(Enemy.State.WINDUP, 0.05)
	Combat.deal(ogre, DamageInfo.make(1.0, "Physical", DamageInfo.Kind.LIGHT, p))
	await _frames(int(t.enemy_hit_attack_lock * 60.0) - 5)
	check(ogre.state == Enemy.State.WINDUP, "a big one hit as it winds up holds its blow")
	await _frames(15)
	check(ogre.state != Enemy.State.WINDUP, "until a quarter second has passed")
	ogre.queue_free()


## The colossus (a giant boss): the chain takes a hook point on its body, you swing from it as it moves,
## and letting go flies you off faster than the swing's speed.
func test_chain_colossus() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	p.god_mode = true
	await _until_on_floor()
	var s := _scripted()
	var big: Enemy = _arena.waves.spawn(EndlessArena.COLOSSUS)
	big.global_position = p.global_position + p.facing * 9.0
	await _frames(2)
	check(is_equal_approx(big.size_scale, t.colossus_scale), "the colossus is colossus_scale x a man (%.2f)" % big.size_scale)
	var aim := PlayerIntent.new()
	aim.crosshair = big.to_global(Chain.COLOSSUS_HOOKS[0] * big.size_scale)  # aimed at its shoulder
	check(p.chain.find_target(aim) == big, "aimed at a shoulder, the chain picks the colossus")
	p._set_state(Player.State.CHAIN)
	p.chain.fire(big, aim)
	s.hold({"light_held": true}, 60)
	await _frames(60)
	check(p.chain.mode == Chain.Mode.PENDULUM, "it hooks on: you swing from its body (mode %d)" % p.chain.mode)
	var before := p.chain._anchor_point()
	big.global_position += Vector3.RIGHT * 2.0
	check(p.chain._anchor_point().distance_to(before + Vector3.RIGHT * 2.0) < 0.01, "the hook point moves with the body")
	check(p.global_position.distance_to(p.chain._anchor_point()) <= p.chain._anchor_len + 0.5, "held on the chain's length")
	s.hold({}, 2)
	await _frames(3)
	check(p.state == Player.State.FREE, "let go and you're off")
	big.queue_free()
	p.god_mode = false


func test_impact_sounds() -> void:
	# Sound (Council XI, user 2026-12-12): every sound has its files, and each blow, swing, kill, parry
	# and chain hook or slam makes its own.
	for n: String in Sfx.SOUNDS:
		check(Sfx._files(n).size() == int(Sfx.SOUNDS[n][1]), "sound %s has all %d files" % [n, Sfx.SOUNDS[n][1]])
	var p: Player = _arena.player
	p.god_mode = true
	await _until_on_floor()
	var foe: Enemy = _cluster(1, 4.0)[0]
	await _frames(1)
	foe.health.setup(99999.0)
	var blow := func(kind: DamageInfo.Kind, pin := "", sound := "") -> String:
		var info := DamageInfo.make(1.0, "Physical", kind, p)
		info.pin_weapon = pin
		info.sound = sound
		info.no_launch = true
		Combat.deal(foe, info)
		return Sfx.last
	p.equip(GameData.FISTS)
	check(blow.call(DamageInfo.Kind.LIGHT) == "fists_light", "a punch thuds (%s)" % Sfx.last)
	check(blow.call(DamageInfo.Kind.HEAVY) == "fists_heavy", "a kick thuds harder")
	check(blow.call(DamageInfo.Kind.HEAVY, "twin_khopesh") == "blade_heavy", "a thrown blade rings like a blade, not your empty hands (%s)" % Sfx.last)
	p.equip("twin_khopesh")
	check(blow.call(DamageInfo.Kind.LIGHT) == "blade_light", "a blade cut clangs (%s)" % Sfx.last)
	check(blow.call(DamageInfo.Kind.LIGHT, "", "slam") == "slam", "a slam sounds like a slam whatever you hold")
	var swings: int = Sfx.counts.get("swing", 0)
	p._start_light(0.0)
	check(int(Sfx.counts.get("swing", 0)) == swings + 1, "a swing whooshes")
	p._parry(null)
	check(Sfx.last == "parry", "a parry rings")
	var hooks: int = Sfx.counts.get("chain_hook", 0)
	p._set_state(Player.State.FREE)
	p.chain.fire(foe)
	for i in 60:
		if p.chain.mode != Chain.Mode.FLYING:
			break
		p.chain.update(1.0 / 60.0, PlayerIntent.new())
	check(int(Sfx.counts.get("chain_hook", 0)) == hooks + 1, "the chain clanks as it hooks")
	p.chain.cancel()
	foe.release_grab()
	foe.health.setup(1.0)
	var kills: int = Sfx.counts.get("kill", 0)
	blow.call(DamageInfo.Kind.LIGHT)
	check(int(Sfx.counts.get("kill", 0)) == kills + 1, "a killing blow crunches")

## Cleave (Small Magic overhaul, 2026-12-18): a full-charged blade heavy, held, slows the world; let go
## and an enemy on the line is hit and a tree on it splits in two, its stump staying put.
func test_cleave() -> void:
	var p: Player = _arena.player
	p.setup(p.race_id, "forge_god", "greatsword")
	check(p.cleave.usable(), "a sword can Cleave")
	var e: Enemy = _cluster(1, 3.0)[0]
	e.global_position = p.global_position + p.facing * 3.0
	var hp := e.health.hp
	var tree: Node3D = (load(Breakable.PROPS + "Tree_Oak_A.glb") as PackedScene).instantiate()
	_arena.add_child(tree)
	tree.global_position = p.global_position + p.facing * 5.0
	tree.add_to_group("cleavable")
	tree.set_meta("rooted", true)
	Combat.camera_rig.yaw = p.rotation.y
	p._set_state(Player.State.HEAVY)
	p.heavy_charge = 1.0
	p.cleave.start()
	check(is_equal_approx(Engine.time_scale, GameData.tuning.cleave_aim_scale), "aiming slows the world")
	var bodies := _arena.get_children().filter(func(c): return c is RigidBody3D).size()
	p.cleave.release()
	await _frames(2)
	check(e.health.hp < hp, "an enemy on the line is cut")
	var halves := _arena.get_children().filter(func(c): return c is RigidBody3D and not c.is_queued_for_deletion())
	check(not is_instance_valid(tree) and halves.size() - bodies == 2, "the tree splits in two (%d)" % (halves.size() - bodies))
	check(halves.filter(func(h): return h.freeze).size() == 1, "its stump stays put")
	HitStop.clear()
	check(is_equal_approx(Engine.time_scale, 1.0), "and the world runs again")
	for h in halves:
		h.queue_free()
