class_name EndlessArena
extends Arena
## Endless survival against mythical foes: skeletons and goblins, goblin archers, gorgons, goat-headed beast-men,
## barbarians, trolls and cyclopes, each wave a little bigger, until you fall. Your score is the wave and the kills. You
## fight with your weapon and element as they are.
## Everything else (the player, combat, the gladiator arena, the things to throw) is Arena's.

## Enemies in the first wave, and how many more each wave brings (user, 2026-11-19: fewer, tougher).
const START_SIZE := 4
const GROWTH := 1
## The arena is this much larger than the gladiator arena model (user, 2026-11-22).
const ARENA_SCALE := 1.25
## The main enemy: skeletons and goblins take turns (user, 2026-11-21).
const BASIC_ALT := "horde_goblin_warrior"
## Every third enemy shoots (a goblin archer); from the third wave one of them casts instead (a gorgon).
const SHOOTER := "horde_goblin_archer"
const CASTER := "monster_gorgon"
const CASTER_FROM := 2
## From this wave on, every fifth enemy is a tough one (a barbarian, who charges).
const TOUGH_FROM := 3
## From the second wave, Arcadian beast-men come too: goat-headed, horned, quick, and they lunge at you. They take the
## fourth slots the archers, toughs and brutes leave over: 1-2 a wave (user, 2026-12-18: keep that mix).
const DARTER := WaveDirector.DARTER_UNIT
const DARTER_FROM := 1
## Every this many waves, a large one joins: a cyclops, then a troll, by turns.
const LARGE_EVERY := 4
const LARGE_ALT := "horde_troll"
## Your light hits it takes to kill each kind (user, 2026-11-19: 3-4 hits for the common ones).
## Health comes from your light hit at the start, so every weapon needs about the same count.
## A boss joins every BOSS_EVERY waves (rework plan phase 5): the setting's roster names it.
const BOSS_EVERY := 5
## The colossus: a giant boss you swing from by its hook points (Chain). Stand-in model until its own.
const COLOSSUS := "monster_colossus"
const HEALTH_WEAPON := "warhammer"
const HITS_TO_KILL := {WaveDirector.BASIC_UNIT: 3.5, BASIC_ALT: 3.0, SHOOTER: 3.0, CASTER: 3.0, DARTER: 4.0, WaveDirector.TOUGH_UNIT: 6.0, BRUTE: 5.0, TOUGH_ALT: 6.0, WaveDirector.LARGE_UNIT: 18.0, LARGE_ALT: 16.0,
	"barb_warlord": 30.0, "human_hired_ogre": 30.0, "monster_frost_giant": 30.0, "monster_magma_golem": 30.0, "horde_minigun_demon": 30.0, "monster_wendigo": 30.0, "monster_stone_giant": 30.0, COLOSSUS: 40.0}
## Fighters that may close in on you at once (the tuning's max_attackers is 3); the rest circle and
## wait their turn (user, 2026-11-19: FightQuest's pacing, one foe at a time). Shooters take turns apart.
const ATTACKERS := 4  # 1 until 2026-11-22, 2 until 2026-11-24 (user: more enemies at a time)
## Enemies on the field at once: a wave walks in this many at a time, the rest as they fall.
const ON_FIELD := 8  # 4 until 2026-11-22 (user: twice as many at once)
## From the second wave, some skeleton warriors carry a shield: the second slot of every four, when nothing
## else took it (2-4 a wave).
const SHIELD_FROM := 1
## The arena's pace (user, 2026-11-19: "a little faster combat"): quicker swings and feet, stamina back sooner.
const PACE := {"attack_speed_pct": 20.0, "move_speed_pct": 10.0, "stamina_regen_pct": 25.0}
## The traps: two spike walls and two fire pits on a ring around the middle.
const HAZARD_RING := 15.0 * ARENA_SCALE
## Who fights in each wave slot (rework plan phase 2). A setting's "roster" overrides some slots.
## The shield token goes on `basic`, so keep a skeleton there (only skeletons carry the hoplon).
## From wave BRUTE_FROM + 1, every sixth enemy is an orc brute: slow, hits hard (Orc and Minotaur ticket, 2026-11-24).
const BRUTE := "orc_axe_warrior"
const BRUTE_FROM := 1
## The minotaur charges like the barbarian and takes every other tough slot.
const TOUGH_ALT := "minotaur_labrys_warrior"
const ROSTER := {"basic": WaveDirector.BASIC_UNIT, "basic_alt": BASIC_ALT, "shooter": SHOOTER, "caster": CASTER, "brute": BRUTE, "tough_alt": TOUGH_ALT,
	"tough": WaveDirector.TOUGH_UNIT, "darter": DARTER, "large": WaveDirector.LARGE_UNIT, "large_alt": LARGE_ALT, "boss": "barb_warlord"}
