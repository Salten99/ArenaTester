extends Node
## Pantheon Valley mode tests (the valley, runs, saves, mounts, gifts, battles). tools\run_tests.bat runs them after the arena tests.
## From the GodsGame project (2026-12-18). Run from the ArenaGame folder:
##   tools\run_tests.bat
## or directly:
##   <godot_console.exe> --headless --path game --fixed-fps 60 res://tests/valley/valley_main.tscn
## Exit code 0 = all passed.

const ARENA := preload("res://scenes/main.tscn")
const VALLEY := preload("res://scenes/valley.tscn")
const ENDLESS := preload("res://scenes/endless_arena.tscn")

var _failures: Array = []
var _passed := 0
var _arena: Node3D


## Feeds the player pre-planned intents (instead of keyboard input).
class ScriptedInput:
	extends RefCounted
	var queue: Array = []
	var aim_yaw := 0.0

	func press(field: String) -> void:
		var i := PlayerIntent.new()
		i.aim_yaw = aim_yaw
		i.set(field, true)
		queue.append(i)

	## Queues `frames` intents with the given fields set, e.g. {"move": Vector2.UP, "sprint": true}.
	func hold(fields: Dictionary, frames: int) -> void:
		for f in frames:
			var i := PlayerIntent.new()
			i.aim_yaw = aim_yaw
			for k in fields:
				i.set(k, fields[k])
			queue.append(i)

	func read() -> PlayerIntent:
		if queue.is_empty():
			var idle := PlayerIntent.new()
			idle.aim_yaw = aim_yaw
			return idle
		return queue.pop_front()


func _ready() -> void:
	Meta.persist = false
	Playtest.persist = false
	SaveSystem.RUN_PATH = "user://test_run_save.json"
	SaveSystem.PROFILE_PATH = "user://test_profile.json"
	await get_tree().process_frame
	var tests := [
		"test_unbuilt_content_is_hidden",
		"test_run_opens_with_camp_raid",
		"test_first_fight_and_playtest_numbers",
		"test_god_pick_and_class_sidearm",
		"test_godly_gift_offer_and_duo",
		"test_searing_strikes_ignites_slam",
		"test_thunderforged_combo",
		"test_kiln_heart_on_burning_kill",
		"test_wave_and_godly_gift_flow",
		"test_hollow_tower_climb",
		"test_valley_generation",
		"test_evil_tribe_clock",
		"test_diplomacy",
		"test_encounters",
		"test_level_ups",
		"test_shrines_and_healing",
		"test_save_round_trip",
		"test_meta_unlocks",
		"test_save_resume_keeps_build",
		"test_clock_pauses_in_fights",
		"test_end_to_end_run",
		"test_arena_plays_an_encounter",
		"test_valley_terrain",
		"test_battle_sizing",
		"test_valley_befriend_battle",
		"test_tribe_welcomes",
		"test_village_raid_and_sites",
		"test_mount_keeps_your_pace",
		"test_race_preview",
		"test_spyglass_bestiary_wings",
		"test_main_weapon_and_sidearm",
		"test_throwing_knife",
		"test_god_mode_no_mount",
		"test_big_villages",
		"test_exploration_life",
		"test_dungeons",
		"test_caves_and_towers",
		"test_end_of_run_exit",
		"test_wild_sides",
		"test_mount_stats",
		"test_mount_orders",
		"test_camp_stealth",
		"test_war_chest",
		"test_compass_and_crowds",
		"test_target_search",
		"test_custom_battle",
		"test_roads_and_caravans",
		"test_fog_of_war",
		"test_stealth",
		"test_giants",
		"test_menus_wait_their_turn",
		"test_saves_survive",
		"test_open_offers_come_back",
		"test_jungle",
		"test_native_animals",
		"test_glide",
		"test_pitched_battle",
		"test_world_events",
		"test_valley_wilds",
		"test_mount",
		"test_new_races",
		"test_islands",
		"test_valley_water",
		"test_home_biomes",
		"test_race_carousel",
		"test_item_field",
		"test_batch_2026_11_09",
		"test_wall_occluders",
		"test_audit_2026_12_19",
		"test_fight_death_is_logged",
	]
	if OS.get_environment("ONLY") != "":  # ONLY=test_mount,test_stealth runs just those
		tests = tests.filter(func(name): return name in OS.get_environment("ONLY").split(","))
	for t in tests:
		await _setup()
		var before := _failures.size()
		await call(t)
		var done := tests.find(t) + 1
		var bar := "#".repeat(done * 20 / tests.size()).rpad(20, "-")  # a progress bar: [#####---------------] 17/69
		print(("PASS  " if _failures.size() == before else "FAIL  ") + "[%s] %d/%d  " % [bar, done, tests.size()] + t)
		_teardown()
	print("\n%d checks passed, %d failed" % [_passed, _failures.size()])
	for f in _failures:
		print("  - " + f)
	get_tree().quit(1 if _failures.size() > 0 else 0)


# ---------------------------------------------------------------- helpers

func _setup() -> void:
	GameData.tuning.base_crit_chance = 0.0
	GameData.tuning.hitstop_enabled = false
	GameData.tuning.show_damage_numbers = false
	_arena = ARENA.instantiate()
	_arena.auto_start = false
	_arena.run_seed = 1234
	add_child(_arena)
	await _frames(2)
	await _until_on_floor()


## The player starts above the gladiator arena's floor and drops onto it.
func _until_on_floor() -> void:
	for i in 120:
		if _arena.player.is_on_floor():
			return
		await get_tree().physics_frame


func _teardown() -> void:
	get_tree().paused = false
	_arena.queue_free()
	_arena = null


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func check(cond: bool, what: String) -> void:
	if cond:
		_passed += 1
	else:
		_failures.append(what)


func _scripted() -> ScriptedInput:
	var s := ScriptedInput.new()
	_arena.player.input_source = s
	return s


## Spawns `count` raiders in a tight cluster `dist` meters in front of the player.
func _cluster(count: int, dist := 2.5, unit := "barb_raider") -> Array:
	var p: Player = _arena.player
	var out: Array = []
	for i in count:
		var e: Enemy = _arena.waves.spawn(unit)
		var angle := TAU * i / count
		e.global_position = p.global_position + Vector3(0, 0, -dist) + Vector3(cos(angle), 0, sin(angle)) * 0.9
		out.append(e)
	return out


# ---------------------------------------------------------------- tests

func test_unbuilt_content_is_hidden() -> void:
	var unbuilt: Array = GodlyGiftManager.unbuilt().map(func(u): return u.id)
	check(not unbuilt.is_empty() and not "forge_masterwork" in unbuilt,
		"godly gifts without code are found (%d), including ones on triggers that never happen (block)" % unbuilt.size())
	var b: GodlyGiftManager = _arena.player.godly_gifts
	var offered_bad := []
	for g in GameData.rows("gods"):
		for i in 25:
			for id in b.make_offer(g.god_id):
				if id in unbuilt:
					offered_bad.append(id)
	check(offered_bad.is_empty(), "a godly gift that does nothing is never offered (offered: %s)" % [offered_bad])
	var s := _fresh_run(61)
	var bad_levels := []
	for i in 60:
		for id in LevelSystem.make_offer(s):
			if not LevelSystem.is_implemented(GameData.row("level_up_options", id)):
				bad_levels.append(id)
	check(bad_levels.is_empty() and not LevelSystem.is_implemented(GameData.row("level_up_options", "magnet")), "level-ups that raise an unread stat are never offered (offered: %s)" % [bad_levels])
	_fresh_run()


func test_run_opens_with_camp_raid() -> void:
	# The opening (user, 2026-11-08): a short clip of you walking home over a hill to your burning,
	# wrecked village. No fight; then the elder sends you after Count Fuckula.
	var v: Valley = await _valley(77, true)
	await _frames(3)
	var clip := v.get_node_or_null("OpeningClip") as OpeningClip
	check(clip != null and not Run.in_fight and v.player.input_source == clip and OpeningClip.LENGTH <= 20.0,
		"a new run opens with a short clip (at most 20 s), no fight")
	var home: Village = v.villages[Run.state.race_id]
	check(Run.state.flags.get("home_burned", false) and home.buildings.has_meta("burned") and ValleyWorld.burned_spots(home.buildings).size() >= 3,
		"your village is burning, its houses wrecked (%d)" % ValleyWorld.burned_spots(home.buildings).size())
	var flat := func() -> float:
		return Vector2(home.global_position.x - v.player.global_position.x, home.global_position.z - v.player.global_position.z).length()
	var far: float = flat.call()
	await _frames(90)
	check(flat.call() < far - 3.0, "you walk toward it (%.0f -> %.0f m)" % [far, flat.call()])
	clip.stop()  # any key skips it
	await _frames(2)
	# Then the gods answer your call (user, 2026-11-16): pledge to one before the elder speaks.
	check(v.player.input_source != clip and v.hud._offer_kind == "god_pick" and not Run.in_fight, "then the gods answer your call")
	var picked: String = v.hud._offer[v.hud._offer.size() - 1]
	v.hud._pick(v.hud._offer.size() - 1)
	await _frames(2)
	check(Run.state.god_id == picked and v.player.god_id == picked, "the god you pick is yours from now on (%s)" % picked)
	check(v.hud._offer_kind == "elder", "then the village elder speaks")
	var pages := 0
	var heard_early := false
	while v.hud.is_choosing() and v.hud._offer_kind == "elder" and pages < 10:
		heard_early = heard_early or Run.state.flags.get("elder_spoke", false)
		pages += 1
		v.hud._pick(0)
		await _frames(1)
	check(pages == v.elder_pages().size() and Run.state.flags.get("elder_spoke", false), "the elder explains the run (%d pages)" % pages)
	check(not heard_early, "and it only counts as heard once the last page closes (quit midway and it comes back)")
	check(v.hud._offer_kind == "god" and v.hud.is_choosing(), "then your god gives you a first godly gift")
	v.hud._pick(0)
	await _frames(2)
	# The fires burn until you leave (user, 2026-11-08); the charred houses stay.
	check(not v._smoke.is_empty(), "the village is still burning while you're there")
	v.player.global_position = home.global_position + Vector3(Valley.FIRE_LEFT + 30.0, 5.0, 0.0)
	await _frames(40)
	check(v._smoke.is_empty() and home.buildings.has_meta("burned"), "leave and the fires go out; the burned houses stay")
	# A weapon found in a chest replaces the one of its kind.
	var before := [Run.state.weapon_id, Run.state.sidearm_id]
	v.offer_weapon()
	await _frames(1)
	var found: String = v.hud._offer[0] if v.hud._offer_kind == "weapon" else ""
	v.hud._pick(0)
	await _frames(2)
	var now := [Run.state.weapon_id, Run.state.sidearm_id]
	check(found != "" and GameData.is_sidearm(found) and now[0] == before[0] and now[1] == found and v.player.sidearm_id == found,
		"a chest's weapon is a sidearm, in place of yours; your class keeps its weapon (%s -> %s)" % [before, now])


func test_first_fight_and_playtest_numbers() -> void:
	var s := _fresh_run(71)
	ValleyTerrain.assign_slots(s)
	var home := ValleyTerrain.region_center(s.flags.home_region)
	var p := ValleyTerrain.site_point(s, "first_fight")
	check(s.encounters.has("first_fight") and p.distance_to(home) < 150.0, "a first fight waits right by your camp (%.0f m)" % p.distance_to(home))
	var fights_before: int = Playtest.fights.size()
	Playtest.fight_started("first_fight")
	await _frames(3)
	check(Playtest._frames > 0 and Playtest._frame_worst > 0.0, "frame times are counted during a fight (%d frames)" % Playtest._frames)
	Playtest.fight_ended("first_fight", true)
	var f: Dictionary = Playtest.fights.back()
	check(Playtest.fights.size() == fights_before + 1 and f.name == "First Fight" and is_equal_approx(f.target, 90.0) and Playtest.first_fight_after >= 0.0,
		"the playtest numbers time each fight against its target")
	check(Playtest.summary().contains("First Fight"), "the F11 overlay lists it")
	check(Playtest.summary().contains("draw calls"), "and shows where a frame's time goes")
	EncounterSystem.start(s, "first_fight")
	check(EncounterSystem.finish(s, "first_fight", true) == s.god_id, "winning the first fight offers a godly gift from your own god")
	_fresh_run()


func test_god_pick_and_class_sidearm() -> void:
	# Fewer picks before a run (user, 2026-11-16): the class sets the sidearm, the god is picked after the opening.
	check(GameData.sidearm_for("warhammer") == "staff" and GameData.sidearm_for("greatsword") == "staff"
		and GameData.sidearm_for("twin_khopesh") == "bow" and GameData.sidearm_for("naginata") == "bow",
		"Barbarian and Guardian start with the staff, Rogue and Lancer with the bow")
	check(Run.start_valley("dwarf", "forge_god", 5, 1.0, "twin_khopesh").sidearm_id == "bow", "a run started without a sidearm takes the class's")
	var s := _fresh_run(43)
	var patron := s.god_id
	var offer := Run.god_offer()
	var kept: int = GameData.rows("gods").filter(func(g): return Meta.is_unlocked("gods", g.god_id)).size()
	check(offer.size() == mini(3, kept) and patron in offer and offer.all(func(g): return offer.count(g) == 1),
		"after the opening up to three different gods answer, your race's patron among them (%s)" % ", ".join(offer))
	check(offer == Run.god_offer(), "and the same ones come back if you quit and return")
	# Pick a god the valley already uses elsewhere: it swaps places with the patron.
	# With 4 gods there may be no wild or captive god (and the evil tribe's god is then ""): take a tribe's.
	var other: String = s.wild_gods[0] if not s.wild_gods.is_empty() else s.tribes.values().map(func(t): return t.god).filter(func(g): return g != "" and g != patron)[0]
	Run.choose_god(other)
	var holders := func(g: String) -> int:
		var n: int = s.wild_gods.count(g) + (1 if s.evil.captive_god == g else 0)
		for t in s.tribes.values():
			n += 1 if t.god == g else 0
		return n
	check(s.god_id == other and s.encounters.first_fight.god == other, "the god you pick is yours, and gives the first gift")
	check(holders.call(other) == 0 and holders.call(patron) >= 1, "the patron takes its place in the valley; no god is in two places")
	Run.choose_god(patron)
	check(s.god_id == patron and holders.call(patron) == 0 and holders.call(other) >= 1, "picking back swaps back")
	_fresh_run()


func test_godly_gift_offer_and_duo() -> void:
	var b: GodlyGiftManager = _arena.player.godly_gifts
	var offer := b.make_offer("forge_god")
	check(offer.size() == 3, "offer has 3 godly_gifts")
	check(offer.size() == Array(offer).filter(func(id): return offer.count(id) == 1).size(), "offer has no duplicates")
	check(b.available_duos().is_empty(), "no duo before a storm godly_gift")
	b.add_godly_gift("storm_thunderclap")
	check("duo_forge_storm" in b.available_duos(), "the Fire + Lightning duo godly_gift unlocks with a storm godly_gift")
	check(b.add_godly_gift("storm_thunderclap") and b.rank_of("storm_thunderclap") == 2, "taking it again ranks up")


func test_searing_strikes_ignites_slam() -> void:
	var p: Player = _arena.player
	p.equip("warhammer")  # the arena's fists kick one foe in a 45-degree arc; a hammer's heavy is the slam (arena weapons, 2026-11-20)
	p.godly_gifts.add_godly_gift("forge_searing_strikes")
	var enemies := _cluster(5, 2.5, "barb_warlord")
	var s := _scripted()
	s.press("heavy")
	await _frames(40)
	var burning := enemies.filter(func(e): return is_instance_valid(e) and e.statuses.has("fire")).size()
	check(burning == 5, "heavy slam set all 5 enemies on fire (got %d)" % burning)


func test_thunderforged_combo() -> void:
	var p: Player = _arena.player
	for id in DebugTools.COMBO_KIT:
		p.godly_gifts.add_godly_gift(id)
	_fire_godly_gift_hits = 0
	Combat.hit_landed.connect(_count_fire_godly_gift_hit)
	_cluster(6, 2.5, "barb_warlord")
	var s := _scripted()
	s.press("heavy")
	await _frames(45)
	Combat.hit_landed.disconnect(_count_fire_godly_gift_hit)
	check(_fire_godly_gift_hits >= 6, "the Fire + Lightning duo godly_gift explosions hit enemies (got %d fire godly_gift hits)" % _fire_godly_gift_hits)


var _fire_godly_gift_hits := 0


func _count_fire_godly_gift_hit(_target: Node, info: DamageInfo, _dealt: float) -> void:
	if info.kind == DamageInfo.Kind.GODLY_GIFT and info.damage_type == "Fire":
		_fire_godly_gift_hits += 1


func test_batch_2026_11_09() -> void:
	var v: Valley = await _valley(80)
	var p := v.player
	p.god_mode = true
	var t: CombatTuning = GameData.tuning
	# No sliding: from a sprint, letting go stops you within a step or two.
	await _until_on_floor()
	var s := ScriptedInput.new()
	p.input_source = s
	s.hold({"move": Vector2(0, 1), "sprint": true}, 60)
	await _frames(60)
	var from := p.global_position
	s.hold({}, 30)
	await _frames(30)
	var coast := Vector2(p.global_position.x - from.x, p.global_position.z - from.z).length()
	check(coast < 1.5, "letting go of a sprint stops you short, no slide (%.2f m)" % coast)
	# First person: T puts the camera at your eyes and hides your body.
	var rig: CameraRig = v.camera_rig
	var key := InputEventAction.new()
	key.action = "camera_view"
	key.pressed = true
	rig._unhandled_input(key)
	await _frames(3)
	check(rig.first_person and rig._arm.spring_length == 0.0 and p.visual.visible, "T switches to first person; your body and weapons stay visible")
	rig._unhandled_input(key)
	await _frames(3)
	check(not rig.first_person and p.visual.visible, "and back")
	# Spells leave the staff's tip.
	var caster := CharacterModel.new()
	add_child(caster)
	caster.setup(ModelRegistry.for_unit("barb_hedge_witch").model, ModelRegistry.weapon_model("staff"), 1.0)
	caster.global_position = Vector3(500, 0, 500)
	caster.play("Idle_A")
	await _frames(20)  # in its idle pose, staff held up
	var tip_node: Node3D = caster.weapon_tip()
	var away: float = tip_node.global_position.distance_to(tip_node.get_parent().get_parent().global_position) if tip_node != null else 0.0  # from the hand slot
	check(away > 0.6, "a staff has a tip, well away from the hand (%.2f m)" % away)
	caster.queue_free()
	# Pixels 20% finer.
	check(is_equal_approx(float(load("res://tuning/retro_screen.tres").get_shader_parameter("pixel_height")), 324.0), "the screen is 324 pixels tall")
	# One big battle: battle_size enemies, the boss when boss_when_left are left.
	var camp: String = v.sites.keys().filter(func(id): return v.sites[id].auto)[0]
	v.start_site(camp)
	await _frames(int(t.time_between_waves * 60.0) + 30)
	check(v.waves.total() == 1 and v.waves.alive() >= t.battle_size, "a fight is one battle of %d (%d)" % [t.battle_size, v.waves.alive()])
	var ground_ok := v.waves.members.all(func(e): return e.global_position.y < v.terrain.height(e.global_position.x, e.global_position.z) + 1.5)
	check(ground_ok, "nobody starts on a roof or a tree")
	v.waves.reserve = []  # this checks the boss's timing, not the reinforcements
	var foes: Array = v.waves.members.duplicate()
	for i in foes.size() - t.boss_when_left - 1:
		Combat.deal(foes[i], DamageInfo.make(999999.0, "Physical", DamageInfo.Kind.GODLY_GIFT, p))
	await _frames_past_menus(v, 30)
	check(not v.waves._boss_spawned, "no boss while more than %d are left" % t.boss_when_left)
	Combat.deal(foes[foes.size() - t.boss_when_left - 1], DamageInfo.make(999999.0, "Physical", DamageInfo.Kind.GODLY_GIFT, p))
	await _frames_past_menus(v, 30)
	check(v.waves._boss_spawned and v.waves.alive() == t.boss_when_left + 1, "at %d left the mini boss comes in" % t.boss_when_left)
	var boss_node: Enemy = v.waves._boss_node
	check(boss_node != null and is_equal_approx(boss_node.health_mult, v.waves.health_mult) and is_equal_approx(float(foes[-1].health_mult), v.waves.health_mult * v.waves.army_mult),
		"the mini boss keeps its planned health; the army shares the plan's (x%.2f)" % v.waves.army_mult)
	v._return_to_valley()
	# Roads: a strip of dirt you can see.
	var roads: MeshInstance3D = v.world.get_node_or_null("Roads")
	check(roads != null and roads.mesh != null and roads.mesh.get_surface_count() > 0, "the roads are laid as dirt on the land")
	# Buildings: a small one comes down, a big one loses a chunk.
	var small: Breakable = null
	var big: Breakable = null
	for b in get_tree().get_nodes_in_group("breakables"):
		if b.kind == "building" and not b._big and small == null:
			small = b
		elif b.kind == "building" and b._big and big == null:
			big = b
	check(small != null and big != null, "houses and walls are breakable")
	var house: Node3D = small._model
	var at: Vector3 = small.nearest(house.global_position + Vector3(0, 1, 30))
	for i in 12:
		var before: int = small._hits_left
		Breakable.smash_near(get_tree(), at, 1.0, at + Vector3(0, 0, 5))
		Breakable.smash_near(get_tree(), at, 1.0, at + Vector3(0, 0, 5))  # same moment: counts once
		if i == 1:
			check(small._hits_left == before - 1, "two blows at once (a gallop, a dash) count as one")
		await _frames(20)  # past Breakable.HIT_GAP_MS
		if not is_instance_valid(small) or (small._chunks.is_empty() and small._body != null):
			break
		at = small.nearest(at)  # once it's in pieces, the next blow lands on the nearest one
	await _frames(2)
	check(not is_instance_valid(house) and (not is_instance_valid(small) or small._chunks.is_empty()), "a small building comes down after a few blows")
	var spot: Vector3 = big.nearest(big._model.global_position + Vector3(0, 1, 60))
	Breakable.smash_near(get_tree(), spot, 1.4, spot + Vector3(0, 0, 5))
	await _frames(2)
	var left: int = big._chunks.size()
	check(left > 4 and is_instance_valid(big._body), "a big one loses only a chunk (%d pieces left)" % left)
	var hole := PhysicsRayQueryParameters3D.create(spot + (spot - big._body.global_position).normalized() * 0.0 + Vector3.UP * 0.2, spot + Vector3.UP * 0.21, 0b001)
	Breakable.smash_near(get_tree(), spot, 1.4, spot + Vector3(0, 0, 5))
	await _frames(2)
	check(big._chunks.size() <= left, "and more with each blow")
	# Towers: some climbed the other way, some hollow, with a way in.
	var kinds := {}
	for sp in v.loot.spots.filter(func(x): return x.kind == "tower"):
		kinds[sp.variant] = true
	check(kinds.size() == 3, "plain, mirrored and hollow towers (%s)" % [kinds.keys()])
	var hollow: Dictionary = v.loot.spots.filter(func(x): return x.kind == "tower" and x.variant == "hollow")[0]
	var space := v.get_world_3d().direct_space_state
	var door_out := LootSpots.tower_point(hollow, 0.0, 9.0, 1.2)
	var inside := LootSpots.tower_point(hollow, 0.0, 0.5, 1.2)
	check(space.intersect_ray(PhysicsRayQueryParameters3D.create(door_out, inside, 0b001)).is_empty(), "a hollow tower's door is open")
	var steps_ok := true
	for k in LootSpots.INSIDE.size():
		var step: Array = LootSpots.INSIDE[k]
		var top := LootSpots.tower_point(hollow, step[0], step[1], step[2])
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(top + Vector3.UP * 0.6, top + Vector3.DOWN * 0.4, 0b001))
		steps_ok = steps_ok and hit and absf(hit.position.y - top.y) < 0.2
		if k > 0:
			var rise: float = float(step[2]) - float(LootSpots.INSIDE[k - 1][2])
			steps_ok = steps_ok and rise < 1.1
	check(steps_ok, "and steps inside, each an easy hop up")
	var last: Array = LootSpots.INSIDE[-1]
	var hatch_from := LootSpots.tower_point(hollow, last[0], last[1], last[2] + 0.2)
	check(space.intersect_ray(PhysicsRayQueryParameters3D.create(hatch_from, hatch_from + Vector3.UP * 3.0, 0b001)).is_empty(), "up through a hatch to the roof")
	for k in range(1, LootSpots.ROUTE.size()):
		if k != LootSpots.GAP:
			check(float(LootSpots.ROUTE[k][2]) - float(LootSpots.ROUTE[k - 1][2]) <= 1.0, "outside steps are about 1 m up (%d)" % k)
	get_tree().paused = false


