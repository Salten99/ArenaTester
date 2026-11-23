class_name EndlessArena
extends Arena
## Endless survival against mythical foes: skeletons and goblins, goblin archers, gorgons, goat-headed beast-men,
## barbarians, trolls and cyclopes, each wave a little bigger, until you fall. Your score is the wave and the kills. You
## fight with your weapon and element as they are.
## Everything else (the player, combat, the gladiator arena, the things to throw) is Arena's.

## Enemies in the first wave, and how many more each wave brings (user, 2026-11-19: fewer, tougher).
const START_SIZE := 4
const GROWTH := 1
## Every wave has a third more enemies than that (user, 2026-11-22), and waves grow without a cap.
const COUNT_MULT := 1.33
## While a wave goes on, one more enemy joins every this many seconds (user, 2026-11-22).
const RAMP_EVERY := 12.0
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
## From the second wave, every fourth enemy is an Arcadian beast-man: goat-headed, horned, quick, and it lunges at you.
const DARTER := WaveDirector.DARTER_UNIT
const DARTER_FROM := 1
## Every this many waves, a large one joins: a cyclops, then a troll, by turns.
const LARGE_EVERY := 4
const LARGE_ALT := "horde_troll"
## Your light hits it takes to kill each kind (user, 2026-11-19: 3-4 hits for the common ones).
## Health comes from your light hit at the start, so every weapon needs about the same count.
## A boss joins every BOSS_EVERY waves (rework plan phase 5): the setting's roster names it.
const BOSS_EVERY := 5
const HEALTH_WEAPON := "warhammer"
const HITS_TO_KILL := {WaveDirector.BASIC_UNIT: 3.5, BASIC_ALT: 3.0, SHOOTER: 3.0, CASTER: 3.0, DARTER: 4.0, WaveDirector.TOUGH_UNIT: 6.0, WaveDirector.LARGE_UNIT: 18.0, LARGE_ALT: 16.0,
	"barb_warlord": 30.0, "monster_frost_giant": 30.0, "monster_magma_golem": 30.0, "horde_minigun_demon": 30.0, "monster_wendigo": 30.0, "monster_stone_giant": 30.0}
## Fighters that may close in on you at once (the tuning's max_attackers is 3); the rest circle and
## wait their turn (user, 2026-11-19: FightQuest's pacing, one foe at a time). Shooters take turns apart.
const ATTACKERS := 2  # 1 until 2026-11-22 (user)
## Enemies on the field at once: a wave walks in this many at a time, the rest as they fall.
const ON_FIELD := 8  # 4 until 2026-11-22 (user: twice as many at once)
## From the second wave, the second skeleton warrior of every four carries a shield.
const SHIELD_FROM := 1
## The arena's pace (user, 2026-11-19: "a little faster combat"): quicker swings and feet, stamina back sooner.
const PACE := {"attack_speed_pct": 20.0, "move_speed_pct": 10.0, "stamina_regen_pct": 25.0}
## Seconds between waves, and the health orb and barrel left in that pause.
const WAVE_GAP := 5.0
## The traps: two spike walls and two fire pits on a ring around the middle.
const HAZARD_RING := 15.0 * ARENA_SCALE
## Who fights in each wave slot (rework plan phase 2). A setting's "roster" overrides some slots.
## The shield token goes on `basic`, so keep a skeleton there (only skeletons carry the hoplon).
const ROSTER := {"basic": WaveDirector.BASIC_UNIT, "basic_alt": BASIC_ALT, "shooter": SHOOTER, "caster": CASTER,
	"tough": WaveDirector.TOUGH_UNIT, "darter": DARTER, "large": WaveDirector.LARGE_UNIT, "large_alt": LARGE_ALT, "boss": "barb_warlord"}