## The arenas (level planner, 2026-11-23): one is picked each run. Each has its light, fog, obstacles and traps.
## "model": the round arena model at that scale (the Colosseum only); the rest get "ground", a floor that wide.
## "env": other Environment settings to change. "spawn": how far out enemies appear; "ring": how far out the traps stand.
const SETTINGS := [
	{"name": "The Colosseum", "light": Color(1.0, 0.78, 0.5), "energy": 1.25, "fog": Color(0.9, 0.66, 0.42), "fog_density": 0.004,
		"env": {"ambient_light_source": Environment.AMBIENT_SOURCE_COLOR, "ambient_light_color": Color(0.5, 0.47, 0.72), "fog_sun_scatter": 0.5, "glow_bloom": 0.12},  # the warm grade (D482)
		"obstacles": "colosseum", "model": 1.5, "spawn": 13.0, "ring": 11.0, "stone": Color(0.78, 0.7, 0.56),
		"roster": {"boss": "human_hired_ogre"},
		"hazards": [["fire", 45.0], ["spikes", 135.0], ["fire", 225.0], ["spikes", 315.0]]},
	# Rework plan phase 6: the handoff's three themed levels, built from blocks and today's foes until their models come.
	{"name": "The Western Town", "light": Color(1.0, 0.85, 0.6), "energy": 1.1, "fog": Color(0.85, 0.7, 0.5), "fog_density": 0.004,
		"obstacles": "town", "ground": 70.0, "ground_color": Color(0.62, 0.5, 0.36), "spawn": 20.0, "stone": Color(0.55, 0.38, 0.22),
		"roster": {"darter": WaveDirector.TOUGH_UNIT, "large": LARGE_ALT, "large_alt": LARGE_ALT, "boss": "horde_minigun_demon"},
		"chain": {"color": Color(0.75, 0.6, 0.38), "metallic": 0.0, "glow": Color(0.25, 0.18, 0.1)}, "hazards": [["spikes", 90.0], ["spikes", 270.0]]},
	{"name": "The Fantasy Forest", "light": Color(0.8, 1.0, 0.75), "energy": 0.85, "fog": Color(0.45, 0.6, 0.45), "fog_density": 0.01,
		"obstacles": "forest", "ground": 90.0, "ground_color": Color(0.22, 0.3, 0.13), "spawn": 30.0, "stone": Color(0.35, 0.25, 0.16),
		"roster": {"large": LARGE_ALT, "large_alt": LARGE_ALT, "boss": "monster_wendigo"},
		"chain": {"color": Color(0.3, 0.6, 0.2), "metallic": 0.0, "glow": Color(0.2, 0.7, 0.25)}, "hazards": [["fire", 0.0], ["fire", 180.0]]},
	{"name": "The Medieval Castle", "light": Color(0.85, 0.88, 0.95), "energy": 0.8, "fog": Color(0.55, 0.6, 0.7), "fog_density": 0.02,
		"obstacles": "castle", "ground": 80.0, "ring": 14.0, "ground_color": Color(0.36, 0.34, 0.3), "spawn": 18.0, "stone": Color(0.5, 0.5, 0.52),
		"roster": {"boss": COLOSSUS},
		"chain": {"color": Color(0.5, 0.5, 0.55), "metallic": 0.9, "glow": Color(0.6, 0.4, 0.9)}, "hazards": [["spikes", 45.0], ["spikes", 135.0], ["spikes", 225.0], ["spikes", 315.0]]},
]
const HINT := "Walk over a weapon to take it; hold G and let go to throw it through them.  Break them (gold !) and grab to finish.  Dodge just as a blow lands.  Dodge standing still to parry.\nSlide key: tap to dash, hold to slide.  While chained: right click to yank.  Throw enemies into the spikes and fire."

var kills := 0
## Which of SETTINGS this run is in (-1 = pick one at random).
@export var setting := -1
var _wave_time := 0.0
var menu: ArenaMenu
## The run so far, carried through the exit gate into the next setting (level planner):
## {setting, wave, kills, hp, weapon}. Empty for a fresh run.
static var carry := {}
## Settings this run has fought in; the gate picks one not in here until all have been seen.
static var visited: Array = []
var _entry_wave := 0
var gate: Area3D


## The units for wave `index` (0 = the first).
static func wave_units(index: int, roster: Dictionary = ROSTER) -> Array:
	var r := ROSTER.merged(roster, true)
	var count := ceili((START_SIZE + GROWTH * index) * GameData.tuning.wave_count_mult)
	var units: Array = []
	var cast := index >= CASTER_FROM
	for i in count:
		if i % 3 == 2:
			units.append(r.caster if cast else r.shooter)
			cast = false  # one caster a wave; the other ranged slots stay archers
		elif index >= TOUGH_FROM and i % 5 == 4:
			units.append(r.tough if i % 10 == 4 else r.tough_alt)
		elif index >= BRUTE_FROM and i % 6 == 3:  # one in six; the third slots are the archers'
			units.append(r.brute)
		elif index >= DARTER_FROM and i % 4 == 3:
			units.append(r.darter)
		elif index >= SHIELD_FROM and i % 4 == 1:  # what the slots before leave: 2-4 shields a wave
			units.append(r.basic + WaveDirector.SHIELD_TAG)
		else:
			units.append(r.basic if i % 2 == 0 else r.basic_alt)
	if (index + 1) % LARGE_EVERY == 0:
		units.append(r.large if (index + 1) % (LARGE_EVERY * 2) == LARGE_EVERY else r.large_alt)
	if (index + 1) % BOSS_EVERY == 0:
		units.append(r.boss)
	return units


## Damage of one plain light hit with a warhammer (no crit), which sets enemy health: the same
## whether you hold a weapon yet or not (you start with your fists).
func light_hit_damage() -> float:
	return player._boosted(GameData.num(GameData.weapon(HEALTH_WEAPON), "weapon_base_damage", 15.0), "Physical", "Melee", null)


## Builds one of each roster type out of sight and frees it, so a type's first spawn mid-fight
## doesn't stall while its animations are fitted to its body (audit 2026-12-11: 55-85 ms each).
## The run's random sequence is put back after, so a seed plays the same as before.
func _warm_up_models() -> void:
	var state := RunRng.rng.state
	var seen := {}
	for token: String in roster().values():
		var id := token.trim_suffix(WaveDirector.SHIELD_TAG)
		if seen.has(id):
			continue
		seen[id] = true
		var e := Enemy.new()
		e.setup(id, player, null)
		e.visible = false
		add_child(e)
		e.free()
	RunRng.rng.state = state


