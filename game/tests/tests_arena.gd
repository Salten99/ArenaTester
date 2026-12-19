extends "res://tests/test_base.gd"
## Arena tests (run by test_runner.gd).


# ---------------------------------------------------------------- tests

func test_data_is_consistent() -> void:
	var problems := DataCheck.run()
	check(problems.is_empty(), "spreadsheet cross-references are consistent: %s" % "; ".join(problems))

func test_data_loads() -> void:
	check(GameData.rows("gods").size() == 15 - GameData.SHELVED_GODS.size(), "every god not set aside is loaded")
	check(GameData.rows("races").size() == 20 - GameData.SHELVED_RACES.size(), "every race not set aside is loaded")
	check(not GameData.status("fire").is_empty(), "fire status exists")
	check(GameData.abilities_for("forge_god").size() == 5, "forge has 5 abilities")
	check(GameData.text(GameData.weapon("warhammer"), "weapon_class") == "Heavy", "the warhammer is a Heavy weapon")
	check(GameData.pickup_weapons().size() == GameData.rows("weapons").size() - 1 - GameData.sidearms().size() and not GameData.FISTS in GameData.pickup_weapons(), "every weapon but your fists and the sidearms can be picked up")

func test_rng_is_deterministic() -> void:
	RunRng.start_run(42)
	var a := [RunRng.randf_range(0, 1), RunRng.randi_range(0, 100), RunRng.chance(50)]
	RunRng.start_run(42)
	var b := [RunRng.randf_range(0, 1), RunRng.randi_range(0, 100), RunRng.chance(50)]
	check(a == b, "same seed gives same rolls")

func test_breakable_props() -> void:
	var p: Player = _arena.player
	var barrel: Node3D = (load(Breakable.PROPS + "barrel.glb") as PackedScene).instantiate()
	_arena.add_child(barrel)
	barrel.scale = Vector3.ONE * 3.2
	barrel.global_position = p.global_position + p.facing * 1.5
	Breakable.attach(barrel, "barrel")
	Breakable.attach(barrel, "well")  # stone: not breakable
	check(barrel.get_children().filter(func(c): return c is Breakable).size() == 1 and get_tree().get_nodes_in_group("breakables").size() == 1, "a barrel is breakable, a well isn't")
	var before := _arena.get_child_count()
	p.moveset.light_hit(p, false)
	await _frames(2)
	var chunks := 0
	for c in _arena.get_children():
		if c is RigidBody3D:
			chunks += 1
	check(not is_instance_valid(barrel) and chunks >= 4, "a swing breaks it into chunks (%d)" % chunks)
	check(get_tree().get_nodes_in_group("breakables").is_empty(), "and it can't break twice")
	for c in _arena.get_children():
		if c is RigidBody3D:
			c.queue_free()

func test_performance_40_enemies() -> void:
	var p: Player = _arena.player
	p.god_mode = true
	for i in 40:
		_arena.waves.spawn("barb_raider", p.global_position)
	await _frames(30)
	var start := Time.get_ticks_usec()
	await _frames(120)
	var avg_ms := (Time.get_ticks_usec() - start) / 120.0 / 1000.0
	print("      40 enemies: %.2f ms per frame (headless, no rendering)" % avg_ms)
	check(avg_ms < 8.0, "40 enemies simulate in under 8 ms per frame (got %.2f)" % avg_ms)

func test_models_and_animations() -> void:
	# Barbarians are every race in barbarian clothes (user, 2026-11-08): each one a race at random.
	var picks := {}
	for i in 40:
		picks[ModelRegistry.barbarian_of_any_race("barb_raider.glb")] = true
	check(picks.size() >= 6 and picks.keys().all(func(f): return f.begins_with("barb_raider_") and ModelRegistry.own(f) != "" and ModelRegistry.held(f) != ""),
		"a barbarian is a random race in barbarian clothes, armed (%d kinds seen)" % picks.size())
	check(ModelRegistry.barbarian_of_any_race("barb_berserker.glb") == "barb_berserker.glb" and ModelRegistry.held("barb_berserker.glb") != "",
		"the arena's own berserker model wins over the race versions, armed")
	var p: Player = _arena.player
	check(p.visual != null, "player uses the KayKit model")
	if p.visual != null:
		check(p.visual.anim.has_animation("Running_A") and p.visual.anim.has_animation("Melee_1H_Attack_Jump_Chop"), "shared animation library loaded")
		check(not p.visual.find_children("*", "BoneAttachment3D", true, false).is_empty(), "weapon attached to the hand")
	# The weapons the user picked in the Sculta review (mockups/sculta/review.md) load from gen/ and
	# are held at the grip: the hand (origin) sits inside or at the edge of each model, which points up.
	var picked := ["gear_sword", "gear_saber", "gear_knife", "gear_katana", "gear_flame_sword", "weapon_twin_khopesh",
		"weapon_spear", "gear_javelin", "gear_lance", "weapon_trident", "weapon_guandao", "gear_pitchfork", "weapon_staff",
		"gear_club", "weapon_mace", "gear_hammer", "weapon_battle_axe", "gear_cane", "gear_candle_staff", "gear_skull_staff",
		"gear_yumi", "weapon_crossbow", "gear_blowgun", "gear_chakram", "weapon_claws", "gear_hooks", "gear_net", "gear_wand",
		"gear_bell", "gear_bomb", "gear_drum", "gear_fan", "gear_flute", "gear_lamp", "gear_ofuda", "gear_scroll", "gear_spindle"]
	var off := []
	for w: String in picked:
		var path := ModelRegistry.own(w + ".glb")
		var box := AABB()
		if path.begins_with(ModelRegistry.GEN):
			var n: Node3D = load(path).instantiate()
			for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
				var t := Transform3D.IDENTITY
				var at: Node = m
				while at != n:  # the scene is not in the tree, so build its transform by hand
					t = (at as Node3D).transform * t
					at = at.get_parent()
				var mb: AABB = t * m.get_aabb()
				box = box.merge(mb) if box.size != Vector3.ZERO else mb
			n.free()
		if not (box.position.y <= 0.01 and box.end.y > 0.05):
			off.append(w)
	check(off.is_empty(), "every picked weapon loads from gen/ and is held at its grip (off: %s)" % [off])
	var e: Enemy = _cluster(1, 3.0)[0]
	check(e.model != null, "raider uses the skeleton model")
	var s := _scripted()
	s.hold({"move": Vector2.UP, "sprint": true}, 20)
	await _frames(20)
	check(p.visual != null and p.visual.current() == "Running_B", "sprinting plays the sprint animation (got %s)" % (p.visual.current() if p.visual else "none"))
	s.press("heavy")
	await _frames(3)
	check(p.visual != null and p.visual.current() == "Melee_1H_Attack_Jump_Chop", "heavy attack plays the jump chop")

# ---------------------------------------------------------------- architecture

func test_one_god_per_race() -> void:
	check(not ResourceLoader.exists("res://scripts/progression/pledge_system.gd"), "you can't switch gods any more")
	var src := FileAccess.get_file_as_string("res://scripts/ui/hud.gd")
	check(not src.contains("PLEDGE"), "a god you meet offers only godly gifts")
	var dwarf_first: String = GameData.text(GameData.race("dwarf"), "starting_gods").split(",")[0].strip_edges()
	check(dwarf_first != "", "each race starts with its own god (the dwarf's is %s)" % dwarf_first)

func test_shelved_races() -> void:
	for race in GameData.SHELVED_RACES:
		check(GameData.rows("races").all(func(r): return r.race_id != race) and GameData.where("army_units", "race_id", race).is_empty(),
			"the %s is set aside: not offered, no army in fights" % race)
		check(GameData.text(GameData.race(race), "race_id") == race, "but its row still loads, for old saves and later")
	# Milestone 1's roster (Council VIII; gods cut to Fire, Ice, Lightning, Stone 2026-11-16).
	var elements: Array = GameData.rows("gods").map(func(g): return GameData.text(g, "element"))
	elements.sort()
	check(elements == ["Fire", "Ice", "Lightning", "Sand", "Stone"], "the Fire, Ice, Lightning, Sand and Stone gods (%s)" % [elements])
	var shelved := func(r): return r.get("god_id") in GameData.SHELVED_GODS
	check(not GameData.rows("god_abilities").any(shelved), "set-aside gods' abilities are never offered")
	check(GameData.text(GameData.god("moon_god"), "god_id") == "moon_god", "but their rows still load")

