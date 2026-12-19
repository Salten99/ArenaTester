class_name Arena
extends Node3D
## The fight scene: the base of EndlessArena (tests use it bare, as main.tscn). Everything is
## built in code so the scene file stays a single node.

const ARENA_SIZE := 60.0
const START_GOD := "forge_god"
const START_RACE := "dwarf"

## The arena model's look: the user's grass and stone pictures (shaders/arena_ground.gdshader).
const ARENA_GROUND := preload("res://materials/arena_ground.tres")
## The level the fight happens in (the gladiator arena from sam-movement).
## Clear it to fall back to the plain box arena built in code.
@export var world_scene: PackedScene = preload("res://scenes/gladiator_arena.tscn")
## Where the player starts; they drop onto the floor below.
@export var player_start := Vector3(0, 0.0, 0.4)
## Set a seed to replay a run exactly; -1 = random.
@export var run_seed := -1
## Start the fight on its own (tests turn it off and drive it themselves).
@export var auto_start := true
## The arena model is scaled by this (EndlessArena makes it larger).
var world_scale := 1.0

## True once a loadout was picked: a restart then goes straight into the fight.
static var loadout_picked := false

var player: Player
var camera_rig: CameraRig
var director: CrowdDirector
var waves: WaveDirector
var hud: Hud


func _exit_tree() -> void:
	if EndlessArena.carry.is_empty():  # through the exit gate the same run goes on in the next setting
		Playtest.run_ended("left")  # a restart or back to the menu (a death already ended the run)
	if Combat.effects_root == self:
		Combat.effects_root = null  # a freed root in a typed var would error on the next effect


func _ready() -> void:
	HitStop.clear()
	_prepare_run()
	var mode := scene_file_path.get_file().get_basename()
	if EndlessArena.carry.is_empty():  # a run carried through the gate is already logged as started
		Playtest.run_started(mode if mode != "" else String(name), Run.state.god_id, Run.state.seed)
	_build_level()
	_catch_chain()
	Combat.effects_root = self

	director = CrowdDirector.new()
	add_child(director)
	Combat.crowd = director

	player = Player.new()
	player.race_id = Run.state.race_id
	player.god_id = Run.state.god_id
	camera_rig = CameraRig.new()
	add_child(camera_rig)
	var input := PlayerInput.new()
	input.camera_rig = camera_rig
	player.input_source = input
	player.add_child(input)
	add_child(player)
	player.global_position = player_start
	player.died.connect(_on_player_died)
	Run.player = player  # food and saves find the fighter through Run
	player.apply_run_state(Run.state)
	camera_rig.target = player
	camera_rig.snap_to_target()
	Combat.camera_rig = camera_rig

	waves = WaveDirector.new()
	waves.arena = self
	waves.director = director
	waves.player = player
	add_child(waves)

	hud = Hud.new()
	hud.player = player
	hud.waves = waves
	hud.director = director
	add_child(hud)
	hud.godly_gift_chosen.connect(_on_godly_gift_chosen)
	hud.level_up_chosen.connect(_on_level_up_chosen)
	hud.choice_made.connect(func(_kind, _id): _offer_level_up.call_deferred())  # a level-up that waited behind another menu

	var debug := DebugTools.new()  # only P (god mode) works in a release .exe
	debug.arena = self
	add_child(debug)
	_begin()


## Every standing thing with no solid body of its own (trees, roofs, carts, banners) gets one only the
## chain feels, so any surface you see can be hooked (user, 2026-12-03). Bodies and the camera pass through.
func _catch_chain() -> void:
	var shapes := {}  # mesh -> its shape, shared
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or m.skin != null or not m.is_visible_in_tree() or _has_own_body(m):
			continue
		if not shapes.has(m.mesh):
			shapes[m.mesh] = m.mesh.create_trimesh_shape()
		if shapes[m.mesh] == null:
			continue
		var body := StaticBody3D.new()
		body.collision_layer = Chain.CATCH_LAYER
		body.collision_mask = 0
		body.top_level = true  # a scaled body is refused; its shape carries the scale instead
		var col := CollisionShape3D.new()
		col.shape = shapes[m.mesh]
		body.add_child(col)
		m.add_child(body)
		body.global_transform = Transform3D(Basis.IDENTITY, m.global_position)
		col.basis = m.global_basis