func _begin() -> void:
	_warm_up_models()
	waves.wave_started.connect(_on_wave_started)
	waves.wave_cleared.connect(_on_wave_cleared)
	Combat.killed.connect(_on_killed)
	waves.battle_size = ON_FIELD
	waves.spawn_radius = SETTINGS[setting].get("spawn", waves.spawn_radius * ARENA_SCALE)
	waves.spawn_points = spawn_points()
	_queue_wave(0)
	camera_rig.first_person = true  # FightQuest's view (user, 2026-11-19); T switches back
	waves.hit_damage = light_hit_damage() * GameData.tuning.wave_health_mult
	waves.hits_to_kill = HITS_TO_KILL
	waves.tactics = true
	director.max_attackers = ATTACKERS
	player.perfect_dodge = true
	player.parry_for_all = true
	player.no_stamina = true  # a fight and movement training ground: no stamina for now (user, 2026-11-19)
	hud._stamina_bar.visible = false
	if not self is TestArena:
		hud.idle_text = "Get ready"  # before wave 1; "Practice" is the test arena's (the tutorial clears it)
	if player.input_source is PlayerInput:
		player.input_source.slide_dashes = true  # the slide key: tap to dash, hold to slide
	player.stats.set_source("arena_pace", PACE)  # a little faster combat (user, 2026-11-19)
	_build_hazards()
	player.chain.skin.merge(SETTINGS[setting].get("chain", {}), true)  # frost-blue in the Ruins, ember-hot in the Pit
	menu = ArenaMenu.new()
	menu.arena = self
	add_child(menu)
	menu.loadout_chosen.connect(_on_loadout_chosen)
	if not carry.is_empty():  # through the gate: the same run goes on here
		_entry_wave = carry.wave
		kills = carry.kills
		player.equip(carry.weapon)
		player.health.hp = minf(carry.hp, player.health.max_hp)
		waves.plan_waves.clear()
		for i in _entry_wave:
			waves.plan_waves.append([])
		waves.reserve.clear()
		_queue_wave(_entry_wave)
		waves.wave = _entry_wave - 1  # _continue_waves resumes into the carried wave
		carry = {}
		if auto_start:
			_start_fight()
		return
	if not auto_start:
		return  # tests start the waves themselves
	if not loadout_picked:
		menu.open_loadout(player.god_id)
		return
	_start_fight()


func _start_fight() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.show_message(HINT, 6.0)
	get_tree().create_timer(GameData.tuning.wave_gap, false).timeout.connect(_continue_waves)


## The gladiator arena, plus walls and heights to run, climb and chain up (ArenaCourse).
func _build_level() -> void:
	if carry.has("setting"):
		setting = carry.setting
	elif setting < 0:
		setting = int(RunRng.randf_range(0.0, SETTINGS.size() - 0.001))
	if carry.is_empty():
		visited = []
	if not setting in visited:
		visited.append(setting)
	var look: Dictionary = SETTINGS[setting]
	world_scale = look.get("model", ARENA_SCALE)
	super()
	if look.has("ground"):  # its own floor: the round arena model belongs to the Colosseum (level planner)
		find_child("arena", true, false).queue_free()  # the model's root (its mesh inside shares the name)
		_obstacle(Vector3(0.0, -1.0, 0.0), Vector3(look.ground, 1.0, look.ground), 0.0, look.ground_color)
	else:  # the model's floor is one thin sheet, and falling stones get pressed through it: solid ground right under it
		var ground := StaticBody3D.new()
		var solid := CollisionShape3D.new()
		solid.shape = BoxShape3D.new()
		(solid.shape as BoxShape3D).size = Vector3(60.0, 1.0, 60.0)
		solid.position.y = -0.5
		ground.add_child(solid)
		add_child(ground)
	for l in find_children("*", "DirectionalLight3D", true, false):
		(l as DirectionalLight3D).light_color = look.light
		(l as DirectionalLight3D).light_energy *= look.energy
	for w in find_children("*", "WorldEnvironment", true, false):
		var e: Environment = (w as WorldEnvironment).environment.duplicate()
		e.fog_light_color = look.fog
		e.fog_density = look.fog_density
		for key in look.get("env", {}):
			e.set(key, look.env[key])
		(w as WorldEnvironment).environment = e
	match look.obstacles:
		"colosseum":
			_build_colosseum(look.stone)
		"town":
			_build_town(look.stone)
		"forest":
			_build_forest(look.stone)
		"castle":
			_build_castle(look.stone)


## A 30 m sand pit behind a climbable podium wall, four gates cut through eight tiers of seats, the
## emperor's box, and banner masts on the back wall; the round arena model's own stands rise behind.
func _build_colosseum(stone: Color) -> void:
	var dark := stone.darkened(0.25)
	for i in 4:  # four columns with rings to swing around (rework plan phase 1)
		var a := TAU * (i + 0.5) / 4.0
		_swing_column(Vector3(cos(a), 0.0, sin(a)) * 9.0, 5.0, stone.lightened(0.15))
	_ring_wall(15.0, 1.0, 3.5, dark, true)  # the podium wall: climb it out of the pit
	_ring_wall(14.8, 1.4, 0.3, stone.lightened(0.3), false, 3.5)  # its marble coping
	for k in 8:  # seat tiers a metre apart, the first level with the podium's top
		var band := stone.lightened(0.25) if k < 2 else (stone if k < 5 else stone.darkened(0.06))  # marble low, travertine above
		_ring_wall(16.0 + 3.0 * k, 3.0, 3.5 + k, band.lightened(0.05 * (k % 2)))
	_ring_wall(40.0, 35.0, 11.0, stone.darkened(0.08))  # the upper terrace, out to the model's podium wall (75 m)
	_ring_wall(40.0, 1.0, 1.2, stone.lightened(0.3), false, 11.0)  # its parapet over the seats
	for i in 4:  # a gate frame where each passage meets the pit
		var a := TAU * i / 4.0
		var out := Vector3(cos(a), 0.0, sin(a))
		var side := Vector3(-out.z, 0.0, out.x)
		for s in [-1.0, 1.0]:
			_obstacle(out * 15.5 + side * s * 2.6, Vector3(1.0, 5.0, 1.4), -a + PI * 0.5, dark)
		_obstacle(out * 15.5 + Vector3.UP * 5.0, Vector3(6.2, 1.0, 1.4), -a + PI * 0.5, dark)
	var crimson := Color(0.55, 0.08, 0.06)
	var box_a := PI * 0.25  # the emperor's box, on the seats between two gates
	var box := Vector3(cos(box_a), 0.0, sin(box_a)) * 25.0
	var box_yaw := -box_a + PI * 0.5
	_obstacle(box, Vector3(9.0, 8.5, 6.0), box_yaw, stone.lightened(0.2))
	for c in [Vector3(-4.0, 0, -2.5), Vector3(4.0, 0, -2.5), Vector3(-4.0, 0, 2.5), Vector3(4.0, 0, 2.5)]:
		_obstacle(box + c.rotated(Vector3.UP, box_yaw) + Vector3.UP * 8.5, Vector3(0.6, 4.0, 0.6), box_yaw, stone.lightened(0.3))
	_obstacle(box + Vector3.UP * 12.5, Vector3(10.0, 0.5, 7.0), box_yaw, stone.lightened(0.3))
	_deco(box - Vector3(cos(box_a), 0, sin(box_a)) * 3.1 + Vector3.UP * 7.3, Vector3(7.0, 2.4, 0.08), box_yaw, crimson)
	for i in 32:  # masts on the parapet with banners, where the awning would hang
		var a := TAU * (i + 0.5) / 32.0
		var out := Vector3(cos(a), 0.0, sin(a))
		_deco(out * 40.5 + Vector3.UP * 16.0, Vector3(0.4, 10.0, 0.4), -a + PI * 0.5, dark)
		_deco(out * 40.0 + Vector3.UP * 17.5, Vector3(1.8, 5.0, 0.08), -a + PI * 0.5, crimson if i % 2 == 0 else Color(0.32, 0.12, 0.4))