func test_art_checklist() -> void:
	var app = load("res://tests/art_checklist.gd").new()
	app.models_dir = "user://checklist_test/"
	app.sounds_dir = "user://checklist_test/sounds/"
	app.state_path = OS.get_user_data_dir() + "/checklist_test.json"
	var items: Array = app.gather()
	var groups := {}
	for i in items:
		groups[i.group] = true
	check(items.size() > 300 and groups.has("Army units") and groups.has("Animations (humanoid rig)") and groups.has("Sounds (not in the game yet)"), "the checklist lists models, animations and sounds (%d)" % items.size())
	var by_file := func(f: String) -> Dictionary:
		var found := items.filter(func(i): return i.file == f)
		return found[0] if not found.is_empty() else {}
	var axe: Dictionary = by_file.call("dwarf/guardian/weapon.glb")
	check(not axe.is_empty() and axe.group == "Race: Dwarf" and not by_file.call("dwarf/guardian/shield.glb").is_empty()
		and not by_file.call("dwarf/rogue/body.glb").is_empty() and by_file.call("dwarf/knife.glb").is_empty() and by_file.call("dwarf/fists.glb").is_empty(),
		"each race lists every class's body and weapon and the Guardian's shield; no throwing knife or fists")
	check(app.current(axe) == ModelRegistry.OWN + "dwarf/guardian/weapon.glb", "and shows what the game uses now (the user's dwarf axe)")
	var soldier: Dictionary = by_file.call(str(GameData.rows("army_units")[0].model_file))
	check(app.target(soldier).begins_with("user://checklist_test/own/%s/people/" % soldier.dir.get_slice("/", 0)), "an army unit goes in its race's people folder")
	var dwarf: Dictionary = items.filter(func(i): return i.file == "race_dwarf.glb")[0]
	var gen_copy := ProjectSettings.globalize_path("user://checklist_test/gen/race_dwarf.glb")
	DirAccess.make_dir_recursive_absolute(gen_copy.get_base_dir())
	DirAccess.copy_absolute(ProjectSettings.globalize_path(ModelRegistry.GEN + "race_dwarf.glb"), gen_copy)
	check(not app.is_done(dwarf), "a model not made yet isn't ticked")
	var said: String = app.import_file(dwarf, ProjectSettings.globalize_path(ModelRegistry.GEN + "race_dwarf.glb"))
	check(FileAccess.file_exists("user://checklist_test/own/race_dwarf.glb") and not FileAccess.file_exists(gen_copy), "importing puts yours in models/own and deletes the generated one (%s)" % said)
	check(app.is_done(dwarf) and FileAccess.file_exists(app.state_path), "and ticks it, saved")
	check(app.import_file(dwarf, "C:/nowhere/x.glb").begins_with("No file"), "a wrong path says so")
	check(app.import_file(items.filter(func(i): return i.kind == "sound")[0], gen_copy.get_base_dir() + "/../own/race_dwarf.glb").begins_with("This needs a .wav"), "a sound needs a .wav")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://checklist_test/own/race_dwarf.glb"))
	DirAccess.remove_absolute(app.state_path)
	app.plant_garden()
	check(app.garden_spots.size() > 400 and app.garden_spots.has("res://textures/grass.png") and app.garden_spots.has("res://textures/stone_masonry.png"),
		"the texture garden plants every picture in the game (%d)" % app.garden_spots.size())
	app.free()

func test_practice_picks() -> void:
	var gods: Array = ArenaMenu.elements()
	check(gods.size() >= 4 and not gods.any(func(g): return g in GameData.SHELVED_GODS), "Practice offers every kept god (%s)" % ", ".join(gods))
	var god: String = gods.back()
	_arena.queue_free()
	await _frames(1)
	Flow.practice_god = god
	_arena = ARENA.instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	check(Run.state.race_id == "dwarf" and Run.state.god_id == god and Run.state.weapon_id == GameData.FISTS,
		"Practice starts as a dwarf with the god picked, bare-handed (%s, %s)" % [Run.state.god_id, Run.state.weapon_id])
	check(_arena.player.god_id == god, "and you fight with that god's element")
	Flow.practice_god = ""

func test_checklist_viewer() -> void:
	# The art checklist is also the model viewer (merged from the asset viewer, user 2026-11-17).
	var v: Node = load("res://tests/art_checklist.tscn").instantiate()
	add_child(v)
	check(v._list.item_count > 300 and v._import_box.visible, "it opens on the art to make (%d rows)" % v._list.item_count)
	v._source.select(1)
	v._fill()
	check(v._list.item_count > 100, "All game models lists every model (%d)" % v._list.item_count)
	v.select({"view": "res://models/own/mount_war_ram.glb"})
	check(not v._import_box.visible, "a model off the checklist just shows, no import box")
	check(range(v._clips.item_count).any(func(i): return v._clips.get_item_text(i) == "Attack_Headbutt  (attack)"), "an animal's clip says what the game uses it for")
	v.play_clip("Attack_Headbutt")
	var bones: Skeleton3D = v._body.model.find_children("*", "Skeleton3D", true, false)[0]
	var head := bones.find_bone("Head")
	v.scrub(0.0)
	await _frames(2)
	var start := bones.get_bone_global_pose(head).origin
	v.scrub(0.38)
	await _frames(2)
	check(bones.get_bone_global_pose(head).origin.distance_to(start) > 0.1 and is_equal_approx(v._body.anim.current_animation_position, 0.38), "dragging the time bar shows that moment and holds it")
	v.show_model("res://models/gen/race_dwarf.glb")
	check(v._clips.item_count > 20 and v._body.anim.is_playing(), "a person plays the shared animations (%d)" % v._clips.item_count)
	v.play_clip("Running_A")
	v.show_model("res://models/gen/race_dwarf.glb")
	check(v._clip_name == "Running_A" and v._body.anim.current_animation == "Running_A", "the chosen clip stays chosen on the next model, to compare")
	v.show_model("res://models/own/horde_slime.glb")
	check(v._body.anim != null and v._clips.item_count > 0, "an object-animated model plays its own clips")
	v.show_model("res://models/gen/beast_kraken.glb")
	v.play_clip("Death_A")
	v.play_clip("Hit_A")
	check(v._body.anim == null and v._clips.item_count == v.CODE_MOVES.size() and not v._beast._dead, "a creature moved in code lists its moves, and gets up after dying")
	v.show_model("res://models/gen/world/well.glb")
	check(v._clips.item_count == 0, "a prop just stands there")
	var all: int = v._list.item_count
	v._filter.text = "mount_war"
	v._fill()
	check(v._list.item_count > 0 and v._list.item_count < all, "the search box narrows the list (%d)" % v._list.item_count)
	v._filter.text = ""
	v._source.select(2)
	v._fill()
	for ext in ["glb", "fbx", "png"]:  # asset_library/ isn't in git: only where it exists
		var found: Array = v._library.filter(func(f): return f.get_extension().to_lower() == ext)
		if not found.is_empty():
			v.show_model(found[0])
			check((v._picture.texture != null) if ext == "png" else (v._body != null and v._body.model != null), "the asset library opens a .%s (%s)" % [ext, found[0].get_file()])
	v.free()

## The Controls menu's rebinding: a new key replaces the old one, a clash unbinds
## the other action, and reset brings the defaults back.
func test_controls_rebind() -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_G
	Controls.rebind("jump", key, false)
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_G
	ev.pressed = true
	check(InputMap.event_is_action(ev, "jump"), "G now jumps")
	var space := InputEventKey.new()
	space.physical_keycode = KEY_SPACE
	space.pressed = true
	check(not InputMap.event_is_action(space, "jump"), "Space no longer jumps")
	var stolen := Controls.rebind("dodge", key, false)
	check(stolen == "jump" and InputMap.event_is_action(ev, "dodge") and not InputMap.event_is_action(ev, "jump"),
		"binding G to dodge takes it off jump (stolen from %s)" % stolen)
	check(Controls.binding_text("dodge") == "G", "the menu shows the new key (%s)" % Controls.binding_text("dodge"))
	var t_key := InputEventKey.new()  # T switches the camera, a fixed key: it can't be taken
	t_key.physical_keycode = KEY_T
	Controls.rebind("jump", t_key, false)
	t_key.pressed = true
	check(Controls.reserved_by(t_key) == "camera_view" and not InputMap.event_is_action(t_key, "jump"), "a fixed key (T, the camera) can't be bound (jump: %s)" % Controls.binding_text("jump"))
	Controls.reset_to_defaults(false)
	Controls.load_saved()  # the player's real saved bindings, untouched by this test
	check(InputMap.event_is_action(space, "jump") or FileAccess.file_exists(Controls.SAVE_PATH), "reset puts Space back on jump")

