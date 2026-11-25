extends Node3D
## Pictures of the player avatar in its armor, run by hand in a window (not part of the tests):
##   <godot_console.exe> --path game res://tests/armor_shots.tscn -- --out=<folder>
## Front, side and back of the magma body with its placeholder armor, standing idle.

const VIEWS := [Vector3(0, 1.1, -3.0), Vector3(-3.0, 1.1, 0), Vector3(0, 1.1, 3.0), Vector3(-2.0, 1.8, -2.0)]
const CELL := 400


func _ready() -> void:
	var out := "user://armor_shots"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
	DirAccess.make_dir_recursive_absolute(out)
	get_window().size = Vector2i(CELL, CELL)
	var cam := Camera3D.new()
	add_child(cam)
	cam.fov = 40.0
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation = Vector3(-0.8, 0.6, 0)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.57, 0.62)
	env.environment.ambient_light_color = Color(0.6, 0.6, 0.6)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	add_child(env)
	var m := CharacterModel.new()
	add_child(m)
	m.setup(ModelRegistry.for_race("dwarf"), "")
	await get_tree().process_frame
	m.set_head_ball("Fire")
	m.set_element_skin("Fire")
	m.set_armor(true)
	if m.anim.has_animation("Idle_A"):
		m.anim.play("Idle_A")
	var sheet := Image.create(CELL * VIEWS.size(), CELL, false, Image.FORMAT_RGB8)
	for i in VIEWS.size():
		cam.position = VIEWS[i]
		cam.look_at(Vector3(0, 0.9, 0))
		for f in 4:
			await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(img, Rect2i(0, 0, CELL, CELL), Vector2i(CELL * i, 0))
	sheet.save_png(out.path_join("armor.png"))
	get_tree().quit()