## A scripted player really climbs a hollow tower: hop from each inside step to the next, then out the hatch.
func test_hollow_tower_climb() -> void:
	var v: Valley = await _valley(80)
	var p := v.player
	var hollow: Dictionary = v.loot.spots.filter(func(x): return x.kind == "tower" and x.variant == "hollow")[0]
	var s := ScriptedInput.new()
	p.input_source = s
	var steps: Array = LootSpots.INSIDE
	var first: Array = steps[0]
	p.global_position = LootSpots.tower_point(hollow, first[0], first[1], first[2] + 0.3)
	p.velocity = Vector3.ZERO
	await _frames(30)
	var reached := 0
	for hop in 40:  # hop to whichever step is next above you, like a player would
		var k := -1
		for n in steps.size():
			if LootSpots.tower_point(hollow, steps[n][0], steps[n][1], steps[n][2]).y > p.global_position.y + 0.3:
				k = n
				break
		if k < 0:
			break
		var st: Array = steps[k]
		var top := LootSpots.tower_point(hollow, st[0], st[1], st[2])
		s.press("jump")
		for f in 80:  # steer at the step, and stop once over it
			var d := top - p.global_position
			s.aim_yaw = atan2(-d.x, -d.z)
			if Vector2(d.x, d.z).length() > 0.25:
				s.hold({"move": Vector2(0, 0.6)}, 1)
			await _frames(1)
			get_tree().paused = false  # no menu stops the climb
		await _frames(15)
		for n in steps.size():
			if p.is_on_floor() and p.global_position.y > LootSpots.tower_point(hollow, steps[n][0], steps[n][1], steps[n][2]).y - 0.35:
				reached = maxi(reached, n)
	check(reached == steps.size() - 1, "a player hops up every step inside a hollow tower (reached %d of %d)" % [reached, steps.size() - 1])
	s.press("jump")
	var highest := p.global_position.y
	for f in 70:
		await _frames(1)
		highest = maxf(highest, p.global_position.y)
	check(highest > hollow.base.y + LootSpots.ROOF_Y, "and jumps out through the hatch above the roof (%.1f m up)" % (highest - hollow.base.y))


