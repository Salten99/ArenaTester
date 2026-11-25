extends Node
## Pictures of every arena setting, run by hand in a window (not part of the tests):
##   <godot_console.exe> --path game res://tests/setting_shots.tscn -- --out=<folder>
## Per setting: a high view of the whole arena and a view from your shoulder, with wave 5 (a boss) on the field.

const ENDLESS := preload("res://scenes/endless_arena.tscn")
var _out := "user://setting_shots"


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.get_slice("=", 1)
	Playtest.persist = false
	DirAccess.make_dir_recursive_absolute(_out)
	get_window().size = Vector2i(1280, 720)
	for i in EndlessArena.SETTINGS.size():
		var arena: EndlessArena = ENDLESS.instantiate()
		arena.auto_start = false
		arena.setting = i
		add_child(arena)
		await _frames(5)
		var p := arena.player
		p.god_mode = true
		p.equip("naginata")
		for token in EndlessArena.wave_units(EndlessArena.BOSS_EVERY - 1, arena.roster()):
			arena.waves.spawn(token, p.global_position + Vector3(RunRng.randf_range(-8, 8), 0, -12 + RunRng.randf_range(-4, 4)))
		await _frames(40)
		var cam := Camera3D.new()
		arena.add_child(cam)
		cam.current = true
		cam.global_position = Vector3(0, 45, 38)
		cam.look_at(Vector3.ZERO)
		arena.open_gate().global_position = p.global_position + Vector3(0, 0, -6)
		await _shot("%d_wide" % i)
		cam.global_position = p.global_position + Vector3(0.8, 2.0, 3.5)
		cam.look_at(p.global_position + Vector3(0, 1.2, -10))
		await _shot("%d_close" % i)
		arena.queue_free()
		await _frames(3)
	get_tree().quit()


func _shot(name: String) -> void:
	await _frames(3)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_out.path_join(name + ".png"))


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame
