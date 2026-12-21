extends "res://tests/test_base.gd"
## Pictures of the Fireball and a fire heavy in the Colosseum with 40 foes, run by hand in a window
## (not part of the tests; build hub part 0.4):
##   <godot_console.exe> --path game --fixed-fps 60 res://tests/fire_shots.tscn -- --out=<folder>
## One picture every 3 frames, from over your shoulder. --haze=<x> times the haze, --god leans the light to
## the god's colour while the effect plays (the two questions of part 0.4).

var _out := "user://fire_shots"
var _cam: Camera3D
var _haze := 1.0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.get_slice("=", 1)
		elif a.begins_with("--haze="):
			_haze = a.get_slice("=", 1).to_float()
	Playtest.persist = false
	DirAccess.make_dir_recursive_absolute(_out)
	get_window().size = Vector2i(1280, 720)
	_arena = ENDLESS.instantiate()
	_arena.auto_start = false
	_arena.setting = 0
	add_child(_arena)
	var p: Player = _arena.player
	p.setup("dwarf", "forge_god", "warhammer")
	p.god_mode = true
	for w in _arena.find_children("*", "WorldEnvironment", true, false):
		w.environment.fog_density *= _haze
	if "--god" in OS.get_cmdline_user_args():
		for l in _arena.find_children("*", "DirectionalLight3D", true, false):
			l.light_color = l.light_color.lerp(ElementFx.color(p.element()), 0.4)
	await _frames(5)
	await _until_on_floor()
	p.global_position = Vector3(0, p.global_position.y, 4)
	_cam = Camera3D.new()
	_arena.add_child(_cam)
	_cam.current = true
	var s := _scripted()
	for i in 40:
		var e: Enemy = _arena.waves.spawn("barb_raider")
		e.global_position = p.global_position + Vector3((i % 8 - 3.5) * 1.5, 0, -6.5 - (i / 8) * 1.6)
	await _frames(20)
	p._cast("Signature", 0.0, p.global_position + Vector3(0, 0, -9))
	await _film("spell", 28)
	for e in get_tree().get_nodes_in_group("enemies"):
		e.queue_free()
	await _frames(200)  # the burning ground goes out
	for i in 40:
		var e: Enemy = _arena.waves.spawn("barb_raider")
		e.global_position = p.global_position + Vector3((i % 8 - 3.5) * 1.3, 0, -2.0 - (i / 8) * 1.5)
	await _frames(5)
	s.press("heavy")
	await _film("hit", 24)
	get_tree().quit()


func _film(name: String, shots: int) -> void:
	for i in shots:
		var at: Vector3 = _arena.player.global_position
		_cam.global_position = at + Vector3(0.9, 2.3, 4.0)
		_cam.look_at(at + Vector3(0.3, 1.1, -6))
		await _frames(3)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(_out.path_join("%s_%02d.png" % [name, i]))