## Three arenas (user, 2026-11-22): one is picked each run. Each has its light, fog, obstacles and traps.
const SETTINGS := [
	{"name": "The Sunlit Colosseum", "light": Color(1.0, 0.95, 0.85), "energy": 1.0, "fog": Color(0.62, 0.6, 0.72), "fog_density": 0.0012,
		"obstacles": "course", "hazards": [["fire", 45.0], ["spikes", 135.0], ["fire", 225.0], ["spikes", 315.0]]},
	{"name": "The Frozen Ruins", "light": Color(0.7, 0.82, 1.0), "energy": 0.8, "fog": Color(0.75, 0.85, 0.95), "fog_density": 0.012,
		"obstacles": "pillars", "stone": Color(0.72, 0.78, 0.85),
		"roster": {"basic_alt": WaveDirector.BASIC_UNIT, "large": LARGE_ALT, "boss": "monster_frost_giant"},
		"chain": {"color": Color(0.75, 0.9, 1.0), "glow": Color(0.3, 0.6, 0.9)}, "hazards": [["spikes", 0.0], ["spikes", 90.0], ["spikes", 180.0], ["spikes", 270.0]]},
	{"name": "The Burning Pit", "light": Color(1.0, 0.55, 0.3), "energy": 0.7, "fog": Color(0.55, 0.22, 0.1), "fog_density": 0.008,
		"obstacles": "boulders", "stone": Color(0.25, 0.2, 0.18),
		"roster": {"darter": WaveDirector.TOUGH_UNIT, "large_alt": WaveDirector.LARGE_UNIT, "boss": "monster_magma_golem"},
		"chain": {"color": Color(0.22, 0.18, 0.16), "metallic": 0.4, "glow": Color(0.9, 0.3, 0.05)}, "hazards": [["fire", 30.0], ["fire", 90.0], ["fire", 150.0], ["fire", 210.0], ["fire", 270.0], ["fire", 330.0]]},
	# Rework plan phase 6: the handoff's three themed levels, built from blocks and today's foes until their models come.
	{"name": "The Western Town", "light": Color(1.0, 0.85, 0.6), "energy": 1.1, "fog": Color(0.85, 0.7, 0.5), "fog_density": 0.004,
		"obstacles": "town", "stone": Color(0.55, 0.38, 0.22),
		"roster": {"darter": WaveDirector.TOUGH_UNIT, "large": LARGE_ALT, "large_alt": LARGE_ALT, "boss": "horde_minigun_demon"},
		"chain": {"color": Color(0.75, 0.6, 0.38), "metallic": 0.0, "glow": Color(0.25, 0.18, 0.1)}, "hazards": [["spikes", 90.0], ["spikes", 270.0]]},
	{"name": "The Fantasy Forest", "light": Color(0.8, 1.0, 0.75), "energy": 0.85, "fog": Color(0.45, 0.6, 0.45), "fog_density": 0.01,
		"obstacles": "forest", "stone": Color(0.35, 0.25, 0.16),
		"roster": {"large": LARGE_ALT, "large_alt": LARGE_ALT, "boss": "monster_wendigo"},
		"chain": {"color": Color(0.3, 0.6, 0.2), "metallic": 0.0, "glow": Color(0.2, 0.7, 0.25)}, "hazards": [["fire", 0.0], ["fire", 180.0]]},
	{"name": "The Medieval Castle", "light": Color(0.95, 0.92, 0.88), "energy": 0.9, "fog": Color(0.6, 0.62, 0.68), "fog_density": 0.006,
		"obstacles": "castle", "stone": Color(0.5, 0.5, 0.52),
		"roster": {"boss": "monster_stone_giant"},
		"chain": {"color": Color(0.5, 0.5, 0.55), "metallic": 0.9, "glow": Color(0.6, 0.4, 0.9)}, "hazards": [["spikes", 45.0], ["spikes", 135.0], ["spikes", 225.0], ["spikes", 315.0]]},
]
const HINT := "Walk over a weapon to take it; hold G and let go to throw it through them.  Break them (gold !) and grab to finish.  Dodge just as a blow lands.  Dodge standing still to parry.\nSlide key: tap to dash, hold to slide.  While chained: right click to yank.  Throw enemies into the spikes and fire."

var kills := 0
## Which of SETTINGS this run is in (-1 = pick one at random).
@export var setting := -1
var _wave_time := 0.0
var menu: ArenaMenu
## True once a loadout was picked: a restart then goes straight into the fight.
static var loadout_picked := false


## The units for wave `index` (0 = the first).
static func wave_units(index: int, roster: Dictionary = ROSTER) -> Array:
	var r := ROSTER.merged(roster, true)
	var count := ceili((START_SIZE + GROWTH * index) * COUNT_MULT)
	var units: Array = []
	var cast := index >= CASTER_FROM
	for i in count:
		if i % 3 == 2:
			units.append(r.caster if cast else r.shooter)
			cast = false  # one caster a wave; the other ranged slots stay archers
		elif index >= TOUGH_FROM and i % 5 == 4:
			units.append(r.tough)
		elif index >= DARTER_FROM and i % 4 == 3:
			units.append(r.darter)
		elif index >= SHIELD_FROM and i % 4 == 1:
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