## The main street: buildings with porches and a ring on each roof's lip, hitching posts to swing
## around, a water tower at one end, and a plank fence closing it in.
func _build_town(wood: Color) -> void:
	var dark := wood.darkened(0.35)
	_fence(48.0, 64.0, 3.0, dark)
	for side in [-1.0, 1.0]:
		for i in 4:
			var at := Vector3(side * 13.0, 0.0, -18.0 + 12.0 * i) * ARENA_SCALE
			_obstacle(at, Vector3(7.0, 5.0 + 1.5 * ((i + int(side > 0)) % 2), 8.0), 0.0, wood.lightened(0.08 * (i % 3)))
			var ring := LedgeAnchor.make(self, at + Vector3(-side * 3.6, 4.7, 0.0), side * -PI * 0.5)
			ring.landing_at = Vector3(0.0, 1.0, -2.0)
			_deco(at + Vector3(-side * 4.6, 2.9, 0.0), Vector3(2.2, 0.15, 7.6), 0.0, dark)  # the porch roof
			var face: float = at.x - side * 3.52  # the street face: a door, windows, and a signboard on the porch
			_deco(Vector3(face, 1.1, at.z), Vector3(0.05, 2.2, 1.3), 0.0, Color(0.12, 0.08, 0.05))
			for z in [-2.4, 2.4]:
				_deco(Vector3(face, 1.6, at.z + z), Vector3(0.05, 1.0, 1.0), 0.0, Color(0.16, 0.13, 0.1))
				_deco(Vector3(face, 4.1, at.z + z), Vector3(0.05, 0.9, 0.8), 0.0, Color(0.16, 0.13, 0.1))
			_deco(at + Vector3(-side * 5.65, 3.35, 0.0), Vector3(0.08, 0.7, 4.2), 0.0, Color(0.85, 0.75, 0.55))
			for z in [-3.6, 3.6]:
				_deco(at + Vector3(-side * 5.5, 1.45, z), Vector3(0.2, 2.9, 0.2), 0.0, dark)
	for i in 4:  # hitching posts down the middle of the street to swing around
		_swing_column(Vector3(0.0, 0.0, -15.0 + 10.0 * i) * ARENA_SCALE, 2.5, wood.lightened(0.2))
	for i in 12:  # desert outside the fence
		var a := TAU * i / 12.0 + 0.3
		var at := Vector3(cos(a) * 30.0, 0.0, sin(a) * 38.0)
		_scenery(["Tree_Saguaro_A", "Tree_Saguaro_B", "Tree_Joshua_A", "Tree_Dead_A"][i % 4], at, a * 3.0, 2.4 + 0.4 * (i % 3))
	for i in 8:  # barrels, crates and hay on the porches, a cart and a woodpile, all to smash
		var side := -1.0 if i % 2 == 0 else 1.0
		var z := (-22.0 + 6.5 * i) * 1.0
		_scenery(["barrel", "crate", "hay", "barrel"][i % 4], Vector3(side * 10.6, 0.0, z), i * 0.7)
	_scenery("cart", Vector3(-5.0, 0.0, 8.0), 0.4)
	_scenery("cart", Vector3(5.5, 0.0, -14.0), 2.6)
	_scenery("woodpile", Vector3(-19.0, 0.0, 29.5), 0.0)
	_scenery("well", Vector3(4.0, 0.0, 22.0), 0.0)
	var tower := Vector3(0.0, 0.0, -29.0)
	for c in [Vector3(-1.6, 0, -1.6), Vector3(1.6, 0, -1.6), Vector3(-1.6, 0, 1.6), Vector3(1.6, 0, 1.6)]:
		_obstacle(tower + c, Vector3(0.4, 7.0, 0.4), 0.0, dark)
	_obstacle(tower + Vector3.UP * 7.0, Vector3(4.4, 3.5, 4.4), 0.0, wood)
	_deco(tower + Vector3.UP * 11.0, Vector3(4.8, 0.3, 4.8), PI * 0.25, dark)