func test_anim_library() -> void:
	var lib: AnimationLibrary = load("res://models/quaternius/ual_rig_medium.res")
	var names := lib.get_animation_list()
	check(names.size() == 84 and names.has("UAL2_Sword_Heavy_Combo") and names.has("UAL1_Roll"), "the Quaternius clips are converted to our rig (%d)" % names.size())
	var a := lib.get_animation("UAL2_Sword_Regular_A")
	var bones := {}
	for t in a.get_track_count():
		if a.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			bones[String(a.track_get_path(t)).get_slice(":", 1)] = true
	check(bones.has("hips") and bones.has("upperarm.r") and bones.has("toes.l") and bones.size() == 23, "and key every Rig_Medium bone, so nothing is left from the clip before")
	# The conversion follows the original: limb directions match within a few degrees.
	var src: Node3D = AnimRetarget.load_library_glb("itch/quaternius-ual2/Universal Animation Library 2[Standard]/Unreal-Godot/UAL2_Standard.glb")
	if src != null:
		add_child(src)
		var tgt: Node3D = (load("res://models/kaykit/animations/Rig_Medium_General.glb") as PackedScene).instantiate()
		add_child(tgt)
		var sp: AnimationPlayer = src.find_children("*", "AnimationPlayer", true, false)[0]
		var tp: AnimationPlayer = tgt.find_children("*", "AnimationPlayer", true, false)[0]
		var ssk: Skeleton3D = src.find_children("*", "Skeleton3D", true, false)[0]
		var tsk: Skeleton3D = tgt.find_children("*", "Skeleton3D", true, false)[0]
		tp.add_animation_library("ual", lib)
		var worst := 0.0
		for f in 5:
			var t := 0.43 * f / 4.0
			AnimRetarget._seek(sp, "Sword_Regular_A", t)
			AnimRetarget._seek(tp, "ual/UAL2_Sword_Regular_A", t)
			var sw := AnimRetarget.world_pose(ssk)
			var tw := AnimRetarget.world_pose(tsk)
			for l in [["upperarm.r", "lowerarm.r", "upperarm_r", "lowerarm_r"], ["lowerarm.r", "wrist.r", "lowerarm_r", "hand_r"], ["upperleg.l", "lowerleg.l", "thigh_l", "calf_l"]]:
				var d1: Vector3 = tw[l[1]][1] - tw[l[0]][1]
				var d2: Vector3 = sw[l[3]][1] - sw[l[2]][1]
				worst = maxf(worst, rad_to_deg(d1.angle_to(d2)))
		check(worst < 12.0, "a converted sword swing moves the arms and legs like the original (worst %.1f deg)" % worst)
		src.free()
		tgt.free()
	# The viewer: every clip, marks and notes saved, filters.
	var v = load("res://tests/anim_library.tscn").instantiate()
	v.state_path = OS.get_user_data_dir() + "/anim_notes_test.json"
	DirAccess.remove_absolute(v.state_path)
	add_child(v)
	var by_lib := {}
	for c in v.clips:
		by_lib[c.lib] = by_lib.get(c.lib, 0) + 1
	var extra_ok: bool = by_lib.get("kaykit_extra", 0) > 40 or AnimRetarget.load_library_glb(v.KAYKIT_DIR + v.KAYKIT_UNUSED[0]) == null  # the extra KayKit files are local only (asset_library)
	check(by_lib.get("ual", 0) == 84 and by_lib.get("", 0) > 70 and extra_ok, "the animation library lists every clip (%s)" % by_lib)
	check(v._by_name["Idle_A"].in_game and not v._by_name["UAL2_Slide_Loop"].in_game, "and knows which the game uses")
	check(v._hero.anim.has_animation("ual/UAL2_Slide_Loop"), "the hero can play a converted clip")
	v.set_verdict("UAL2_Slide_Loop", "use")
	v.set_notes("UAL2_Slide_Loop", "dodge while running")
	var saved = JSON.parse_string(FileAccess.get_file_as_string(v.state_path))
	check(saved is Dictionary and saved["UAL2_Slide_Loop"].verdict == "use" and saved["UAL2_Slide_Loop"].notes == "dodge while running", "a mark and a note save to the notes file")
	check(v.matches(v._by_name["UAL2_Slide_Loop"], v.FILTERS.find("Use"), "slide") and not v.matches(v._by_name["UAL2_Slide_Loop"], v.FILTERS.find("Discard"), ""), "the filters find it")
	v.set_verdict("UAL2_Slide_Loop", "use")
	check(v.verdict("UAL2_Slide_Loop") == "", "pressing the same mark again clears it")
	v.free()
	DirAccess.remove_absolute(OS.get_user_data_dir() + "/anim_notes_test.json")

func test_arena_menu() -> void:
	# The endless arena's menus: elements to choose from (no weapon: you find those), and Esc to pause and back.
	check(ArenaMenu.elements().size() >= 2, "elements to choose from")
	_arena.queue_free()
	await _frames(1)
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	var a: EndlessArena = _arena
	check(a.menu != null, "the arena has its menu")
	var esc := InputEventAction.new()
	esc.action = "release_mouse"
	esc.pressed = true
	a.menu._unhandled_input(esc)
	check(a.menu.is_open() and get_tree().paused, "Esc pauses")
	a.menu._unhandled_input(esc)
	check(not a.menu.is_open() and not get_tree().paused, "Esc again resumes")
	a.menu.open_loadout(a.player.god_id)
	check(a.menu.is_open() and get_tree().paused, "the loadout menu pauses the fight")
	a.menu.close()

func test_arena_tactics() -> void:
	# The endless arena's combat (user, 2026-11-19): posture breaks and finishers, shields, perfect
	# dodges, parry for all, witch circles, element reactions, traps, thrown bodies, pickups.
	_arena.queue_free()
	await _frames(1)
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	_arena.setting = 0  # the Colosseum: it has both spikes and fire
	add_child(_arena)
	await _frames(2)
	await _until_on_floor()
	var a: EndlessArena = _arena
	var p: Player = a.player
	var ahead := func(e: Enemy, d := 1.6) -> void:
		e.global_position = p.global_position + p.facing * d
	var hit := func(e: Node, kind: DamageInfo.Kind, amount := 10.0) -> float:
		var info := DamageInfo.make(amount, "Physical", kind, p)
		return Combat.deal(e, info)
	check(EndlessArena.wave_units(1).has(WaveDirector.BASIC_UNIT + WaveDirector.SHIELD_TAG), "shield bearers join from the second wave")
	check(not EndlessArena.DARTER in EndlessArena.wave_units(0) and EndlessArena.DARTER in EndlessArena.wave_units(1) and GameData.text(GameData.unit(EndlessArena.DARTER), "description").contains("goat"),
		"goat-headed Arcadian beast-men join from the second wave")

	# Posture: hits fill it, full breaks it, and a grab finishes a broken enemy.
	var e: Enemy = a.waves.spawn(WaveDirector.BASIC_UNIT)
	e.health.setup(10000.0)
	ahead.call(e)
	await _frames(2)
	check(e.tactics and not e.is_broken(), "arena enemies use tactics")
	for i in 4:
		hit.call(e, DamageInfo.Kind.LIGHT)
	check(e.is_broken(), "four light hits break its posture (poise %.0f)" % e.poise)
	check(p._try_grab(), "a grab on a broken enemy is a finisher")
	check(e.is_dead(), "the finisher kills it outright")
	check(Engine.time_scale < 1.0, "a finisher slows time for a moment")
	HitStop.clear()  # its slow motion runs on the real clock, which barely moves in a headless test

	# Thrown bodies bowl enemies over; the berserker crashing into a wall is left open.
	var b: Enemy = a.waves.spawn(WaveDirector.BASIC_UNIT)
	await _frames(1)
	Enemy.bowled_over([b])
	check(b.is_broken() and b.state == Enemy.State.DOWN, "hit by a thrown body: down and broken")
	b.queue_free()
	var zerk: Enemy = a.waves.spawn(Enemy.CHARGER)
	await _frames(1)
	zerk._crash()
	check(zerk.is_broken(), "a berserker that charges into a wall is broken")
	zerk.queue_free()

	# Shields block from the front only.
	await _frames(int(GameData.tuning.ram_time * 60.0) + 5)  # the finished one's body has stopped knocking into others
	var s: Enemy = a.waves.spawn(WaveDirector.BASIC_UNIT + WaveDirector.SHIELD_TAG)
	s.health.setup(10000.0)
	ahead.call(s, 2.0)
	await _frames(1)
	s.set_physics_process(false)  # hold still: it mustn't turn while we test the facing
	var to_p := p.global_position - s.global_position
	s.rotation.y = atan2(-to_p.x, -to_p.z)
	check(s.shielded and is_zero_approx(hit.call(s, DamageInfo.Kind.LIGHT)), "a shield turns a blow from the front")
	s.rotation.y += PI
	check(hit.call(s, DamageInfo.Kind.LIGHT) > 0.0, "and not from behind")
	s.queue_free()

	# Element reactions: your element (Fire, the forge god) ignites poison; a heavy shatters ice.
	var r: Enemy = a.waves.spawn(WaveDirector.BASIC_UNIT)
	r.health.setup(10000.0)
	ahead.call(r, 3.0)
	await _frames(1)
	Combat.apply_status(r, "poison", 1, null)
	hit.call(r, DamageInfo.Kind.LIGHT)
	check(p.element() == "Fire" and not r.statuses.has("poison"), "Fire on a poisoned enemy ignites the poison")
	Combat.apply_status(r, "ice", 1, null)
	var before := r.health.hp
	var dealt: float = hit.call(r, DamageInfo.Kind.HEAVY, 20.0)
	check(not r.statuses.has("ice") and before - r.health.hp > dealt * 1.5, "a heavy shatters ice for double damage (%.0f lost)" % (before - r.health.hp))
	r.queue_free()

	# A witch's circle bursts where you stood; she has an element.
	var w: Enemy = a.waves.spawn(EndlessArena.CASTER)
	w.global_position = p.global_position + Vector3(8, 0, 8)
	await _frames(1)
	w.set_physics_process(false)
	check(w.element_status in WaveDirector.WITCH_ELEMENTS, "a witch carries an element (%s)" % w.element_status)
	var hp := p.health.hp
	var circle := WitchCircle.cast(w, p.global_position, 10.0, w.element_status)
	await _frames(int(GameData.tuning.witch_circle_delay * 60.0) + 6)
	check(p.health.hp < hp and not is_instance_valid(circle), "standing in a witch's circle hurts")
	p.health.heal(1000.0)
	p.statuses.clear()
	w.queue_free()

	# A perfect dodge slows time and powers up your hits; the dodge key standing still parries.
	var dmg := p.stats.get_stat("damage_pct")
	p._start_dodge(p.facing)
	var blow := DamageInfo.make(10.0, "Physical", DamageInfo.Kind.ENEMY, null)
	check(is_zero_approx(p.take_hit(blow)) and p.stats.get_stat("damage_pct") > dmg, "a perfect dodge powers up your hits")
	HitStop.clear()
	await _frames(40)
	var sc := _scripted()
	sc.press("dodge")
	await _frames(2)
	check(p.state == Player.State.PARRY, "the dodge key with no direction parries, any weapon (state %d)" % p.state)
	await _frames(40)

	# Traps: a body thrown into the spikes dies; the health orb heals.
	var spikes: ArenaHazard = get_tree().get_nodes_in_group("arena_hazards").filter(func(h): return h.kind == "spikes")[0]
	var t: Enemy = a.waves.spawn(WaveDirector.BASIC_UNIT)
	await _frames(1)
	t.throw(Vector3.UP * 2.0, p)
	t.global_position = spikes.global_position + Vector3.UP * 0.5
	await _frames(3)
	check(t.is_dead(), "thrown into the spikes, it dies")
	p.health.hp = 10.0
	ArenaPickup.make(a, p.global_position - Vector3.UP)
	await _frames(3)
	check(p.health.hp > 10.0, "the health orb heals")

func test_training_ground() -> void:
	# User, 2026-11-19: no stamina in the arena; the slide key taps to dash and holds to slide.
	_arena.queue_free()
	await _frames(1)
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	var a: EndlessArena = _arena
	var p: Player = a.player
	var full := p.stamina
	p.spend_stamina(50.0)
	check(p.no_stamina and is_equal_approx(p.stamina, full) and not a.hud._stamina_bar.visible, "nothing costs stamina, and its bar is gone")
	var input: PlayerInput = p.input_source
	check(input.slide_dashes, "the arena's slide key dashes too")
	Input.action_press("slide")
	var i1 := input.read()
	Input.action_release("slide")
	var i2 := input.read()
	check(not i1.slide and not i1.dodge and i2.dodge and i2.dash and not i2.slide, "a tap dashes, once, on release")
	Input.action_press("slide")
	input.read()
	OS.delay_msec(PlayerInput.SLIDE_HOLD_MSEC + 30)
	var held := input.read()
	var still := input.read()
	Input.action_release("slide")
	var after := input.read()
	check(held.slide and held.slide_held and not still.slide and still.slide_held and not after.dodge, "held, it slides (no dash when let go)")
	check(after.aim_point != Vector3.INF, "where you aim is known with no spell key held (each Kaminari pillar lands where you click)")
	check(GameData.tuning.death_launch > 1.3 and GameData.tuning.hurl_boost > 1.3 and Throwable.DEBRIS_SCALE > 1.3, "killing blows launch, throws and debris fly a third farther")

func test_playtest_run_log() -> void:
	# Every run is logged (Council XI): its start (mode, god, seed), and its end (died or left) with time and kills.
	_arena.queue_free()
	await _frames(1)
	check(Playtest.last_event.begins_with("run ended (left)"), "leaving an arena ends its run in the log: %s" % Playtest.last_event)
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	_arena.run_seed = 7
	add_child(_arena)
	await _frames(2)
	check(Playtest.last_event.begins_with("run started: endless_arena,") and Playtest.last_event.ends_with("(seed 7)"),
		"a run's start names its mode, god and seed: %s" % Playtest.last_event)
	var a: EndlessArena = _arena
	a._continue_waves()
	await _frames(40)
	var foe: Enemy = get_tree().get_nodes_in_group("enemies")[0]
	Combat.deal(foe, DamageInfo.make(9999.0, "Physical", DamageInfo.Kind.GODLY_GIFT, a.player))
	await _frames(2)
	a._on_player_died()
	var ended := Playtest.last_event
	check(ended.begins_with("run ended (died) after ") and ", 1 kills" in ended and ended.ends_with("wave 1"),
		"a death ends the run with its time, kills and wave: %s" % ended)
	Playtest.run_ended("left")
	check(Playtest.last_event == ended, "a run that ended in a death isn't ended twice")


func test_endless_waves() -> void:
	# Endless survival: each cleared wave brings a bigger one, kills are counted, and it never ends.
	check(EndlessArena.wave_units(1).size() > EndlessArena.wave_units(0).size(), "each wave is bigger than the last")
	check(EndlessArena.wave_units(0).size() == ceili(EndlessArena.START_SIZE * GameData.tuning.wave_count_mult), "waves are wave_count_mult times bigger")
	check(EndlessArena.wave_units(30).size() > EndlessArena.wave_units(10).size(), "waves keep growing")
	check(EndlessArena.SETTINGS.size() == 4, "four arena settings")
	_arena.queue_free()
	await _frames(1)
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	_arena.run_seed = 7
	add_child(_arena)
	await _frames(2)
	var a: EndlessArena = _arena
	check(a.camera_rig.first_person, "the arena starts in first person")
	a._continue_waves()
	await _frames(40)
	var first: int = EndlessArena.wave_units(0).size()
	check(a.waves.wave == 0 and a.waves.alive() == mini(EndlessArena.ON_FIELD, first) and a.waves.alive() + a.waves.reserve.size() == first,
		"wave 1's %d walk in %d at a time (%d in, %d waiting)" % [first, EndlessArena.ON_FIELD, a.waves.alive(), a.waves.reserve.size()])
	for i in 6:  # kill whoever's in, and the next ones as they come
		for e in get_tree().get_nodes_in_group("enemies"):
			Combat.deal(e, DamageInfo.make(9999.0, "Physical", DamageInfo.Kind.GODLY_GIFT, a.player))
		await _frames(30)
	check(a.kills == first, "every kill is counted (%d of %d)" % [a.kills, first])
	check(EndlessArena.SHOOTER in EndlessArena.wave_units(0) and EndlessArena.CASTER in EndlessArena.wave_units(EndlessArena.CASTER_FROM),
		"waves bring shooters, and casters later")
	check(a.director.attacker_limit() == EndlessArena.ATTACKERS, "fewer enemies swing at you at once")
	var raider: Enemy = a.waves.spawn(WaveDirector.BASIC_UNIT)
	var hit := a.light_hit_damage()
	var hits := ceili(raider.health.max_hp / hit)
	check(is_equal_approx(raider.health.max_hp, hit * GameData.tuning.wave_health_mult * EndlessArena.HITS_TO_KILL[WaveDirector.BASIC_UNIT]), "enemies have wave_health_mult of their hits row")
	check(hits >= 3 and hits <= 4, "a raider takes 3-4 light hits (%d: %.0f hp, %.0f a hit)" % [hits, raider.health.max_hp, hit])
	raider.queue_free()
	await _frames(int(GameData.tuning.wave_gap * 60.0) + 10)
	check(get_tree().get_nodes_in_group("arena_pickups").size() == 1, "a health orb waits between waves")
	check(a.waves.wave == 1 and a.waves.alive() + a.waves.reserve.size() == EndlessArena.wave_units(1).size(), "wave 2 follows, bigger (%d)" % (a.waves.alive() + a.waves.reserve.size()))
	# Pacing: one fighter closes in at a time, and a shooter may fire beside it.
	var d: CrowdDirector = a.director
	var fighters: Array = []
	for k in EndlessArena.ATTACKERS + 1:
		fighters.append(a.waves.spawn(WaveDirector.BASIC_UNIT))
	var sh: Enemy = a.waves.spawn(EndlessArena.SHOOTER)
	await _frames(1)
	d._holders.clear()
	var granted := fighters.filter(func(f): return d.request_token(f)).size()
	check(granted == EndlessArena.ATTACKERS and d.request_token(sh) and d.full(),
		"%d fighters at a time (user, 2026-11-24), the next waits, and a shooter beside them (%d got in)" % [EndlessArena.ATTACKERS, granted])
	# The barrel: one in your hand outlasts the next pause, then goes.
	a._leave_supplies()
	var barrel: Throwable = a._supplies[-1]
	barrel.held_by = a.player
	a._leave_supplies()
	check(not barrel.is_queued_for_deletion() and barrel in a._supplies, "a barrel in your hand stays through the next pause")
	barrel.held_by = null
	a._leave_supplies()
	check(barrel.is_queued_for_deletion(), "put down, it goes the pause after")
	# Death stops the waves: nobody joins, and no wave is cleared behind "You fell".
	a.waves.running = true
	a.waves.reserve = [WaveDirector.BASIC_UNIT]
	a._on_player_died()
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await _frames(30)
	check(a.waves.reserve.size() == 1 and not a.waves.running, "once you fall no reinforcements come")

