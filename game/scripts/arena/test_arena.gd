class_name TestArena
extends EndlessArena
## Test mode (user, 2026-11-20): the arena with no enemies and no traps, for animation and effect
## testing. Number keys switch your element at will, spells have no cooldown, nothing hurts you,
## weapons lie about, and a ring of props stands ready to smash (each comes back a while after).

const SCENE := "res://scenes/test_arena.tscn"
## The props to smash (Breakable kinds), on a ring this far from the middle.
const TARGETS := ["barrel", "crate", "hay", "cart", "market_stand", "barrel", "crate", "hay", "amphora"]
## Trees and rocks for Cleave (a full-charged blade or axe heavy, held), on an outer ring.
const CLEAVE_TARGETS := ["Tree_Oak_A", "Tree_Dead_A", "rock_a", "Tree_Saguaro_A", "Tree_Ancient_A", "rock_c"]
const CLEAVE_RING := 9.0
## The breakable pillar, clear of the props, columns and gates (Colosseum only).
const PILLAR_AT := Vector3(10.0, 0.0, 5.75)
const TARGET_RING := 5.5  # inside every layout's open middle (castle houses stand at 11 m)
## Seconds before a smashed prop stands again.
const TARGET_BACK := 3.0

## The layout Test opens in (L picks the next; a restart keeps it).
static var layout := 0
## One layout past SETTINGS: open ground with one of each block structure to break ([id, where, degrees turned]).
const YARD := [["wall", Vector3(-11, 0, 22), 0], ["gate", Vector3(0, 0, 22), 0], ["wall", Vector3(11, 0, 22), 0], ["tower", Vector3(18.5, 0, 22), 0],
	["watchtower", Vector3(-20, 0, 14), 0], ["house", Vector3(-20, 0, 2), -90], ["hall", Vector3(21, 0, 4), 90], ["bridge", Vector3(0, 0, -20), 0],
	["pillar", Vector3(12, 0, -10), 0], ["tree", Vector3(-13, 0, -10), 0], ["tree", Vector3(-17, 0, -15), 0], ["tree_tall", Vector3(-22, 0, -9), 0], ["tree_tall", Vector3(19, 0, -17), 0]]
var _yard := false
var _targets := {}  ## ring slot -> the prop's model (freed once smashed)


## The endless arena's setup without its loadout menu, waves or traps.
func _begin() -> void:
	var picked := loadout_picked
	loadout_picked = true
	super()
	loadout_picked = picked


## The picked layout (the Colosseum at first) unless a setting was set.
func _build_level() -> void:
	if setting < 0:
		_yard = layout == SETTINGS.size()
		setting = SETTINGS.size() - 1 if _yard else layout  # the yard has the castle's light and ground
	super()


func _build_castle(stone: Color) -> void:
	if not _yard:
		super(stone)
		return
	for s in YARD:
		Structure.make(self, s[0], s[1], deg_to_rad(s[2]))


## Starts Test over in the next layout (L).
func next_layout() -> void:
	layout = 0 if _yard else setting + 1
	restart()


func _queue_wave(_index: int) -> void:
	pass


func _build_hazards() -> void:
	pass


func _start_fight() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	start_test()


func start_test() -> void:
	player.god_mode = true
	for i in TARGETS.size() + CLEAVE_TARGETS.size():
		_place_target(i)
	if setting == 0:
		Structure.make(self, "pillar", Vector3(PILLAR_AT.x, waves.ground_y(PILLAR_AT.x, PILLAR_AT.z), PILLAR_AT.z))
	var names: Array = ArenaMenu.elements().map(func(g): return GameData.text(GameData.god(g), "element", g))
	var keys := ""
	for i in names.size():
		keys += "%d %s   " % [i + 1, names[i]]
	hud.show_message("Test mode: %s (L: next layout, B: a colossus). No cooldowns, nothing hurts you.\nSwitch element: " % ("Block Yard" if _yard else SETTINGS[setting].name) + keys, 6.0)


## Switches to the `index`th element (ArenaMenu.elements), keeping your weapon.
func switch_element(index: int) -> void:
	var gods := ArenaMenu.elements()
	if index < 0 or index >= gods.size():
		return
	Flow.practice_god = gods[index]  # a restart keeps it
	Run.state.god_id = gods[index]
	player.setup(player.race_id, gods[index], player.weapon_id)
	hud.show_message(GameData.text(GameData.god(gods[index]), "element", gods[index]), 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and not get_tree().paused:
		var k: int = event.keycode - KEY_1
		if k >= 0 and k < 9:
			switch_element(k)
		elif event.keycode == KEY_L:
			next_layout()
		elif event.keycode == KEY_B:  # a colossus a few steps off, to swing from
			waves.spawn(COLOSSUS, player.global_position)


func _physics_process(_delta: float) -> void:
	for slot in player.abilities.remaining:
		player.abilities.remaining[slot] = 0.0  # no spell cooldowns
	for i in _targets.keys():
		if not is_instance_valid(_targets[i]):
			_targets.erase(i)  # its timer puts it back
			get_tree().create_timer(TARGET_BACK, false).timeout.connect(_place_target.bind(i))


func _place_target(i: int) -> void:
	if i >= TARGETS.size():
		var j := i - TARGETS.size()
		var b := TAU * j / CLEAVE_TARGETS.size()
		var spot := Vector3(cos(b), 0.0, sin(b)) * CLEAVE_RING
		spot.y = waves.ground_y(spot.x, spot.z)
		_targets[i] = _scenery(CLEAVE_TARGETS[j], spot, b, 1.6)
		return
	var kind: String = TARGETS[i]
	var a := TAU * (i + 0.5) / TARGETS.size()
	var at := Vector3(cos(a), 0.0, sin(a)) * TARGET_RING
	at.y = waves.ground_y(at.x, at.z)
	var model := (load(Breakable.PROPS + kind + ".glb") as PackedScene).instantiate() as Node3D
	add_child(model)
	model.global_position = at
	model.rotation.y = -a
	CharacterModel.use_vertex_colors(model)
	Breakable.attach(model, kind)
	_targets[i] = model