func test_wall_occluders() -> void:
	check(ProjectSettings.get_setting("rendering/occlusion_culling/use_occlusion_culling"), "occlusion culling is on")
	for model in ["human_wall", "human_tower", "landmark_castle"]:
		var n: Node3D = (load(ValleyWorld.VILLAGE + model + ".glb") as PackedScene).instantiate()
		_arena.add_child(n)
		ValleyWorld.occlude(n)
		var occ: Array = n.find_children("*", "OccluderInstance3D", true, false)
		var tris := 0
		for o: OccluderInstance3D in occ:
			tris += (o.occluder as ArrayOccluder3D).indices.size() / 3
		check(not occ.is_empty() and tris >= 12, "%s gets an occluder from its own mesh (%d triangles)" % [model, tris])
		n.queue_free()
	# The Old Towers wear the stone picture (2026-11-17), tiled in world space.
	var tower: Node3D = (load(ValleyWorld.VILLAGE + "tower_meadow.glb") as PackedScene).instantiate()
	ValleyWorld.stone(tower)
	var mat := (tower.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh.surface_get_material(0) as BaseMaterial3D
	check(mat != null and mat.albedo_texture == ValleyWorld.STONE_TEXTURE and mat.uv1_triplanar, "an Old Tower wears the stone picture")
	tower.free()


func test_wave_and_godly_gift_flow() -> void:
	# Replace the test arena with one that starts like a real run. Arena update: the endless fight
	# starts its waves on request (auto_start off, as in tests_arena) and has no godly gift offers.
	_arena.queue_free()
	await _frames(1)
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	_arena.run_seed = 99
	add_child(_arena)
	await _frames(2)
	var hud: Hud = _arena.hud
	check(not hud.is_choosing(), "an endless fight opens with no godly_gift choice")
	_arena._continue_waves()
	await _frames(40)
	var first_wave: int = EndlessArena.wave_units(0).size()
	check(_arena.waves.wave == 0 and _arena.waves.alive() == mini(EndlessArena.ON_FIELD, first_wave) and _arena.waves.alive() + _arena.waves.reserve.size() == first_wave,
		"wave 1's %d walk in %d at a time (%d in, %d waiting)" % [first_wave, EndlessArena.ON_FIELD, _arena.waves.alive(), _arena.waves.reserve.size()])
	for i in 6:  # kill whoever's in, and the next ones as they come (as tests_arena does)
		for e in get_tree().get_nodes_in_group("enemies"):
			Combat.deal(e, DamageInfo.make(9999.0, "Physical", DamageInfo.Kind.GODLY_GIFT, _arena.player))
		await _frames(30)
	await _frames(int(GameData.tuning.wave_gap * 60.0) + 40)
	check(_arena.waves.wave == 1 and not hud.is_choosing(), "clearing the wave brings the next one, with no offer")


func test_kiln_heart_on_burning_kill() -> void:
	var p: Player = _arena.player
	p.godly_gifts.add_godly_gift("forge_kiln_heart")
	var e: Enemy = _cluster(1)[0]
	Combat.apply_status(e, "fire", 1, p)
	Combat.deal(e, DamageInfo.make(999.0, "Physical", DamageInfo.Kind.LIGHT, p))
	check(p.stats.get_stat("damage_pct") >= 10.0, "killing a burning enemy grants Kiln Heart's +10%% damage (got %.0f)" % p.stats.get_stat("damage_pct"))


func _horizontal_speed() -> float:
	var v: Vector3 = _arena.player.velocity
	return Vector2(v.x, v.z).length()


# ---------------------------------------------------------------- architecture

func _fresh_run(seed_value := 777, length := 1.0) -> RunState:
	return Run.start_valley("dwarf", "forge_god", seed_value, length)


func test_valley_generation() -> void:
	var a := _fresh_run(42).to_dict()
	var b := _fresh_run(42).to_dict()
	check(JSON.stringify(a) == JSON.stringify(b), "same seed gives the same valley")
	var s := _fresh_run(42)
	check(s.tribes.size() == ValleyGenerator.FULL_TRIBES, "full run places %d tribes (got %d)" % [ValleyGenerator.FULL_TRIBES, s.tribes.size()])
	check(not s.tribes.has("dwarf"), "the player's race isn't a rival tribe")
	check(s.tribes[s.evil.race].status == "corrupted", "one tribe is corrupted by Count Fuckula")
	check(s.evil.captive_god != "" and not s.evil.captive_god in s.wild_gods, "its patron god is the captive")
	check(s.encounters.has("final_battle"), "the final battle is placed")
	# Count Fuckula's tribe is his horde of monsters and skeletons (user, 2026-10-30).
	check(s.evil.race == EvilTribe.HORDE and not GameData.rows("races").any(func(r): return s.tribes.has(r.race_id) and s.tribes[r.race_id].god == s.evil.captive_god),
		"Count Fuckula's tribe is the horde; his captive god is no tribe's")
	var final_plan := EncounterSystem.plan(s, "final_battle")
	var horde_units: Array = EncounterSystem.army_rows(EvilTribe.HORDE).map(func(u): return u.unit_id)
	var outsiders: Array = []
	for wave in final_plan.waves:
		for token in wave:
			if not str(token).get_slice("@", 0) in horde_units:
				outsiders.append(token)
	check(final_plan.boss == EvilTribe.HORDE_BOSS and outsiders.is_empty() and horde_units.size() >= 6,
		"the final battle is the horde's (%d kinds), ending with the Evil Dragon (%s)" % [horde_units.size(), outsiders])
	var regions_used := {}
	for race in s.tribes:
		regions_used[s.tribes[race].region] = true
	check(regions_used.size() == s.tribes.size(), "every tribe has its own region")
	var short := _fresh_run(42, 0.34)
	var tribeless: Array = short.regions.keys().filter(func(r): return short.regions[r].tribe == "")
	check(short.tribes.size() == s.tribes.size() and tribeless.is_empty(), "every region has a tribe, short runs too (user, 2026-10-29)")


func test_evil_tribe_clock() -> void:
	var s := _fresh_run(9)
	var interval := EvilTribe.interval(s)
	check(is_equal_approx(interval, 12.0 * 60.0 * GameData.tuning.evil_push_scale), "full run pushes every 12 x %.2f minutes" % GameData.tuning.evil_push_scale)
	var r := EvilTribe.tick(s, interval + 1.0)
	check(r.event in ["attack", "fell"], "the evil tribe pushes when the clock runs out (got %s)" % r.event)
	if r.event == "attack":
		EvilTribe.resolve_defense(s, true)
		check(not s.regions[r.region].corrupted, "winning Border Defense saves the region")
		r = EvilTribe.tick(s, interval + 1.0)
		if r.event == "attack":
			check(float(s.evil.pending.time_left) >= 299.0, "you get 5 minutes to reach the village under attack")
			EvilTribe.tick(s, GameData.tuning.border_defense_seconds + 1.0)
			check(s.regions[r.region].corrupted, "an unanswered attack takes the region")
	check(not s.regions[s.flags.home_region].corrupted, "the home region is never attacked")


func test_diplomacy() -> void:
	var s := _fresh_run(5)
	var race: String = s.tribes.keys().filter(func(r): return s.tribes[r].status == "neutral")[0]
	Diplomacy.change_reputation(s, race, 35)
	check(s.tribes[race].status == "friendly", "35 reputation = friendly")
	Diplomacy.change_reputation(s, race, 40)
	check(s.tribes[race].status == "allied" and race in Diplomacy.allies(s), "75 reputation = allied, joins the final battle")
	check(not s.encounters.keys().any(func(id): return id.begins_with("ct_")), "no tribe can be conquered (user, 2026-11-16)")


func test_encounters() -> void:
	var s := _fresh_run(11)
	var mission: String = s.encounters.keys().filter(func(id): return id.begins_with("tm_"))[0]
	var plan := EncounterSystem.plan(s, mission)
	check(plan.has("waves") and plan.waves.size() >= 1 and plan.waves[0].size() >= 1, "a mission makes a spawn plan")
	check(JSON.stringify(plan) == JSON.stringify(EncounterSystem.plan(s, mission)), "plans are deterministic")
	var race: String = s.encounters[mission].race
	var god := EncounterSystem.finish(s, mission, true)
	check(god == s.tribes[race].god and god in s.gods_met, "finishing a tribe mission reveals its god")
	check(s.tribes[race].reputation >= 40, "and raises reputation")


func test_level_ups() -> void:
	var s := _fresh_run(3)
	var p: Player = _arena.player
	var ups := LevelSystem.add_xp(s, LevelSystem.xp_to_next(1) + LevelSystem.xp_to_next(2), p.stats)
	check(ups == 2 and s.level == 3, "enough XP gives two level-ups")
	var offer := LevelSystem.make_offer(s)
	check(offer.size() == 3, "a level-up offers 3 upgrades")
	var hp_before := p.health.max_hp
	LevelSystem.pick(s, "vitality", p.stats)
	check(p.health.max_hp > hp_before, "Vitality raises max health (%.0f -> %.0f)" % [hp_before, p.health.max_hp])


## Shrines (user, 2026-11-19): level-ups wait for a rest; resting heals, refills potions, offers
## them and is where you wake after falling. Healing comes from potions, food and godly gifts.
func test_shrines_and_healing() -> void:
	var t: CombatTuning = GameData.tuning
	# The arena heals 4% a second out of fights after a short pause (arena tuning; the valley had 0).
	check(t.rest_regen_pct == 4.0, "healing out of fights after a pause (%.1f%%/s)" % t.rest_regen_pct)
	check(LevelSystem.xp_to_next(10) > 900, "later levels take longer (level 10 needs %d XP)" % LevelSystem.xp_to_next(10))
	for god in GameData.rows("gods"):
		# The arena's desert god has no healing gift (arena godly gift sheet).
		if not god.god_id in GameData.SHELVED_GODS and god.god_id != "desert_god":
			check(GameData.rows("godly_gifts").any(func(g): return g.god_id == god.god_id and g.effect_type == "Heal"),
				"%s offers a healing godly gift" % god.god_id)
	var v: Valley = await _valley(93)
	var p: Player = v.player
	check(v.shrines.spots.size() >= 3, "shrines stand across the valley (%d)" % v.shrines.spots.size())
	check(v.shrines.spots.any(func(sp): return sp.id == v.home_region()), "one of them at your camp")
	v.give_xp(LevelSystem.xp_to_next(Run.state.level) + 1)
	await _frames(1)
	check(Run.state.pending_level_ups >= 1 and not v.hud.is_choosing() and not get_tree().paused, "a level-up doesn't stop the game")
	p.health.hp = p.health.max_hp * 0.5
	Run.state.potions = 1
	v.drink_potion()
	check(Run.state.potions == 0 and p.health.hp > p.health.max_hp * 0.5, "H drinks a potion and heals")
	p.health.hp = p.health.max_hp * 0.5
	var food := FoodPickup.drop(v, p.global_position)
	await _frames(3)
	check(not is_instance_valid(food) and p.health.hp > p.health.max_hp * 0.5, "walking over food eats it and heals")
	p.health.hp = 1.0
	var spot: Dictionary = v.shrines.spots.back()
	p.global_position = spot.pos + Vector3.UP
	check(v.shrines.interact(), "F at a shrine rests")
	await _frames(1)
	check(p.health.hp == p.health.max_hp and Run.state.potions == t.potion_max, "resting heals fully and refills potions")
	check(v.hud.is_choosing() and v.hud._offer_kind == "level", "and offers the level-ups you earned")
	while v.hud.is_choosing():
		v.hud._pick(0)
		await _frames(2)
	check(Run.state.pending_level_ups == 0 and not v.resting, "until none are left")
	check(v.wake_at_shrine() and Vector3(Run.state.player_pos[0], Run.state.player_pos[1], Run.state.player_pos[2]).distance_to(spot.pos) < 5.0 		and Run.state.hp < 0.0 and Run.active, "falling wakes you at the last shrine you rested at, the run goes on")


func test_save_round_trip() -> void:
	var s := _fresh_run(8)
	s.supplies = 77
	s.godly_gifts = [{"id": "forge_tempered", "rank": 2}]
	var back := RunState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	check(back.supplies == 77 and back.seed == 8 and back.tribes.size() == s.tribes.size(), "run state survives JSON")
	# Compare after one JSON pass each (JSON stores every number as a float).
	var once := func(d): return JSON.stringify(JSON.parse_string(JSON.stringify(d)))
	check(once.call(back.to_dict()) == once.call(s.to_dict()), "round trip keeps every value")


func test_meta_unlocks() -> void:
	var saved: Dictionary = Meta.data.duplicate(true)
	var s := _fresh_run(6)
	s.gods_met.append("chaos_god")
	var unlocked := Meta.record_run(s, true)
	var ids: Array = unlocked.map(func(u): return u.id)
	check(Meta.is_unlocked("gods", "chaos_god"), "meeting a god unlocks it")
	check(Meta.is_unlocked("gods", s.evil.captive_god) or s.evil.captive_god == "", "winning frees the captive god")
	check(GameData.rows("races").all(func(r): return Meta.is_unlocked("races", r.race_id)), "every race is available from the start")
	Meta.data = saved


func test_save_resume_keeps_build() -> void:
	var s := _fresh_run(21)
	var p: Player = _arena.player
	p.apply_run_state(s)
	p.godly_gifts.add_godly_gift("forge_searing_strikes")
	p.godly_gifts.add_godly_gift("forge_tempered")
	p.godly_gifts.add_godly_gift("forge_tempered")
	p.health.hp = 123.0
	Run.player = p
	Run.checkpoint("test")
	var next_roll := RunRng.randf_range(0.0, 1.0)
	check(Run.resume(), "the saved run loads")
	check(SaveSystem.has_run(), "and stays on disk, so a crash right after loading loses nothing")
	check(Run.state.godly_gifts.size() == 2 and Run.state.godly_gifts[1].rank == 2, "godly_gifts and ranks survive the save")
	check(is_equal_approx(Run.state.hp, 123.0), "health survives the save")
	check(is_equal_approx(RunRng.randf_range(0.0, 1.0), next_roll), "the dice continue where they were, not from the start")
	p.apply_run_state(Run.state)
	check(p.godly_gifts.rank_of("forge_tempered") == 2 and is_equal_approx(p.health.hp, 123.0), "the player rebuilds from the save")
	Run.state.weapon_id = "a_weapon_taken_off_the_sheet"
	Run.checkpoint("test")
	check(Run.resume() and not GameData.weapon(Run.state.weapon_id).is_empty(), "an old save whose weapon left the sheet gets one of the race's weapons")
	Run.player = null


func test_clock_pauses_in_fights() -> void:
	var s := _fresh_run(22)
	var before: float = s.evil.next_push_in
	Run.in_fight = true
	Run.tick(30.0)
	check(is_equal_approx(s.evil.next_push_in, before), "the evil clock waits during fights")
	Run.in_fight = false
	Run.tick(30.0)
	check(is_equal_approx(s.evil.next_push_in, before - 30.0), "and runs in the valley")


func test_end_to_end_run() -> void:
	var s := _fresh_run(23, 0.34)
	check(s.tribes.size() == ValleyGenerator.FULL_TRIBES, "a short run has a tribe in every region but yours")
	var offered := []
	var on_offer := func(g): offered.append(g)
	Run.god_offered.connect(on_offer)
	var rival: String = s.tribes.keys().filter(func(r): return s.tribes[r].status != "corrupted")[0]
	Run.finish_encounter("tm_" + rival, true)
	check(offered.size() == 1 and offered[0] == s.tribes[rival].god, "a tribe mission reveals its god")
	# Let the evil tribe push until it attacks the rival.
	var attack := {}
	for i in 10:
		var r := EvilTribe.tick(s, EvilTribe.interval(s) + 1.0)
		if r.event == "attack":
			attack = r
			break
	if not attack.is_empty():
		var border := "border_" + str(attack.region)
		check(s.encounters.has(border) and s.encounters[border].state == "available", "a border attack creates a Border Defense encounter")
		Run.finish_encounter(border, true)
		check(not s.regions[attack.region].corrupted, "holding the line saves the region")
	Run.finish_encounter("final_battle", true)
	check(not Run.active and Run.last_result.get("victory", false), "winning the final battle ends the run as a victory")
	Run.god_offered.disconnect(on_offer)


func test_arena_plays_an_encounter() -> void:
	_arena.queue_free()
	await _frames(1)
	var s := _fresh_run(24, 0.34)
	var rival: String = s.tribes.keys().filter(func(r): return s.tribes[r].status != "corrupted")[0]
	var id := "tm_" + rival
	Flow.pending_encounter = id
	_arena = ARENA.instantiate()
	add_child(_arena)
	await _frames(2)
	await _until_on_floor()
	check(_arena.encounter_id == id, "the arena runs the run's encounter")
	_arena.player.god_mode = true
	for i in 3000:  # fights are crowds of weak minions now (2026-11-18): reinforcements take a while to all arrive
		for e in get_tree().get_nodes_in_group("enemies"):
			Combat.deal(e, DamageInfo.make(9999.0, "Physical", DamageInfo.Kind.GODLY_GIFT, _arena.player))
		await get_tree().physics_frame
		if _arena.hud.is_choosing():
			if _arena.hud._offer_kind == "god":
				break
			_arena.hud._pick(0)  # take level-ups as they come
	check(s.encounters[id].state == "done", "clearing every wave finishes the encounter")
	check(_arena.hud.is_choosing() and _arena.hud._offer_kind == "god", "its god appears with godly gifts")
	_arena.hud._pick(0)
	check(s.god_id != "forge_god" or s.godly_gifts.size() > 0, "the choice is applied to the run")
	Flow.pending_encounter = ""


func test_valley_terrain() -> void:
	var s := _fresh_run(51, 0.34)
	var a := ValleyTerrain.new(51)
	var b := ValleyTerrain.new(51)
	check(is_equal_approx(a.height(37.0, -81.0), b.height(37.0, -81.0)), "the same seed gives the same valley")
	var wrong := 0
	for r in GameData.rows("valley_regions"):
		var c := ValleyTerrain.region_center(r.region_id)
		if a.region_at(c.x, c.y) != r.region_id:
			wrong += 1
	check(wrong == 0, "every region center lies in its own region")
	var lake: Dictionary = a.lakes[0]
	var radii: Array = range(16).map(func(k): return ValleyTerrain.shore_radius(lake, TAU * k / 16.0))
	check(radii.max() - radii.min() > lake.radius * 0.08, "lake shores are irregular, not circles (%.0f-%.0f m)" % [radii.min(), radii.max()])
	check(not is_equal_approx(ValleyTerrain.new(52).rivers[0].c[100], a.rivers[0].c[100]), "rivers take a different course each run")
	var home := ValleyTerrain.region_center(s.flags.home_region)
	var evil := ValleyTerrain.region_center(s.evil.territories[0])
	check(s.flags.home_region == GameData.text(GameData.race("dwarf"), "home_region"), "a dwarf's camp is in the dwarves' home region (%s)" % s.flags.home_region)
	check(home.distance_to(evil) > 3000.0, "Count Fuckula starts at the other end of the valley (%.0f m)" % home.distance_to(evil))
	check(home.y > 1000.0 and evil.y < -1000.0, "you start in the south, Count Fuckula holds the north (north is -z)")
	check(ValleyTerrain.shape_q(0.0, 2270.0) < 1.0 and ValleyTerrain.shape_q(1130.0, 0.0) < 1.0 and ValleyTerrain.shape_q(0.0, 2400.0) > 1.0, "the valley is about 2.3 km wide and 4.6 km long (30% more area than 2 x 4 km)")
	ValleyTerrain.assign_slots(s)
	var spots := {}
	var bumpy := 0
	for id in s.encounters:
		var key := "%s:%d" % [s.encounters[id].region, s.encounters[id].slot]
		spots[key] = true
		var p := ValleyTerrain.site_point(s, id)
		if absf(a.height(p.x, p.y) - a.height(p.x + 8.0, p.y)) > 0.05:
			bumpy += 1
		if ValleyTerrain.shape_q(p.x, p.y) > ValleyTerrain.SAFE_Q + 0.01:
			bumpy += 1
	check(spots.size() == s.encounters.size(), "every encounter has its own spot")
	check(bumpy == 0, "encounter spots are flat and inside the valley")
	# River banks: from the water's edge, the ground rises gently.
	var steepest := 0.0
	for i in a.rivers.size():
		var river: Dictionary = a.rivers[i]
		if river.branch:
			continue
		for along in ([-600.0, -240.0, 120.0, 480.0] if river.axis == "x" else [-1200.0, -400.0, 400.0, 1200.0]):
			var c := a.river_center(i, along)
			# Walk out across the river (z for rivers that cross the valley, x for the main river).
			var at := func(d: float) -> float: return a.height(along, c + d) if river.axis == "x" else a.height(c + d, along)
			for side in [-1.0, 1.0]:
				var d := 2.0
				while d < 300.0 and at.call(side * d) < ValleyTerrain.WATER_Y:
					d += 1.0
				steepest = maxf(steepest, (at.call(side * (d + 12.0)) - at.call(side * d)) / 12.0)
	check(steepest < 0.6, "river banks are gentle enough to walk out of the water (steepest %.0f degrees)" % rad_to_deg(atan(steepest)))


func test_battle_sizing() -> void:
	var s := _fresh_run(55, 0.34)
	var t: CombatTuning = GameData.tuning
	var rival: String = s.tribes.keys().filter(func(r): return s.tribes[r].status != "corrupted" and s.encounters["tm_" + r].def == "tm_raid_defense" and not s.encounters["tm_" + r].get("siege", false))[0]
	var plan := EncounterSystem.plan(s, "tm_" + rival, 4)
	check(is_equal_approx(plan.budget, (t.battle_player_dps + t.battle_ally_dps * pow(4, t.battle_ally_scaling)) * 90.0), "befriending a tribe is a 1.5-minute raid: (your damage + 4 warriors') x 90 s of enemy health")
	check(plan.waves.size() == t.wave_count, "battles come in %d waves (got %d)" % [t.wave_count, plan.waves.size()])
	var sizes: Array = plan.waves.map(func(w): return w.size())
	check(sizes[0] >= t.first_wave_min and sizes[0] <= t.first_wave_max, "the first wave has %d-%d enemies (got %d)" % [t.first_wave_min, t.first_wave_max, sizes[0]])
	check(sizes[1] == roundi(sizes[0] * t.wave_growth) and sizes[2] == roundi(sizes[0] * t.wave_growth * t.wave_growth), "each wave is 1.5x the one before: %s" % str(sizes))
	check(plan.boss != "" and not GameData.unit(plan.boss.get_slice("@", 0)).is_empty(), "a mini boss ends the fight (%s)" % plan.boss)
	# Reinforcements (2026-11-10): a long fight holds its target length with more enemies, not tougher ones.
	var final_plan := EncounterSystem.plan(s, "final_battle", 10)
	check(final_plan.reserve.size() > plan.reserve.size() and final_plan.reserve.size() > 50, "the final battle brings reinforcements (%d)" % final_plan.reserve.size())
	var field: Array = _arena._one_battle(final_plan.waves, final_plan.reserve)
	check(field[0].size() == t.battle_size and _arena.waves.reserve.size() > 0, "%d on the field at once, the rest join as they fall" % t.battle_size)
	_arena.waves.reserve = []
	_arena.waves.health_mult = 1.0
	var more := EncounterSystem.plan(s, "tm_" + rival, 10)
	check(not more.has("health_mult") and more.waves[0].size() + more.reserve.size() >= plan.waves[0].size() + plan.reserve.size(),
		"more defenders on your side: more enemies, never tougher ones")
	s.level = 6
	check(EncounterSystem.plan(s, "tm_" + rival, 4).budget > plan.budget, "a stronger you means more enemies")
	var dueler: String = s.tribes.keys().filter(func(r): return s.encounters.get("tm_" + r, {}).get("def", "") == "ct_champion_duel")[0]
	var champ := EncounterSystem.plan(s, "tm_" + dueler, 4)
	check(champ.leader == "champ_" + dueler and champ.boss == champ.leader and not GameData.unit(champ.leader).is_empty(), "a champion's challenge ends with the champion")
	check(champ.waves.all(func(w): return w.all(func(id): return GameData.text(GameData.unit(id), "race_id") == dueler)), "a tribe's warriors are all of that race")
	# Fights not tied to a tribe are barbarians, just barbarians (user, 2026-11-08).
	for i in 6:
		s.encounters["probe_%d" % i] = {"def": "tm_clear_camp", "region": s.flags.home_region, "state": "available", "race": "", "god": ""}
		var p := EncounterSystem.plan(s, "probe_%d" % i, 0)
		var units: Array = []
		for w in p.waves:
			units.append_array(w)
		check(p.party == "bandits" and units.all(func(id): return id in EncounterSystem.BARBARIANS or id == EncounterSystem.BANDIT_BOSS),
			"a raiding party is barbarians only (%s)" % str(units.slice(0, 4)))
		s.encounters.erase("probe_%d" % i)


func _valley(seed_value: int, raided := false) -> Valley:
	_arena.queue_free()
	await _frames(1)
	Run.in_fight = false
	_fresh_run(seed_value, 0.34)
	if not raided:
		Run.state.encounters["first_fight"]["state"] = "expired"  # most tests start after the opening raid
	_arena = VALLEY.instantiate()
	add_child(_arena)
	_arena.wilds.discovering = false
	await _frames(2)
	await _until_on_floor()
	return _arena


## Kills every hostile unit in the fight each frame until a god offer appears (or `frames` pass).
func _win_fight(v: Valley, frames := 6000) -> void:
	for i in frames:
		for e in v.waves.members.duplicate():
			if is_instance_valid(e) and not e.is_dead():
				Combat.deal(e, DamageInfo.make(99999.0, "Physical", DamageInfo.Kind.GODLY_GIFT, v.player))
		await get_tree().physics_frame
		if v.hud.is_choosing() and v.hud._offer_kind == "god":
			return
		if v.hud.is_choosing():
			v.hud._pick(0)


var _ally_damage := 0.0


func _count_ally_damage(target: Node, info: DamageInfo, dealt: float) -> void:
	if target.get("team") == Enemy.Team.HOSTILE and info.source != null and is_instance_valid(info.source) and info.source.get("team") == Enemy.Team.FRIENDLY:
		_ally_damage += dealt


func test_valley_befriend_battle() -> void:
	var v: Valley = await _valley(52)
	var s: RunState = Run.state
	var home := ValleyTerrain.region_center(s.flags.home_region)
	check(Vector2(v.player.global_position.x, v.player.global_position.z).distance_to(home) < 20.0 and v.player.is_on_floor(), "you start on the ground at your tribe's camp")
	check(v.villages.size() == s.tribes.size() + 1, "every tribe (and you) has a village")
	var evil: Village = v.villages[s.evil.race]
	check(not evil.guards.is_empty() and evil.guards.all(func(g): return g.team == Enemy.Team.HOSTILE and g.aggro_radius > 0.0), "Count Fuckula's village is guarded by sentries")
	var rival: String = s.tribes.keys().filter(func(r): return s.tribes[r].status != "corrupted" and s.encounters["tm_" + r].def == "tm_raid_defense" and not s.encounters["tm_" + r].get("siege", false))[0]
	var village: Village = v.villages[rival]
	check(not village.villagers.is_empty() and village.guards.all(func(g): return g.team == Enemy.Team.NEUTRAL), "a tribe's village has villagers and warriors on guard")
	var before: float = s.evil.next_push_in
	await _frames(40)
	check(s.evil.next_push_in < before, "Count Fuckula's clock runs while you explore")
	# Playtest 2026-10-29: a leap left the player inside the ground. The safety net pops you back up.
	var spot: Vector3 = v.player.global_position
	v.player.global_position.y = v.terrain.height(spot.x, spot.z) - 4.0
	await _frames(3)
	check(v.player.global_position.y > v.terrain.height(spot.x, spot.z) - 0.6, "you can never stay stuck under the ground")
	# A villager walking into a house side-steps instead of pushing forever.
	var walker: Enemy = village.villagers[0]
	walker._check_stuck(walker.global_position, Vector3(2, 0, 0), 0.6)
	check(walker._detour_time > 0.0 and walker._detour.length() > 0.9, "a blocked villager side-steps around the obstacle")
	v.player.global_position = spot
	await _frames(2)
	v.player.global_position = village.global_position + Vector3(0, 2, Valley.MEET_RANGE - 8.0)
	await _frames(40)
	check(not v.hud.is_choosing() and Run.in_fight and s.encounters["tm_" + rival].state == "active", "walking into a new tribe's village, a raid is already on: no menu")
	check(v.helpers.is_empty() and village.guards.all(func(g): return g.team == Enemy.Team.FRIENDLY), "no warriors of yours come; the village's own guards defend it with you")
	v.player.god_mode = true
	_ally_damage = 0.0
	Combat.hit_landed.connect(_count_ally_damage)
	await _frames(600)
	Combat.hit_landed.disconnect(_count_ally_damage)
	check(_ally_damage > 0.0, "the village guards damage the raiders (%.0f)" % _ally_damage)
	await _win_fight(v)
	check(s.encounters["tm_" + rival].state == "done" and v.hud._offer_kind == "god", "winning the defense reveals their god")
	v.hud._pick(0)
	await _frames(2)
	check(s.tribes[rival].status == "allied", "they become your allies")
	check(not Run.in_fight and v.helpers.is_empty(), "afterwards your warriors head home")
	check(s.xp > 0 or s.level > 1, "kills by anyone on your side give you XP")
	check(s.player_pos.size() == 3, "your position is saved for resuming")
	var old := s.to_dict()
	old.erase("player_pos")
	old["version"] = 3
	check(RunState.from_dict(old).player_pos.is_empty(), "older saves start at the camp")


func test_tribe_welcomes() -> void:
	# Playtest 2026-11-09: a run was nine raids in a row. Tribes win you over four ways now (2026-11-16).
	var s := _fresh_run(61, 0.34)
	var tms: Array = s.encounters.keys().filter(func(id): return id.begins_with("tm_"))
	var defs: Array = tms.map(func(id): return "siege" if s.encounters[id].get("siege", false) else s.encounters[id].def)
	for d in ValleyGenerator.WELCOMES:
		check(defs.count(d) >= defs.size() / 4, "about a quarter of the tribes: %s (%d of %d)" % [d, defs.count(d), defs.size()])
	var raided: Array = tms.filter(func(id): return s.encounters[id].def == "tm_raid_defense")
	check(raided.all(func(id): return s.encounters[id].get("source", "") in ValleyGenerator.ATTACKERS), "every raid and siege has its attackers: bandits, monsters or the Count's army")
	for src in ValleyGenerator.ATTACKERS:  # each kind of attacker makes a fight
		s.encounters[raided[0]]["source"] = src
		var kind: String = EncounterSystem.plan(s, raided[0], 4).party
		check(kind == {"Barbarians": "bandits", "Beasts": "beasts", "Evil tribe": "race:" + EvilTribe.HORDE}[src], "%s attack: %s" % [src, kind])
	var fallen: String = s.tribes.keys().filter(func(r): return s.encounters.get("tm_" + r, {}).get("def", "") == "tm_clear_camp")[0]
	EvilTribe.fall(s, s.tribes[fallen].region)
	check(s.encounters["tm_" + fallen].state == "expired", "the Count takes a tribe's region: the camp they asked you to clear is gone (no gift from a fallen tribe)")
	var v: Valley = await _valley(61)
	s = Run.state
	var by := func(def: String) -> String:
		return s.tribes.keys().filter(func(r): return s.encounters.get("tm_" + r, {}).get("def", "") == def and v.villages.has(r))[0]
	var camp_tribe: String = by.call("tm_clear_camp")
	v.meet(camp_tribe)
	check(not Run.in_fight and s.encounters["tm_" + camp_tribe].asked and not v.can_meet(camp_tribe), "a tribe that asks for help: no fight at the village, and it asks once")
	check(v.sites.has("tm_" + camp_tribe), "the camp they want cleared is out in the valley")
	var duel_tribe: String = by.call("ct_champion_duel")
	v.player.god_mode = true
	v.meet(duel_tribe)
	check(Run.in_fight and v.encounter_id == "tm_" + duel_tribe, "a tribe whose champion challenges you: the fight starts at the village")
	check(v.villages[duel_tribe].guards.all(func(g): return not is_instance_valid(g) or g.team == Enemy.Team.NEUTRAL), "their guards watch, they don't join in")
	await _win_fight(v)
	if v.hud.is_choosing():
		v.hud._pick(0)
	await _frames(2)
	check(s.tribes[duel_tribe].status == "allied", "beat their champion and the tribe joins you")
	# A siege: time to get ready, then the attack comes from outside the far gate.
	var siege_tribe: String = s.tribes.keys().filter(func(r): return s.encounters.get("tm_" + r, {}).get("siege", false) and v.villages.has(r) and s.encounters["tm_" + r].state == "available")[0]
	var town: Village = v.villages[siege_tribe]
	v.player.global_position = town.global_position + Vector3(0, 2, 30)
	v.meet(siege_tribe)
	check(not Run.in_fight and v._siege_race == siege_tribe and v._siege_left > 30.0, "a siege: you get time to get ready")
	await _frames(40)
	check(not Run.in_fight and v._siege_race == siege_tribe, "the tribe isn't met again while it waits")
	v._siege_left = 0.01
	await _frames(int((GameData.tuning.time_between_waves + 1.0) * 60))
	check(Run.in_fight and v.encounter_id == "tm_" + siege_tribe, "then the attack comes")
	var outside: Array = v.waves.members.filter(func(e): return is_instance_valid(e) and e.global_position.distance_to(town.global_position) > ValleyWorld.GATE_RING)
	check(not outside.is_empty() and v.waves.center.distance_to(v.player.global_position) > town.global_position.distance_to(v.player.global_position),
		"from outside the gate on the far side (%d of %d outside the walls)" % [outside.size(), v.waves.members.size()])
	await _win_fight(v)
	if v.hud.is_choosing():
		v.hud._pick(0)
	await _frames(2)
	check(s.tribes[siege_tribe].status == "allied", "hold the village and the tribe joins you")
	Run.finish_encounter("tm_" + camp_tribe, true)
	check(s.tribes[camp_tribe].status == "allied", "clear their camp and that tribe joins you too")


func test_village_raid_and_sites() -> void:
	var v: Valley = await _valley(53)
	var s: RunState = Run.state
	var rival: String = s.tribes.keys().filter(func(r): return s.tribes[r].status != "corrupted")[0]
	var village: Village = v.villages[rival]
	v.start_village_battle(rival)
	await _frames(2)
	var guard: Enemy = village.guards.filter(func(g): return is_instance_valid(g) and not g.is_dead())[0]
	check(Run.in_fight and not guard in Combat.weapon_targets(guard.global_position, 1.0), "in a raid your weapon can't reach the tribe's warriors (no conquering, user 2026-11-16)")
	check(village.villagers.all(func(c): return c.flee_from != Vector3.INF and (c.hide_at != Vector3.INF or c.unit_id.begins_with("animal_"))), "their villagers flee to a house (the livestock just runs)")
	v.player.god_mode = true
	for f in 300:
		if village.villagers.any(func(c): return is_instance_valid(c) and not c.visible):
			break
		await get_tree().physics_frame
	check(village.villagers.any(func(c): return is_instance_valid(c) and not c.visible), "and hide inside instead of standing at the edge of town")
	await _win_fight(v)
	if v.hud.is_choosing():
		v.hud._pick(0)
	await _frames(2)
	check(s.tribes[rival].status == "allied", "win the raid and the tribe joins you")
	check(village.villagers.all(func(c): return not is_instance_valid(c) or c.visible), "after the fight the villagers come back out")
	var beam: String = v.sites.keys().filter(func(id): return not v.sites[id].auto)[0]  # camps start when you walk in
	v.player.global_position = (v.sites[beam] as Node3D).global_position + Vector3(0, 2, 3)
	await _frames(30)
	check(v.nearest_site(Valley.INTERACT_RANGE) == beam, "other encounters are places: standing at one offers it")
	v.start_site(beam)
	check(Run.in_fight and s.encounters[beam].state == "active", "pressing F starts the fight right there")


## The final battle is a pitched battle (user, 2026-10-30): two lines, your allies
## on your side, Count Fuckula's horde and his converted tribes on his.
func test_mount_keeps_your_pace() -> void:
	var v: Valley = await _valley(54)
	var p := v.player
	check(v.valley_hud._goal.visible and "Goal" in v.valley_hud._goal.text and "attacks a region" in v.valley_hud._clock.text, "the valley always shows your goal and a plain clock")
	check(not v.hud._stats.visible, "test numbers are hidden unless you ask for them")
	var s := ScriptedInput.new()
	p.input_source = s
	p.god_mode = true
	await _frames(30)
	var buddy: Enemy = p.mount.companion
	check(buddy != null, "your mount is beside you on foot")
	if buddy == null:
		return
	for e in get_tree().get_nodes_in_group("enemies"):  # nothing around to fight: just the walk
		e.queue_free()
	# Along a road between villages: roads are kept clear of trees and buildings.
	var road: PackedVector2Array = v.terrain.roads[0].line
	var a2: Vector2 = road[0].lerp(road[1], 0.35)
	var road_dir := Vector3(road[1].x - road[0].x, 0.0, road[1].y - road[0].y).normalized()
	p.global_position = Vector3(a2.x, v.terrain.height(a2.x, a2.y) + 1.0, a2.y)
	buddy.global_position = p.global_position + p.mount.beside_you()
	await _frames(5)
	var best_yaw := atan2(-road_dir.x, -road_dir.z)
	s.aim_yaw = best_yaw
	s.hold({"move": Vector2(0, 1)}, 150)
	await _frames(150)
	var walking: String = buddy.model.current()
	var walk_speed := Vector2(buddy.velocity.x, buddy.velocity.z).length()
	s.hold({"move": Vector2(0, 1), "sprint": true}, 150)
	await _frames(150)
	var running: String = buddy.model.current()
	var run_speed := Vector2(buddy.velocity.x, buddy.velocity.z).length()
	# the arena's walk is move_speed 5 m/s (the valley had 4): the range follows it
	# the arena's walk is move_speed 5 m/s (the valley had 4), and it can still be closing up the gap: a walk, not a gallop
	check(walking == "Walking_A" and walk_speed > 1.0 and walk_speed < 9.0,"it walks when you walk (%s, %.1f m/s)" % [walking, walk_speed])
	check(running == "Running_A" and run_speed > 6.0, "it gallops when you sprint (%s, %.1f m/s)" % [running, run_speed])
	check(buddy.global_position.distance_to(p.global_position) < 12.0, "it keeps up (%.1f m)" % buddy.global_position.distance_to(p.global_position))
	var from_you: Vector3 = buddy.global_position - p.global_position
	from_you.y = 0.0
	check(from_you.normalized().dot(-p.facing) < 0.9, "it stays out of the line between you and the camera")
	await _frames(180)
	check(buddy.model.current() == "Idle_A", "it stands when you stop (%s)" % buddy.model.current())


func test_race_preview() -> void:
	var box := Control.new()
	box.size = Vector2(400, 300)
	add_child(box)
	var preview := RacePreview.new()
	box.add_child(preview)
	var mounts := 0
	for r in GameData.rows("races"):
		preview.show_choice(r.race_id, "warhammer", GameData.text(r, "starting_gods").split(",")[0].strip_edges())  # arena: the first option is fists, which has no model
		check(preview.person != null and preview.person.model != null and preview.weapon != null, "the home screen shows the %s and a weapon" % r.race_id)
		mounts += 1 if preview.mount != null else 0
	check(mounts >= GameData.rows("mounts").size() - 1, "and their mounts (%d)" % mounts)
	var count := func(m: Node) -> Dictionary:
		var seen := {}
		for mesh in m.find_children("*", "MeshInstance3D", true, false):
			for s in (mesh.mesh as ArrayMesh).get_surface_count():
				var cols = (mesh.mesh as ArrayMesh).surface_get_arrays(s)[Mesh.ARRAY_COLOR]  # arena meshes may have no colors
				for c in (cols if cols != null else []):
					seen[c.to_html()] = true
		return seen
	preview.show_choice("dwarf", "warhammer", "forge_god")
	var fire: Dictionary = count.call(preview.person)
	preview.show_choice("dwarf", "warhammer", "snow_god")
	var ice: Dictionary = count.call(preview.person)
	check(fire.keys().any(func(k): return not ice.has(k)), "a different starting god changes the colors of the clothes")
	box.free()


func test_spyglass_bestiary_wings() -> void:
	Meta.persist = false
	var p: Player = _arena.player
	p.god_mode = true
	# Holding attack is just an attack; C switches to the sidearm and back (user, 2026-11-08).
	p.setup("dwarf", "forge_god", "warhammer", "bow")
	var input := _scripted()
	input.hold({"light": true, "light_held": true}, 1)
	input.hold({"light_held": true}, 90)
	await _frames(80)
	check(not p.using_sidearm and p.weapon_class() == "Heavy", "holding left click doesn't draw the sidearm")
	await _frames(40)
	input.press("switch_weapon")
	await _frames(4)
	check(p.using_sidearm and p.weapon_class() == "Ranged" and p.aiming, "the wheel switches to the bow, with the crosshair")
	input.press("light")
	await _frames(4)
	check(p.state == Player.State.LIGHT and p.using_sidearm, "a click shoots it")
	await _frames(90)
	check(p.using_sidearm, "and it stays out")
	input.press("heavy")
	await _frames(6)
	check(p.state == Player.State.HEAVY and p.using_sidearm, "right click fires the heavy shot")
	await _frames(120)
	input.press("sidearm")
	await _frames(4)
	check(not p.using_sidearm and p.weapon_class() == "Heavy", "C from the bow: back to the melee weapon")
	input.press("light")
	var swung := false
	for i in 20:
		await _frames(1)
		swung = swung or (p.state == Player.State.LIGHT and not p.using_sidearm)
	check(swung, "a click swings the main weapon")
	await _frames(60)
	# The spyglass: a narrow view, and what's in the middle is named and goes in the bestiary.
	input.hold({"spyglass_held": true}, 40)
	await _frames(30)
	var cam := get_viewport().get_camera_3d()
	var wolf: Enemy = _arena.waves.spawn("beast_dire_wolf", cam.global_position - cam.global_basis.z * 80.0)
	wolf.global_position = cam.global_position - cam.global_basis.z * 80.0 - Vector3.UP * wolf.aim_height()
	await _frames(1)
	check(p.spying and cam.fov < 30.0, "the spyglass narrows the view (%.0f degrees)" % cam.fov)
	var seen: Node3D = _arena.hud.spy_target()
	check(seen == wolf and Hud.describe(wolf).contains(GameData.text(wolf.unit, "display_name")), "it names the creature in the middle, 80 m away (%s)" % (Hud.describe(seen) if seen else "nothing"))
	Meta.data.codex.erase("creature:beast_dire_wolf")
	Meta.data.codex.erase("creature:giant_beast_dire_wolf")
	await _frames(8)
	check(Bestiary.is_discovered("beast_dire_wolf"), "and puts it in the bestiary")
	wolf.queue_free()
	var book := Bestiary.open(_arena)
	await _frames(2)
	check(book._title.text.contains("discovered") and book._info.text != "", "the bestiary lists what you've found")
	book._close()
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
	check(demon.model is BeastModel and demon.flying and demon.is_ranged() and "horde_minigun_demon" in EncounterSystem._army(EvilTribe.HORDE), "the minigun demon flies with Count Fuckula's horde")
	check(demon.model.find_child("barrels", true, false) != null, "its minigun barrels are on its arm")
	demon.target = p
	var bullets: Array = []
	var count := func(n): if n is Projectile: bullets.append(n)
	get_tree().node_added.connect(count)
	var to: Vector3 = p.global_position - demon.global_position
	demon.rotation.y = atan2(-to.x, -to.z)
	demon._strike(30.0, to, to.length())
	await _frames(45)
	get_tree().node_added.disconnect(count)
	check(bullets.size() == Enemy.BURSTS["horde_minigun_demon"], "one attack is a burst of %d bullets (%d)" % [Enemy.BURSTS["horde_minigun_demon"], bullets.size()])
	demon.queue_free()
	input.hold({}, 1)


func test_main_weapon_and_sidearm() -> void:
	var mains := GameData.weapon_options("dwarf")
	check(mains.size() == 5 and GameData.FISTS in mains and "naginata" in mains and not "guandao" in mains and not "mace" in mains, "five main weapons to start with, fists included as the arena's start (%s)" % ", ".join(mains))
	check(GameData.sidearms() == ["bow", "staff"], "and two sidearms: bow or spells")
	check(GameData.rows("weapons").size() == 7, "only the seven weapons in use are on the sheet (arena: fists added)")
	check(GameData.text(GameData.weapon("twin_khopesh"), "weapon_class") == "Twin" and WeaponMoveset.for_class("Twin") is WeaponMoveset.Twin, "twin blades are their own class")
	check(ModelRegistry.weapon_model("naginata").ends_with("weapon_naginata.glb"), "the naginata has its own model")
	check(ModelRegistry.weapon_model("staff", "macaque").ends_with("macaque/weapon_staff.glb") and ModelRegistry.weapon_model("bow", "dwarf").ends_with("dwarf/weapon_bow.glb"),
		"a race's own weapon versions are used for that race")
	check(ModelRegistry.weapon_model("naginata", "macaque") == ModelRegistry.OWN + "weapon_naginata.glb"
		and ModelRegistry.weapon_model("naginata", "minotaur").ends_with("minotaur/weapon_naginata.glb") and ModelRegistry.weapon_model("naginata", "frog").ends_with("frog/weapon_naginata.glb"),
		"polearms by race: your naginata for the macaques, the minotaurs' and frogfolk's own (user, 2026-11-09; the dwarves' is your lance, below)")
	# Every race has its own set of all six weapons (user, 2026-11-09).
	var shared: Array = []
	for r in GameData.rows("races"):
		for w in GameData.rows("weapons"):
			if w.weapon_id in [GameData.FISTS, "twin_khopesh"]:  # bare hands: no model to own; every race carries the one new khopesh (Sculta review, 2026-12-18)
				continue
			if not ModelRegistry.weapon_model(w.weapon_id, r.race_id).contains("/%s/" % r.race_id):
				shared.append("%s %s" % [r.race_id, w.weapon_id])
	check(shared == ["macaque naginata"], "every race has its own version of every weapon; only the macaques' polearm is your naginata (%s)" % [shared])
	check(ModelRegistry.weapon_model("staff", "nobody") == ModelRegistry.weapon_model("staff"), "and the normal weapon where there is no race version")
	check(ModelRegistry.own("dwarf/gear_knife.glb") == "", "the dwarves' own throwing axe is gone: the new seax is everyone's (Sculta review, 2026-12-18)")
	# Each race has the same classes, each with its own look (user, 2026-11-17): own/<race>/<class>/.
	check(ModelRegistry.weapon_model("greatsword", "dwarf") == ModelRegistry.OWN + "dwarf/guardian/weapon.glb"
		and ModelRegistry.weapon_model("warhammer", "dwarf") == ModelRegistry.OWN + "dwarf/barbarian/weapon.glb"
		and ModelRegistry.weapon_model("naginata", "dwarf") == ModelRegistry.OWN + "dwarf/lancer/weapon.glb",
		"a race's class weapons come from its class folders (the user's dwarf axe, warhammer and lance)")
	check(ModelRegistry.for_race("dwarf", "Guardian") == ModelRegistry.for_race("dwarf") and ModelRegistry.class_part("dwarf", "Guardian", "body") == "",
		"a class without its own body for a race wears the race's model")
	check(ModelRegistry.weapon_model("bow", "dwarf") == ModelRegistry.own("dwarf/weapon_bow.glb"), "sidearms without your own file keep the race's generated one")
	var old := RunState.from_dict({"version": 6, "weapon_id": "crossbow", "race_id": "dwarf", "god_id": "forge_god"})
	check(old.weapon_id == "warhammer" and old.sidearm_id == "bow", "an old bow run keeps its bow as the sidearm")
	var p: Player = _arena.player
	p.god_mode = true
	p.setup("dwarf", "forge_god", "greatsword", "staff")
	check(is_equal_approx(p._light_duration() * 1.5 * GameData.num(GameData.weapon("greatsword"), "weapon_attacks_per_sec", 1.2) * p.stats.mult("attack_speed_pct") * GameData.tuning.light_speed_mult, 1.0),
		"sword swings are 50% faster (user, 2026-11-08)")
	var dash_from := p.global_position
	p.moveset.heavy_hit(p)
	await _frames(1)
	var first := p.global_position.distance_to(dash_from)
	await _frames(15)
	check(first < 2.5 and p.global_position.distance_to(dash_from) > 3.0,
		"the sword's heavy dashes forward, not in one jump (%.1f m in a frame, %.1f m after)" % [first, p.global_position.distance_to(dash_from)])
	var input := _scripted()
	input.press("sidearm")
	await _frames(4)
	check(p.using_sidearm and p.weapon_class() == "Caster" and p.aiming, "C draws the sidearm, with the crosshair")
	input.press("sidearm")
	await _frames(4)
	check(not p.using_sidearm and p.weapon_class() == "Blade", "pressed again: back to your class's weapon")
	# Classes (user, 2026-11-09): your class is your melee weapon, with its own strengths.
	check(GameData.text(GameData.weapon("warhammer"), "class_name") == "Barbarian" and GameData.text(GameData.weapon("twin_khopesh"), "class_name") == "Rogue",
		"the warhammer is the Barbarian's, the twin blades the Rogue's")
	var plain_hp: float = p.health.max_hp
	p.equip("warhammer", p.sidearm_id)
	check(p.health.max_hp == plain_hp and p.stats.get_stat("melee_pct") == 0.0, "classes give no stats (arena rule, 2026-11-24)")
	p.equip("greatsword", p.sidearm_id)
	# The mouse wheel switches and stays switched (user, 2026-11-08).
	check(Controls.binding_text("switch_weapon") == "Wheel Up / Wheel Down", "scrolling the wheel switches weapon (%s)" % Controls.binding_text("switch_weapon"))
	input.press("switch_weapon")
	await _frames(12)
	check(p.using_sidearm and p.weapon_class() == "Caster", "a turn of the wheel draws your sidearm, and it stays out")
	input.press("switch_weapon")
	await _frames(4)
	check(not p.using_sidearm and p.weapon_class() == "Blade", "another turn puts the main weapon back")
	# The staff's heavy: a bolt that drifts to its target and bursts there.
	var target: Enemy = _cluster(1, 10.0)[0]
	target.health.setup(5000.0)
	await _frames(1)
	p._face_yaw(atan2(-(target.global_position.x - p.global_position.x), -(target.global_position.z - p.global_position.z)))
	var burst_at := []
	var bolt := p.fire_burst_bolt(WeaponMoveset.Caster.BOLT_SPEED, WeaponMoveset.Caster.BOLT_PULL, func(at): burst_at.append([at, target.global_position]))
	check(bolt != null, "a staff's heavy fires a bolt")
	await _frames(60)
	check(burst_at.size() == 1 and (burst_at[0][0] as Vector3).distance_to(burst_at[0][1] + Vector3.UP) < 2.0 and target.health.hp == target.health.max_hp,
		"which bursts once, where it meets an enemy (the burst does the damage)")
	target.queue_free()
	# A spell bursts where it lands.
	var foes := _cluster(3, 6.0)
	var hp: float = foes[1].health.hp
	var info := p.make_hit(12.0, "Fire", "Magic", foes[0], DamageInfo.Kind.LIGHT)
	p._spell_blast(foes[0], info)
	check(foes[1].health.hp < hp, "a spell hurts the ones around the one it hit")
	for e in foes:
		e.queue_free()
	# The frogfolk's bow is a blowgun, held at the mouth, shooting darts (user, 2026-11-10).
	p.setup("frog", "forge_god", "warhammer", "bow")
	p._use_sidearm(true)
	var slot: Array = p.visual._skeleton.find_children("*", "BoneAttachment3D", false, false).filter(func(s): return s.get_child_count() > 0 and not s.is_queued_for_deletion())  # the hand and head slots (not the model's own HeadBall)
	var dart := p.fire_projectile(p.facing, 45.0, 1.0, DamageInfo.Kind.LIGHT, 0, [])
	check(p.moveset is WeaponMoveset.Blowgun and slot.size() == 1 and slot[0].bone_name == "head" and dart != null and (dart._mesh.mesh as BoxMesh).size.x < 0.1,
		"the frogfolk hold a blowgun at the mouth and shoot darts")
	if dart != null:
		dart.queue_free()
	p.setup("dwarf", "forge_god", "warhammer", "bow")
	input.hold({}, 1)


func test_throwing_knife() -> void:
	var p: Player = _arena.player
	p.god_mode = true
	var key := InputEventKey.new()
	key.physical_keycode = KEY_V  # arena: V is the knife, G throws your weapon (test updated to the arena's keys)
	check(InputMap.event_is_action(key, "throw_knife"), "V throws the knife")
	var god_key := InputEventKey.new()
	god_key.physical_keycode = KEY_P
	check(InputMap.event_is_action(god_key, "god_mode"), "P is god mode")
	# Every god's knife has its own throw, path and explosion, and every one lands and deals its type.
	var clips := {}
	var blasts := {}
	for g in GameData.rows("gods"):
		var element := GameData.text(g, "element")
		check(HomingKnife.STYLES.has(element), "%s's %s has a knife style" % [g.god_id, element])
		clips[HomingKnife.throw_clip(element)] = true
		blasts[HomingKnife.STYLES.get(element, HomingKnife.STYLES["Physical"])[5]] = true
		check(p.visual.anim.has_animation(HomingKnife.throw_clip(element)), "%s's throw animation exists" % element)
		p.setup("human", g.god_id)
		await _frames(1)
		get_tree().paused = false
		var targets := _cluster(3, 22.0)
		for e in targets:
			e.global_position = p.global_position + Vector3(0, 0, -22) + Vector3(randf_range(-1.0, 1.0), 0, randf_range(-1.0, 1.0))
			e.set_physics_process(true)
		await _frames(2)  # the crowd grid learns where they stand
		var hp: Array = targets.map(func(e): return e.health.hp)
		var seen := []
		var listen := func(_t, info: DamageInfo, _d):
			seen.append(info.damage_type)
		Combat.hit_landed.connect(listen)
		p._knife_left = 0.0
		var thrown := p.throw_knife(p.rotation.y)
		for i in 240:
			get_tree().paused = false
			await _frames(1)
			if not seen.is_empty():
				break
			for e in targets:  # they run: it still catches them
				if is_instance_valid(e) and not e.is_dead():
					e.global_position += Vector3(0, 0, -0.08)
		Combat.hit_landed.disconnect(listen)
		check(thrown and seen.size() >= 3, "%s's knife hits everyone in the blast (%d)" % [element, seen.size()])
		check(seen.all(func(d): return d == element), "with %s damage (%s)" % [element, seen])
		for e in targets:
			if is_instance_valid(e):
				e.queue_free()
		await _frames(1)
		await _frames(1)
	check(clips.size() == GameData.rows("gods").size() and blasts.size() == GameData.rows("gods").size(), "each damage type has its own throw and explosion (%d, %d)" % [clips.size(), blasts.size()])
	p._knife_left = 1.0
	check(not p.throw_knife(0.0), "and it has a cooldown")
	p._knife_left = 0.0
	# The aura around the weapon, in your god's color, through weapon swaps.
	p.setup("human", "forge_god", "warhammer")  # fists have no weapon to glow (arena starts with fists)
	await _frames(1)  # the last god's weapon goes away at the end of the frame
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


func test_god_mode_no_mount() -> void:
	var v: Valley = await _valley(54)
	var p := v.player
	await _frames(30)
	check(p.mount.companion != null, "on foot your mount walks with you")
	p.god_mode = true
	p.flying = true
	await _frames(3)
	check(p.mount.companion == null and not p.mount.can_ride(), "in god mode it's gone")
	p.god_mode = false
	p.flying = false
	await _frames(3)
	check(p.mount.companion != null, "and back when you leave god mode")


func test_big_villages() -> void:
	var v: Valley = await _valley(70)
	for row in GameData.rows("races"):
		for g in ValleyWorld.GROUP_TYPES:
			check(ResourceLoader.exists(ValleyWorld.VILLAGE + "%s_%s.glb" % [row.race_id, g]), "the %s have a %s" % [row.race_id, g])
	var town: Variant = v.villages.values().filter(func(t): return not t.is_home)[0] if v.villages.values().any(func(t): return not t.is_home) else v.villages.values()[0]
	var near_ring := func(r: float, reach: float) -> Array:
		return town.buildings.get_children().filter(func(n): return n is Node3D and absf((n as Node3D).position.length() - r) < reach)
	var outer: Array = near_ring.call(ValleyWorld.OUTER_RING, 2.5)
	var inner: Array = near_ring.call(ValleyWorld.INNER_RING, 2.0)
	check(outer.size() >= inner.size() and inner.size() > 0, "a village's outer ring doubles it (%d + %d)" % [inner.size(), outer.size()])
	# A village is a place, not a ring (user, 2026-11-03): streets, a market, farm land, walls with gates.
	var spots: Dictionary = town.buildings.get_meta("spots")
	check(town.buildings.has_node("Streets"), "it has streets")
	check(near_ring.call(ValleyWorld.MIDDLE_RING, 2.0).size() >= 6, "and a street of houses")
	check(spots.market.size() >= 4 and spots.yard.size() >= 4 and spots.pens.size() >= 2, "a market and farm land")
	check(spots.gates.size() == ValleyWorld.ROADS, "a gate for each road")
	var wall_parts: Array = near_ring.call(ValleyWorld.WALL_RING, 1.0)
	check(wall_parts.size() >= 6, "and walls (%d sections)" % wall_parts.size())
	for row in GameData.rows("races"):
		for part in ["wall", "gate", "tower"]:
			check(ResourceLoader.exists(ValleyWorld.VILLAGE + "%s_%s.glb" % [row.race_id, part]), "the %s build a %s" % [row.race_id, part])
	for m in ValleyWorld.YARD:
		check(ResourceLoader.exists(ValleyWorld.VILLAGE + m + ".glb"), "%s exists" % m)
	var at_gate: Vector3 = town.global_position + spots.gates[0]
	var road_dir: Vector3 = (at_gate - town.global_position).normalized()
	var q := PhysicsRayQueryParameters3D.create(town.global_position + road_dir * 50.0 + Vector3.UP, town.global_position + road_dir * 75.0 + Vector3.UP, 0b001)
	check(v.get_world_3d().direct_space_state.intersect_ray(q).is_empty(), "the road through a gate is open")
	check(town.villagers.any(func(u): return u.global_position.distance_to(town.global_position) > ValleyWorld.OUTER_RING + 5.0), "villagers work out in the fields")


## Peaceful mobs, water life, things in the sky, and finding them (user, 2026-11-03).
func test_exploration_life() -> void:
	var v: Valley = await _valley(72)
	var p := v.player
	p.god_mode = true
	await _frames(2)
	for pack in Wilds.WATER_PACKS:
		check(ModelRegistry.for_beast(pack[0][0]).has("model"), "%s has a model" % pack[0][0])
	var water_kinds := {}
	var sky_kinds := {}
	for g in v.wilds.groups:
		for u in g.units:
			if u.water_bound:
				water_kinds[u.unit_id] = true
			if u.flying:
				sky_kinds[u.unit_id] = true
	check(water_kinds.size() >= 8, "plenty of kinds in the water (%d)" % water_kinds.size())
	check(sky_kinds.size() >= 5, "and in the sky (%d)" % sky_kinds.size())
	var at := p.global_position
	# A peaceful giant: no interest in you until you hit it.
	var giant := Enemy.new()
	giant.setup("beast_triceratops", p, v.director, Enemy.Team.HOSTILE)
	giant.aggro_radius = 22.0
	giant.post = at + Vector3(6, 0, 0)
	v.add_child(giant)
	giant.global_position = giant.post + Vector3.UP * 0.5
	await _frames(40)
	check(giant.peaceful and giant.target == null, "a peaceful giant ignores you, standing right there")
	var hit := DamageInfo.make(1.0, "Physical", DamageInfo.Kind.LIGHT, p)
	Combat.deal(giant, hit)
	await _frames(40)
	check(giant.target != null, "until you hit it")
	giant.queue_free()
	var fight_unit: Enemy = v.waves.spawn("beast_triceratops", at + Vector3(30, 0, 0))
	check(not fight_unit.peaceful, "in a fight, it fights")
	fight_unit.queue_free()
	# Something flying stays up, comes down to attack; shot down, it falls.
	var hawk := Enemy.new()
	hawk.setup("beast_hawk", p, v.director, Enemy.Team.HOSTILE)
	hawk.aggro_radius = 0.0
	hawk.post = at + Vector3(80, 0, 0)
	hawk.fly_height = 16.0
	hawk.team = Enemy.Team.NEUTRAL
	v.add_child(hawk)
	hawk.global_position = hawk.post + Vector3.UP * 16.0
	await _frames(90)
	var ground: float = v.terrain.height(hawk.global_position.x, hawk.global_position.z)
	check(hawk.global_position.y > ground + 8.0, "a hawk stays up in the air (%.1f m)" % (hawk.global_position.y - ground))
	hawk.team = Enemy.Team.HOSTILE
	hawk.global_position = at + Vector3(10, 16, 0)
	for i in 200:
		get_tree().paused = false
		await _frames(1)
		if hawk.global_position.y < at.y + 5.0:
			break
	check(hawk.global_position.y < at.y + 5.0, "and dives on you")
	hawk.queue_free()
	# Finding things.
	Run.state.flags.erase("discovered")
	var xp: float = Run.state.xp
	var level: int = Run.state.level
	var some: Enemy = v.wilds.groups[0].units[0]
	v.wilds.groups[0].asleep = false
	v.wilds.groups[0].center = p.global_position
	some.global_position = p.global_position + Vector3(5, 0, 5)
	for k in 6:
		v.wilds._discover(p.global_position)
	check(some.unit_id in Run.state.flags.get("discovered", []), "coming close to a new kind discovers it")
	check(Run.state.xp > xp or Run.state.level > level, "for some XP")
	check(("creature:" + some.unit_id) in Meta.data.codex, "and it goes in the codex")
	get_tree().paused = false


func test_dungeons() -> void:
	var v: Valley = await _valley(75)
	var p := v.player
	p.god_mode = true
	var caves: Array = v.loot.spots.filter(func(s): return s.kind == "cave" and s.has("dungeon"))
	check(caves.size() >= 11, "every cave is a dungeon (%d)" % caves.size())
	var cave: Dictionary = caves[0]
	var units: Array = cave.dungeon.units
	check(units.size() == LootSpots.CAVE_POSTS.size() + 1 and units.filter(func(u): return u.mini_boss).size() == 1, "its tunnel holds %d foes and a boss" % units.size())
	check(units.all(func(u): return v.loot._in_cave(cave, u.post)), "all of them inside the cave")
	# Clear it: XP, supplies, and a godly gift or a weapon.
	p.global_position = cave.base + Vector3(0, 1.5, 0)
	var supplies := Run.state.supplies
	var xp := Run.state.xp + Run.state.level * 1000
	for u in units:
		if is_instance_valid(u):
			Combat.deal(u, DamageInfo.make(99999.0, "Physical", DamageInfo.Kind.GODLY_GIFT, p))
	for i in 40:  # the kills' level-ups come first (and pause the game)
		if v.hud.is_choosing() and v.hud._offer_kind == "level":
			v.hud._pick(0)
		await _frames(1)
	check(cave.get("cleared", false) and cave.id in Run.state.flags.get("dungeons_cleared", []), "the cave is cleared, for the run")
	check(Run.state.supplies >= supplies + GameData.tuning.dungeon_supplies and Run.state.xp + Run.state.level * 1000 > xp, "clearing pays supplies and XP")
	var kinds: Array = [v.hud._offer_kind] + v.hud._waiting_choices.map(func(c): return c[0])
	check(kinds.any(func(k): return k in ["weapon", "event_gift"]), "and a godly gift or a weapon (%s)" % [kinds])
	while v.hud.is_choosing():
		v.hud._pick(v.hud._offer.size() - 1)
		await _frames(1)
	# A castle is a dungeon too: more defenders and a boss.
	var castles: Array = v.events.events.filter(func(e): return e.get("dungeon", false))
	check(castles.size() == ValleyTerrain.LANDMARK_COPIES + 1, "every castle is a dungeon (%d)" % castles.size())
	check(castles[0].foes.size() > 10 and castles[0].foes.filter(func(e): return e.mini_boss).size() == 1, "with %d defenders and a boss" % castles[0].foes.size())


func test_caves_and_towers() -> void:
	var v: Valley = await _valley(75)
	var p := v.player
	p.god_mode = true
	var art := {}
	for l in v.terrain.landmarks:
		if l.has("chest"):
			check(ResourceLoader.exists(ValleyWorld.VILLAGE + l.model + ".glb"), "%s has its model" % l.model)
			var biome := GameData.text(GameData.row("valley_regions", v.terrain.region_at(l.pos.x, l.pos.y)), "biome")
			if not art.has(biome):
				art[biome] = {}
			art[biome][l.model] = true
	var all_art := {}
	for biome in art:
		for model in art[biome]:
			all_art[model] = all_art.get(model, 0) + 1
	check(all_art.size() >= 12 and all_art.values().all(func(n): return n == 1), "each region's caves and towers have their own art (%s)" % [all_art.keys()])
	var caves := v.loot.spots.filter(func(s): return s.kind == "cave")
	var towers := v.loot.spots.filter(func(s): return s.kind == "tower")
	check(caves.size() >= 11 and towers.size() >= 11, "caves and towers fill the valley (%d, %d)" % [caves.size(), towers.size()])
	# Caves go a little underground (user, 2026-11-08): level at the mouth, sunk in the chamber, the chest on the floor.
	var sunk := caves.filter(func(c): return v.terrain.cave_dip(c.pos.x, c.pos.z) > 2.0)
	check(sunk.size() >= caves.size() / 2, "caves sink underground (%d of %d)" % [sunk.size(), caves.size()])
	var c0: Dictionary = sunk[0] if not sunk.is_empty() else caves[0]
	var mouth: Vector3 = c0.base + Vector3(0, 0, 19).rotated(Vector3.UP, c0.angle)
	check(v.terrain.cave_dip(mouth.x, mouth.z) < 0.2 and c0.base.y - c0.pos.y > 2.0, "level at the mouth, the chest down on the sunk floor (%.1f m down)" % (c0.base.y - c0.pos.y))
	for l in v.terrain.landmarks:
		if l.has("chest"):
			check(ValleyTerrain.shape_q(l.pos.x, l.pos.y) <= ValleyTerrain.SAFE_Q and v.terrain.water_surface(l.pos.x, l.pos.y) == -INF, "%s is on dry land in the valley" % l.kind)
	var space := v.get_world_3d().direct_space_state
	await _frames(2)
	# You can walk into a cave and stand at its chest.
	var cave: Dictionary = v.terrain.landmarks.filter(func(l): return l.get("kind") == "cave")[0]
	var base := Vector3(cave.pos.x, cave.y, cave.pos.y)
	var way_in := base + Vector3(0, 0, 22).rotated(Vector3.UP, cave.angle)
	var to_chest := base + Vector3(0, 0, -16).rotated(Vector3.UP, cave.angle)
	way_in.y = v.terrain.height(way_in.x, way_in.z) + 1.5  # down the sloping floor
	to_chest.y = v.terrain.height(to_chest.x, to_chest.z) + 1.5
	check(space.intersect_ray(PhysicsRayQueryParameters3D.create(way_in, to_chest, 0b001)).is_empty(), "a cave is open from its mouth to its chest")
	var above := PhysicsRayQueryParameters3D.create(to_chest, to_chest + Vector3.UP * 30.0, 0b001)
	check(not space.intersect_ray(above).is_empty(), "and has a roof")
	# A tower is a climb: platforms you can stand on, each a walking jump from the last, but
	# one gap no jump clears until the lever drops the plank; from the top the map clears.
	var tspot: Dictionary = v.loot.spots.filter(func(s): return s.kind == "tower" and s.variant == "plain")[0]
	var foot: Vector3 = tspot.base
	var standing := true
	for step in LootSpots.ROUTE + LootSpots.LEVER_WAY:
		var at := LootSpots.tower_point(tspot, step[0], step[1], step[2])
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 1.0, at + Vector3.DOWN * 1.0, 0b001))
		standing = standing and not hit.is_empty() and absf(hit.position.y - at.y) < 0.2
	check(standing, "every step of a tower's climb is solid to stand on")
	var t: CombatTuning = GameData.tuning
	var reach := func(a: Array, b: Array) -> bool:
		# a walking jump from a's edge to b's: how far it carries at b's height
		var rise: float = b[2] - a[2]
		var vy: float = t.jump_velocity_base + t.move_speed * t.jump_speed_scale
		var peak: float = vy * vy / (2.0 * t.gravity)
		if rise > peak - 0.3:
			return false
		var air: float = vy / t.gravity + sqrt(2.0 * (peak - maxf(rise, -6.0)) / t.gravity)
		var gap: float = LootSpots.tower_point(tspot, a[0], a[1], 0.0).distance_to(LootSpots.tower_point(tspot, b[0], b[1], 0.0)) - minf(a[3], a[4]) * 0.5 - minf(b[3], b[4]) * 0.5
		return gap < t.move_speed * air
	var r: Array = LootSpots.ROUTE
	var route_ok: bool = r[0][2] < 1.5  # the first crate is a jump from the ground
	for i in range(1, r.size()):
		if i != LootSpots.GAP:
			route_ok = route_ok and reach.call(r[i - 1], r[i])
	var lw: Array = LootSpots.LEVER_WAY
	check(route_ok and reach.call(r[LootSpots.LANDING], lw[0]) and reach.call(lw[0], lw[1]) and reach.call(lw[0], r[LootSpots.LANDING]),
		"each step is a walking jump from the last, out to the lever and back too")
	var too_high: float = r[LootSpots.GAP][2] - r[LootSpots.LANDING][2]
	var best_vy: float = minf(t.jump_velocity_base + t.sprint_speed * t.jump_speed_scale, t.jump_velocity_max)
	check(too_high > best_vy * best_vy / (2.0 * t.gravity), "but no jump clears the gap above the landing (%.1f m up)" % too_high)
	var plank_mid: Vector3 = (LootSpots.tower_point(tspot, r[LootSpots.LANDING][0], r[LootSpots.LANDING][1], r[LootSpots.LANDING][2])
		+ LootSpots.tower_point(tspot, r[LootSpots.GAP][0], r[LootSpots.GAP][1], r[LootSpots.GAP][2])) * 0.5
	var plank_ray := PhysicsRayQueryParameters3D.create(plank_mid + Vector3.UP * 1.5, plank_mid + Vector3.DOWN * 1.5, 0b001)
	check(space.intersect_ray(plank_ray).is_empty(), "there's no plank across it yet")
	p.global_position = tspot.lever + Vector3.UP
	await _frames(1)
	check(v.loot.prompt().contains("lever") and v.loot.interact(), "at the lever, F pulls it")
	await _frames(100)
	check(not space.intersect_ray(plank_ray).is_empty(), "and the plank swings down across the gap")
	var top := PhysicsRayQueryParameters3D.create(foot + Vector3(1.5, 25.0, 1.5), foot + Vector3(1.5, 0.0, 1.5), 0b001)
	var roof := space.intersect_ray(top)
	check(roof and absf(roof.position.y - foot.y - 16.25) < 1.0, "to a flat roof, where the chest is")
	var far := Vector2(foot.x, foot.z) + (Vector2.ZERO - Vector2(foot.x, foot.z)).normalized() * 400.0  # toward the middle
	check(not v.fog.is_seen(far), "the land 400 m from a tower is still dark on the map")
	p.global_position = foot + Vector3(0, LootSpots.ROOF_Y + 0.5, 0)
	await _frames(12)
	check(v.fog.is_seen(far), "until you reach the top: from there you see far")
	# Your mount stays out.
	p.god_mode = false
	p.flying = false
	p.global_position = foot + Vector3(40, 3, 0)
	await _frames(20)
	p.mount.cooldown = 0.0
	p.mount.hp = p.mount.max_hp
	p.no_mount = false
	p.mount.ride()
	check(p.mount.riding, "riding toward a tower")
	p.global_position = foot + Vector3(8, 1, 0)
	await _frames(15)
	check(p.no_mount and not p.mount.riding, "you get down at its foot")
	check(not p.mount.can_ride(), "and can't mount up there")
	check(p.mount.companion == null, "and it doesn't follow you in")
	var inside: Vector3 = base + Vector3(0, 1, -10).rotated(Vector3.UP, cave.angle)
	check(v.loot.in_mount_free_zone(inside) and v.loot.in_mount_free_zone(base + Vector3(0, 1, 20).rotated(Vector3.UP, cave.angle)), "the same goes for a cave, from its mouth in")
	check(not v.loot.in_mount_free_zone(base + Vector3(0, 1, 34).rotated(Vector3.UP, cave.angle)), "but not out in front of it")
	p.global_position = foot + Vector3(40, 3, 0)
	await _frames(15)
	check(not p.no_mount and p.mount.can_ride(), "walk away and it's yours again")
	p.god_mode = true
	# Opening one: once, for loot, and it's remembered.
	var spot: Dictionary = towers.filter(func(s): return s.variant != "hollow")[0]
	p.global_position = spot.pos + Vector3.UP
	await _frames(1)
	check(v.loot.prompt() != "", "standing at a chest, F opens it")
	var supplies := Run.state.supplies
	var level := Run.state.level
	var xp := Run.state.xp
	check(v.loot.interact(), "it opens")
	get_tree().paused = false
	check(Run.state.supplies > supplies and (Run.state.xp > xp or Run.state.level > level), "for supplies and XP")
	check(not v.loot.interact(), "and only once")
	check(spot.id in Run.state.flags.looted, "and a saved run remembers")
	var groups: int = v.wilds.groups.size()
	check(groups >= Wilds.GROUPS + Wilds.WATER_GROUPS, "with guards on top of the usual groups (%d)" % groups)
	get_tree().paused = false


