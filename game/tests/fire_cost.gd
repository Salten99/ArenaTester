extends "res://tests/test_base.gd"
## Frame cost of the Fireball in the Colosseum with 40 foes (build hub 0.4, ticket 23-05). Run by hand in a real window
## (headless draws nothing):
##   <godot_console.exe> --path game res://tests/fire_cost.tscn -- --out=<folder> --run=<n>
## Phases: no fire, the first Fireball ever cast, a later single one, six overlapping, twelve into the crowd.
## Each frame is timed by the clock (not delta), with CPU and GPU render time where Godot reports them.
## Writes fire_cost_<run>.csv into --out and prints the same table.

var _out := "user://fire_cost"
var _run := "0"
var _p: Player
var _rec := false
var _last := 0
var _vp: RID
var _wall := PackedFloat64Array()
var _cpu := PackedFloat64Array()
var _gpu := PackedFloat64Array()
var _rows := PackedStringArray()


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.get_slice("=", 1)
		elif a.begins_with("--run="):
			_run = a.get_slice("=", 1)
	Playtest.persist = false
	DirAccess.make_dir_recursive_absolute(_out)
	get_window().size = Vector2i(1280, 720)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)  # so the cost shows, not the refresh rate
	Engine.max_fps = 0
	_rows.append("run,phase,frames,avg_ms,p95_ms,worst_ms,frames_over_20ms,cpu_ms,gpu_ms,foes_left")
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	_arena.setting = 0
	add_child(_arena)
	_p = _arena.player
	_p.setup("dwarf", "forge_god", "warhammer")
	_p.god_mode = true
	_vp = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(_vp, true)
	await _frames(5)
	await _until_on_floor()
	_p.global_position = Vector3(0, _p.global_position.y, 4)
	await _phase("no fire", 300, 0, 0)
	await _phase("first Fireball", 120, 1, 1)
	await _phase("later single Fireball", 120, 1, 1)
	await _phase("six overlapping", 240, 15, 6)
	await _phase("twelve into the crowd", 360, 30, 12)
	var f := FileAccess.open(_out.path_join("fire_cost_%s.csv" % _run), FileAccess.WRITE)
	f.store_string("\n".join(_rows) + "\n")
	f.close()
	print("\n".join(_rows))
	get_tree().quit()


## Respawns 40 foes, lets them close in, then times `frames` frames, casting `casts` Fireballs every `every` frames.
func _phase(phase: String, frames: int, every: int, casts: int) -> void:
	_crowd()
	await _wait(200)  # not timed: the crowd closes in and the last burst goes out
	_wall.clear()
	_cpu.clear()
	_gpu.clear()
	_rec = true
	var n := 0
	for i in frames:
		if every > 0 and i % every == 0 and n < casts:
			_cast_fire()
			n += 1
		await get_tree().process_frame
	_rec = false
	_report(phase)


func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	if _rec and _last > 0:
		_wall.append((now - _last) / 1000.0)
		_cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(_vp))
		_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(_vp))
	_last = now


func _crowd() -> void:
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await _wait(2)
	for i in 40:
		var e: Enemy = _arena.waves.spawn("barb_raider")
		e.global_position = _p.global_position + Vector3((i % 8 - 3.5) * 1.5, 0, -6.5 - (i / 8) * 1.6)


func _cast_fire() -> void:
	_p.abilities.remaining["Signature"] = 0.0  # no cooldown between the test's bursts
	_p.stamina = _p.max_stamina
	_p._cast("Signature", 0.0, _p.global_position + Vector3(0, 0, -7))


func _report(phase: String) -> void:
	var s := _wall.duplicate()
	s.sort()
	var n := s.size()
	if n == 0:
		return
	var total := 0.0
	var over := 0
	for v in s:
		total += v
		if v > 20.0:
			over += 1
	_rows.append("%s,%s,%d,%.2f,%.2f,%.2f,%d,%.2f,%.2f,%d" % [_run, phase, n, total / n, s[int(n * 0.95)], s[n - 1],
		over, _mean(_cpu), _mean(_gpu), get_tree().get_nodes_in_group("enemies").size()])


func _mean(a: PackedFloat64Array) -> float:
	var t := 0.0
	for v in a:
		t += v
	return t / maxi(a.size(), 1)


func _wait(n: int) -> void:
	for i in n:
		await get_tree().process_frame