func _begin() -> void:
	waves.wave_started.connect(_on_wave_started)
	waves.wave_cleared.connect(_on_wave_cleared)
	Combat.killed.connect(_on_killed)
	waves.battle_size = ON_FIELD
	waves.spawn_radius *= ARENA_SCALE
	_queue_wave(0)
	camera_rig.first_person = true  # FightQuest's view (user, 2026-11-19); T switches back
	waves.hit_damage = light_hit_damage()
	waves.hits_to_kill = HITS_TO_KILL
	waves.tactics = true
	director.max_attackers = ATTACKERS
	player.perfect_dodge = true
	player.parry_for_all = true
	player.no_stamina = true  # a fight and movement training ground: no stamina for now (user, 2026-11-19)
	hud._stamina_bar.visible = false
	if player.input_source is PlayerInput:
		player.input_source.slide_dashes = true  # the slide key: tap to dash, hold to slide
	player.stats.set_source("arena_pace", PACE)  # a little faster combat (user, 2026-11-19)
	_build_hazards()
	player.chain.skin.merge(SETTINGS[setting].get("chain", {}), true)  # frost-blue in the Ruins, ember-hot in the Pit
	menu = ArenaMenu.new()
	menu.arena = self
	add_child(menu)
	menu.loadout_chosen.connect(_on_loadout_chosen)
	if not auto_start:
		return  # tests start the waves themselves
	if not loadout_picked:
		menu.open_loadout(player.god_id)
		return
	_start_fight()


## Restarts with the picked element (Arena._prepare_run reads it from Flow).
func _on_loadout_chosen(god_id: String) -> void:
	Flow.practice_god = god_id
	loadout_picked = true
	restart()


func _start_fight() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.show_message(HINT, 6.0)
	get_tree().create_timer(WAVE_GAP, false).timeout.connect(_continue_waves)


## The gladiator arena, plus walls and heights to run, climb and chain up (ArenaCourse).
func _build_level() -> void:
	if setting < 0:
		setting = int(RunRng.randf_range(0.0, SETTINGS.size() - 0.001))
	world_scale = ARENA_SCALE
	super()
	var look: Dictionary = SETTINGS[setting]
	for l in find_children("*", "DirectionalLight3D", true, false):
		(l as DirectionalLight3D).light_color = look.light
		(l as DirectionalLight3D).light_energy *= look.energy
	for w in find_children("*", "WorldEnvironment", true, false):
		var e: Environment = (w as WorldEnvironment).environment.duplicate()
		e.fog_light_color = look.fog
		e.fog_density = look.fog_density
		(w as WorldEnvironment).environment = e
	match look.obstacles:
		"course":
			ArenaCourse.build(self)
			for i in 4:  # four columns with rings to swing around (rework plan phase 1)
				var a := TAU * (i + 0.5) / 4.0
				_swing_column(Vector3(cos(a), 0.0, sin(a)) * (9.0 * ARENA_SCALE), 5.0, Color(0.85, 0.8, 0.7))
		"pillars":  # broken columns on two rings, and fallen ones lying between
			for i in 12:
				var a := TAU * i / 12.0
				var high := 3.0 + 4.0 * float((i * 7) % 5) / 4.0
				_obstacle(Vector3(cos(a), 0.0, sin(a)) * (22.0 * ARENA_SCALE), Vector3(1.6, high, 1.6), a, look.stone)
			for i in 6:
				var a := TAU * (i + 0.5) / 6.0
				_swing_column(Vector3(cos(a), 0.0, sin(a)) * (11.0 * ARENA_SCALE), 3.0 + i % 3, look.stone)
				_obstacle(Vector3(cos(a), 0.0, sin(a)) * (17.0 * ARENA_SCALE), Vector3(5.0, 1.2, 1.2), a, look.stone)
		"town":  # a main street of buildings, each with a ring on its roof's lip to sling up by
			for side in [-1.0, 1.0]:
				for i in 4:
					var at := Vector3(side * 13.0, 0.0, -18.0 + 12.0 * i) * ARENA_SCALE
					_obstacle(at, Vector3(7.0, 5.0, 8.0), 0.0, look.stone)
					var ring := LedgeAnchor.make(self, at + Vector3(-side * 3.6, 4.7, 0.0), side * -PI * 0.5)
					ring.landing_at = Vector3(0.0, 1.0, -2.0)
			for i in 4:  # hitching posts down the middle of the street to swing around
				_swing_column(Vector3(0.0, 0.0, -15.0 + 10.0 * i) * ARENA_SCALE, 2.5, look.stone.lightened(0.2))
		"forest":  # a clearing ringed by tall trees, every one a post to swing around
			for i in 14:
				var a := TAU * i / 14.0 + 0.2
				_swing_column(Vector3(cos(a), 0.0, sin(a)) * ((10.0 + 7.0 * (i % 3)) * ARENA_SCALE), 7.0, look.stone)
		"castle":  # a ring of ramparts with rings on the lip to sling up onto, and a keep's pillars in the middle
			for i in 8:
				var a := TAU * i / 8.0
				var at := Vector3(cos(a), 0.0, sin(a)) * (22.0 * ARENA_SCALE)
				_obstacle(at, Vector3(12.0, 4.5, 3.0), -a + PI * 0.5, look.stone)
				var ring := LedgeAnchor.make(self, at * (1.0 - 1.6 / at.length()) + Vector3.UP * 4.2, atan2(-cos(a), -sin(a)))
				ring.landing_at = Vector3(0.0, 1.0, -2.2)
			for i in 4:
				var a := TAU * (i + 0.5) / 4.0
				_swing_column(Vector3(cos(a), 0.0, sin(a)) * (6.0 * ARENA_SCALE), 5.0, look.stone)
		"boulders":  # big rocks to break line of sight, and low ridges of rock to vault
			for i in 10:
				var a := TAU * i / 10.0 + 0.3
				var size := 2.0 + float(i % 3)
				_obstacle(Vector3(cos(a), 0.0, sin(a)) * ((13.0 + 3.0 * (i % 4)) * ARENA_SCALE), Vector3(size, size * 0.8, size), a * 3.0, look.stone)
			for i in 3:
				var a := TAU * i / 3.0
				_obstacle(Vector3(cos(a), 0.0, sin(a)) * (25.0 * ARENA_SCALE), Vector3(10.0, 1.0, 2.0), -a + PI * 0.5, look.stone)