## Solid already, or something the chain takes as a target (an item, a weapon, a ring).
func _has_own_body(m: Node) -> bool:
	if not m.find_children("*", "CollisionObject3D", true, false).is_empty():
		return true
	var n := m
	while n != null and n != self:
		if n is CollisionObject3D or n is LedgeAnchor or n.is_in_group("throwables") or n.is_in_group("chain_weapons"):
			return true
		n = n.get_parent()
	return false


## Starts play once everything exists (EndlessArena starts its waves here).
func _begin() -> void:
	if encounter_id != "":
		_start_encounter()
	elif auto_start:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## A fresh fight state, with the god picked in the arena menu (Flow).
## You start with your fists (Run.start_new); weapons lie about the arena (scatter_weapons).
func _prepare_run() -> void:
	encounter_id = Flow.pending_encounter if Run.active else ""  # opened from the valley: the run's fight
	if encounter_id != "":
		return
	var god := Flow.practice_god if Flow.practice_god != "" else START_GOD
	Run.start_new(START_RACE, god, run_seed)


## Builds the level the player stands in.
func _build_level() -> void:
	if world_scene != null:
		var world := world_scene.instantiate()
		add_child(world)
		world.scale = Vector3.ONE * world_scale
		CharacterModel.use_vertex_colors(world)
		# The user's grass and stone pictures on the arena model (tune them in materials/arena_ground.tres).
		for m in world.find_children("arena", "MeshInstance3D", true, false):
			var ground: ShaderMaterial = ARENA_GROUND
			for pic in ["grass", "stone"]:
				var avg := _average((ground.get_shader_parameter(pic) as Texture2D).get_image())
				ground.set_shader_parameter(pic + "_gain", Vector3(1.0 / avg.r, 1.0 / avg.g, 1.0 / avg.b))
			(m as MeshInstance3D).material_override = ground
	else:
		_build_world()
	_add_motes()
	# Things to throw in the practice arena (combat feel plan, 2026-11-18).
	for i in 8:
		var a := TAU * i / 8.0
		Throwable.make(Throwable.KINDS[i % 4], self, Vector3(cos(a), 0.0, sin(a)) * 9.0, a)
	scatter_weapons()


## Lays weapons about the arena until weapon_pickups lie there (user, 2026-11-20): at the start one of
## each kind in turn on a ring, and after each wave more to make up for thrown ones that were lost.
func scatter_weapons() -> void:
	var kinds := GameData.pickup_weapons()
	if kinds.is_empty():
		return  # weapons.json lost its rows (GameData printed why): fists only
	var lying := get_tree().get_nodes_in_group("weapon_pickups").filter(func(w): return not w.is_queued_for_deletion() and is_ancestor_of(w)).size()  # not a freed arena's
	for i in maxi(0, GameData.tuning.weapon_pickups - lying):
		spawn_weapon(kinds[(lying + i) % kinds.size()])


## Lays weapon `id` somewhere about the arena (a new one for one stuck in a wall).
func spawn_weapon(id: String) -> WeaponPickup:
	var a := RunRng.randf_range(0.0, TAU)
	return WeaponPickup.make(id, self, Vector3(cos(a), 0.0, sin(a)) * RunRng.randf_range(5.0, 14.0))


