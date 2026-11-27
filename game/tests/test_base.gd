extends Node
## What every test suite shares: the arena setup, check() and helpers. Run the tests from the ArenaGame folder:
##   tools\run_tests.bat
## or directly:
##   <godot_console.exe> --headless --path game --fixed-fps 60 res://tests/test_main.tscn
## Exit code 0 = all passed.

const ARENA := preload("res://scenes/main.tscn")
const ENDLESS := preload("res://scenes/endless_arena.tscn")

static var _failures: Array = []  ## shared by every suite
static var _passed := 0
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


# ---------------------------------------------------------------- helpers

func _setup() -> void:
	GameData.tuning.base_crit_chance = 0.0
	GameData.tuning.hitstop_enabled = false
	GameData.tuning.show_damage_numbers = false
	_arena = ARENA.instantiate()
	_arena.auto_start = false
	_arena.run_seed = 1234
	add_child(_arena)
	_arena.player.equip("warhammer")  # most tests swing a warhammer; fists, pickups and throws have their own test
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

func _hurt(es: Array) -> int:
	return es.filter(func(e): return is_instance_valid(e) and e.health.hp < e.health.max_hp).size()

func _free_all(es: Array) -> void:
	for e in es:
		if is_instance_valid(e):
			e.queue_free()

## A tough enemy standing `offset` from the player.
func _dummy(offset: Vector3, hold := true) -> Enemy:
	var e: Enemy = _arena.waves.spawn("barb_warlord")
	e.global_position = _arena.player.global_position + offset
	if hold:
		e.freeze(20.0)
	return e

func _horizontal_speed() -> float:
	var v: Vector3 = _arena.player.velocity
	return Vector2(v.x, v.z).length()