func test_arena_textures() -> void:
	# User, 2026-11-19: their grass picture on the arena floor, their stone picture on its walls.
	_arena.queue_free()
	await _frames(1)
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	_arena.setting = 0  # the Colosseum: the only setting on the arena model
	add_child(_arena)
	await _frames(2)
	var looks := _arena.find_children("arena", "MeshInstance3D", true, false).map(func(m): return m.material_override)
	var mat := looks[0] as ShaderMaterial if looks.size() == 1 else null
	check(mat != null and mat.get_shader_parameter("grass").resource_path == "res://textures/grass.png"
		and mat.get_shader_parameter("stone").resource_path == "res://textures/stone_masonry.png"
		and mat.get_shader_parameter("grass_gain") != Vector3.ONE,
		"the arena model wears the grass and stone pictures, each shading its own color")

## The fantasy pivot (2026-11-19): full-resolution rendering, a golden-hour sky with haze and glow,
## and motes of magic drifting over the floor.
func test_arena_look() -> void:
	check(not Engine.has_singleton("RetroLook") and get_tree().root.get_node_or_null("RetroLook") == null, "no retro pixel filter over the world")
	var env: Environment = (_arena.find_children("*", "WorldEnvironment", true, false)[0] as WorldEnvironment).environment
	check(env.fog_enabled and env.glow_enabled and env.ssao_enabled and env.tonemap_mode != Environment.TONE_MAPPER_LINEAR,
		"the arena has haze, glow, ambient occlusion and a filmic tone map")
	var motes: GPUParticles3D = _arena.get_node_or_null("Motes")
	check(motes != null and motes.amount == GameData.tuning.arena_motes, "motes of magic drift over the arena (%d)" % (motes.amount if motes != null else 0))
	var kept := GameData.tuning.arena_motes
	GameData.tuning.arena_motes = 0
	var bare := ARENA.instantiate()
	bare.auto_start = false
	add_child(bare)
	await _frames(1)
	check(bare.get_node_or_null("Motes") == null, "arena_motes 0 turns them off")
	bare.queue_free()
	GameData.tuning.arena_motes = kept
	await _frames(1)

## The fantasy pivot (2026-11-19): the endless arena fights mythical foes, each with a model.
func test_mythical_roster() -> void:
	var seen := {}
	for w in 12:
		for token in EndlessArena.wave_units(w):
			seen[str(token).trim_suffix(WaveDirector.SHIELD_TAG)] = true
	# The roster (user, 2026-11-21): skeletons and goblins, goblin archers and the gorgon, barbarians and
	# goat-men charging, the cyclops and the troll; orcs and minotaurs (2026-11-24).
	check(seen.size() == 11 and seen.has(EndlessArena.ROSTER.boss), "ten kinds and a boss fight in the waves (%s)" % ", ".join(seen.keys()))
	for id in [WaveDirector.BASIC_UNIT, EndlessArena.BASIC_ALT, EndlessArena.SHOOTER, EndlessArena.CASTER, WaveDirector.TOUGH_UNIT,
			EndlessArena.DARTER, WaveDirector.LARGE_UNIT, EndlessArena.LARGE_ALT]:
		check(seen.has(id) and not GameData.unit(id).is_empty() and EndlessArena.HITS_TO_KILL.has(id), "%s fights in the waves and has a row" % id)
		var e: Enemy = _arena.waves.spawn(id, _arena.player.global_position + Vector3(0, 0, -10))
		await _frames(1)
		check(e.model != null, "%s has a model" % id)
		e.queue_free()
	# Each setting fights its own roster (rework plan phase 2), drawn from the same kinds.
	for look in EndlessArena.SETTINGS:
		for token in EndlessArena.wave_units(11, look.get("roster", {})):
			check(seen.has(str(token).trim_suffix(WaveDirector.SHIELD_TAG)), "%s sends known kinds (%s)" % [look.name, token])
	var town: Array = EndlessArena.wave_units(7, EndlessArena.SETTINGS[1].roster)
	check(not EndlessArena.DARTER in town and town.has(EndlessArena.LARGE_ALT), "the Western Town sends barbarians and the troll")
	# A boss every BOSS_EVERY waves, the setting's own (phase 5); six settings in all (phase 6).
	check(EndlessArena.wave_units(EndlessArena.BOSS_EVERY - 1).has("barb_warlord") and not EndlessArena.wave_units(0).has("barb_warlord"), "a boss joins every fifth wave")
	check(EndlessArena.SETTINGS.size() == 4, "four arena settings")
	for look in EndlessArena.SETTINGS:
		var boss: String = EndlessArena.ROSTER.merged(look.get("roster", {}), true).boss
		check(GameData.text(GameData.unit(boss), "role") in ["Boss", "Miniboss"] and EndlessArena.HITS_TO_KILL.has(boss), "%s has a boss with a boss row (%s)" % [look.name, boss])
	# Each setting's chain look (rework plan phase 4).
	var skin := Chain.new(_arena.player).skin
	skin.merge(EndlessArena.SETTINGS[1].chain, true)
	check(skin.color == EndlessArena.SETTINGS[1].chain.color and skin.has("glow"), "the Western Town's chain is its own colour, the rest kept")
	check(Enemy.CHARGER == WaveDirector.TOUGH_UNIT and GameData.text(GameData.unit(EndlessArena.CASTER), "role") == "Magic", "the barbarian charges and the gorgon casts")
	# Orc and Minotaur (2026-11-24): the orc brute from wave 2, one in six, slower and harder-hitting than a
	# skeleton; the minotaur charges and shares the tough slots from the barbarian's first wave.
	var w1 := EndlessArena.wave_units(EndlessArena.BRUTE_FROM)
	check(not EndlessArena.BRUTE in EndlessArena.wave_units(0) and w1.count(EndlessArena.BRUTE) >= w1.size() / 8,
		"orcs come from wave 2, about one in six (%d of %d)" % [w1.count(EndlessArena.BRUTE), w1.size()])
	var orc := GameData.unit(EndlessArena.BRUTE)
	var skel := GameData.unit(WaveDirector.BASIC_UNIT)
	check(GameData.num(orc, "move_speed") < GameData.num(skel, "move_speed") and GameData.num(orc, "damage") > GameData.num(skel, "damage"),
		"the orc is a brute: slower than a skeleton, hits harder")
	var wt := EndlessArena.wave_units(EndlessArena.TOUGH_FROM)
	check(EndlessArena.TOUGH_ALT in wt and WaveDirector.TOUGH_UNIT in wt and EndlessArena.TOUGH_ALT in Enemy.CHARGERS
		and EndlessArena.HITS_TO_KILL.has(EndlessArena.BRUTE) and EndlessArena.HITS_TO_KILL.has(EndlessArena.TOUGH_ALT),
		"minotaurs charge and share the tough slots with the barbarians")
	await _frames(1)

func test_tutorial() -> void:
	# The tutorial (user, 2026-11-20): each lesson goes on once its move is made, with foes to practise on.
	_arena.queue_free()
	await _frames(1)
	_arena = load(TutorialArena.SCENE).instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	await _until_on_floor()
	var a: TutorialArena = _arena
	var p: Player = a.player
	check(a.waves.reserve.is_empty() and not a.waves.running, "the tutorial has no waves")
	a.start_tutorial()
	await _frames(2)
	check(a.step == 0 and p.god_mode, "the tutorial begins at the first lesson and nothing hurts you")
	check(a._foes.size() == TutorialArena.FOES, "skeletons stand by to practise on")
	check(not a.hud._message.text.contains("{"), "the prompt shows your keys")
	p.chain.mode = Chain.Mode.ROPE
	await _frames(2)
	p.chain.mode = Chain.Mode.OFF
	p.state = Player.State.GRAB
	await _frames(2)
	p.state = Player.State.FREE
	check(a.step == 2, "hooking and reeling pass their lessons")
	p.grabber._throw = 0.0
	await _frames(2)
	p.grabber._throw = -1.0
	check(a.step == 3, "a hurl passes its lesson")
	for mode in [Chain.Mode.YANK, Chain.Mode.ROPE]:
		p.chain.mode = mode
		await _frames(2)
	p.chain.mode = Chain.Mode.OFF
	await _frames(2)
	check(a.step == 5 and is_instance_valid(a._cyclops), "the chain moves pass, and a cyclops comes for the drop kick")
	p.chain.mode = Chain.Mode.PULL
	await _frames(2)
	p.chain.mode = Chain.Mode.OFF
	check(a.step == 6 and get_tree().get_nodes_in_group("weapon_pickups").size() > 0, "the drop kick passes, and a weapon lies ready (step %d, holding %s)" % [a.step, p.weapon_id])
	p.equip("warhammer")
	await _frames(2)
	p.throw_weapon(0.0)
	await _frames(2)
	p.equip("warhammer")
	await _frames(2)
	check(a.step == a.steps.size(), "taking up, throwing and taking back a weapon finish the tutorial")