func test_end_of_run_exit() -> void:
	# Playtest 2026-11-05: the final kill's level-up took the mouse from "Back to the start screen".
	var hud: Hud = _arena.hud
	hud.offer_choice("test", "A choice", ["a"], ["1.  A"])
	hud.show_action("Back to the start screen", func(): pass)
	hud._pick(0)
	check(hud.mouse_after_choice() == Input.MOUSE_MODE_VISIBLE, "closing a menu leaves the mouse free while the end-of-run button waits")
	hud._action.queue_free()
	await _frames(1)
	check(hud.mouse_after_choice() == Input.MOUSE_MODE_CAPTURED, "otherwise the mouse goes back to the camera")
	check(FileAccess.get_file_as_string("res://scripts/arena/arena.gd").contains("if not Run.active or Run.state.pending_level_ups"), "no level-up opens after the run is over")


func test_wild_sides() -> void:
	var v: Valley = await _valley(75)
	var sides := {}
	for g in v.wilds.groups:
		for u in g.units:
			if is_instance_valid(u) and u.faction != "":
				sides[u.faction] = true
	check(sides.has("barbarians") and sides.size() >= 4, "wild packs belong to sides (%d)" % sides.size())
	# A beast and a barbarian that meet fight each other.
	var p := v.player
	p.god_mode = true
	var at := Vector3.INF
	for k in 16:  # flat ground 40 m away (on a slope they'd slide apart)
		var c := p.global_position + Vector3(40, 0, 0).rotated(Vector3.UP, k * TAU / 16.0)
		var hs: Array = [-4.0, 0.0, 4.0, 8.0].map(func(dx): return v.terrain.height(c.x + dx, c.z))
		if hs.max() - hs.min() < 1.0 and v.terrain.water_surface(c.x, c.z) == -INF:
			at = Vector3(c.x, v.terrain.height(c.x, c.z) + 1.0, c.z)
			break
	# Arena version: waves.spawn defaults to an arena foe (team -1); valley wild sides are HOSTILE.
	var beast: Enemy = v.waves.spawn("beast_dire_wolf", at, Enemy.Team.HOSTILE)
	var barb: Enemy = v.waves.spawn("barb_raider", at + Vector3(3, 0, 0), Enemy.Team.HOSTILE)
	beast.faction = "beast_dire_wolf"
	barb.faction = "barbarians"
	beast.aggro_radius = 22.0
	barb.aggro_radius = 22.0
	await _frames(2)
	check(beast._pick_target() == barb and barb._pick_target() == beast, "a beast and a barbarian go for each other")
	var holds: Array = v.events.events.filter(func(e): return e.kind == "hold")
	check(holds.size() >= 6 and holds.all(func(e): return e.foes.size() >= 6), "big landmarks are held by war bands (%d)" % holds.size())
	check(ModelRegistry.held("unit_gnome_spore_slinger.glb").ends_with("weapon_gnome_rifle.glb"), "gnome shooters carry rifles")
	var sizes := v.world.find_children("*", "Node3D", true, false).size()
	check(ValleyWorld.BUILDING_GROWTH >= 1.3 and ValleyWorld.BUILDING_GROWTH <= 1.5 and sizes > 0, "houses are 30-50% bigger")