## Glowing motes of magic drifting slowly up over the arena floor (arena_motes, arena_mote_color).
func _add_motes() -> void:
	var t: CombatTuning = GameData.tuning
	if t.arena_motes <= 0:
		return
	var motes := GPUParticles3D.new()
	motes.name = "Motes"
	motes.amount = t.arena_motes
	motes.lifetime = 9.0
	motes.preprocess = 9.0  # already drifting when the fight opens
	motes.visibility_aabb = AABB(Vector3(-40, -2, -40), Vector3(80, 16, 80))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(32, 3, 32)
	pm.direction = Vector3.UP
	pm.spread = 60.0
	pm.initial_velocity_min = 0.1
	pm.initial_velocity_max = 0.5
	pm.gravity = Vector3(0, 0.08, 0)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.6
	pm.turbulence_noise_scale = 6.0
	pm.scale_min = 0.5
	pm.scale_max = 1.4
	var fade := Gradient.new()  # fade in and out, so none pops
	fade.set_color(0, Color(1, 1, 1, 0))
	fade.add_point(0.2, Color(1, 1, 1, 1))
	fade.add_point(0.8, Color(1, 1, 1, 1))
	fade.set_color(fade.get_point_count() - 1, Color(1, 1, 1, 0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	pm.color_ramp = ramp
	motes.process_material = pm
	var quad := QuadMesh.new()
	quad.size = Vector2(0.09, 0.09)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = t.arena_mote_color
	mat.emission_enabled = true
	mat.emission = t.arena_mote_color
	mat.emission_energy_multiplier = 4.0  # bright enough to bloom
	Vfx.fade_near_camera(mat)
	quad.material = mat
	motes.draw_pass_1 = quad
	add_child(motes)
	motes.position = Vector3(0, 3.5, 0)


func _continue_waves() -> void:
	if player.is_dead():
		return
	if waves.wave < 0:
		waves.start()
	else:
		waves.resume()


func _on_player_died() -> void:
	Playtest.death()
	hud.show_message("You fell.", 0.0)
	hud.show_action("Try again", restart)


## Restarts with the picked element (Arena._prepare_run reads it from Flow).
func _on_loadout_chosen(god_id: String) -> void:
	Flow.practice_god = god_id
	loadout_picked = true
	restart()


## Starts this scene over (the Try again button, and F9 in debug builds).
func restart() -> void:
	HitStop.clear()
	get_tree().paused = false
	get_tree().reload_current_scene()


func _build_world() -> void:
	_build_sky()
	_box(Vector3(0, -0.5, 0), Vector3(ARENA_SIZE, 1.0, ARENA_SIZE), Color(0.42, 0.45, 0.35))
	var half := ARENA_SIZE * 0.5
	var wall_color := Color(0.5, 0.47, 0.42)
	_box(Vector3(0, 1.5, -half), Vector3(ARENA_SIZE, 3, 1), wall_color)
	_box(Vector3(0, 1.5, half), Vector3(ARENA_SIZE, 3, 1), wall_color)
	_box(Vector3(-half, 1.5, 0), Vector3(1, 3, ARENA_SIZE), wall_color)
	_box(Vector3(half, 1.5, 0), Vector3(1, 3, ARENA_SIZE), wall_color)
	for p in [Vector3(-12, 2, -12), Vector3(12, 2, -12), Vector3(-12, 2, 12), Vector3(12, 2, 12)]:
		_box(p, Vector3(2, 4, 2), wall_color.darkened(0.15))


## Sky, ambient light and sun for a level built in code.
func _build_sky() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.35, 0.5, 0.75)
	sky_mat.sky_horizon_color = Color(0.75, 0.7, 0.6)
	sky_mat.ground_horizon_color = Color(0.5, 0.45, 0.4)
	sky.sky_material = sky_mat
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.8
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.environment = e
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_energy = 1.2
	add_child(sun)


func _box(pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 0b001
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mesh.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	body.add_child(mesh)
	add_child(body)
	body.position = pos
	return body


## The average color of a picture (linear), to even out the ground textures' brightness.
static func _average(img: Image) -> Color:
	if img.is_compressed():
		img.decompress()
	var sum := Color(0, 0, 0)
	for y in img.get_height():
		for x in img.get_width():
			sum += img.get_pixel(x, y).srgb_to_linear()
	return sum / float(img.get_width() * img.get_height())


# ---------------------------------------------------------------- from Pantheon Valley (2026-12-18)
const START_WEAPON := "warhammer"


## Gods whose godly gifts are offered, in turn, after each wave.
const OFFER_GODS := ["forge_god", "storm_god"]


var _offer_index := 0


## Gods whose gifts are offered in turn (Practice sets it from the god you picked).
var offer_gods: Array = OFFER_GODS


## The run encounter this fight is for ("" = practice arena with its own short run).
var encounter_id := ""


## True while a god's godly gift choice is open after an encounter.
var _offering_god := false


## Whose godly gifts the Practice arena offers after each wave, for the god you picked.
func _practice_offer_gods(god: String) -> Array:
	# The picked god comes first (user, 2026-11-17); Practice is for animations and effects, not gifts.
	return [god] + OFFER_GODS.filter(func(g): return g != god)


## Warriors fighting on your side in this encounter (the Valley brings some).
func _friendly_count() -> int:
	return 0


## True when this fight belongs to a run (death ends the run, wins go back to the valley).
func _in_run() -> bool:
	return encounter_id != ""


func _physics_process(delta: float) -> void:
	Run.tick(delta)  # only the run's play time moves during fights; the valley clock waits


# ---------------------------------------------------------------- encounter mode


func _start_encounter() -> void:
	var plan := EncounterSystem.plan(Run.state, encounter_id, _friendly_count())
	EncounterSystem.start(Run.state, encounter_id)
	Playtest.fight_started(encounter_id)
	waves.health_mult = 1.0  # enemies keep their sheet health (pivot, 2026-11-18)
	waves.foe_team = Enemy.Team.HOSTILE  # the valley's sides: its foes fight, the arena's do not
	_wire_waves()
	waves.plan_waves = _one_battle(plan.get("waves", []), plan.get("reserve", []))
	waves.overlap = GameData.tuning.wave_overlap
	waves.boss = plan.get("boss", "")  # after the last wave: a mini boss, or the champion
	waves.second_boss = plan.get("second_boss", "")
	var def := GameData.row("encounters", Run.state.encounters[encounter_id].def)
	waves.corrupted = str(Run.state.encounters[encounter_id].get("source", GameData.text(def, "enemy_source"))).begins_with("Evil")  # a raid by the Count's army too
	if not Run.god_offered.is_connected(_on_god_offered):
		Run.god_offered.connect(_on_god_offered)
	if not hud.god_chosen.is_connected(_on_god_chosen):
		hud.god_chosen.connect(_on_god_chosen)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.show_message("%s: %s" % [GameData.text(def, "display_name"), GameData.text(def, "objective")], 3.0)
	get_tree().create_timer(GameData.tuning.time_between_waves, false).timeout.connect(_continue_waves)


## The wave director and kills feed this fight (encounters and custom battles; the endless arena wires its own).
func _wire_waves() -> void:
	if waves.wave_started.is_connected(_on_wave_started):
		return
	waves.wave_started.connect(_on_wave_started)
	waves.wave_cleared.connect(_on_wave_cleared)
	waves.boss_started.connect(_on_boss_started)
	if not Combat.killed.is_connected(_on_killed):
		Combat.killed.connect(_on_killed)


## The plan's waves as one big battle of battle_size enemies (user, 2026-11-09). Their health
## is scaled so the whole fight still holds as much as the plan meant.
## A fight needing more than battle_size enemies keeps battle_size on the field and sends the rest
## in as the others fall (WaveDirector.reserve).
func _one_battle(planned: Array, reserve: Array = []) -> Array:
	waves.army_mult = 1.0
	var all: Array = []
	for w in planned:
		all.append_array(w)
	all.append_array(reserve)
	if all.is_empty():
		return []
	var size: int = GameData.tuning.battle_size
	if all.size() > size:
		waves.reserve = all.slice(size)
		return [all.slice(0, size)]
	waves.army_mult = float(all.size()) / size
	var army: Array = []
	for i in size:
		army.append(all[i % all.size()])
	return [army]


func _finish_encounter(won: bool) -> void:
	var was_final := encounter_id == "final_battle"
	Playtest.fight_ended(encounter_id, won)
	Run.finish_encounter(encounter_id, won)
	if was_final and won:
		hud.show_message("Count Fuckula's tribe is broken. You won the run!", 0.0)
		_announce_unlocks(Run.last_result.get("unlocked", []))
		hud.show_action("Back to the start screen", Flow.goto_director)
	elif not _offering_god:
		_return_to_valley()


## After an encounter (and its god choice): back to exploring.
func _return_to_valley() -> void:
	hud.show_action("Return to the valley", Flow.goto_valley)


func _on_god_offered(god_id: String) -> void:
	_offering_god = true
	hud.offer_god(god_id, player.godly_gifts.make_offer(god_id))


func _on_god_chosen(choice: String) -> void:
	_offering_god = false
	Run.state.pending_god = ""
	_offer_level_up.call_deferred()
	if choice != "":
		player.godly_gifts.add_godly_gift(choice)
		hud.show_message("Gained %s" % _godly_gift_name(choice), 1.5)
	Run.checkpoint("after_god_choice")
	if encounter_id != "":  # an offer left open from last session comes with no fight to leave
		_return_to_valley()


func _offer_next() -> void:
	var god: String = offer_gods[_offer_index % offer_gods.size()]
	_offer_index += 1
	hud.offer_godly_gifts(god, player.godly_gifts.make_offer(god))


## XP for every enemy that falls in your fight, whoever landed the blow.
func _on_killed(target: Node, info: DamageInfo) -> void:
	if not Run.active or target.get("team") != Enemy.Team.HOSTILE:
		return
	if info != null and info.source is Enemy and (info.source as Enemy).team == Enemy.Team.HOSTILE:
		return  # one wild side killing another: not your XP
	Run.note("kills")
	Meta.discover(str(target.get("unit_id")))
	if GameData.text(target.get("unit") if target.get("unit") != null else {}, "faction") in ["Beast", "Animal"] \
				and RunRng.chance(GameData.tuning.food_drop_chance_beast):
		FoodPickup.drop(self, (target as Node3D).global_position)
	give_xp(GameData.num(target.get("unit") if target.get("unit") != null else {}, "xp_reward", 2.0) * float(target.get_meta("xp_mult", 1.0)))  # a battle's share (WaveDirector.army_mult)


func give_xp(xp: float) -> void:
	Run.state.pending_level_ups += LevelSystem.add_xp(Run.state, xp, player.stats)
	_offer_level_up()


func _offer_level_up() -> void:
	if not Run.active or Run.state.pending_level_ups <= 0 or hud.is_choosing() or player.is_dead():
		return  # no level-ups once the run is over
	hud.offer_level_up(Run.state.level, LevelSystem.make_offer(Run.state))


func _on_level_up_chosen(upgrade_id: String) -> void:
	Run.state.pending_level_ups -= 1  # counted off only now: quit on this menu and it's still owed
	if upgrade_id != "":
		LevelSystem.pick(Run.state, upgrade_id, player.stats)
		hud.show_message("Gained %s" % GameData.text(GameData.row("level_up_options", upgrade_id), "display_name"), 1.2)
	_offer_level_up.call_deferred()


func _on_godly_gift_chosen(godly_gift_id: String) -> void:
	_offer_level_up.call_deferred()
	if godly_gift_id != "":
		player.godly_gifts.add_godly_gift(godly_gift_id)
		hud.show_message("Gained %s" % _godly_gift_name(godly_gift_id), 1.5)
	var delay := GameData.tuning.time_between_waves
	get_tree().create_timer(delay, false).timeout.connect(_continue_waves)


func _on_wave_started(index: int, total: int) -> void:
	hud.show_message("Wave %d of %d" % [index + 1, total] if total > 1 else "The battle is on!", 1.5)


func _on_boss_started(e: Enemy) -> void:
	hud.show_message("%s joins the fight!" % GameData.text(e.unit, "display_name", "A mini boss"), 2.0)


func _on_wave_cleared(index: int) -> void:
	if encounter_id != "":
		if index + 1 >= waves.total():
			_finish_encounter(true)
		else:
			get_tree().create_timer(GameData.tuning.time_between_waves, false).timeout.connect(_continue_waves)
		return
	if index + 1 >= GameData.tuning.wave_sizes.size():
		_on_victory()
	elif GameData.tuning.godly_gift_after_each_wave:
		_offer_next()
	else:
		_continue_waves()


func _on_victory() -> void:
	if encounter_id != "":
		return  # encounter mode finishes in _on_wave_cleared
	hud.show_message("The arena is cleared!  F9 to play again.", 0.0)
	_announce_unlocks(Run.end(true))


func _announce_unlocks(unlocked: Array) -> void:
	for u in unlocked:
		var row := GameData.row(u.kind, u.id)
		var name_key := "display_name"
		hud.show_message("Unlocked: %s" % GameData.text(row, name_key, u.id), 3.0)


func _godly_gift_name(id: String) -> String:
	var def := GameData.row("godly_gifts", id)
	if def.is_empty():
		def = GameData.row("duo_godly_gifts", id)
	return GameData.text(def, "display_name", id)