## An octagonal clearing 75 m across: a dense tree line, fourteen great trees to swing around,
## grassy mounds, mossy boulders for cover, ferns of every size, and glowing toadstools.
func _build_forest(bark: Color) -> void:
	var leaf := [Color(0.2, 0.45, 0.15), Color(0.28, 0.52, 0.18), Color(0.15, 0.36, 0.2)]
	for i in 8:  # the octagon's edge
		var a := TAU * i / 8.0
		_obstacle(Vector3(cos(a), 0.0, sin(a)) * 38.5, Vector3(32.5, 12.0, 2.0), -a + PI * 0.5, Color(0.08, 0.15, 0.07))
	for i in 28:  # old trees along the edge
		var a := TAU * (i + 0.5) / 28.0
		var at := Vector3(cos(a), 0.0, sin(a)) * (34.5 - 2.0 * (i % 2))
		_scenery(["Tree_Ancient_A", "Tree_Oak_A", "Tree_Ancient_B", "Tree_Willow_A", "Tree_Ancient_C", "Tree_Oak_B"][i % 6], at, a * 2.0, 2.2 + 0.3 * (i % 3))
	for i in 40:  # grass tufts and rocks
		var a := i * 2.39996 + 1.0
		var at := Vector3(cos(a), 0.0, sin(a)) * (4.0 + fmod(i * 5.9, 31.0))
		_scenery(["grass_a", "grass_b", "rock_a", "grass_a", "rock_c"][i % 5], at, a, 1.0 + 0.4 * (i % 3))
	for i in 14:  # the swing trees, with root flares and crowns
		var a := TAU * i / 14.0 + 0.2
		var at := Vector3(cos(a), 0.0, sin(a)) * ((10.0 + 7.0 * (i % 3)) * ARENA_SCALE)
		_swing_column(at, 9.0, bark)
		_deco(at + Vector3.UP * 0.3, Vector3(2.6, 0.6, 2.6), PI * 0.25, bark.darkened(0.1))
		_deco(at + Vector3.UP * 11.2, Vector3(5.5, 3.5, 5.5), a, leaf[i % 3], true)
	var moss := Color(0.25, 0.38, 0.16)
	for h in [[20.0, 30.0, 2.0, 8.0], [60.0, 24.0, 2.5, 9.0], [130.0, 20.0, 1.8, 7.0], [240.0, 24.0, 3.0, 10.0], [300.0, 18.0, 1.5, 6.0]]:
		var a := deg_to_rad(h[0])
		_hill(Vector3(cos(a), 0.0, sin(a)) * float(h[1]), h[2], h[3], moss)
	for k in 6:  # mossy boulders, tipped this way and that
		var a := TAU * k / 6.0 + 0.26
		var at := Vector3(cos(a), 0.6, sin(a)) * (14.0 + (k * 5) % 9)
		_slab(Vector3(at.x, 0.6, at.z), Vector3(2.6, 1.8, 2.0), Vector3(0.12 * (k % 3), a * 2.0, 0.1), Color(0.38, 0.43, 0.35))
	for i in 46:  # ferns and bushes, scattered on the golden angle
		var a := i * 2.39996
		var r := 5.0 + fmod(i * 7.3, 30.0)
		var s := 0.5 + fmod(i * 0.37, 1.4)
		_deco(Vector3(cos(a) * r, s * 0.25, sin(a) * r), Vector3(s, s * 0.6, s), a, leaf[i % 3].darkened(0.1 * (i % 2)), true)
	for i in 10:  # glowing toadstools
		var a := i * 1.7 + 0.4
		var at := Vector3(cos(a), 0.0, sin(a)) * (8.0 + fmod(i * 4.1, 26.0))
		var h := 0.4 + 0.15 * (i % 3)
		_deco(at + Vector3.UP * h * 0.5, Vector3(0.18, h, 0.18), 0.0, Color(0.85, 0.82, 0.7))
		_deco(at + Vector3.UP * h, Vector3(0.7, 0.25, 0.7), 0.0, Color(0.3, 0.9, 0.8) if i % 2 == 0 else Color(0.7, 0.4, 1.0), true, 2.0)


## A square castle 50 m a side: curtain walls with merlons and a timber ramp up each, towers in
## the corners (two whole with a ring at the top, one crumbled into a rubble ramp, one blown open
## to climb inside), four keep pillars and small timber houses in the courtyard.
func _build_castle(stone: Color) -> void:
	var wood := Color(0.42, 0.28, 0.16)
	for k in 4:
		var yaw := k * PI * 0.5
		_obstacle(_turn(Vector3(0, 0, 25), k), Vector3(42.0, 8.0, 3.0), yaw, stone)
		for j in 11:  # merlons on the outer lip
			_obstacle(_turn(Vector3(-20.0 + 4.0 * j, 8.0, 26.1), k), Vector3(1.6, 1.2, 0.8), yaw, stone.darkened(0.08))
		_ramp(_turn(Vector3(-4, 0, 22), k), _turn(Vector3(12, 8, 22), k), 3.0, wood)
		_deco(_turn(Vector3(-13.0, 5.0, 23.45), k), Vector3(1.8, 4.5, 0.08), yaw, Color(0.15, 0.2, 0.5) if k % 2 == 0 else Color(0.5, 0.1, 0.08))  # a banner
		for t in [0.33, 0.66, 0.97]:  # trestles under the ramp
			for z in [20.7, 23.3]:
				_deco(_turn(Vector3(-4.0 + 16.0 * t, 4.0 * t, z), k), Vector3(0.3, 8.0 * t, 0.3), yaw, wood.darkened(0.3))
	var tall := stone.darkened(0.06)
	for c in [Vector3(25, 0, 25), Vector3(-25, 0, -25)]:  # the two whole towers, each with a ring on its inner face
		_obstacle(c, Vector3(8.0, 15.0, 8.0), 0.0, tall)
		_tower_merlons(c, 15.0, signf(c.x), tall)
		var ring := LedgeAnchor.make(self, Vector3(c.x - signf(c.x) * 4.1, 14.6, c.z), atan2(-signf(c.x), 0.0))
		ring.landing_at = Vector3(0.0, 1.0, -2.2)
	var nw := Vector3(-25, 0, 25)  # crumbled level with the wall walk, its rubble a ramp from the courtyard
	_obstacle(nw, Vector3(8.0, 8.0, 8.0), 0.0, stone.darkened(0.15))
	_obstacle(nw + Vector3(-3.0, 8.0, 1.0), Vector3(2.0, 3.5, 6.0), 0.0, stone.darkened(0.15))
	_obstacle(nw + Vector3(1.0, 8.0, 3.0), Vector3(5.0, 2.0, 2.0), 0.0, stone.darkened(0.15))
	_ramp(Vector3(-10, 0, 16), Vector3(-22, 8, 22), 4.5, stone.darkened(0.25))
	for i in 9:  # loose rubble down both sides of the ramp
		var t := (i + 0.5) / 9.0
		var at := Vector3(-10, 0, 16).lerp(Vector3(-22, 0, 22), t) + Vector3(1.0, 0, 2.0) * (2.8 if i % 2 == 0 else -2.8)
		var s := 0.8 + 0.25 * (i % 4)
		_slab(at + Vector3.UP * s * 0.4, Vector3(s, s * 0.8, s * 1.2), Vector3(0.3 * (i % 3), i * 1.3, 0.2), stone.darkened(0.25))
	var se := Vector3(25, 0, -25)  # blown open on the courtyard side: climb its inner faces to look out from the top
	var moss := stone.lerp(ArenaCourse.MOSS, 0.35)
	_obstacle(se + Vector3(2.75, 0, 0), Vector3(2.5, 15.0, 8.0), 0.0, moss, true)
	_obstacle(se + Vector3(0, 0, -2.75), Vector3(8.0, 15.0, 2.5), 0.0, moss, true)
	_obstacle(se + Vector3(-3.5, 0, -1.5), Vector3(1.0, 3.0, 5.0), 0.0, tall)
	_obstacle(se + Vector3(1.5, 0, 3.5), Vector3(5.0, 2.0, 1.0), 0.0, tall)
	for i in 4:  # the keep's pillars, to swing around
		var a := TAU * (i + 0.5) / 4.0
		_swing_column(Vector3(cos(a), 0.0, sin(a)) * 7.5, 5.0, stone.lightened(0.1))
	for i in 4:  # small timber houses
		var a := TAU * i / 4.0 + PI * 0.125
		_house(Vector3(cos(a), 0.0, sin(a)) * 11.0, -a + PI * 0.5, wood)
	_scenery("well", Vector3(4.0, 0.0, -15.0), 0.3)
	_scenery("woodpile", Vector3(-21.0, 0.0, -6.0), PI * 0.5)
	_scenery("cart", Vector3(15.0, 0.0, 6.0), 1.1)
	_scenery("market_stand", Vector3(-6.0, 0.0, -16.0), 0.0)
	for i in 10:  # barrels, crates and hay against the walls, to smash
		var k := i % 4
		_scenery(["barrel", "crate", "hay", "crate", "barrel"][i % 5], _turn(Vector3(-16.0 + 3.1 * i, 0.0, 19.5 - (i % 2) * 1.2), k), i * 0.9)