func test_mount_stats() -> void:
	var p: Player = _arena.player
	p.setup("angel", "forge_god")
	check(is_equal_approx(p.mount.jump_speed(), GameData.num(GameData.row("mounts", "pegasus"), "jump_mps")) and p.mount.double_jump(), "each mount has its own jump from the sheet; the pegasus jumps twice")
	p.setup("minotaur", "forge_god")
	check(not p.mount.double_jump() and is_equal_approx(p.mount.attack_force(), GameData.num(p.mount.data, "attack_force")), "the minotaur's mount hits as hard as its sheet says")
	await _until_on_floor()
	# A minotaur sprinting flat out on foot tramples like a mount.
	p.god_mode = false
	p.flying = false
	var foe: Enemy = _cluster(1, 1.5)[0]
	await _frames(1)
	foe.health.setup(9999.0)
	p.velocity = p.facing * GameData.tuning.sprint_speed
	p._rush_time = 0.0
	p._rushed.clear()
	var hp := foe.health.hp
	p._bull_rush(0.016)
	check(foe.health.hp < hp and not foe.thrown, "a minotaur at a sprint tramples, without throwing at first")
	p._rushed.clear()
	p._rush_time = GameData.tuning.mount_throw_after
	p.velocity = p.facing * GameData.tuning.sprint_speed
	p._bull_rush(0.016)
	check(foe.thrown, "and after 2 s at full speed throws them")
	# A hurt mount walking beside you heals too (or each ride starts lower and one hit throws you off).
	p.mount._call_companion()
	await _frames(1)
	p.mount.companion.health.hp = 10.0
	await _frames(30)
	check(p.mount.companion.health.hp > 10.0 and is_equal_approx(p.mount.hp, p.mount.companion.health.hp),
		"a hurt mount heals while it walks beside you (%.1f hp)" % p.mount.companion.health.hp)
	check(Mount.in_the_way(Vector3(0, 1, -5), Vector3.ZERO, Vector3(0, 1, -10), 1.0) and not Mount.in_the_way(Vector3(4, 1, -5), Vector3.ZERO, Vector3(0, 1, -10), 1.0),
		"a mount between the camera and you fades; one beside you doesn't")
	p.mount._put_away_companion()
	p.setup("human", "forge_god")
	p.god_mode = true
	check(GameData.tuning.mount_follow_gap <= 3.0, "your mount walks within 3 m of you")


func test_mount_orders() -> void:
	# Far Cry Primal style (user, 2026-11-16): hold the mount key and it leaves; a tap calls it back.
	var v: Valley = await _valley(75)
	var p := v.player
	p.god_mode = false
	await _frames(30)
	check(p.mount.companion != null, "your mount walks beside you")
	var hold := PlayerIntent.new()
	hold.mount = true
	hold.mount_held = true
	for k in int(Player.MOUNT_HOLD * 60.0) + 2:
		p._mount_key(hold, false)
		hold.mount = false
	check(p.mount.away and p.mount.companion == null and not p.mount.riding, "holding the mount key: it leaves")
	await _frames(30)
	check(p.mount.companion == null, "and stays gone")
	var tap := PlayerIntent.new()
	tap.mount = true
	p._mount_key(tap, false)
	await _frames(30)
	check(not p.mount.away and p.mount.companion != null and not p.mount.riding, "a tap calls it back (it doesn't ride yet)")
	# Through the spyglass: a tap on an enemy marks it; on the ground, it goes there and waits.
	var foe: Enemy = v.waves.spawn(EncounterSystem.BARBARIANS[0], p.global_position + Vector3(30, 0, 0))
	p.mount.order(foe, Vector3.INF)
	check(p.mount.has_mark() and foe.has_node("MountMark") and p.mount.companion._pick_target() == foe, "an enemy you mark: your mount goes for it, however far, under a gold arrow")
	var there := p.mount.companion.global_position + Vector3(0, 0, 12)
	p.mount.order(null, there)
	check(foe.get_node("MountMark").is_queued_for_deletion(), "a new order takes the arrow away")
	check(p.mount.staying and p.mount.companion._pick_target() == null, "sent to a spot: it waits there, out of fights")
	foe.queue_free()
	await _frames(120)
	var c := p.mount.companion.global_position
	check(Vector2(c.x - there.x, c.z - there.z).length() < 8.0, "and walks to it (%.1f m off)" % Vector2(c.x - there.x, c.z - there.z).length())
	p._mount_key(tap, false)
	check(not p.mount.has_orders(), "a tap calls it back")


func test_camp_stealth() -> void:
	# A camp cleared quietly (user, 2026-11-16): sneak in and pick off its sentries, and there's no battle.
	var v: Valley = await _valley(61)
	var p := v.player
	p.god_mode = true
	var id: String = v.sites.keys().filter(func(k): return v.sites[k].auto and not v.sites[k].sentries.is_empty() and not str(k).begins_with("border_"))[0]
	var site: EncounterSite = v.sites[id]
	var sentry: Enemy = site.sentries[0]
	p.global_position = site.global_position + Vector3(0, 2, 15)
	p.is_crouching = false
	check(site.spotted(p, 15.0), "walk in standing and the camp fights")
	p.is_crouching = true
	check(not site.spotted(p, 15.0), "sneaking, you get closer unseen")
	p.is_crouching = false
	for e in site.sentries:
		Combat.deal(e, DamageInfo.make(1.0, "Physical", DamageInfo.Kind.LIGHT, p))
	check(site.sentries.all(func(e): return e.is_dead()), "a blow on a sentry that hasn't seen you takes it out")
	p.global_position = site.global_position + Vector3(0, 2, 60)
	v._update_sites()
	check(not Run.in_fight and Run.state.encounters[id].state == "done", "every sentry down: the camp is cleared without the battle")
	get_tree().paused = false
	if v.hud.is_choosing():
		v.hud._pick(0)


func test_war_chest() -> void:
	var v: Valley = await _valley(62)
	var s := Run.state
	s.supplies = 1000
	check(WarChest.buy(s, "catapult") and WarChest.buy(s, "meteors") and WarChest.buy(s, "champion") and WarChest.buy(s, "veterans"), "supplies buy help for the final battle")
	check(s.supplies == 1000 - 60 - 90 - 75 - 40, "for its price (%d left)" % s.supplies)
	s.supplies = 10
	check(not WarChest.buy(s, "catapult") and WarChest.owned(s, "catapult") == 1, "not without the supplies")
	s.supplies = 1000
	for k in 5:
		WarChest.buy(s, "veterans")
	check(WarChest.owned(s, "veterans") == WarChest.ITEMS.veterans.max, "and only up to its limit")
	WarChest.buy(s, "meteors")
	v.player.god_mode = true
	var t: CombatTuning = GameData.tuning
	v.debug_final_battle()
	var extra := WarChest.owned(s, "veterans") * WarChest.VETERANS_EACH + WarChest.owned(s, "champion")
	check(v.helpers.size() == maxi(t.final_battle_min_side, t.battle_home_warriors + extra + Diplomacy.allies(s).size() * t.battle_ally_warriors), "veterans and the champion stand in your line (%d)" % v.helpers.size())
	check(v.helpers.any(func(h): return h.giant), "the champion is a giant")
	check(v.war.engines.size() == 1, "the catapult stands behind it")
	await _frames(int((t.time_between_waves + 1.0) * 60))
	var foes: Array = v.waves.members.filter(func(e): return is_instance_valid(e) and e.team == Enemy.Team.HOSTILE)
	var hp_before: float = foes.map(func(e): return e.health.hp).reduce(func(a, b): return a + b, 0.0)
	await _frames(60 * 9)
	var hp_after: float = foes.filter(func(e): return is_instance_valid(e)).map(func(e): return e.health.hp).reduce(func(a, b): return a + b, 0.0)
	check(hp_after < hp_before, "meteors and stones hurt his army (%.0f -> %.0f)" % [hp_before, hp_after])
	get_tree().paused = false


func test_compass_and_crowds() -> void:
	check(is_equal_approx(Compass.bearing(Vector3(0, 0, -1)), 0.0) and is_equal_approx(Compass.bearing(Vector3(1, 0, 0)), 90.0) and is_equal_approx(Compass.bearing(Vector3(0, 0, 1)), 180.0), "the compass reads north up the valley, east to the right")
	var p: Player = _arena.player
	var e: Enemy = _arena.waves.spawn("barb_raider", p.global_position + Vector3(0, 0, -60))
	await _frames(2)
	var start := e.global_position
	Enemy.crowd_stride = 3
	e.velocity = Vector3.ZERO
	e._skip_left = 0
	var ticks := 0
	var moved := 0
	for i in 9:
		var before := e.global_position
		e._physics_process(1.0 / 60.0)
		Enemy.crowd_stride = 3
		ticks += 1
		if e.global_position.distance_to(before) > 0.0001:
			moved += 1
	check(moved <= 4, "in a big battle a far unit thinks only every few ticks (%d of %d)" % [moved, ticks])
	Enemy.crowd_stride = 1
	check(start.distance_to(e.global_position) > 0.5, "but still gets where it's going")


func test_target_search() -> void:
	var w: WaveDirector = _arena.waves
	var at: Vector3 = _arena.player.global_position + Vector3(0, 0, 80)
	var me := w.spawn("barb_raider", at)
	var foes: Array = []
	for i in 30:
		foes.append(w.spawn("barb_raider", at, Enemy.Team.FRIENDLY))
	var far := w.spawn("barb_raider", at + Vector3(45, 0, 0), Enemy.Team.FRIENDLY)
	await _frames(2)
	var nearest: Node3D = null
	for f in foes:
		if nearest == null or me.global_position.distance_to(f.global_position) < me.global_position.distance_to(nearest.global_position):
			nearest = f
	var any := func(u: Enemy, d: float) -> float: return d
	check(w.director.best_near(me, Enemy.Team.FRIENDLY, 70.0, any) == nearest, "the target search finds the nearest foe among many")
	check(w.director.best_near(me, Enemy.Team.HOSTILE, 70.0, any) == null, "and looks only at the side it asks for")
	for f in foes:
		f.queue_free()
	await _frames(2)
	check(w.director.best_near(me, Enemy.Team.FRIENDLY, 70.0, func(u: Enemy, d: float) -> float: return INF if u.is_dead() else d) == far, "with the near ones gone, it finds the one farther off")
	for u in [me, far]:
		u.queue_free()


func test_custom_battle() -> void:
	_arena.queue_free()
	await _frames(1)
	Run.in_fight = false
	_fresh_run(81, 0.34)
	Run.practice = true
	var small := {"Melee": 4, "Ranged": 2, "Magic": 1, "Large": 1, "Cavalry": 1}
	Run.state.flags["battle"] = {"scenario": "plain", "region": "grassland_steppe",
		"ours": {"race": "dwarf", "counts": small}, "theirs": {"race": EvilTribe.HORDE, "counts": small}}
	_arena = VALLEY.instantiate()
	add_child(_arena)
	var v: Valley = _arena
	await _frames(3)
	check(v.wilds.groups.is_empty(), "a custom battle's field has no wild packs")
	check(Run.in_fight and v.helpers.size() == 9, "your chosen army stands with you (%d)" % v.helpers.size())
	check(Valley.army_of({"race": "dwarf", "counts": small}).count("dwarf_ram_rider") == 1, "with the troops you picked")
	await _frames(int((GameData.tuning.time_between_waves + 1.0) * 60))
	var foes: Array = v.waves.members.filter(func(e): return is_instance_valid(e) and e.team == Enemy.Team.HOSTILE)
	check(foes.size() == 9 and foes.all(func(e): return e.unit_id.begins_with("horde_")), "and theirs across the field (%d)" % foes.size())
	var side := func(units: Array) -> float:
		return units.map(func(u): return (u.global_position - v._battle_center).dot(v._front)).reduce(func(a, b): return a + b, 0.0) / units.size()
	check(side.call(v.helpers) > 10.0 and side.call(foes) < -10.0, "two lines facing each other")
	# The other three ways to fight, on the same valley.
	var river: Dictionary = v.battle_field("river", "river_farmland")
	var bridge_near := v.terrain.bridges.any(func(b): return Vector2(river.center.x, river.center.z).distance_to(b.mid) < 1.0)
	var bank_a: Vector3 = river.center + river.front * river.gap
	var bank_b: Vector3 = river.center - river.front * river.gap
	check(bridge_near and v.terrain.water_surface(bank_a.x, bank_a.z) == -INF and v.terrain.water_surface(bank_b.x, bank_b.z) == -INF,
		"a river battle has a line on each bank of a bridged river")
	for scenario in ["defend", "siege"]:
		var f: Dictionary = v.battle_field(scenario, "old_forest")
		var mine: Vector3 = f.center + f.front * f.gap
		var theirs: Vector3 = f.center - f.front * f.gap
		var near_village := func(p: Vector3) -> float:
			var best := INF
			for vil in v.villages.values():
				best = minf(best, Vector2(p.x, p.z).distance_to(Vector2(vil.global_position.x, vil.global_position.z)))
			return best
		var inside: Vector3 = mine if scenario == "defend" else theirs
		var outside: Vector3 = theirs if scenario == "defend" else mine
		check(near_village.call(inside) < ValleyWorld.WALL_RING * 0.5 and near_village.call(outside) > ValleyWorld.WALL_RING + 20.0,
			"%s: one army holds the village square, the other comes at it from outside" % Valley.SCENARIOS[scenario])
	for e in foes:
		Combat.deal(e, DamageInfo.make(99999.0, "Physical", DamageInfo.Kind.GODLY_GIFT, v.player))
	await _frames(30)
	check(not Run.active, "win and the battle is over")
	Run.practice = false