func test_test_arena_and_start_menu() -> void:
	# Test mode (user, 2026-11-20): no enemies, switch element at will, no cooldowns, props to smash.
	var menu: StartMenu = load(StartMenu.SCENE).instantiate()
	add_child(menu)
	check(menu.find_children("*", "Button", true, false).size() == 8 + FieldBattle.MAPS.size() + 1, "the start menu has Pantheon Valley, Tutorial, Play, Field Battle, Test, Jail, Controls and Quit, and the map list with Back")
	var first := ControlsMenu.open(menu)
	check(ControlsMenu.open(menu) == first and menu.get_children().filter(func(c): return c is ControlsMenu).size() == 1, "opening Controls twice shows one screen")
	first._start_waiting("jump")
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	check(first._clicks_button(press, first._rows["dodge"]) and not first._clicks_button(press, first._rows["jump"]), "a left click on another row is that row; on the waiting row it binds")
	press.button_index = MOUSE_BUTTON_RIGHT
	check(not first._clicks_button(press, first._rows["dodge"]), "any other mouse button binds, wherever the pointer is")
	first.free()
	menu.queue_free()
	_arena.queue_free()
	await _frames(1)
	_arena = load(TestArena.SCENE).instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	var a: TestArena = _arena
	var p: Player = a.player
	a.start_test()
	await _frames(2)
	check(get_tree().get_nodes_in_group("enemies").is_empty() and a.waves.reserve.is_empty(), "test mode has no enemies")
	check(get_tree().get_nodes_in_group("breakables").size() == TestArena.TARGETS.size(), "a ring of props stands ready to smash")
	var jar: Node3D = a._targets[TestArena.TARGETS.find("amphora")]
	var jar_box := AABB()
	for m: MeshInstance3D in jar.find_children("*", "MeshInstance3D", true, false):
		jar_box = jar_box.merge(m.get_aabb()) if jar_box.size != Vector3.ZERO else m.get_aabb()
	check(jar_box.size.y > 0.8 and jar_box.size.y < 1.0 and jar_box.size.x < 0.6, "the Sculta amphora stands upright at its size")
	check(p.god_mode, "nothing hurts you in test mode")
	a.switch_element(1)
	check(p.god_id == ArenaMenu.elements()[1], "a number key switches your element")
	p.abilities.remaining["Ultimate"] = 30.0
	await _frames(2)
	check(p.abilities.ready_in("Ultimate") == 0.0, "spells have no cooldown")
	var b: Breakable = get_tree().get_nodes_in_group("breakables")[0]
	b.smash(p.global_position)
	await _frames(2)
	check(a._targets.size() == TestArena.TARGETS.size() + TestArena.CLEAVE_TARGETS.size() - 1, "a smashed prop is gone")

## The jail (user, 2026-11-26): a barred cell per enemy Play sends; only the ones you defeated stand inside.
func test_museum() -> void:
	DirAccess.remove_absolute(Jail.path)
	Jail.unlock(EndlessArena.BASIC_ALT)
	check(Jail.unlocked() == [EndlessArena.BASIC_ALT], "a defeated enemy is saved")
	_arena.queue_free()
	await _frames(1)
	_arena = load(MuseumArena.MUSEUM_SCENE).instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	var a: MuseumArena = _arena
	a.start_test()
	await _frames(3)
	var shown := get_tree().get_nodes_in_group("enemies")
	check(shown.size() == 1 and shown[0].unit_id == EndlessArena.BASIC_ALT, "only the defeated enemy stands in its cell")
	check(not shown[0].is_physics_processing() and shown[0].global_position.distance_to(a.player.global_position) > 5.0, "it stands still, away from you")
	var to_mid := -Vector3(shown[0].global_position.x, 0, shown[0].global_position.z).normalized()
	check(Vector3(sin(shown[0].rotation.y), 0, cos(shown[0].rotation.y)).dot(to_mid) > 0.99, "it faces the middle of the ring")
	var mid := Vector3(0, shown[0].global_position.y + 1.0, 0)
	var ray := PhysicsRayQueryParameters3D.create(mid, shown[0].global_position + Vector3.UP, 0b001)
	var hit := a.get_world_3d().direct_space_state.intersect_ray(ray)
	check(not hit.is_empty() and hit.collider is StaticBody3D and hit.position.distance_to(shown[0].global_position) < 2.0, "the bars are solid: the cell door blocks the way in")
	var signs := a.find_children("*", "Label3D", true, false)
	check(signs.size() == EndlessArena.HITS_TO_KILL.size() and signs.filter(func(l): return l.text == "?").size() == signs.size() - 1, "every enemy has a cell; the uncaught ones are empty")
	var e: Enemy = shown[0]
	DirAccess.remove_absolute(Jail.path)
	e.health.take(99999.0)
	check(Jail.unlocked().is_empty(), "a kill outside Play (Test, Tutorial, the jail) doesn't unlock it")
	_arena.queue_free()
	await _frames(1)
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	_arena.waves.spawn(EndlessArena.BASIC_ALT, _arena.player.global_position + Vector3(6.0, 0.0, 0.0)).health.take(99999.0)
	check(EndlessArena.BASIC_ALT in Jail.unlocked(), "killing an enemy in Play unlocks it")
	DirAccess.remove_absolute(Jail.path)

func test_walls_and_ledges() -> void:
	# User, 2026-11-20: 33% faster, 25% less gravity (then 20% more: 13.5), and walls to run, jump off, climb and chain up.
	var p: Player = _arena.player
	var t: CombatTuning = GameData.tuning
	check(is_equal_approx(t.move_speed, 5.0) and is_equal_approx(t.sprint_speed, 13.0) and is_equal_approx(t.gravity, 20.0),
		"33%% faster (walk %.2f, sprint %.2f), gravity (%.2f)" % [t.move_speed, t.sprint_speed, t.gravity])
	await _until_on_floor()
	var s := _scripted()
	var start := p.global_position
	var fwd: Vector3 = Vector3.FORWARD  # aim_yaw 0: forward is -z
	var right := Vector3.RIGHT
	# Climb: push into a mossy wall and you go up it and over onto the top.
	var cliff := ArenaCourse.block(_arena, start + fwd * 4.0 + Vector3.UP * 2.0, Vector3(4.0, 4.0, 6.0), 0.0, true)
	var climbed := false
	for i in 240:
		s.hold({"move": Vector2(0.0, 1.0)}, 1)
		await _frames(1)
		climbed = climbed or p.climbing
		if climbed and p.is_on_floor() and p.global_position.y > start.y + 3.9:
			break  # on top: stop before walking off the back
	check(climbed and p.global_position.y > start.y + 3.9 and p.is_on_floor(), "you climb a mossy wall and stand on top (%.1f m up)" % (p.global_position.y - start.y))
	cliff.queue_free()
	p.global_position = start
	p.velocity = Vector3.ZERO
	await _frames(2)
	await _until_on_floor()
	# Wall run: sprint, jump, and drift into a long stone wall on your left.
	var wall := ArenaCourse.block(_arena, start + right * -1.2 + fwd * 14.0 + Vector3.UP * 3.0, Vector3(0.6, 6.0, 30.0), 0.0)
	s.hold({"move": Vector2(0.0, 1.0), "sprint": true}, 20)
	s.hold({"move": Vector2(0.0, 1.0), "sprint": true, "jump": true}, 1)
	await _frames(21)
	var ran := 0
	var top_speed := 0.0
	for i in 50:
		s.hold({"move": Vector2(-0.5, 1.0), "sprint": true}, 1)
		await _frames(1)
		if p.wall_running:
			ran += 1
			top_speed = maxf(top_speed, _horizontal_speed())
	check(ran > 10 and top_speed >= t.wall_run_speed * 0.9, "you run along the wall (%d frames, %.1f m/s)" % [ran, top_speed])
	# Wall jump: off it, up and away.
	s.hold({"move": Vector2(-0.5, 1.0), "sprint": true, "jump": true}, 1)
	await _frames(1)
	check(p.velocity.y > t.wall_jump_up - 1.0 and p.velocity.x > 2.0, "a jump off the wall goes up and away (up %.1f, out %.1f)" % [p.velocity.y, p.velocity.x])
	wall.queue_free()
	p.global_position = start
	p.velocity = Vector3.ZERO
	await _frames(2)
	await _until_on_floor()
	# Sling: hold grab aiming at the ring on a tall wall's lip; the chain hauls you up onto the top.
	var tower := ArenaCourse.block(_arena, start + fwd * 12.0 + Vector3.UP * 4.0, Vector3(4.0, 8.0, 4.0), 0.0)
	var ring := LedgeAnchor.make(_arena, start + fwd * 9.9 + Vector3.UP * 7.7, 0.0)
	var grab_frames := ceili(t.grab_hold_time * 60.0) + 2
	s.hold({"light": true, "light_held": true, "crosshair": ring.global_position}, 1)
	s.hold({"light_held": true, "crosshair": ring.global_position}, grab_frames + 20)
	var slung := false
	for i in grab_frames + 120:
		await _frames(1)
		slung = slung or (p.state == Player.State.CHAIN and p.chain.mode == Chain.Mode.SLING)
	check(slung and p.global_position.y > start.y + 7.9 and p.global_position.z < start.z - 10.0, "the chain slings you up onto the tower (%.1f m up, %.1f m in)" % [p.global_position.y - start.y, start.z - p.global_position.z])
	tower.queue_free()
	ring.queue_free()
	# Column swing (rework plan phase 1): hold grab on a column's ring, swing round it, let go to fling off.
	p.global_position = start
	p.velocity = Vector3.ZERO
	await _frames(2)
	await _until_on_floor()
	var column := ArenaCourse.block(_arena, start + fwd * 5.0 + Vector3.UP * 2.5, Vector3(1.4, 5.0, 1.4), 0.0)
	var post := LedgeAnchor.make(_arena, start + fwd * 4.25 + Vector3.UP * 4.6, 0.0)
	post.swing = true
	s.hold({"light": true, "light_held": true, "crosshair": post.global_position}, 1)
	s.hold({"light_held": true, "crosshair": post.global_position}, grab_frames + 40)
	var orbited := 0
	var gaps: Array = []
	for i in grab_frames + 40:
		await _frames(1)
		if p.state == Player.State.CHAIN and p.chain.mode == Chain.Mode.ORBIT:
			orbited += 1
			gaps.append(Chain._flat(p.global_position - post.global_position).length())
	await _frames(2)
	var gap_ok: bool = gaps.size() > 10 and absf(float(gaps[-1]) - float(gaps[0])) < 1.0
	check(orbited > 20 and gap_ok, "the chain swings you around a column (%d frames)" % orbited)
	check(p.chain.mode == Chain.Mode.OFF and _horizontal_speed() > t.column_swing_speed * 0.5, "letting go flings you off the column (%.1f m/s)" % _horizontal_speed())
	column.queue_free()
	post.queue_free()
	p.input_source = null