## One of the models in models/gen/world at `at` (a barrel, crate, hay, cart or market stand can be smashed).
func _scenery(model_name: String, at: Vector3, yaw: float, size := 1.0) -> Node3D:
	var m := (load(Breakable.PROPS + model_name + ".glb") as PackedScene).instantiate() as Node3D
	add_child(m)
	m.position = at
	m.rotation.y = yaw
	m.scale = Vector3.ONE * size
	CharacterModel.use_vertex_colors(m)
	Breakable.attach(m, model_name)
	if model_name.begins_with("Tree_") or model_name.begins_with("rock_"):
		m.add_to_group("cleavable")  # Cleave cuts it; the stump stays
		m.set_meta("rooted", true)
	return m


## `v` turned a quarter turn `k` times about the middle (the castle's four sides).
static func _turn(v: Vector3, k: int) -> Vector3:
	return v.rotated(Vector3.UP, k * PI * 0.5)


## Merlons around a tower's top at `c`, leaving a gap mid-face on the courtyard side (`inward` x) for its ring.
func _tower_merlons(c: Vector3, top: float, inward: float, color: Color) -> void:
	for k in 4:
		for o in [-2.8, 0.0, 2.8]:
			var at := c + _turn(Vector3(o, 0, 3.6), k) + Vector3.UP * top
			if o == 0.0 and signf(at.x - c.x) == -inward and absf(at.x - c.x) > 3.0:
				continue
			_obstacle(at, Vector3(1.4, 1.2, 0.8), k * PI * 0.5, color)


## A small plastered house with timber corner posts and a pitched roof, facing `yaw`.
func _house(at: Vector3, yaw: float, wood: Color) -> void:
	_obstacle(at, Vector3(5.0, 3.5, 4.0), yaw, Color(0.78, 0.74, 0.64))
	for x in [-2.45, 2.45]:
		for z in [-1.95, 1.95]:
			_deco(at + Vector3(x, 1.75, z).rotated(Vector3.UP, yaw), Vector3(0.25, 3.5, 0.25), yaw, wood.darkened(0.2))
	for s in [-1.0, 1.0]:
		_slab(at + Vector3(0, 4.25, s * 1.1).rotated(Vector3.UP, yaw), Vector3(5.6, 0.25, 2.9), Vector3(s * 0.55, yaw, 0.0), wood.darkened(0.1))


## A ring of blocks `depth` deep from radius `r_in`, `height` tall (from `base` up), cut by four
## straight 5 m gates at 0, 90, 180 and 270 degrees (the Colosseum's passages). One body and one
## mesh for the whole ring: hundreds of separate blocks cost too much to draw.
func _ring_wall(r_in: float, depth: float, height: float, color: Color, climbable := false, base := 0.0) -> void:
	var r_out := r_in + depth
	var r_mid := r_in + depth * 0.5
	var body := StaticBody3D.new()
	body.collision_layer = 0b001
	if climbable:
		body.add_to_group("climbable")
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gap := 2.5 / r_in  # half a gate, as an angle at the ring's inner edge
	for q in 4:
		var from := q * PI * 0.5 + gap
		var span := PI * 0.5 - gap * 2.0
		var m := maxi(2, ceili(span * r_out / 4.0))
		var box := BoxMesh.new()
		box.size = Vector3(span / m * r_out * 1.02, height, depth)
		for i in m:
			var a := from + span * (i + 0.5) / m
			var xf := Transform3D(Basis(Vector3.UP, -a + PI * 0.5), Vector3(cos(a) * r_mid, base + height * 0.5, sin(a) * r_mid))
			st.append_from(box, 0, xf)
			var shape := CollisionShape3D.new()
			shape.shape = BoxShape3D.new()
			(shape.shape as BoxShape3D).size = box.size
			shape.transform = xf
			body.add_child(shape)
	var mesh := MeshInstance3D.new()
	mesh.mesh = st.commit()
	mesh.material_override = StandardMaterial3D.new()
	body.add_child(mesh)
	add_child(body)
	_paint(body, color)