func test_roads_and_caravans() -> void:
	var v: Valley = await _valley(75)
	var terrain: ValleyTerrain = v.terrain
	var map := ValleyGenerator.neighbors()
	check(terrain.roads.size() >= 5, "roads join the villages (%d)" % terrain.roads.size())
	var joined := terrain.roads.all(func(r): return r.b in map.get(r.a, []) and Run.state.regions[r.a].get("tribe", "") != "" and Run.state.regions[r.b].get("tribe", "") != "")
	check(joined, "each road runs between two neighboring villages")
	var dry := true
	for road in terrain.roads:
		var line: PackedVector2Array = road.line
		for i in line.size() - 1:
			var length := line[i].distance_to(line[i + 1])
			var t := 12.0
			while t < length - 12.0:
				var q := line[i].lerp(line[i + 1], t / length)
				if terrain.water_surface(q.x, q.y) != -INF and not terrain.near_bridge(q.x, q.y, 2.0):
					dry = false
				t += 6.0
	check(dry, "roads stay out of the water, crossing rivers on bridges")
	var road: Dictionary = terrain.roads[0]
	var mid: Vector2 = road.line[0].lerp(road.line[1], 0.5)
	check(terrain.near_road(mid.x, mid.y) and not terrain.near_road(mid.x + 40.0, mid.y + 40.0), "you can tell where a road is")
	var center := ValleyTerrain.region_center(road.a)
	check(terrain.road_angles(center).size() >= 1, "a road leaves its village by a gate")
	var on_road: Color = v.world.ground_color(mid.x, mid.y, terrain.height(mid.x, mid.y), [])
	# Since 2026-11-09 (user: more prominent) a dirt strip lies on top too, just above the ground.
	check(v.world.get_node_or_null("Roads") != null and on_road.is_equal_approx(terrain.color(mid.x, mid.y, terrain.height(mid.x, mid.y), []).lerp(ValleyWorld.ROAD_COLOR, 0.85)), "and is the ground colored along the way, with a dirt strip on it")
	var p := v.player
	p.global_position = Vector3(mid.x, terrain.height(mid.x, mid.y) + 0.5, mid.y)
	check(is_equal_approx(p._road_factor(), GameData.tuning.road_mount_speed), "a mount is quicker on a road")
	var off: Vector2 = Vector2(mid.x, mid.y) + (road.line[1] - road.line[0]).normalized().orthogonal() * 30.0
	p.global_position = Vector3(off.x, terrain.height(off.x, off.y) + 0.5, off.y)
	check(is_equal_approx(p._road_factor(), 1.0), "than off it")


func test_fog_of_war() -> void:
	var fog := FogOfWar.new()
	check(not fog.is_seen(Vector2(100, 200)), "the map starts dark")
	check(fog.reveal(Vector2(100, 200)) and fog.is_seen(Vector2(150, 220)), "walking somewhere reveals the land around it")
	check(not fog.is_seen(Vector2(100 + FogOfWar.SIGHT + 60.0, 200)), "but not far away")
	check(not fog.reveal(Vector2(100, 200)), "nothing new the second time")
	var again := FogOfWar.new(fog.save_text())
	check(again.is_seen(Vector2(150, 220)) and not again.is_seen(Vector2(900, -900)), "a saved run remembers what you've seen")
	check(FogOfWar.new("not base64 at all").seen.size() == FogOfWar.NX * FogOfWar.NZ, "a damaged save just starts the map dark")
	check(fog.get_texture() != null, "the map gets the fog as a picture")


func test_stealth() -> void:
	var p: Player = _arena.player
	var was_active := Run.active
	Run.active = true  # noticing is the valley's rule: only in a valley run
	# A wild valley side (HOSTILE): arena foes (team -1) don't notice you, they always chase.
	var e: Enemy = _arena.waves.spawn("barb_raider", p.global_position + Vector3(0, 0, -15), Enemy.Team.HOSTILE)
	e.global_position = p.global_position + Vector3(0, 0, -15)  # the spawn spot can be moved: place it
	e.aggro_radius = 22.0
	e._aggroed = false
	e.rotation.y = 0.0  # looks toward -Z, away from the player
	check(e._pick_target() == p, "standing, a guard 15 m away notices you")
	e._aggroed = false
	p.is_crouching = true
	check(e._pick_target() == null, "sneaking (crouched) behind a guard 15 m away, it doesn't notice you")
	e.rotation.y = PI  # turns to face you
	check(e._pick_target() == null and e._notice_distance() > 22.0 * 0.4, "sneaking in front of it, it would notice you closer (%.1f m)" % e._notice_distance())
	p.global_position = e.global_position + Vector3(0, 0, 5)
	check(e._pick_target() == p, "sneak right up to it and it notices you")
	p.is_crouching = false
	Run.active = was_active
	await _frames(1)



func test_giants() -> void:
	var v: Valley = await _valley(74)
	var p := v.player
	p.god_mode = true
	var t: CombatTuning = GameData.tuning
	var giants: Array = []
	for g in v.wilds.groups:
		giants.append_array(g.units.filter(func(u): return u.giant))
	check(giants.size() >= 8, "giants roam the valley (%d)" % giants.size())
	check(giants.all(func(g): return not g.flying and not g.water_bound and g.mini_boss), "only on land, each a mini boss")
	var kinds := {}
	for g in giants:
		kinds[g.unit_id] = true
	check(kinds.size() >= 5, "many kinds of them (%d)" % kinds.size())
	# Even a deer: huge, tough, it fights, and it's worth the fight.
	var deer := Enemy.new()
	deer.setup("animal_deer", p, v.director, Enemy.Team.HOSTILE)
	deer.make_giant()
	var base: Dictionary = GameData.unit("animal_deer")
	deer.aggro_radius = 30.0
	deer.post = p.global_position + Vector3(8, 0, 0)
	v.add_child(deer)
	deer.global_position = deer.post + Vector3.UP * 0.5
	await _frames(45)
	check(deer.health.max_hp >= GameData.num(base, "hp") * t.giant_health_mult, "a giant has many times the health")
	check(is_equal_approx(deer._visual.scale.x, t.giant_scale), "and it's huge")
	check(deer.target != null, "a giant deer attacks, though a deer wouldn't")
	check(GameData.text(deer.unit, "display_name") == "Giant Deer" and GameData.text(base, "display_name") == "Deer", "named for what it is, and the sheet's deer stays a deer")
	check(GameData.num(deer.unit, "xp_reward") > GameData.num(base, "xp_reward"), "it gives far more XP")
	var hit := DamageInfo.make(1.0, "Physical", DamageInfo.Kind.HEAVY, p)
	Combat.deal(deer, hit)
	check(not deer.thrown, "your heavy hits don't launch it")
	Combat.deal(deer, DamageInfo.make(999999.0, "Physical", DamageInfo.Kind.LIGHT, p))
	await _frames(3)
	check(deer.is_dead(), "and it dies like anything else")
	get_tree().paused = false


func test_menus_wait_their_turn() -> void:
	var v: Valley = await _valley(78)
	v.player.god_mode = true
	v.player.global_position = v.loot.spots[0].pos + Vector3.UP
	# A chest that levels you up and offers a gift: the gift now, the level-up banked for a shrine;
	# rest while the gift's menu is open and the level-up waits behind it.
	GameData.tuning.loot_gift_chance_tower = 100.0
	GameData.tuning.loot_gift_chance_cave = 100.0
	Run.state.xp = LevelSystem.xp_to_next(Run.state.level) - 1
	v.loot.open(v.loot.spots[0])
	check(v.hud.is_choosing() and v.hud._offer_kind == "event_gift" and get_tree().paused, "the gift comes first")
	check(Run.state.pending_level_ups == 1, "the level-up is banked")
	v.shrines.rest(v.shrines.spots[0])
	var gifts: int = v.player.godly_gifts.owned.size()
	v.hud._pick(0)
	check(v.player.godly_gifts.owned.size() == gifts + 1, "and you get the gift")
	await _frames(1)
	check(v.hud.is_choosing() and v.hud._offer_kind == "level", "then the level-up, instead of it being lost")
	var picks: Array = Run.state.level_picks.duplicate()
	v.hud._pick(0)
	await _frames(1)
	check(Run.state.level_picks.size() == picks.size() + 1 and not get_tree().paused, "and you get your upgrade")
	check(not Run.state.flags.has("pending_gift") and Run.state.pending_level_ups == 0, "with nothing left owing")
	GameData.tuning.loot_gift_chance_tower = 70.0
	GameData.tuning.loot_gift_chance_cave = 35.0
	# A god with nothing left to give must not trap you in an empty menu.
	var seen := [""]
	var heard := func(c): seen[0] = "heard:" + c
	v.hud.god_chosen.connect(heard)
	v.hud.offer_god("forge_god", [])
	check(not v.hud.is_choosing() and seen[0] == "heard:", "an empty god offer closes itself")
	v.hud.god_chosen.disconnect(heard)


func test_saves_survive() -> void:
	# Start Run asks before it replaces a saved run.
	var kept: RunState = Run.state
	var was_active := Run.active
	Run.state = RunState.new()
	Run.practice = false
	Run.active = true
	Run.checkpoint("test")
	Run.active = false
	var screen = load("res://scenes/run_director.tscn").instantiate()
	add_child(screen)
	await _frames(2)
	screen._race = "dwarf"
	screen._god = "forge_god"
	screen._weapon = "warhammer"
	screen._start_run()
	check(not Run.active and SaveSystem.has_run(), "Start Run doesn't start while a saved run exists")
	var asks: Array = screen.find_children("*", "ConfirmationDialog", false, false)
	check(asks.size() == 1 and asks[0].visible, "it asks first")
	asks[0].hide()
	screen.queue_free()
	await _frames(1)
	# Abandoning keeps nothing (user, 2026-11-10): no save to continue, nothing in the profile.
	Run.state = RunState.new()
	Run.practice = false
	Run.active = true
	Run.checkpoint("test")
	var runs: int = Meta.data.runs
	Run.end(false, false)
	check(not SaveSystem.has_run() and Meta.data.runs == runs, "abandoning a run leaves no save and nothing in your profile")
	# Abandoning a custom battle (a practice run) keeps your real run's save.
	SaveSystem.save_run(_fresh_run(32), "test")
	Run.practice = true
	Run.abandon()
	check(SaveSystem.has_run(), "abandoning a custom battle keeps your saved run")
	Run.practice = false
	SaveSystem.delete_run()
	Run.state = kept
	Run.active = was_active
	# A crash in the middle of swapping the files leaves only the temp file: it's still your run.
	var s := _fresh_run(31)
	s.supplies = 55
	check(SaveSystem.save_run(s, "test"), "a run saves")
	var abs_path := ProjectSettings.globalize_path(SaveSystem.RUN_PATH)
	DirAccess.rename_absolute(abs_path, abs_path + ".tmp")
	check(SaveSystem.has_run(), "a save caught mid-swap still counts")
	var back := SaveSystem.load_run()
	check(back != null and back.supplies == 55, "and it loads")
	check(SaveSystem.load_run() != null, "loading doesn't use it up")
	SaveSystem.delete_run()
	check(not SaveSystem.has_run(), "and a finished run leaves no temp file to come back from")
	# A half-written save is thrown away, not offered forever.
	var f := FileAccess.open(SaveSystem.RUN_PATH, FileAccess.WRITE)
	f.store_string("{broken")
	f.close()
	check(SaveSystem.load_run() == null and not SaveSystem.has_run(), "a broken save is removed")
	# Saves from before this change still load.
	var old := RunState.from_dict({"version": 5, "seed": 3})
	check(old.pending_god == "" and old.pending_level_ups == 0, "older saves load with nothing owing")
	# An unreadable profile is moved aside, not wiped by the next save.
	var aside := SaveSystem.PROFILE_PATH.get_basename() + ".broken.json"
	f = FileAccess.open(SaveSystem.PROFILE_PATH, FileAccess.WRITE)
	f.store_string("{broken")
	f.close()
	check(SaveSystem.load_profile().is_empty() and FileAccess.file_exists(aside) and not FileAccess.file_exists(SaveSystem.PROFILE_PATH),
		"a broken profile is kept as profile.broken.json")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(aside))


## The deep audit of 2026-12-19: each check fails if its fix is undone.
func test_audit_2026_12_19() -> void:
	# A big battle splits a kill's XP into shares under 0.5: they add up instead of rounding to nothing.
	var s := RunState.new()
	for _i in ceili(LevelSystem.xp_to_next(1) / 0.3) + 1:
		LevelSystem.add_xp(s, 0.3)
	check(s.level == 2, "small XP shares add up to a level")
	# A tribe you once wronged still becomes your ally when you finish its mission.
	s.tribes = {"elf": {"god": "storm_god", "region": "", "reputation": -35, "status": "neutral"}}
	Diplomacy.complete_mission(s, "elf")
	check(s.tribes.elf.status == "allied", "a finished tribe mission makes them allies even from -35")
	# A finished encounter pays out once.
	s.encounters = {"e": {"def": "ba_first_raid", "region": "", "state": "available", "race": "", "god": ""}}
	EncounterSystem.finish(s, "e", true)
	var paid := s.supplies
	EncounterSystem.finish(s, "e", true)
	check(paid == 20 and s.supplies == paid, "finishing an encounter twice pays once")
	# A broken main save with a complete temp file beside it loads the temp file, not nothing.
	var run := _fresh_run(32)
	run.supplies = 66
	SaveSystem.save_run(run, "test")
	var abs_path := ProjectSettings.globalize_path(SaveSystem.RUN_PATH)
	DirAccess.copy_absolute(abs_path, abs_path + ".tmp")
	var f := FileAccess.open(SaveSystem.RUN_PATH, FileAccess.WRITE)
	f.store_string("{broken")
	f.close()
	var back := SaveSystem.load_run()
	check(back != null and back.supplies == 66, "a broken save falls back to its complete temp file")
	SaveSystem.delete_run()


func test_open_offers_come_back() -> void:
	_fresh_run(79, 0.34)
	var s: RunState = Run.state
	s.pending_god = "storm_god"
	s.pending_level_ups = 1
	s.flags["pending_gift"] = s.god_id
	s.encounters["first_fight"]["state"] = "done"  # past the opening raid
	s.flags["elder_spoke"] = true
	s = RunState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	check(s.pending_god == "storm_god" and s.pending_level_ups == 1, "what's still open is in the save")
	Run.state = s
	ValleyLayout.use(s)
	_arena.queue_free()
	await _frames(1)
	Run.in_fight = true  # as after F9 mid-fight: the scene reloads without going through Flow
	_arena = VALLEY.instantiate()
	add_child(_arena)
	var v: Valley = _arena
	v.wilds.discovering = false
	v.player.god_mode = true
	await _frames(2)
	check(not Run.in_fight, "a reloaded valley isn't stuck in a fight")
	var w: ValleyWorld = v.world
	var same := true
	for k in [0, 4321, w._heights.size() / 2, w._heights.size() - 1]:
		var gp := w._grid_point(k % (w._nx + 1), k / (w._nx + 1))
		same = same and is_equal_approx(w._heights[k], v.terrain.height(gp.x, gp.y))
	check(same, "the ground built on many threads matches the terrain")
	check(v.hud.is_choosing() and v.hud._offer_kind == "god", "the god's offer comes back")
	v.hud._pick(0)
	await _frames(1)
	check(s.pending_god == "", "and is settled once you choose")
	check(not v.hud._message.text.contains("fight is won"), "with no word of a fight that didn't happen")
	check(v.hud.is_choosing() and v.hud._offer_kind == "event_gift", "then the gift you left open")
	v.hud._pick(0)
	await _frames(2)
	check(not s.flags.has("pending_gift"), "settled too")
	check(not v.hud.is_choosing(), "the upgrade you were owed waits for a shrine")
	v.shrines.rest(v.shrines.spots[0])
	await _frames(1)
	check(v.hud.is_choosing() and v.hud._offer_kind == "level", "then comes when you rest")
	v.hud._pick(0)
	await _frames(2)
	check(s.pending_level_ups == 0 and not v.hud.is_choosing() and not get_tree().paused, "and then you're back in the game")


func test_jungle() -> void:
	var row := GameData.row("valley_regions", "jungle")
	check(not row.is_empty(), "the jungle is a region")
	var biome := GameData.text(row, "biome")
	check(ValleyTerrain.BIOMES.has(biome) and Wilds.PACKS.has(biome) and Wilds.MONSTERS.has(biome), "with its own ground, wildlife and monster")
	var style: Dictionary = ValleyTerrain.BIOMES[biome]
	for model in ValleyWorld.TREES[style.tree]:
		check(ResourceLoader.exists(ValleyWorld.NATURE + model + ".glb"), "%s exists" % model)
	check(GameData.text(GameData.race("cat"), "home_region") == "jungle", "it's the Cat people's home")
	var s := Run.start_valley("cat", "animal_god", 77, 1.0)
	check(s.flags.home_region == "jungle" and s.regions["jungle"].tribe == "cat", "and they start there")
	s = Run.start_valley("dwarf", "forge_god", 77, 1.0)
	var v: Valley = await _valley(77)
	var c := ValleyTerrain.region_center("jungle")
	check(ValleyTerrain.shape_q(c.x, c.y) <= ValleyTerrain.SAFE_Q, "it's inside the valley")
	check(v.terrain.region_at(c.x, c.y) == "jungle", "and you can walk into it")
	var met: Array = []
	for g in v.wilds.groups:
		if v.terrain.region_at(g.center.x, g.center.z) == "jungle":
			for u in g.units:
				if not u.unit_id in met:
					met.append(u.unit_id)
	check(met.size() >= 3, "things live there (%s)" % [met])


func test_native_animals() -> void:
	var v: Valley = await _valley(71)
	var seen := {}
	for biome in Wilds.PACKS:
		for k in 3:
			for entry in Wilds.PACKS[biome][k]:
				var row := GameData.unit(entry[0])
				check(not row.is_empty(), "%s has a sheet row" % entry[0])
				check(ModelRegistry.for_beast(entry[0]).has("model"), "%s has a model" % entry[0])
				seen[entry[0]] = seen.get(entry[0], {})
				seen[entry[0]][biome] = true
	for id in seen:
		check(seen[id].size() == 1, "%s lives in one biome only" % id)
	check(seen.size() >= 20, "at least two animals of their own per region (%d)" % seen.size())
	var kinds := {}
	for g in v.wilds.groups:
		for u in g.units:
			if seen.has(u.unit_id):
				kinds[u.unit_id] = true
	check(kinds.size() >= 12, "they really roam the valley (%d kinds)" % kinds.size())
	# Stronger monsters, one per biome, and groups of more than one kind (user, 2026-11-03).
	check(Wilds.MONSTERS.size() == GameData.rows("valley_regions").size(), "every region has its monster")
	for biome in Wilds.MONSTERS:
		var row := GameData.unit(Wilds.MONSTERS[biome])
		# Arena version: the region monsters are role Boss in the arena's sheet (not Large).
		check(GameData.num(row, "hp") >= 400.0 and GameData.text(row, "role") in ["Large", "Boss"], "the %s is far stronger" % row.display_name)
		var models: Dictionary = ModelRegistry.for_beast(Wilds.MONSTERS[biome]) if str(Wilds.MONSTERS[biome]).begins_with("beast_") else ModelRegistry.for_unit(Wilds.MONSTERS[biome])
		check(models.has("model") and str(row.model_file).get_basename() in str(models.model), "and has its own model")
	var mixed := 0
	var monsters := 0
	for g in v.wilds.groups:
		var ids := {}
		for u in g.units:
			ids[u.unit_id] = true
			if Wilds.MONSTERS.values().has(u.unit_id):
				monsters += 1
		if ids.size() > 1:
			mixed += 1
	check(mixed >= 15, "many groups mix kinds of enemies (%d)" % mixed)
	check(monsters >= 5, "monsters roam the valley (%d)" % monsters)
	var s: RunState = Run.state
	s.encounters["test_beasts"] = {"def": "", "region": "old_forest", "state": "available", "race": "", "god": ""}
	var party := EncounterSystem._party(s, "Beasts", "", RandomNumberGenerator.new(), "old_forest")
	check(party.boss == "monster_wendigo" and "beast_panther" in party.pool, "a beast fight in the forest brings its panthers and its Wendigo")
	s.encounters.erase("test_beasts")


func test_glide() -> void:
	var p: Player = _arena.player
	await _until_on_floor()
	var heights := {}
	for race in ["dwarf", "bird"]:
		p.setup(race, "forge_god")
		await _until_on_floor()
		var s := _scripted()
		var floor_y := p.global_position.y
		s.press("jump")
		var top: float = floor_y
		var fastest := 0.0
		for i in 300:
			await _frames(1)
			top = maxf(top, p.global_position.y)
			fastest = minf(fastest, p.velocity.y)
			if i > 10 and p.is_on_floor():
				break
		heights[race] = [top - floor_y, fastest]
	check(heights.bird[0] > heights.dwarf[0] * 2.0, "bird people jump much higher (%.1f m vs %.1f m)" % [heights.bird[0], heights.dwarf[0]])
	check(heights.bird[1] >= -GameData.tuning.glide_fall_speed - 0.5 and heights.dwarf[1] < heights.bird[1], "and glide down slowly (%.1f m/s vs %.1f m/s)" % [heights.bird[1], heights.dwarf[1]])
	p.setup("dwarf", "forge_god")


func test_pitched_battle() -> void:
	var v: Valley = await _valley(62)
	var s := Run.state
	var t: CombatTuning = GameData.tuning
	var races: Array = s.tribes.keys().filter(func(r): return r != EvilTribe.HORDE)
	s.tribes[races[0]].status = "allied"
	s.tribes[races[0]].reputation = 80
	s.tribes[races[1]].status = "corrupted"
	v.player.god_mode = true
	v.debug_final_battle()
	check(Run.in_fight and v.encounter_id == "final_battle", "the final battle starts")
	check(v.helpers.size() == maxi(t.final_battle_min_side, t.battle_home_warriors + t.battle_ally_warriors), "your tribe and your ally line up with you, at least 30 (%d)" % v.helpers.size())
	await _frames(int((t.time_between_waves + 1.0) * 60))
	var foes: Array = v.waves.members.filter(func(e): return is_instance_valid(e) and e.team == Enemy.Team.HOSTILE)
	var converted: Array = foes.filter(func(e): return GameData.text(e.unit, "race_id") == races[1])
	check(converted.size() == t.battle_converted_warriors and foes.size() > converted.size(), "his line: the horde and the converted tribe's warriors (%d of %d)" % [converted.size(), foes.size()])
	check(foes.size() >= t.final_battle_min_side, "at least 30 on his side too (%d)" % foes.size())
	var stats: Dictionary = Run.state.flags.get("stats", {})
	check(float(stats.get("seconds", 0.0)) > 0.0, "the run keeps numbers for its recap")
	var mid := v._battle_center
	var ours: float = v.helpers.map(func(h): return (h.global_position - mid).dot(v._front)).reduce(func(a, b): return a + b, 0.0) / v.helpers.size()
	var theirs: float = foes.map(func(e): return (e.global_position - mid).dot(v._front)).reduce(func(a, b): return a + b, 0.0) / foes.size()
	check(ours > 10.0 and theirs < -5.0, "two lines across the field (%.0f m and %.0f m from the middle)" % [ours, theirs])
	# Count Fuckula rides in on his dragon once his line is broken, then fights on foot.
	check(not GameData.unit(EvilTribe.HORDE_LEADER).is_empty() and ResourceLoader.exists(ModelRegistry.for_unit(EvilTribe.HORDE_LEADER).model), "Count Fuckula has a model")
	check(not EncounterSystem.army_rows(EvilTribe.HORDE).any(func(u): return u.unit_id == EvilTribe.HORDE_LEADER), "he isn't one of the rank and file")
	var the_boss := func(id: String) -> Enemy:
		for i in 1800:
			get_tree().paused = false
			for e in v.waves.members:
				if is_instance_valid(e) and not e.is_dead():
					if e.unit_id == id:
						return e
					if e.unit_id != EvilTribe.HORDE_BOSS or id == EvilTribe.HORDE_LEADER:
						Combat.deal(e, DamageInfo.make(999999.0, "Physical", DamageInfo.Kind.GODLY_GIFT, v.player))
			await _frames(1)
		return null
	var dragon: Enemy = await the_boss.call(EvilTribe.HORDE_BOSS)
	check(dragon != null, "the Evil Dragon comes when his line breaks")
	if dragon == null:
		return
	await _frames(2)
	var riders: Array = dragon._visual.get_children().filter(func(c): return c is CharacterModel and not c is BeastModel)
	check(riders.size() == 1 and riders[0]._seat == EvilTribe.LEADER_SEAT, "Count Fuckula rides it")
	var at := dragon.global_position
	check(Run.active, "the run isn't over yet")
	var count: Enemy = await the_boss.call(EvilTribe.HORDE_LEADER)
	check(count != null and count.global_position.distance_to(at) < 40.0, "when it falls he comes down to fight, near where it fell")
	if count == null:
		return
	check(Run.active and Run.in_fight, "and killing the dragon doesn't end the run")
	Combat.deal(count, DamageInfo.make(999999.0, "Physical", DamageInfo.Kind.GODLY_GIFT, v.player))
	for i in 240:
		get_tree().paused = false
		if not Run.active:
			break
		await _frames(1)
	check(not Run.active and Run.last_result.get("victory", false), "killing him wins the run")