## Rework plan phases 6 and 7: every setting builds.
func test_rework_settings_and_guns() -> void:
	for i in EndlessArena.SETTINGS.size():
		_arena.queue_free()
		await _frames(1)
		_arena = ENDLESS.instantiate()
		_arena.auto_start = false
		_arena.setting = i
		add_child(_arena)
		await _frames(2)
		check(_arena.player != null and _arena.get_tree().get_nodes_in_group("ledge_anchors").size() > 0, "%s builds" % EndlessArena.SETTINGS[i].name)
		# Level planner layouts: solid ground where enemies come in, and the setting's own spawn ring.
		var look: Dictionary = EndlessArena.SETTINGS[i]
		var edge: float = look.spawn * 0.75
		var floor_ok := true
		for a in [0.3, 1.9, 3.5, 5.1]:
			var y: float = _arena.waves.ground_y(cos(a) * edge, sin(a) * edge)
			floor_ok = floor_ok and y > -0.5 and y < 12.0
		check(floor_ok and _arena.waves.spawn_radius == look.spawn, "%s has ground where its enemies come in" % look.name)
		# Themed ways in: every enemy appears at one of the setting's points, standing on something.
		var pts: Array = _arena.waves.spawn_points
		var e: Enemy = _arena.waves.spawn(EndlessArena.BASIC_ALT)
		var flat := Vector2(e.global_position.x, e.global_position.z)
		var at_point := pts.any(func(p): return flat.distance_to(Vector2(p.x, p.z)) < 1.5)
		check(pts.size() >= 8 and at_point and e.global_position.y > -0.5, "%s sends enemies in by its own ways (%s)" % [look.name, e.global_position])
		e.queue_free()

## Level planner: after each boss a gate opens; through it the run goes on in a setting not yet seen.
func test_exit_gate() -> void:
	_arena.queue_free()
	await _frames(1)
	EndlessArena.carry = {}
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	_arena.setting = 0
	add_child(_arena)
	await _frames(2)
	var a: EndlessArena = _arena
	a._on_wave_cleared(EndlessArena.BOSS_EVERY - 2)
	check(a.gate == null, "no gate after an ordinary wave")
	a._on_wave_cleared(EndlessArena.BOSS_EVERY - 1)
	check(a.gate != null and a.gate.is_inside_tree(), "a gate opens once the boss wave is cleared")
	var seen := {}
	for i in 20:
		seen[a.next_setting()] = true
	check(not seen.has(0) and seen.size() == EndlessArena.SETTINGS.size() - 1, "the gate leads to a setting not yet fought in (%s)" % [seen.keys()])
	# What the gate carries, as go_through_gate leaves it, starts the next setting mid-run.
	var logged := Playtest.last_event
	EndlessArena.carry = {"setting": 2, "wave": EndlessArena.BOSS_EVERY, "kills": 37, "hp": 120.0, "weapon": "naginata"}
	_arena.queue_free()
	await _frames(1)
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	a = _arena
	check(a.setting == 2 and a.kills == 37 and a.player.weapon_id == "naginata" and absf(a.player.health.hp - 120.0) < 5.0,
		"the run's kills, weapon and health come through the gate (%d, %d, %s, %.0f)" % [a.setting, a.kills, a.player.weapon_id, a.player.health.hp])
	check(EndlessArena.visited.has(0) and EndlessArena.visited.has(2) and EndlessArena.carry.is_empty(), "both settings count as seen")
	check(Playtest.last_event == logged, "the gate neither ends nor starts a run in the log (%s)" % Playtest.last_event)
	a._continue_waves()
	check(a.waves.wave == EndlessArena.BOSS_EVERY, "the waves go on from where they were (wave %d)" % (a.waves.wave + 1))
	EndlessArena.carry = {}

## Test's layout picker: L starts Test over in the next layout, and it opens in the picked one.
func test_test_layout_picker() -> void:
	_arena.queue_free()
	await _frames(1)
	TestArena.layout = 3
	_arena = load(TestArena.SCENE).instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	check(_arena.setting == 3 and _arena.get_tree().get_nodes_in_group("ledge_anchors").size() > 0, "Test opens in the picked layout (%d)" % _arena.setting)
	TestArena.layout = 0

func test_field_battle() -> void:
	# Field battle (user, 2026-11-28): a small band against regiments crossing a river valley; rout them to win.
	_arena.queue_free()
	await _frames(1)
	_arena = load(FieldBattle.SCENE).instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	var f: FieldBattle = _arena
	f.player.god_mode = true
	f.menu.open_pause()
	var change := f.menu.find_children("*", "Button", true, false).filter(func(b): return b.text == "Change element")
	check(change.size() == 1, "the field battle's pause menu can change your element")
	change[0].pressed.emit()
	check(f.menu._mode == "loadout" and f.menu.loadout_chosen.is_connected(f._on_loadout_chosen), "it opens the element choice, and Fight! is answered")
	f.menu.close()
	check(ProjectSettings.get_setting("rendering/mesh_lod/lod_change/threshold_pixels") == 0.0, "far soldiers keep their full models (the automatic LOD flattened them)")
	check(f.alive(1).size() == FieldBattle.ALLIES * FieldBattle.LINE_BLOCKS and f.alive(0).size() == FieldBattle.REGIMENTS * FieldBattle.REG_COLS * FieldBattle.REG_ROWS, "a battle line of 100 against 400 of theirs")
	var ally: Enemy = f.armies[1][0]
	var foe: Enemy = f.armies[0][0]
	check(ally.is_in_group("allies") and not ally.is_in_group("enemies") and foe.is_in_group("enemies"), "your soldiers are out of your swings' search")
	check(ally._pick_target() is Enemy and (ally._pick_target() as Enemy).team == 0, "your soldier picks a foe from their army")
	check(foe.march.size() == 2 and absf(foe.march[1].z) > FieldBattle.RIVER_HALF, "a regiment marches over the river")
	var roles := {}
	for e: Enemy in f.armies[0]:
		roles[GameData.text(e.unit, "role")] = true
	check(roles.has("Ranged") and roles.has("Magic") and roles.has("Large"), "their army has archers, mages and large units (%s)" % ", ".join(roles.keys()))
	var archer: Enemy = f.armies[0].filter(func(e): return GameData.text(e.unit, "role") == "Ranged")[0]
	archer.target = ally
	var arrow_count := get_tree().get_nodes_in_group("projectiles").size()
	archer._shoot(DamageInfo.make(1.0, "Physical", DamageInfo.Kind.ENEMY, archer), "Physical")
	var arrows := get_tree().get_nodes_in_group("projectiles")
	check(arrows.size() == arrow_count + 1 and arrows[-1].player == ally, "an archer's arrow flies at the soldier it aims at")
	check(FieldBattle.height(0, 0) < FieldBattle.WATER_Y - 2.0 and FieldBattle.height(FieldBattle.FORD_X, 0) > FieldBattle.FORD_DEPTH - 0.1, "the river is deep but the fords are shallow")
	check(absf(f.waves.ground_y(0, 0)) < 0.1, "the bridge spans the river level with its banks")
	var start := Time.get_ticks_usec()
	await _frames(60)
	print("      field battle, %d soldiers: %.2f ms per frame (headless)" % [f.armies[0].size() + f.armies[1].size(), (Time.get_ticks_usec() - start) / 60.0 / 1000.0])
	check(foe.global_position.z > -100.0 - 0.5 or foe.is_dead(), "the regiments march toward the river")
	check(f.regiments.size() == FieldBattle.REGIMENTS + FieldBattle.LINE_BLOCKS, "twenty enemy regiments and your five blocks")
	var flank: FieldBattle.Regiment = f.regiments[1]
	check(flank.hold != Vector3.INF and flank.center.distance_to(flank.hold) < 1.0 and absf(flank.hold.x) > 1.0, "a line block holds its place beside you until foes come near")
	var band: FieldBattle.Regiment = f.regiments[0]
	var near_slot := band.living().filter(func(e): return e.slot.distance_to(e.global_position) < 2.5)
	check(near_slot.size() >= band.living().size() * 0.8, "your band keeps its block near you")
	var reg: FieldBattle.Regiment = f.regiments[1]
	for e: Enemy in reg.living():
		e.march.clear()  # as if across the river
		e.global_position = Vector3(e.slot.x, e.global_position.y, e.slot.z)
	await _frames(40)
	check(reg.goal != Vector3.INF and reg.living().all(func(e): return e.slot.distance_to(e.global_position) < 2.5 or e.target != null and e.global_position.distance_to(e.target.global_position) < GameData.tuning.formation_break + 1.0), "a regiment picks one target together and its men keep their slots")
	var front: Vector3 = reg.living()[0].slot
	check(reg.living().all(func(e): return e.slot.distance_to(front) < FieldBattle.SPACING * 6.0), "the block holds together while it advances")
	var gone: Enemy = reg.men[0]
	gone.free()  # a fallen man removed from the field (the run logged an error for it every tick)
	reg.place()
	check(reg.men.size() > 1 and reg.living().size() == reg.men.size() - 1, "a regiment places its men past one that has been removed")
	for e: Enemy in f.alive(0).slice(0, roundi(f.armies[0].size() * 0.85)):
		Combat.deal(e, DamageInfo.make(99999.0, "Physical", DamageInfo.Kind.LIGHT, f.player))
	await _frames(2)
	check(f.won and f.alive(0).all(func(e): return e.fleeing), "they rout once most have fallen: the rest run")