## A fence of planks `h` tall round a `w` by `d` yard.
func _fence(w: float, d: float, h: float, color: Color) -> void:
	for s in [-1.0, 1.0]:
		_obstacle(Vector3(0, 0, s * d * 0.5), Vector3(w, h, 0.6), 0.0, color)
		_obstacle(Vector3(s * w * 0.5, 0, 0), Vector3(0.6, h, d), 0.0, color)


## A slab from `from` up to `to`, `width` wide, to walk up.
func _ramp(from: Vector3, to: Vector3, width: float, color: Color) -> void:
	var d := to - from
	var run := Vector2(d.x, d.z).length()
	_slab((from + to) * 0.5, Vector3(width, 0.4, d.length()), Vector3(-atan2(d.y, run), atan2(d.x, d.z), 0.0), color)


## A solid block centred at `at`, turned by `rot` (pitch, yaw, roll).
func _slab(at: Vector3, size: Vector3, rot: Vector3, color: Color) -> void:
	var body := ArenaCourse.block(self, at, size, 0.0)
	body.rotation = rot
	_paint(body, color)


## A grassy mound `high` m tall and `foot` m in radius at `at`: the cap of a big buried ball, gentle enough to run up.
func _hill(at: Vector3, high: float, foot: float, color: Color) -> void:
	var r := (foot * foot + high * high) / (2.0 * high)
	var body := StaticBody3D.new()
	body.collision_layer = 0b001
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	(shape.shape as SphereShape3D).radius = r
	body.add_child(shape)
	var mesh := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 64
	sm.rings = 32
	mesh.mesh = sm
	mesh.material_override = StandardMaterial3D.new()
	body.add_child(mesh)
	add_child(body)
	body.position = at + Vector3.UP * (high - r)
	_paint(body, color)


## A shape to look at only (no collision): a box, or a ball when `ball`; `glow` makes it shine.
func _deco(at: Vector3, size: Vector3, yaw: float, color: Color, ball := false, glow := 0.0) -> void:
	var mesh := MeshInstance3D.new()
	if ball:
		var sm := SphereMesh.new()
		sm.radius = 0.5
		sm.height = 1.0
		sm.radial_segments = 8  # faceted, like the low-poly tree models
		sm.rings = 4
		mesh.mesh = sm
		mesh.scale = size
	else:
		var bm := BoxMesh.new()
		bm.size = size
		mesh.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	if glow > 0.0:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = glow
	mesh.material_override = mat
	add_child(mesh)
	mesh.position = at
	mesh.rotation.y = yaw


## A column `high` m tall at `at` with a ring near its top: the chain swings you around it.
func _swing_column(at: Vector3, high: float, color: Color) -> LedgeAnchor:
	_obstacle(at, Vector3(1.4, high, 1.4), 0.0, color)
	var out := Vector3(at.x, 0.0, at.z).normalized()
	var ring := LedgeAnchor.make(self, at + Vector3.UP * (high - 0.4) - out * 0.75, atan2(-out.x, -out.z))
	ring.swing = true
	return ring


## A stone block of `size` standing on the ground at `at` (`climbable`: a wall you climb by pushing into it).
func _obstacle(at: Vector3, size: Vector3, yaw: float, color: Color, climbable := false) -> StaticBody3D:
	var body := ArenaCourse.block(self, at + Vector3.UP * size.y * 0.5, size, yaw, climbable)
	_paint(body, color)
	return body


func _paint(body: Node3D, color: Color) -> void:
	for m in body.find_children("*", "MeshInstance3D", false, false):
		((m as MeshInstance3D).material_override as StandardMaterial3D).albedo_color = color


## On physics ticks, not drawn frames: the ramp rolls the run's dice, so a seed must replay at any frame rate.
func _physics_process(delta: float) -> void:
	super(delta)
	if waves == null or not waves.running:  # the director stops running once a wave is cleared
		return
	_wave_time += delta
	if _wave_time >= GameData.tuning.wave_ramp_every:  # the longer a wave lasts, the more join it
		_wave_time -= GameData.tuning.wave_ramp_every
		var r := roster()
		waves.reserve.append(r.basic if RunRng.chance(50) else r.basic_alt)


## This run's roster: ROSTER with the setting's overrides.
func roster() -> Dictionary:
	return ROSTER.merged(SETTINGS[maxi(setting, 0)].get("roster", {}), true)


func _build_hazards() -> void:
	for h in SETTINGS[setting].hazards:
		var a := deg_to_rad(h[1])
		var at := Vector3(cos(a), 0.0, sin(a)) * float(SETTINGS[setting].get("ring", HAZARD_RING))
		at.y = waves.ground_y(at.x, at.z)
		ArenaHazard.make(h[0], self, at, -a + PI * 0.5)  # a spike wall lies along the ring, its spikes facing the middle


## The pause after a wave: a health orb and a barrel to throw, somewhere near the middle.
var _supplies: Array = []  ## last wave's orb and barrel


func _leave_supplies() -> void:
	var in_use: Array = []  # a barrel in your hand or in the air stays, and goes next pause
	for n in _supplies:  # last pause's leftovers go, so an endless run doesn't pile them up
		if not is_instance_valid(n):
			continue
		if n is Throwable and (n.held_by != null or n._flying or n.roped):
			in_use.append(n)
		else:
			n.queue_free()
	var a := RunRng.randf_range(0.0, TAU)
	var at := Vector3(cos(a), 0.0, sin(a)) * RunRng.randf_range(5.0, 9.0)
	at.y = waves.ground_y(at.x, at.z)
	var orb := ArenaPickup.make(self, at)
	var b := at + Vector3(cos(a + 1.2), 0.0, sin(a + 1.2)) * 2.5
	b.y = waves.ground_y(b.x, b.z)
	_supplies = in_use + [orb, Throwable.make("barrel", self, b, a)]