## Encounters and world events are places you come upon (user, 2026-10-29).
func test_world_events() -> void:
	GameData.tuning.giant_chance = 0.0  # a giant's XP would open a level-up menu in the middle of this test
	await _world_events()
	GameData.tuning.giant_chance = 0.16


## Time passes as if the player closed whatever menu comes up (a level-up from a kill, a tribe's question).
func _frames_past_menus(v: Valley, count: int) -> void:
	for i in count:
		if v.hud.is_choosing():
			v.hud._choice.visible = false
		get_tree().paused = false
		await _frames(1)


func _world_events() -> void:
	var v: Valley = await _valley(61)
	for race in v.villages:  # no village raid starting as you pass by: this test is about the wild
		if Run.state.encounters.has("tm_" + race):
			Run.state.encounters["tm_" + race]["asked"] = true
	# God mode flies (user, 2026-10-30): Space rises with no gravity.
	var y0 := v.player.global_position.y
	v.player.flying = true
	var fly := _scripted()
	fly.hold({"jump_held": true}, 30)
	await _frames(30)
	check(v.player.global_position.y > y0 + 10.0, "god mode flies up (%.0f m)" % (v.player.global_position.y - y0))
	v.player.flying = false
	var s := Run.state
	var ev: WorldEvents = v.events
	v.player.god_mode = true  # the attackers fight whoever stands there
	var kinds := {}
	for e in ev.events:
		kinds[e.kind] = int(kinds.get(e.kind, 0)) + 1
	var bridges: int = ev.events.filter(func(e): return e.id.begins_with("bridge_")).size()
	check(bridges >= v.terrain.bridges.size() / 2 and kinds.has("caravan") and kinds.has("ritual") and kinds.has("quest"),
		"bridges, caravans, rituals and quests are out there (%s, %d of %d bridges)" % [kinds, bridges, v.terrain.bridges.size()])
	check(ev.events.filter(func(e): return e.id.begins_with("hamlet_")).size() >= 1, "fishing hamlets give quests")
	var beams := v.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.mesh is CylinderMesh and (m.mesh as CylinderMesh).height > 50.0)
	check(beams.is_empty(), "no beams of light")
	var kill := func(units: Array):
		for u in units:
			if is_instance_valid(u) and not u.is_dead():
				Combat.deal(u, DamageInfo.make(99999.0, "Physical", DamageInfo.Kind.GODLY_GIFT, v.player))
	# A caravan: defend it.
	var caravans: Array = ev.events.filter(func(e): return e.kind == "caravan")
	var c: Dictionary = caravans[0]
	# It travels a trail through the woods until you come near, then it's ambushed (user, 2026-11-08).
	check(not c.sprung and c.foes.is_empty(), "a caravan is on its way, not yet attacked")
	var was: Vector3 = c.pos
	v.player.global_position = c.pos + Vector3(0, 2, WorldEvents.AMBUSH_RANGE + 30.0)
	await _frames(90)
	check(c.pos.distance_to(was) > 1.0 and not c.sprung, "it moves along its trail (%.1f m)" % c.pos.distance_to(was))
	v.player.global_position = c.pos + Vector3(0, 2, 10)
	await _frames(3)
	check(c.sprung and not c.foes.is_empty(), "come near and it's ambushed")
	var rep: int = s.tribes[c.race].reputation
	var supplies := s.supplies
	v.player.global_position = c.pos + Vector3(0, 2, 3)
	ev.on_choice("event:" + c.id, "defend")
	kill.call(c.foes)
	await _frames(40)
	check(c.done and s.tribes[c.race].reputation > rep and s.supplies > supplies, "defending a caravan: its tribe likes you more and pays")
	var guard: Enemy = WorldEvents._living(c.friends)[0] if not WorldEvents._living(c.friends).is_empty() else null
	if guard != null:
		v.player.global_position = c.pos + Vector3(0, 2, 40)
		await _frames(120)
		check(guard.global_position.distance_to(c.pos) < 20.0, "the caravan's guards stay with their cart, not with you")
	if caravans.size() > 1:
		var j: Dictionary = caravans[1]
		rep = s.tribes[j.race].reputation
		v.player.global_position = j.pos + Vector3(0, 2, 3)
		await _frames(40)
		if v.hud.is_choosing():  # a village close by asks first: leave it
			v.hud._pick(v.hud._offer.size() - 1)
		ev.on_choice("event:" + j.id, "join")
		check(j.friends.all(func(u): return not is_instance_valid(u) or u.team == Enemy.Team.HOSTILE), "joining the attack turns the guards on you")
		kill.call(j.friends)
		for f in 180:
			if v.hud.is_choosing():  # level-ups from the kills, or a village asking: move on
				v.hud._pick(v.hud._offer.size() - 1 if v.hud._offer_kind.begins_with("tribe:") else 0)
			await get_tree().process_frame
		check(j.done and s.tribes[j.race].reputation < rep, "robbing a caravan: its tribe likes you less")
	# A ritual: partake.
	var r: Dictionary = ev.events.filter(func(e): return e.kind == "ritual")[0]
	rep = s.tribes[r.race].reputation
	v.player.global_position = r.pos + Vector3(0, 2, 3)
	await _frames(40)
	ev.on_choice("event:" + r.id, "partake")
	check(r.done and s.tribes[r.race].reputation > rep and v.hud.is_choosing() and v.hud._offer_kind == "event_gift", "partaking in a rite: the tribe likes you more, its god offers a gift")
	v.hud._pick(0)
	await _frames(2)
	# A trader's stall.
	var shops: Array = ev.events.filter(func(e): return e.kind == "shop")
	if not shops.is_empty():
		v.player.health.hp = 10.0
		s.supplies = 50
		ev.on_choice("event:" + shops[0].id, "heal")
		check(v.player.health.hp == v.player.health.max_hp and s.supplies == 40, "the trader sells healing for supplies")
		check(WorldEvents.SHOP.size() + 1 <= 3, "the stall's menu fits the HUD's 3 options, Leave included")
	# A quest.
	var q: Dictionary = ev.events.filter(func(e): return e.kind == "quest")[0]
	v.player.global_position = q.pos + Vector3(0, 2, 3)
	await _frames(40)
	ev.on_choice("event:" + q.id, "accept")
	check(q.choice == "accepted" and not q.foes.is_empty(), "a quest sends you after a pack nearby")
	supplies = s.supplies
	kill.call(q.foes)
	await _frames_past_menus(v, 40)
	check(q.done and s.supplies > supplies and q.id in s.flags.events_done, "driving it off pays, and stays done for the run")
	# The big landmarks (user, 2026-10-30; three of each since 2026-11-05), on dry ground, solid to walk into.
	var names: Array = v.terrain.landmarks.filter(func(l): return not l.has("chest")).map(func(l): return l.name)
	check(names.size() == ValleyTerrain.LANDMARKS.size() * ValleyTerrain.LANDMARK_COPIES + 1 + ValleyTerrain.SKY_ISLANDS.size(), "the Mammoth Graveyard, the Abandoned Quarry and the Castle are out there (%s)" % [names])
	var castle: Node3D = v.world.get_node_or_null("landmark_castle")
	check(castle != null and not castle.find_children("*", "StaticBody3D", true, false).is_empty(), "the castle's walls are solid")
	var tower: Node = v.world.get_children().filter(func(c): return String(c.name).begins_with("tower_")).front()
	var tower_mat: BaseMaterial3D = (tower.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh.surface_get_material(0)
	check(tower_mat.albedo_texture == ValleyWorld.STONE_TEXTURE, "the Old Towers wear the user's stone picture")
	# Camps sit at least 500 m from every tribe's village (user, 2026-10-30).
	var close_camps: Array = []
	for id in s.encounters:
		if s.encounters[id].def != "tm_clear_camp":
			continue
		for vi in v.villages.values():
			if Vector2(vi.global_position.x, vi.global_position.z).distance_to(ValleyTerrain.site_point(s, id)) < ValleyTerrain.CAMP_CLEAR:
				close_camps.append(id)
	check(close_camps.is_empty(), "every camp is at least 500 m from every village (%s too close)" % [close_camps])
	# A camp starts its fight when you walk in.
	var camps: Array = v.sites.keys().filter(func(id): return v.sites[id].auto)
	check(not camps.is_empty() and not v.sites[camps[0]].sentries.is_empty(), "camps have their fighters standing around")
	v.player.global_position = v.sites[camps[0]].global_position + Vector3(0, 2, 5)
	await _frames_past_menus(v, 70)
	check(Run.in_fight and v.encounter_id == camps[0], "walking into a camp starts its fight")


func test_valley_wilds() -> void:
	var v: Valley = await _valley(54)
	var home := ValleyTerrain.region_center(v.home_region())
	check(v.wilds.groups.size() >= Wilds.GROUPS - 2, "barbarian patrols and beast packs roam the valley (%d groups)" % v.wilds.groups.size())
	var too_close := v.wilds.groups.filter(func(g): return Vector2(g.center.x, g.center.z).distance_to(home) < Wilds.CLEAR_HOME)
	check(too_close.is_empty(), "none of them near your camp")
	var beasts := 0
	for g in v.wilds.groups:
		for u in g.units:
			if u.unit_id.begins_with("beast_"):
				beasts += 1
	check(beasts > 0, "beasts among them")
	# The user's slime (user, 2026-10-31): roams the world as well as marching with the horde.
	var slimes := 0
	for g in v.wilds.groups:
		slimes += g.units.filter(func(u): return u.unit_id == "horde_slime").size()
	var slime := ModelRegistry.for_beast("horde_slime")
	var blob := BeastModel.new()
	add_child(blob)
	blob.setup_beast(slime.model, 1.0)
	blob.play("Walking_A")
	check(slimes > 0 and slime.model == ModelRegistry.OWN + "horde_slime.glb" and blob._clip.has("attack") and blob.anim.is_playing(), "the user's slime oozes about the valley, animated (%d slimes)" % slimes)
	blob.queue_free()
	# Free animals (user, 2026-10-31): livestock in the villages, herds to hunt, dinosaurs.
	var stock := 0
	for vil in v.villages.values():
		stock += vil.villagers.filter(func(u): return is_instance_valid(u) and u.unit_id.begins_with("animal_")).size()
	check(stock > 0, "cows, sheep and pigs wander the villages (%d)" % stock)
	# Each race builds in its own culture (user, 2026-10-31): its houses and a landmark.
	var styled := 0
	for race in v.villages:
		var vil: Village = v.villages[race]
		if vil.buildings != null and vil.buildings.get_children().any(func(n): return str(n.scene_file_path).get_file().begins_with(race + "_landmark")):
			styled += 1
	check(styled >= v.villages.size() - 2, "the tribes' villages have their own buildings (%d of %d)" % [styled, v.villages.size()])
	var cow := Enemy.new()
	cow.setup("animal_cow", v.player, v.director, Enemy.Team.HOSTILE)
	v.add_child(cow)
	cow.global_position = v.player.global_position + Vector3(4, 0, 0)
	cow.post = cow.global_position
	await _frames(2)
	var start := cow.global_position
	cow.take_hit(DamageInfo.make(5.0, "Physical", DamageInfo.Kind.LIGHT, v.player))
	await _frames(60)
	check(cow.civilian and cow.target == null and cow.model is BeastModel and cow.global_position.distance_to(v.player.global_position) > start.distance_to(v.player.global_position) + 1.5, "a hunted cow never fights back and runs from you")
	cow.queue_free()
	var rex := Enemy.new()
	rex.setup("beast_trex", v.player, v.director, Enemy.Team.HOSTILE)
	check(rex.is_large and rex.size_scale == 1.0 and ModelRegistry.for_beast("beast_trex").model == ModelRegistry.FREE + "beast_trex.glb", "the T-Rex is built at its own (huge) size")
	rex.free()
	# Water monsters (user, 2026-10-29): in deep water, away from bridges, only after swimmers.
	var water: Array = v.wilds.groups.filter(func(g): return g.get("water", false))
	check(water.size() >= Wilds.WATER_GROUPS * 0.7, "water monsters live in the rivers and lakes (%d groups)" % water.size())
	var dry: Array = water.filter(func(g): return v.terrain.water_surface(g.center.x, g.center.z) == -INF or v.terrain.near_bridge(g.center.x, g.center.z, Wilds.CLEAR_BRIDGE - 1.0))
	check(dry.is_empty(), "every one in water, none at a bridge")
	var t: CombatTuning = GameData.tuning
	var kinds := {}
	for g in water:
		for u in g.units:
			kinds[u.unit_id] = true
			var speed := GameData.num(u.unit, "move_speed", 0.0) * t.enemy_speed_scale
			if u.civilian or u.unit_id == "beast_jellyfish":  # harmless, or only drifts: no need to outswim you
				continue
			if not u.water_bound or speed <= t.swim_sprint_speed or speed >= t.sprint_speed:
				kinds["bad"] = u.unit_id
	check(not kinds.has("bad") and kinds.size() >= 4, "they outswim you but not your run (%s)" % [kinds.keys()])
	var m: Enemy = water.filter(func(g): return not g.units[0].civilian)[0].units[0]
	var shore := v.player.global_position
	m.set_dormant(false)
	check(m._pick_target() == null, "on land you're safe from them")
	v.player.global_position = m.global_position + Vector3(6.0, -1.5, 0.0)
	m._aggroed = false
	check(m._pick_target() == v.player, "in the water they come for you")
	v.player.global_position = shore
	await _frames(2)
	# Grass tufts grow only where the shell grass is thin (2026-11-10: they stood out on top of it).
	var meadow: Array = v.world.find_children("grass_meadow_*", "MultiMeshInstance3D", false, false)
	var tufts: Array = v.world.find_children("grass_a_*", "MultiMeshInstance3D", false, false)
	if ValleyWorld.BLADES:
		check(meadow.is_empty() and not tufts.is_empty(), "no tufts on thick shell grass; the generated tufts where it's thin (%d / %d chunks)" % [meadow.size(), tufts.size()])
	else:
		check(meadow.is_empty() and tufts.is_empty() and v.grass == null, "grass blades are off: only the ground texture (ValleyWorld.BLADES)")
	check(not v.world.plant_model("grass_meadow_a").is_empty(), "your grass model still loads from models/own/world")
	for race in v.villages:  # no village raid starting while the test walks around
		if Run.state.encounters.has("tm_" + race):
			Run.state.encounters["tm_" + race]["asked"] = true
	# The user's grass tile (their grass.blend) carpets the ground near you where the grass covers it.
	var covered := Vector2.INF
	for r in GameData.rows("valley_regions"):
		if float(v.terrain.style_at(ValleyTerrain.region_center(r.region_id).x, ValleyTerrain.region_center(r.region_id).y).get("cover", 0.0)) >= ValleyWorld.CARPET_COVER and r.region_id != v.home_region():
			covered = ValleyTerrain.region_center(r.region_id) + Vector2(40.0, 40.0)
			break
	var keep: Vector3 = v.player.global_position
	v.player.global_position = Vector3(covered.x, v.terrain.height(covered.x, covered.y) + 1.0, covered.y)
	await _frames(40)
	if ValleyWorld.BLADES:
		check(v.grass.cell_count() >= 20, "grass covers the ground around you in a covered biome (%d cells)" % v.grass.cell_count())
		var far_cells: Array = v.grass._cells.keys().filter(func(k): return v.grass._center(k).distance_to(covered) > GrassField.RADIUS + GrassField.CELL * 1.5)
		check(far_cells.is_empty(), "the carpet only exists near you")
		await _frames(60)
		var distant: Array = v.grass._cells.keys().filter(func(k): return v.grass._cells[k] != null and v.grass._center(k).distance_to(covered) > GrassField.FULL * 2.0)
		check(not distant.is_empty(), "grass shows out to %d m (thinner past %d m)" % [GrassField.RADIUS, GrassField.FULL])
	check(v.world.plant_model("grass_carpet")[0].get_faces().size() / 3 >= 200, "the tile is your grass, hundreds of blades (%d)" % (v.world.plant_model("grass_carpet")[0].get_faces().size() / 3))
	# The user's grass picture lies on the ground there, and not where the grass doesn't cover it.
	var bare := Vector2.INF
	for r in GameData.rows("valley_regions"):
		var rc := ValleyTerrain.region_center(r.region_id)
		if float(v.terrain.style_at(rc.x, rc.y).get("cover", 0.0)) < 0.2:
			bare = rc
			break
	var grassy: float = v.terrain.color(covered.x, covered.y, v.terrain.height(covered.x, covered.y)).a
	check(grassy > 0.9 and v.terrain.color(bare.x, bare.y, v.terrain.height(bare.x, bare.y)).a < 0.1 and v.world._ground_mat.get_shader_parameter("grass") == ValleyWorld.GRASS_TEXTURE,
		"your grass picture is on the grassy ground only (%.2f)" % grassy)
	v.player.global_position = keep
	await _frames(2)
	var g: Dictionary = v.wilds.groups.filter(func(w): return not w.water and not w.units[0].civilian and not w.units[0].peaceful and not w.units[0].flying)[0]  # a fighting group, not a herd
	v.player.god_mode = true
	v.player.global_position = g.center + Vector3(0, 2, 12)
	for u in g.units:
		u.set_dormant(false)
	await _frames(60)
	var buddy: Enemy = v.player.mount.companion
	check(buddy != null and buddy.team == Enemy.Team.FRIENDLY and buddy.global_position.distance_to(v.player.global_position) < Mount.COMPANION_LEASH, "on foot, your mount walks with you as a fighter")
	check(g.units.any(func(u): return is_instance_valid(u) and (u.target == v.player or (buddy != null and u.target == buddy))), "a group attacks you (or your mount beside you) when you come close")
	for u in g.units:
		Combat.deal(u, DamageInfo.make(99999.0, "Physical", DamageInfo.Kind.GODLY_GIFT, v.player))
	await _frames(2)
	check(Run.state.xp > 0 or Run.state.level > 1, "killing wild enemies gives XP")
	v.wilds.update(Wilds.RESPAWN_SECONDS + 1.0)
	var fresh: Dictionary = v.wilds.groups[0]
	check(not fresh.units.is_empty() and fresh.center.distance_to(v.player.global_position) >= Wilds.RESPAWN_AWAY, "a wiped-out group is replaced somewhere away from you")
	check(Run.state.evil.next_push_in > 0.0 and not Run.in_fight, "wild fights aren't encounters (the clock keeps running)")


func test_mount() -> void:
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	check(p.mount.has_mount() and GameData.text(p.mount.data, "display_name") == "Ram", "the dwarf rides a ram")
	var s := _scripted()
	s.press("mount")
	await _frames(2)
	check(p.mount.riding and p.mount.beast != null, "X calls the mount and you ride it")
	# The user's ram (ram.blend -> models/own) on the Quaternius bull's skeleton (--rig), with its clips.
	var ram := ModelRegistry.for_mount(p.mount.data)
	check(ram.model == ModelRegistry.OWN + "mount_war_ram.glb" and absf(float(ram.saddle) - 1.57) < 0.05, "the dwarf's ram is the user's model, seated on its back (%s)" % [ram])
	check(p.mount.beast._clip.has("run") and String(p.mount.beast._clip.get("attack", "")).ends_with("Attack_Headbutt"), "the user's ram is rigged and attacks with the bull's headbutt")
	var rat := ModelRegistry.for_mount(GameData.where("mounts", "race_id", "ratfolk")[0])
	var rat_model := BeastModel.new()
	add_child(rat_model)
	rat_model.setup_beast(rat.model, 1.0)
	rat_model.play("Walking_A")
	check(rat.model == ModelRegistry.OWN + "mount_dire_rat.glb" and rat_model._clip.get("walk") == rat_model._clip.get("run") and rat_model.anim.is_playing(), "the user's rat runs with its own animation (walking too, slower)")
	rat_model.queue_free()
	var hyena := ModelRegistry.for_mount(GameData.where("mounts", "race_id", "gnoll")[0])
	check(hyena.model == ModelRegistry.OWN + "mount_dire_hyena.glb", "the gnolls ride the user's hyena (%s)" % [hyena])
	var raptor := ModelRegistry.for_mount(GameData.where("mounts", "race_id", "frog")[0])
	check(raptor.model == ModelRegistry.FREE + "mount_raptor.glb" and absf(float(raptor.saddle) - 1.41) < 0.05, "the frogfolk ride a raptor (user, 2026-10-31) (%s)" % [raptor])
	var bird := ModelRegistry.for_mount(GameData.where("mounts", "race_id", "bird")[0])
	var bird_model := BeastModel.new()
	add_child(bird_model)
	bird_model.setup_beast(bird.model, 1.0)
	check(bird.model == ModelRegistry.FREE + "mount_terror_bird.glb" and float(bird.saddle) > 1.0 and bird_model._clip.has("run") and bird_model._clip.has("attack"), "the Birdmen's bird is on the raptor's skeleton, with its clips (%s)" % [bird])
	bird_model.queue_free()
	check(ModelRegistry.weapon_model("warhammer").begins_with(ModelRegistry.OWN) and ModelRegistry.weapon_model("greatsword").begins_with(ModelRegistry.OWN), "the user's warhammer and sword are the Warhammer and Greatsword")
	# Large weapons in both hands (user, 2026-10-29): the left hand on the handle, two-handed animations.
	var two := CharacterModel.new()
	add_child(two)
	two.setup(ModelRegistry.for_race("dwarf"), ModelRegistry.weapon_model("warhammer"))
	two.play("Running_A")
	var one := CharacterModel.new()
	add_child(one)
	one.setup(ModelRegistry.for_race("dwarf"), ModelRegistry.own("weapon_mace.glb"))
	check(two._left_ik != null and two.anim.current_animation == "Running_HoldingRifle" and two.current() == "Running_A" and one._left_ik == null,
		"large weapons are held in both hands, the mace in one")
	two.queue_free()
	one.queue_free()
	s.hold({"move": Vector2(0, 1), "sprint": true}, 90)
	await _frames(90)
	var speed := Vector2(p.velocity.x, p.velocity.z).length()
	check(speed > t.sprint_speed, "riding is faster than running (%.1f vs %.1f m/s)" % [speed, t.sprint_speed])
	var hp := p.health.hp
	var e: Enemy = _cluster(1, 3.0)[0]
	Combat.deal(p, DamageInfo.make(30.0, "Physical", DamageInfo.Kind.ENEMY, e))
	check(is_equal_approx(p.health.hp, hp) and p.mount.hp < p.mount.max_hp, "hits land on the mount, not on you")
	Combat.deal(p, DamageInfo.make(9999.0, "Physical", DamageInfo.Kind.ENEMY, e))
	check(not p.mount.riding and p.mount.cooldown > 0.0 and not p.mount.can_ride(), "a beaten mount throws you and needs time to recover")
	check(p.visual.is_ragdoll(), "thrown off a dying mount: you go limp")
	await _frames(int(Player.THROWN_TIME * 60) + 10)
	check(not p.visual.is_ragdoll(), "and get back up")
	check(is_equal_approx(p.mount.max_hp, GameData.num(p.mount.data, "hp") * t.mount_health_mult), "mounts have half their sheet health")
	p.mount.cooldown = 0.0
	p.mount.ride()
	p.facing = Vector3.FORWARD  # _cluster puts enemies to the north
	var enemies := _cluster(3, 2.0)
	p.velocity = p.facing * 30.0
	# The attack starts before the hit (user, 2026-11-01).
	p.mount._butt_left = 0.0
	p.mount._headbutt(12.0)
	check(p.mount._butt_left > 0.0 and p.mount.beast.anim.current_animation == p.mount.beast._clip.attack, "the mount attacks just before it reaches them")
	p.mount._trample()
	check(enemies.any(func(x): return is_instance_valid(x) and x.health.hp < x.health.max_hp), "charging into enemies tramples them")
	# A full gallop throws them (user, 2026-10-30): limp, flying back; alive, they get up.
	p.velocity = Vector3.ZERO  # standing while the next one arrives: the mount's own trample can't reach it first
	var flung: Enemy = _cluster(1, 2.0, "barb_berserker")[0]
	flung.health.max_hp = 5000.0  # it may land against the arena wall: it has to live to get up
	flung.health.hp = 5000.0
	var start := flung.global_position
	p.velocity = p.facing * p.mount.speed(true)
	p.mount._trampled.clear()
	p.mount._gallop_time = 0.5
	p.mount._trample()
	check(not flung.thrown, "a gallop just begun tramples but doesn't throw (user, 2026-11-05)")
	p.mount._trampled.clear()
	p.mount._gallop_time = GameData.tuning.mount_throw_after + 0.1
	p.mount._trample()
	check(flung.thrown and flung.model.is_ragdoll(), "after 2 s at a full gallop: thrown, limp")
	for i in 480:  # a long throw takes a while to land and get up
		if i >= 240 and not flung.thrown and not flung.model.is_ragdoll():
			break
		await get_tree().physics_frame
	check(not flung.thrown and not flung.is_dead() and not flung.model.is_ragdoll() and flung.global_position.distance_to(start) > 3.0,
		"it lands %.0f m back and gets up" % flung.global_position.distance_to(start))
	var before := flung.health.hp
	flung.throw(Vector3(0, 2, 15), p)
	flung._impact(1.0)  # from 15 m/s to 1 in a frame: it hit a tree
	check(flung.health.hp < before, "hitting something while thrown hurts")
	await _frames(240)
	var doomed: Enemy = _cluster(1, 2.0, "barb_raider")[0]
	doomed.health.hp = 1.0
	p.velocity = p.facing * p.mount.speed(true)
	p.mount._trampled.clear()
	p.mount._gallop_time = GameData.tuning.mount_throw_after + 0.1
	p.mount._trample()
	await _frames(10)
	check(doomed.is_dead(), "a throw that kills: it stays down")
	if not p.mount.riding:  # the throw tests' enemies may have beaten the (half-health) mount
		await _frames(int(Player.THROWN_TIME * 60) + 10)
		p.mount.cooldown = 0.0
		p.mount.ride()
	p.mount.hp = p.mount.max_hp
	s.hold({}, 2)
	s.press("jump")
	await _frames(4)
	check(p.velocity.y > 0.0 or not p.is_on_floor(), "Space makes the mount jump")
	await _frames(60)
	s.press("dodge")
	await _frames(2)
	check(p.mount.riding and p.state != Player.State.DODGE, "dodging does nothing on a mount: you stay on (user, 2026-11-08)")


func test_new_races() -> void:
	var names: Array = ["frog", "macaque", "cat"].map(func(r): return GameData.text(GameData.race(r), "display_name"))
	check(names == ["Frogfolk", "Snow Macaque", "Catfolk"], "Frogfolk, Snow Macaques and Catfolk are races (%s)" % [names])
	check(GameData.where("army_units", "race_id", "cat").size() == 5 and GameData.where("tribe_members", "race_id", "macaque").size() == 4, "each has an army and villagers")
	var mammoth: Array = GameData.where("mounts", "race_id", "macaque")
	check(not mammoth.is_empty() and mammoth[0].mount_id == "giant_rabbit" and not ModelRegistry.for_mount(mammoth[0]).is_empty(), "the Snow Macaques ride the Giant Rabbit")
	check(ValleyGenerator.patron("cat") == "animal_god" and ValleyGenerator.patron("frog") == "", "Catfolk tribes worship the Lord of Beasts (their first starting god); Frogfolk none (both theirs are set aside)")
	check(not ModelRegistry.for_mount(GameData.where("mounts", "race_id", "cat")[0]).is_empty(), "the Jungle Sabertooth has a stand-in model")


func test_islands() -> void:
	for seed_value in [3, 17, 2024, 777]:  # every valley gets them
		var tt := ValleyTerrain.new(seed_value)
		check(tt.lakes.filter(func(l): return l.has("island")).size() == 1 and tt.sky_islands.size() == ValleyTerrain.SKY_ISLANDS.size(),
			"seed %d: a giant lake and %d floating islands" % [seed_value, tt.sky_islands.size()])
	var v: Valley = await _valley(56)
	var t: ValleyTerrain = v.terrain
	var p: Player = v.player
	# The giant lake: water all around an island with a castle (and its war band) on it.
	var lake: Dictionary = t.lakes.filter(func(l): return l.has("island"))[0]
	var lp: Vector2 = lake.pos
	var ring: Vector2 = lp + Vector2(lake.island + ValleyTerrain.ISLAND_SLOPE + 25.0, 0.0)
	check(lake.radius >= ValleyTerrain.GIANT_LAKE.y and not lake.deep, "a giant lake anyone can swim (%d m across)" % int(lake.radius * 2.0))
	check(t.height(lp.x, lp.y) > lake.surface + 2.0 and t.water_surface(lp.x, lp.y) == -INF and t.water_surface(ring.x, ring.y) == lake.surface,
		"an island in its middle, water all around it")
	var castle: Array = t.landmarks.filter(func(l): return l.pos == lp)
	check(castle.size() == 1 and castle[0].model == ValleyTerrain.GIANT_ISLAND, "a castle on the island")
	var holds: Array = v.events.events.filter(func(ev): return ev.kind == "hold")
	var on_lake: Array = holds.filter(func(ev): return Vector2(ev.pos.x, ev.pos.z).distance_to(lp) < 1.0)
	check(on_lake.size() == 1 and on_lake[0].foes.all(func(e): return e.global_position.y > lake.surface), "its war band and boss hold the island")
	# A random shape, and a bridge out to the island held by a war band (user, 2026-11-08).
	var shores: Array = range(36).map(func(k): return ValleyTerrain.shore_radius(lake, TAU * k / 36.0))
	check(shores.max() > shores.min() * 1.3, "the giant lake is a random shape, not a circle (shore %d-%d m out)" % [shores.min(), shores.max()])
	var lb: Array = t.bridges.filter(func(b): return b.get("lake", false))
	check(lb.size() == 1 and t.water_surface(lb[0].a.x, lb[0].a.y) == -INF and lb[0].b.distance_to(lp) < lake.island,
		"a bridge runs from the shore to the island (%d m)" % int(lb[0].a.distance_to(lb[0].b)) if not lb.is_empty() else "a bridge runs from the shore to the island")
	var held_bridge: Array = v.events.events.filter(func(ev): return ev.id == "lake_bridge")
	check(held_bridge.size() == 1 and held_bridge[0].foes.size() == WorldEvents.LAKE_BRIDGE_GUARDS and held_bridge[0].foes.all(func(e): return e.global_position.y > lake.surface + 0.5),
		"a war band holds the bridge, on its deck")
	await _frames(2)
	if not lb.is_empty():
		var deck_at: Vector2 = lb[0].mid
		var deck := v.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(deck_at.x, lake.surface + 30.0, deck_at.y), Vector3(deck_at.x, lake.surface - 5.0, deck_at.y), 0b001))
		check(not deck.is_empty() and deck.position.y > lake.surface, "you can walk across it")
	# The floating islands: up in the sky, each holding a landmark and its band, stepping stones up.
	for s in t.sky_islands:
		var under := t.height(s.pos.x, s.pos.y)
		var held: Array = t.landmarks.filter(func(l): return l.pos == s.pos and l.get("y", -INF) == s.top)
		check(s.top - under >= ValleyTerrain.SKY_CLEAR - 0.5 and held.size() == 1, "%s floats %d m up" % [held[0].name if held.size() else "?", int(s.top - under)])
		var steps: Array = s.steps
		var first: Vector3 = steps[0]
		var last: Vector3 = steps[steps.size() - 1]
		var climbable := first.y - t.height(first.x, first.z) <= ValleyTerrain.STEP_RISE + 0.6
		for k in range(1, steps.size()):
			var a: Vector3 = steps[k - 1]
			var b: Vector3 = steps[k]
			climbable = climbable and b.y - a.y <= ValleyTerrain.STEP_RISE + 0.01 and Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z)) <= ValleyTerrain.STEP_GAP + 0.1
		var edge: float = Vector2(last.x, last.z).distance_to(s.pos) - s.radius
		check(climbable and s.top - last.y <= ValleyTerrain.STEP_RISE + 0.01 and edge < 4.0, "stepping stones a jump apart, up to its edge (%d stones)" % steps.size())
		var ev: Array = holds.filter(func(e): return Vector2(e.pos.x, e.pos.z).distance_to(s.pos) < 1.0)
		check(ev.size() == 1 and ev[0].foes.all(func(e): return absf(e.global_position.y - s.top) < 1.0), "its war band stands up on the island")
		check(t.stand_height(s.pos.x, s.pos.y, s.top) == s.top and t.stand_height(s.pos.x, s.pos.y, under) == under, "standing on it vs under it")
	# The island is solid: you land on it and stay.
	var sky: Dictionary = t.sky_islands[0]
	p.global_position = Vector3(sky.pos.x + 10.0, sky.top + 2.0, sky.pos.y)
	p.velocity = Vector3.ZERO
	await _frames(40)
	check(p.global_position.y > sky.top - 0.3 and p.global_position.y < sky.top + 3.0, "you stand on the floating island (or its landmark) (%.1f vs %.1f)" % [p.global_position.y, sky.top])
	var stone: Vector3 = sky.steps[3]
	p.global_position = stone + Vector3.UP * 1.5
	p.velocity = Vector3.ZERO
	await _frames(30)
	check(absf(p.global_position.y - stone.y) < 0.6, "and on a stepping stone")
	# Knocked off the edge, an enemy falls all the way down and stays down there.
	var sky_ev: Dictionary = holds.filter(func(e): return Vector2(e.pos.x, e.pos.z).distance_to(sky.pos) < 1.0)[0]
	var foe: Enemy = sky_ev.foes.filter(func(e): return not e.mini_boss and not e.is_large)[0]
	foe.set_dormant(false)
	foe.health.max_hp = 1e6
	foe.health.hp = 1e6
	var out := Vector3(foe.global_position.x - sky.pos.x, 0.0, foe.global_position.z - sky.pos.y).normalized()
	foe.global_position = Vector3(sky.pos.x, sky.top, sky.pos.y) + out * (sky.radius - 1.0) + Vector3.UP * 0.5
	foe.throw(out * 12.0 + Vector3.UP * 3.0, p)
	var landed := false
	for i in 600:
		await get_tree().physics_frame
		if not foe.thrown and foe.global_position.y < sky.top - 10.0 and foe.is_on_floor():
			landed = true
			break
	var ground_y := t.height(foe.global_position.x, foe.global_position.z)
	check(landed and absf(foe.global_position.y - ground_y) < 2.0, "knocked off the island, it falls all the way to the ground (%.1f, ground %.1f)" % [foe.global_position.y, ground_y])
	check(foe.post.y < sky.top - 8.0, "and its home is down there now (no walking back up)")
	# Knocked into the water, an enemy is a water monster's prey.
	var wet := Vector3(ring.x, lake.surface, ring.y)
	var monster := Enemy.new()
	monster.setup("beast_water_serpent", p, v.director, Enemy.Team.HOSTILE)
	v.add_child(monster)
	monster.global_position = wet
	monster.aggro_radius = 20.0
	var swimmer := Enemy.new()
	swimmer.setup("barb_raider", p, v.director, Enemy.Team.HOSTILE)
	v.add_child(swimmer)
	swimmer.global_position = wet + Vector3(4.0, -1.2, 0.0)
	check(monster._pick_target() == swimmer, "a water monster goes for an enemy knocked into the water")
	swimmer.global_position = Vector3(lp.x, t.height(lp.x, lp.y) + 0.2, lp.y) + Vector3(0, 0, 0)
	check(monster._pick_target() != swimmer, "but not one on dry land")
	monster.queue_free()
	swimmer.queue_free()