func test_field_battle_element() -> void:
	# Field battle asks for your element first; the pick is the one you fight with.
	_arena.queue_free()
	await _frames(1)
	var picked := Arena.loadout_picked
	Arena.loadout_picked = false
	_arena = load(FieldBattle.SCENE).instantiate()
	add_child(_arena)
	var f: FieldBattle = _arena
	check(f.menu._mode == "loadout" and get_tree().paused and f.armies[0].is_empty(), "the field battle opens on the element choice, the armies not yet raised")
	f.menu.close()
	_arena.free()
	Arena.loadout_picked = true
	Flow.practice_god = "storm_god"
	_arena = load(FieldBattle.SCENE).instantiate()
	add_child(_arena)
	f = _arena
	check(f.player.god_id == "storm_god" and not f.menu.is_open() and not f.armies[0].is_empty(), "once picked, the battle starts with that element")
	Flow.practice_god = ""
	Arena.loadout_picked = picked
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await _frames(2)


func test_field_battle_swings() -> void:
	# Trees, bridge arches and fort ruins to swing on (user, 2026-12-03): the chain bites each one overhead.
	_arena.queue_free()
	await _frames(1)
	_arena = load(FieldBattle.SCENE).instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	var f: FieldBattle = _arena
	var p := f.player
	p.god_mode = true
	for e: Enemy in f.armies[0] + f.armies[1]:
		e.queue_free()  # an empty field: enemies are hooked before surfaces
	await _frames(2)
	var trees := get_tree().get_nodes_in_group("trees")
	check(trees.size() > 50, "woods along the valley (%d trees)" % trees.size())
	check(get_tree().get_nodes_in_group("ledge_anchors").size() == 6, "a ring on each ruined tower")
	var s := _scripted()
	var tree: Node3D = trees[3]  # on your bank
	var crown := PhysicsRayQueryParameters3D.create(tree.position + Vector3(1.5, 30, 0), tree.position + Vector3(1.5, 4, 0), Chain.CATCH_LAYER)
	var top := f.get_world_3d().direct_space_state.intersect_ray(crown)
	check(not top.is_empty(), "a tree's crown catches the chain")
	crown.collision_mask = 0b001
	check(f.get_world_3d().direct_space_state.intersect_ray(crown).is_empty(), "but you and the camera pass through it")
	if top.is_empty():
		return
	var ring: LedgeAnchor = get_tree().get_nodes_in_group("ledge_anchors")[0]
	p.global_position = ring.global_position + Vector3(10, -8, 0)
	await _frames(2)
	var by := PlayerIntent.new()
	by.chain_point = ring.global_position + Vector3(0, -5, 0)
	check(p.chain.find_target(by) is Chain.Spot, "the wall near a ring can be hooked")
	by.chain_point = ring.global_position
	check(p.chain.find_target(by) == ring, "and the ring itself when aimed at")
	for spot: Array in [["bridge arch", Vector3(0, 0.1, 17), Vector3(0, 11.5, 9)], ["fort arch", Vector3(0, 0.1, 68), Vector3(0, 10.5, 60)], ["tree", tree.position + Vector3(1.5, 0.1, 8), top.position - Vector3.UP * 0.3]]:
		p.velocity = Vector3.ZERO
		p.global_position = spot[1]
		p.facing = Vector3.FORWARD
		await _frames(10)
		var aim := PlayerIntent.new()
		aim.crosshair = spot[2]
		var hit: Node3D = p.chain.find_target(aim)
		check(hit is Chain.Spot, "the chain bites the %s (%s)" % [spot[0], hit])
		if not hit is Chain.Spot:
			continue
		p._set_state(Player.State.CHAIN)
		p.chain.fire(hit)
		s.hold({"light_held": true}, 30)
		await _frames(30)
		check(p.chain.mode == Chain.Mode.PENDULUM, "and you swing from it")
		s.hold({}, 2)
		await _frames(4)


func test_field_battle_400() -> void:
	# Big battles (user, 2026-11-28: 400 enemies and your 20): the full battle must stay under a frame budget headless.
	_arena.queue_free()
	await _frames(1)
	_arena = load(FieldBattle.SCENE).instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	var f: FieldBattle = _arena
	f.player.god_mode = true
	await _frames(10)
	var start := Time.get_ticks_usec()
	await _frames(60)
	var ms := (Time.get_ticks_usec() - start) / 60.0 / 1000.0
	var waits := {}
	for e: Enemy in f.alive(0):
		waits[e._skip_left] = true
	check(waits.size() >= 4, "the soldiers take turns thinking, not all in one tick (%d turns)" % waits.size())
	# Far soldiers are drawn by the GPU (FarCrowd, 2026-12-03); near ones wear their real model.
	var far: Array = f.alive(0).filter(func(e): return e._far)
	check(far.size() > 300 and far.all(func(e): return not e._visual.visible and e.far_kind.data[e.far_row + 10] == 1.0), "far soldiers are drawn by the GPU crowd (%d)" % far.size())
	var marcher: Enemy = far[-1]
	check(marcher.far_kind.bake.clips.size() >= 5, "their clips are baked")
	var d: PackedFloat32Array = marcher.far_kind.data
	check(d[marcher.far_row + 9] >= 3.0 / 60.0 and Vector3(d[marcher.far_row], 0, d[marcher.far_row + 2]).distance_to(Vector3(d[marcher.far_row + 4], 0, d[marcher.far_row + 6])) > 0.1, "and glide from think to think")
	marcher.throw(Vector3(0, 6, 4), f.player)
	check(not marcher._far and marcher._visual.visible and marcher.far_kind.data[marcher.far_row + 10] == 0.0, "thrown, it wears its real model again")
	var slain: Enemy = far[0]
	Combat.deal(slain, DamageInfo.make(99999.0, "Physical", DamageInfo.Kind.LIGHT, f.player))
	check(slain.is_dead() and not slain._far and slain._visual.visible, "so does one that falls")
	var freed: Enemy = far[1]
	var k: FarCrowd.Kind = freed.far_kind
	var row: int = freed.far_row
	freed.free()
	check(k.data[row + 10] == 0.0, "one removed leaves the draw")
	print("      field battle, %d soldiers: %.2f ms per frame (headless)" % [f.alive(0).size() + f.alive(1).size(), ms])
	check(ms < 25.0, "500 soldiers (400 and your line of 100) run under 25 ms a frame headless (%.1f)" % ms)


func test_field_battle_maps() -> void:
	# Field battle maps (user, 2026-12-05): each one builds, and both armies spawn on it.
	for id in FieldBattle.MAPS:
		_arena.queue_free()
		await _frames(1)
		FieldBattle.map = id
		_arena = load(FieldBattle.SCENE).instantiate()
		_arena.auto_start = false
		add_child(_arena)
		await _frames(2)
		var f: FieldBattle = _arena
		check(f.alive(1).size() == FieldBattle.ALLIES * FieldBattle.LINE_BLOCKS and f.alive(0).size() == FieldBattle.REGIMENTS * FieldBattle.REG_COLS * FieldBattle.REG_ROWS, "%s: both armies spawn" % id)
		check((Enemy.wade_below > -INF) == (id == "river" or id == "beach"), "%s: only the river and the beach have water to wade" % id)
	# The beach's enemy starts in the sea and lands up the sand.
	FieldBattle.map = "beach"
	_arena.queue_free()
	await _frames(1)
	_arena = load(FieldBattle.SCENE).instantiate()
	_arena.auto_start = false
	add_child(_arena)
	await _frames(2)
	check(_arena.armies[0][0].global_position.y < FieldBattle.WATER_Y, "the beach's enemy comes out of the sea")
	FieldBattle.map = "river"  # the other field battle tests use the river