func _on_wave_started(index: int, _total: int) -> void:
	_wave_time = 0.0
	hud.show_message(("%s
" % SETTINGS[setting].name if index == _entry_wave else "") + "Wave %d" % (index + 1), 1.5)


## Wave `index` walks in ON_FIELD at a time: none placed up front, all of it as reinforcements
## (WaveDirector.reserve), which come from the ring as others fall.
func _queue_wave(index: int) -> void:
	waves.plan_waves.append([])
	waves.reserve = wave_units(index, roster())


func _on_wave_cleared(index: int) -> void:
	_queue_wave(index + 1)
	_leave_supplies()
	if (index + 1) % BOSS_EVERY == 0:  # the boss is down: a gate opens to the next setting
		hud.show_message("Wave %d survived
A gate has opened in the middle: step through" % (index + 1), 4.0)
		open_gate()
		return
	hud.show_message("Wave %d survived" % (index + 1), 1.5)
	scatter_weapons()
	get_tree().create_timer(GameData.tuning.wave_gap, false).timeout.connect(_continue_waves)


## The exit gate: a glowing ring standing in the middle. Walk into it to go on to the next setting.
func open_gate() -> Area3D:
	gate = Area3D.new()
	gate.collision_layer = 0
	gate.collision_mask = 0b010  # the player's layer
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 1.4
	cyl.height = 3.5
	shape.shape = cyl
	shape.position.y = 1.75
	gate.add_child(shape)
	var glow: Color = SETTINGS[setting].get("chain", {}).get("glow", Color(1.0, 0.75, 0.35))
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 1.6
	torus.outer_radius = 1.95
	ring.mesh = torus
	ring.rotation.x = PI * 0.5
	ring.position.y = 2.1
	var mat := StandardMaterial3D.new()
	mat.albedo_color = glow
	mat.emission_enabled = true
	mat.emission = glow
	mat.emission_energy_multiplier = 4.0
	ring.material_override = mat
	gate.add_child(ring)
	var veil := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 1.6
	disc.bottom_radius = 1.6
	disc.height = 0.05
	veil.mesh = disc
	veil.rotation.x = PI * 0.5
	veil.position.y = 2.1
	var vmat := StandardMaterial3D.new()
	vmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vmat.albedo_color = Color(glow.r, glow.g, glow.b, 0.35)
	veil.material_override = vmat
	gate.add_child(veil)
	var light := OmniLight3D.new()
	light.light_color = glow
	light.light_energy = 3.0
	light.omni_range = 8.0
	light.position.y = 2.1
	gate.add_child(light)
	add_child(gate)
	gate.global_position = Vector3(0.0, waves.ground_y(0.0, 0.0), 0.0)
	gate.body_entered.connect(func(body): if body == player: go_through_gate())
	return gate


## Where this setting's enemies come in (level planner): through the Colosseum's gates and down
## from the crowd, down the town's street and off its roofs, out of the forest's tree line, and over
## the castle's walls and down its towers. The floor (or roof) under each is found when they spawn.
func spawn_points() -> Array:
	var pts: Array = []
	match SETTINGS[setting].obstacles:
		"colosseum":
			for i in 4:
				var a := TAU * i / 4.0
				pts.append(Vector3(cos(a), 0, sin(a)) * 13.0)  # out of a gate
				pts.append(Vector3(cos(a), 0, sin(a)) * 13.0)  # (twice as likely as the crowd)
				var b := a + PI * 0.25
				pts.append(Vector3(cos(b), 0, sin(b)) * 17.5)  # a fighter leaping from the front seats
		"town":
			for x in [-3.0, 0.0, 3.0]:
				pts.append(Vector3(x, 0, 27.0))  # up the street from either end
				pts.append(Vector3(x, 0, -24.0))
			for side in [-1.0, 1.0]:
				for i in 4:
					pts.append(Vector3(side * 13.0, 0, -18.0 + 12.0 * i) * ARENA_SCALE)  # on a roof
		"forest":
			for i in 10:
				var a := TAU * (i + 0.25) / 10.0
				pts.append(Vector3(cos(a), 0, sin(a)) * 31.0)  # out of the trees
		"castle":
			for k in 4:
				for x in [-16.0, 0.0, 16.0]:
					pts.append(_turn(Vector3(x, 0, 25.0), k))  # on the wall walk
			pts.append(Vector3(-25, 0, 25))  # the crumbled tower
			pts.append(Vector3(25, 0, -25))  # inside the blown-open one
	return pts


## A setting this run hasn't fought in yet (all seen: any but this one).
func next_setting() -> int:
	var left := range(SETTINGS.size()).filter(func(i): return not i in visited)
	if left.is_empty():
		visited = [setting]
		left = range(SETTINGS.size()).filter(func(i): return i != setting)
	return RunRng.pick(left)


## Carries the run (wave, kills, health, weapon) into the next setting.
var _leaving := false


func go_through_gate() -> void:
	if _leaving:
		return  # walking back in before the reload doesn't re-roll the setting
	_leaving = true
	carry = {"setting": next_setting(), "wave": waves.wave + 1, "kills": kills, "hp": player.health.hp, "weapon": player.weapon_id}
	HitStop.clear()
	get_tree().paused = false
	get_tree().call_deferred("reload_current_scene")


func _on_killed(target: Node, _info: DamageInfo) -> void:
	if target is Enemy:
		kills += 1


func _on_player_died() -> void:
	waves.running = false  # no more reinforcements, ramps or wave-cleared gifts behind "You fell"
	Playtest.death("wave %d" % (waves.wave + 1))
	hud.show_message("You fell on wave %d with %d kills." % [waves.wave + 1, kills], 0.0)
	hud.show_action("Try again", restart)