func test_valley_water() -> void:
	var v: Valley = await _valley(56)
	var t: ValleyTerrain = v.terrain
	var p: Player = v.player
	var branches := t.rivers.filter(func(r): return r.branch)
	check(t.rivers.size() - branches.size() == 3 and t.waterfalls.size() == 6, "two rivers across the valley and the main river along it, each pouring out of the mountains at both ends")
	check(t.rivers.filter(func(r): return r.axis == "z" and not r.branch).size() == 1, "the main river runs the length of the valley")
	check(branches.size() >= 3 and t.lakes.filter(func(l): return l.fed).size() == branches.size(), "branches split off the main river, each into its own lake (%d)" % branches.size())
	var fed_ok := true
	for i in t.rivers.size():
		var r: Dictionary = t.rivers[i]
		if r.branch:
			var line := t.river_line(i)
			var far_end: Vector2 = line[0] if line[0].distance_to(r.from) > line[line.size() - 1].distance_to(r.from) else line[line.size() - 1]
			var mid: Vector2 = line[line.size() / 2]
			fed_ok = fed_ok and t.height(mid.x, mid.y) < ValleyTerrain.WATER_Y and t.lakes.any(func(l): return l.fed and l.pos.distance_to(far_end) < 10.0)
	check(fed_ok, "every branch is deep water and ends in its lake")
	check(t.bridges.size() >= 12, "bridges over every river (%d)" % t.bridges.size())
	check(t.lakes.filter(func(l): return not l.fed).size() >= 5 and t.lakes.filter(func(l): return l.deep).size() == ValleyTerrain.DEEP_LAKES, "more lakes, some of them deep (%d)" % t.lakes.size())
	check(t.hamlets.size() >= 5 and v.hamlets.size() == t.hamlets.size(), "hamlets along the water (%d)" % t.hamlets.size())
	var dry := t.hamlets.all(func(h): return t.water_surface(h.pos.x, h.pos.y) == -INF and absf(t.height(h.pos.x, h.pos.y) - t.height(h.pos.x + 10.0, h.pos.y)) < 0.05)
	var near_water := t.hamlets.all(func(h): return t.water_surface(h.pos.x + h.to_water.x * 120.0, h.pos.y + h.to_water.y * 120.0) != -INF or t.height(h.pos.x + h.to_water.x * 80.0, h.pos.y + h.to_water.y * 80.0) < ValleyTerrain.WATER_Y)
	check(dry and near_water, "hamlets stand on dry, level ground by the water (dry %s, by water %s)" % [dry, near_water])
	check(v.hamlets.any(func(h): return not h.villagers.is_empty()), "hamlet folk live there")
	var b: Dictionary = t.bridges[1]
	var mid: Vector2 = (b.a + b.b) * 0.5
	check(t.height(mid.x, mid.y) < ValleyTerrain.WATER_Y - 2.0 and t.water_surface(mid.x, mid.y) == ValleyTerrain.WATER_Y, "rivers are deep water")
	check(t.water_surface(b.a.x, b.a.y) == -INF and t.water_surface(b.b.x, b.b.y) == -INF, "bridges start and end on dry land")
	var r: Dictionary = t.bridges.filter(func(x): return t.rivers[x.river].rapids)[0]
	var rapids_mid: Vector2 = (r.a + r.b) * 0.5
	check(t.current_push(rapids_mid.x, rapids_mid.y, "dwarf") != Vector2.ZERO and t.current_push(rapids_mid.x, rapids_mid.y, "frog") == Vector2.ZERO, "the rapids push back everyone but the Frogfolk")
	check(t.current_push(mid.x, mid.y, "dwarf") == Vector2.ZERO, "anyone can swim the other river")
	# Swim the open river.
	p.god_mode = true
	p.global_position = Vector3(mid.x + 12.0, ValleyTerrain.WATER_Y - 1.0, mid.y)
	var s := _scripted()
	await _frames(60)
	check(p.swimming and absf(p.global_position.y - (ValleyTerrain.WATER_Y - Player.SWIM_FLOAT)) < 0.6, "in deep water you swim at the surface")
	s.press("light")
	await _frames(2)
	check(p.state == Player.State.FREE, "no attacking while swimming")
	# Try to swim the rapids as a dwarf: the current pushes you back.
	var side := 1.0
	var center_z: float = t.river_center(r.river, rapids_mid.x + 15.0)  # the river bends: measure from its middle here
	var start := Vector3(rapids_mid.x + 15.0, ValleyTerrain.WATER_Y - 1.0, center_z + side * 4.0)
	p.global_position = start
	var blocked := [false]
	var on_block := func(): blocked[0] = true
	p.water_blocked.connect(on_block)
	s.aim_yaw = 0.0 if side > 0.0 else PI  # swim across, toward the far bank
	s.hold({"move": Vector2(0, 1)}, 120)
	await _frames(120)
	check(blocked[0] and (p.global_position.z - center_z) * side > 4.0, "the rapids drive a dwarf back to the bank it came from (warned %s, %.1f m from the middle)" % [blocked[0], (p.global_position.z - center_z) * side])
	p.water_blocked.disconnect(on_block)
	# Walk a bridge from end to end.
	var a3 := Vector3(b.a.x, t.height(b.a.x, b.a.y) + 1.5, b.a.y)
	var b3 := Vector3(b.b.x, t.height(b.b.x, b.b.y) + 1.5, b.b.y)
	p.global_position = a3
	p.velocity = Vector3.ZERO
	await _frames(20)
	var dir := b3 - a3
	s.aim_yaw = atan2(-dir.x, -dir.z)
	var wet := false
	var closest := INF
	var frames := int(b.a.distance_to(b.b) / 8.25 * 60.0 * 1.4) + 120  # long bridges since the gentler banks
	s.hold({"move": Vector2(0, 1), "sprint": true}, frames)
	for i in frames:
		await get_tree().physics_frame
		wet = wet or p.swimming
		closest = minf(closest, Vector2(p.global_position.x, p.global_position.z).distance_to(b.b))
	check(not wet and closest < 4.0, "you can walk across a bridge without getting wet (wet %s, %.0f m short, bridge %.0f m)" % [wet, closest, b.a.distance_to(b.b)])


func test_home_biomes() -> void:
	var wrong: Array = []
	for r in GameData.rows("races"):
		var s := Run.start_valley(r.race_id, GameData.text(r, "starting_gods").split(",")[0].strip_edges(), 99, 1.0)
		var want := GameData.text(r, "home_region")
		if s.flags.home_region != want or s.regions[want].tribe != r.race_id:
			wrong.append("%s in %s" % [r.race_id, s.flags.home_region])
		if ValleyTerrain.region_center(want).distance_to(_sheet_center(ValleyLayout.south())) > 1.0:
			wrong.append("%s: home not at the south end" % r.race_id)
		if ValleyTerrain.region_center(s.evil.territories[0]).distance_to(_sheet_center(ValleyLayout.north())) > 1.0 or s.evil.territories[0] == want:
			wrong.append("%s: evil tribe in %s" % [r.race_id, s.evil.territories[0]])
		var map := ValleyGenerator.neighbors()
		for region in map:
			for n in map[region]:
				if not region in map[n]:
					wrong.append("%s: %s-%s border is one-way" % [r.race_id, region, n])
	check(wrong.is_empty(), "every race starts in its home biome at the south end, the evil tribe at the north end %s" % str(wrong))


func _sheet_center(region: String) -> Vector2:
	var row := GameData.row("valley_regions", region)
	return Vector2(GameData.num(row, "map_x"), GameData.num(row, "map_z")) * ValleyTerrain.SCALE


func test_race_carousel() -> void:
	var was_active := Run.active
	var last: Dictionary = Run.last_result
	Run.active = false
	Run.last_result = {}  # no end-of-run sheet over the screen
	var screen = load("res://scenes/run_director.tscn").instantiate()
	add_child(screen)
	await _frames(2)
	var preview: RacePreview = screen._preview
	var ring: Array = preview.races
	check(ring.size() >= 2 and not ring.any(func(r): return r in GameData.START_HIDDEN_RACES), "the carousel shows only the playable races (%s)" % ", ".join(ring))
	var start: int = ring.find(screen._race)
	check(screen._race == "dwarf" and not screen._begin.disabled, "the dwarf is chosen and can start a run")
	check(preview.locked == ring.filter(func(r): return not r in GameData.PLAYABLE_RACES), "every other race in the ring is locked (%s)" % ", ".join(preview.locked))
	var key := InputEventKey.new()
	key.keycode = KEY_RIGHT
	key.pressed = true
	screen._input(key)
	await _frames(1)
	var next: String = ring[(start + 1) % ring.size()]
	check(screen._race == next and preview.person != null and preview.person.model != null, "the right arrow brings the next race to the front (%s)" % next)
	check(is_equal_approx(preview._ring_target, -TAU * ring.find(next) / ring.size()), "and the ring turns to it")
	if next in preview.locked:
		var meshes: Array = preview.person.find_children("*", "MeshInstance3D", true, false)
		check(not meshes.is_empty() and meshes.all(func(m): return m.material_override != null), "a locked race shows blacked out")
		screen._start_run()
		check(screen._begin.disabled and not Run.active, "and can't start a run")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(1, 1)
	preview._gui_input(click)
	await _frames(1)
	check(screen._race == ring[start], "clicking the left half turns back")
	for i in ring.size():
		screen.turn(-1)
	check(screen._race == ring[start], "a full turn comes round to the same race")
	screen.free()
	Run.active = was_active
	Run.last_result = last


func test_item_field() -> void:
	Run.start_valley("dwarf", "forge_god", 91, 1.0)
	var v: Valley = await _valley(91)
	check(v.items != null, "the valley has an item field")
	v.items.update()
	var n: int = v.items.count()
	check(n > 0, "loose items lie around you (%d)" % n)
	var kinds := {}
	for it in get_tree().get_nodes_in_group("throwables"):
		kinds[it.kind] = true
	check(kinds.has("boulder") or kinds.has("branch"), "boulders or branches: %s" % str(kinds.keys()))
	var key: Vector2i = v.items._items.keys()[0]
	var first: Variant = v.items._items[key]
	var again: Throwable = v.items._roll(key)
	check(first == null or (again != null and again.kind == first.kind and again.global_position.distance_to(first.global_position) < 0.01), "a square holds the same item every time")
	if again != null:
		again.queue_free()


## Falling in a valley fight logs that fight as lost (audit 2026-12-19b: it was never logged, so the run log
## missed every fight you died in).
func test_fight_death_is_logged() -> void:
	var v: Valley = await _valley(80)
	var camp: String = v.sites.keys().filter(func(id): return v.sites[id].auto)[0]
	v.start_site(camp)
	var before: int = Playtest.fights.size()
	v.shrines.spots = []  # no shrine to wake at: the fall shows "Try again" here instead of reloading the valley
	v._on_player_died()
	check(Playtest.fights.size() == before + 1 and not Playtest.fights.back().won and Playtest._fight_id == "", "the fight you fell in is logged as lost")
