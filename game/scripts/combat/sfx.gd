class_name Sfx
extends RefCounted
## Sound effects (Council XI, 2026-12-12): Kenney's CC0 Impact Sounds and RPG Audio in sounds/kenney/
## (licenses beside them). Each name below plays one of its files at random, a little higher or lower
## each time (sfx_pitch_jitter), from where it happens. Volume: sfx_volume_db in the tuning.
## Your own sounds/own/<file> wins over sounds/kenney/<file>, as models/own/ wins for models.

const DIR := "res://sounds/kenney/"
const OWN_DIR := "res://sounds/own/"
## At most this many sounds start in one frame (a heavy blow through a crowd).
const PER_FRAME := 6

## Name: [file prefix, variants, pitch]. Kenney's impact files are <prefix>_000..004.ogg; the RPG ones <prefix>1..n.ogg.
const SOUNDS := {
	"fists_light": ["impactPunch_medium_00", 5, 1.0],
	"fists_heavy": ["impactPunch_heavy_00", 5, 0.9],
	"blunt_light": ["impactPlate_medium_00", 5, 1.0],
	"blunt_heavy": ["impactPlate_heavy_00", 5, 0.9],
	"blade_light": ["impactMetal_light_00", 5, 1.0],
	"blade_heavy": ["impactMetal_heavy_00", 5, 0.9],
	"swing": ["cloth", 4, 1.1],
	"swing_heavy": ["cloth", 4, 0.75],
	"chain_hook": ["impactTin_medium_00", 5, 1.0],
	"slam": ["impactSoft_heavy_00", 5, 0.85],
	"kill": ["impactWood_heavy_00", 5, 0.8],
	"parry": ["impactBell_heavy_00", 5, 1.0],
}
## Your weapon's class sets which hit sounds it makes.
const CLASS_SOUND := {"Fists": "fists", "Heavy": "blunt", "Blade": "blade", "Twin": "blade", "Polearm": "blade"}

## The last sound played, and how many times each has played (tests read them).
static var last := ""
static var counts := {}
static var _frame := -1
static var _count := 0
static var _cache := {}


## Plays sound `name` at `at`. `louder` adds dB (a heavy blow).
static func play(name: String, at: Vector3, louder := 0.0) -> void:
	last = name
	counts[name] = int(counts.get(name, 0)) + 1
	var root := Vfx._root()
	if root == null or not SOUNDS.has(name):
		return
	if Engine.get_process_frames() != _frame:
		_frame = Engine.get_process_frames()
		_count = 0
	_count += 1
	if _count > PER_FRAME:
		return
	var files := _files(name)
	if files.is_empty():
		return
	var t: CombatTuning = GameData.tuning
	var p := AudioStreamPlayer3D.new()
	p.stream = files[randi() % files.size()]
	p.volume_db = t.sfx_volume_db + louder
	p.pitch_scale = float(SOUNDS[name][2]) * randf_range(1.0 - t.sfx_pitch_jitter, 1.0 + t.sfx_pitch_jitter)
	p.unit_size = 8.0
	p.process_mode = Node.PROCESS_MODE_ALWAYS  # hit-stop pauses nothing it shouldn't, and the thud still lands
	root.add_child(p)
	p.global_position = at
	p.finished.connect(p.queue_free)
	p.play()


## The hit sound for the player's weapon class: "fists_light", "blade_heavy"...
static func hit_name(weapon_class: String, heavy: bool) -> String:
	return "%s_%s" % [CLASS_SOUND.get(weapon_class, "blunt"), "heavy" if heavy else "light"]


static func _files(name: String) -> Array:
	if _cache.has(name):
		return _cache[name]
	var row: Array = SOUNDS[name]
	var out: Array = []
	for i in int(row[1]):
		var file := "%s%d.ogg" % [row[0], i if String(row[0]).ends_with("_00") else i + 1]
		for dir in [OWN_DIR, DIR]:
			if ResourceLoader.exists(dir + file):
				out.append(load(dir + file))
				break
	_cache[name] = out
	return out