## A column `high` m tall at `at` with a ring near its top: the chain swings you around it.
func _swing_column(at: Vector3, high: float, color: Color) -> LedgeAnchor:
	_obstacle(at, Vector3(1.4, high, 1.4), 0.0, color)
	var out := Vector3(at.x, 0.0, at.z).normalized()
	var ring := LedgeAnchor.make(self, at + Vector3.UP * (high - 0.4) - out * 0.75, atan2(-out.x, -out.z))
	ring.swing = true
	return ring


## A stone block of `size` standing on the ground at `at`.
func _obstacle(at: Vector3, size: Vector3, yaw: float, color: Color) -> void:
	var body := ArenaCourse.block(self, at + Vector3.UP * size.y * 0.5, size, yaw)
	for m in body.find_children("*", "MeshInstance3D", false, false):
		((m as MeshInstance3D).material_override as StandardMaterial3D).albedo_color = color


func _process(delta: float) -> void:
	if waves == null or not waves.running or waves.alive() + waves.reserve.size() == 0:
		return
	_wave_time += delta
	if _wave_time >= RAMP_EVERY:  # the longer a wave lasts, the more join it
		_wave_time -= RAMP_EVERY
		var r := roster()
		waves.reserve.append(r.basic if randf() < 0.5 else r.basic_alt)


## This run's roster: ROSTER with the setting's overrides.
func roster() -> Dictionary:
	return ROSTER.merged(SETTINGS[maxi(setting, 0)].get("roster", {}), true)


func _build_hazards() -> void:
	for h in SETTINGS[setting].hazards:
		var a := deg_to_rad(h[1])
		var at := Vector3(cos(a), 0.0, sin(a)) * HAZARD_RING
		at.y = waves.ground_y(at.x, at.z)
		ArenaHazard.make(h[0], self, at, -a + PI * 0.5)  # a spike wall lies along the ring, its spikes facing the middle


## The pause after a wave: a health orb and a barrel to throw, somewhere near the middle.
func _leave_supplies() -> void:
	var a := RunRng.randf_range(0.0, TAU)
	var at := Vector3(cos(a), 0.0, sin(a)) * RunRng.randf_range(5.0, 9.0)
	at.y = waves.ground_y(at.x, at.z)
	ArenaPickup.make(self, at)
	var b := at + Vector3(cos(a + 1.2), 0.0, sin(a + 1.2)) * 2.5
	b.y = waves.ground_y(b.x, b.z)
	Throwable.make("barrel", self, b, a)


func _on_wave_started(index: int, _total: int) -> void:
	_wave_time = 0.0
	hud.show_message(("%s
" % SETTINGS[setting].name if index == 0 else "") + "Wave %d" % (index + 1), 1.5)


## Wave `index` walks in ON_FIELD at a time: none placed up front, all of it as reinforcements
## (WaveDirector.reserve), which come from the ring as others fall.
func _queue_wave(index: int) -> void:
	waves.plan_waves.append([])
	waves.reserve = wave_units(index, roster())


func _on_wave_cleared(index: int) -> void:
	_queue_wave(index + 1)
	hud.show_message("Wave %d survived" % (index + 1), 1.5)
	_leave_supplies()
	scatter_weapons()
	get_tree().create_timer(WAVE_GAP, false).timeout.connect(_continue_waves)


func _on_killed(target: Node, _info: DamageInfo) -> void:
	if target is Enemy:
		kills += 1


func _on_player_died() -> void:
	Playtest.death()
	hud.show_message("You fell on wave %d with %d kills." % [waves.wave + 1, kills], 0.0)
	Run.end()
	hud.show_action("Try again", restart)
