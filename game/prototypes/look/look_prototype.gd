extends Node3D
## Look prototype (ticket 20-03, D223): one corner of the Colosseum in two looks, so the user can pick.
## A: crisp pixel (the arena's light before the warm grade, plus the pixel filter the game dropped on 2026-11-19). B: realistic PS1 era, like an old Elder Scrolls game.
## Open look_prototype.tscn and press F6. Keys: 1 = A, 2 = B, G = warm grade (22-05), mouse = look around.
## Pictures: <godot_console.exe> --path game res://prototypes/look/look_prototype.tscn -- --out=<folder>

const MODELS := "res://prototypes/look/models/"
const SURFACE := preload("res://prototypes/look/ps1_surface.gdshader")
const STONE := preload("res://textures/stone_masonry.png")
const DIRT := preload("res://textures/photo/dirt.png")
## [camera position, what it looks at]: play view, fighters close up, the wall and statue.
const VIEWS := [[Vector3(1.0, 2.1, 3.6), Vector3(0.2, 1.3, -4)], [Vector3(2.6, 1.5, 0.2), Vector3(-0.7, 1.0, -1.9)],
	[Vector3(-1.2, 1.7, -4.0), Vector3(-4.6, 2.2, -9)]]

@export var env_a: Environment
@export var env_b: Environment
@export var screen_a: ShaderMaterial
@export var screen_b: ShaderMaterial

var look := "a"
var warm := false
var _paints := []  ## [mesh, surface, look A material, look B material]
var _b_mats := {}  ## one look B material per texture and colour
var _screen := ColorRect.new()
var _pivot := Node3D.new()
var _cam := Camera3D.new()
@onready var _sun: DirectionalLight3D = $Sun
@onready var _world: WorldEnvironment = $World


func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -1  # after the 3D world, as RetroLook does it
	_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_screen)
	add_child(layer)
	add_child(_pivot)
	_pivot.add_child(_cam)
	_cam.fov = 65.0
	_build()
	_view(0)
	apply()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_shots(arg.get_slice("=", 1))
			return
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_pivot.rotation.y -= event.relative.x * 0.003
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_1: look = "a"
			KEY_2: look = "b"
			KEY_G: warm = not warm
			KEY_ESCAPE: get_tree().quit()
		apply()


## Puts the chosen look on everything.
func apply() -> void:
	var a := look == "a"
	for p in _paints:
		(p[0] as MeshInstance3D).set_surface_override_material(p[1], p[2] if a else p[3])
	_screen.material = screen_a if a else screen_b
	_sun.light_color = Color(1, 0.95, 0.85) if a else Color(0.95, 0.88, 0.75)
	_sun.light_energy = 1.6 if a else 1.3
	var env: Environment = (env_a if a else env_b).duplicate()
	if warm:  # golden sun, indigo shadows, haze that glows toward the sun, more bloom
		_sun.light_color = Color(1, 0.78, 0.5)
		_sun.light_energy *= 1.25
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.5, 0.47, 0.72)
		env.fog_light_color = Color(0.9, 0.66, 0.42)
		env.fog_sun_scatter = 0.5
		env.fog_density = 0.008
		env.glow_enabled = true
		env.glow_bloom = 0.12
	_world.environment = env


func _build() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 60)
	plane.subdivide_width = 60  # look B lights each corner, so the ground needs some
	plane.subdivide_depth = 60
	var sand := StandardMaterial3D.new()
	sand.albedo_color = Color(0.6, 0.52, 0.4)
	sand.roughness = 0.95
	plane.material = sand
	ground.mesh = plane
	add_child(ground)
	_paint(ground, DIRT, 3.0, true)
	for x in range(-13, 14, 2):  # the wall, with a gate in the middle, and two stepped tiers above it
		if absf(x) > 2:
			_put("climbable-stone-wall-0052e0", Vector3(x, 0, -10), 0, STONE)
		_put("climbable-stone-wall-0052e0", Vector3(x, 3, -11.5), 0, STONE)
		_put("climbable-stone-wall-0052e0", Vector3(x, 6, -13), 0, STONE)
	_put("arched-passage-56393e", Vector3(0, 0, -11.5), 0, STONE)
	_put("hypostyle-column-run-b2a9ca", Vector3(8, 0, -6.5), 0, STONE)
	_put("broken-stone-column-c91287", Vector3(4.2, 0, -4.8), 30, STONE)
	_put("broken-stone-column-c91287", Vector3(-6.5, 0, -3), 200, STONE)
	_put("marble-statue-on-a-a2c1e7", Vector3(-5.2, 0, -8.6), 15, STONE)
	_put("faction-banner-pole-39835b", Vector3(-3, 0, -9), 0, DIRT)
	_put("faction-banner-pole-39835b", Vector3(3, 0, -9), 0, DIRT)
	_put("oak-barrel-b65311", Vector3(-3.6, 0, -6.6), 0, DIRT)
	_put("oak-barrel-b65311", Vector3(-4.3, 0, -6.2), 70, DIRT)
	for x in [-2.6, 2.6]:
		_put("tall-bronze-brazier-3eaba8", Vector3(x, 0, -7.6), 0, DIRT)
		var fire := OmniLight3D.new()
		fire.position = Vector3(x, 2.1, -7.4)
		fire.light_color = Color(1, 0.6, 0.25)
		fire.light_energy = 2.5
		fire.omni_range = 6.0
		add_child(fire)
	_fighter("human-warrior-base", Vector3(0, 0, 0), 180, "Idle", 0.0)
	_fighter("skeleton-warrior-base", Vector3(-1.5, 0, -2.6), 30, "Walk", 0.3, "double-bit-greataxe-d4f81b")
	_fighter("skeleton-warrior-base", Vector3(1.6, 0, -4.0), -20, "Run", 0.1, "arming-sword-ab8738")
	_fighter("skeleton-warrior-base", Vector3(-3.2, 0, -5.0), 32, "Run", 0.5, "arming-sword-ab8738")


func _put(file: String, at: Vector3, turn: float, photo: Texture2D) -> Node3D:
	var n: Node3D = (load(MODELS + file + ".glb") as PackedScene).instantiate()
	n.position = at
	n.rotation_degrees.y = turn
	add_child(n)
	_paint(n, photo, 2.0 if photo == STONE else 1.0)
	return n


func _fighter(file: String, at: Vector3, turn: float, clip: String, start: float, weapon := "") -> void:
	var n := _put(file, at, turn, DIRT)
	if weapon != "":
		var skeleton: Skeleton3D = n.find_children("*", "Skeleton3D", true, false)[0]
		var hand := BoneAttachment3D.new()
		skeleton.add_child(hand)
		hand.bone_name = "RightHand"
		var w: Node3D = (load(MODELS + weapon + ".glb") as PackedScene).instantiate()
		hand.add_child(w)
		_paint(w, DIRT, 1.0)
	var anim: AnimationPlayer = n.find_children("*", "AnimationPlayer", true, false)[0]
	anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	anim.play(clip)
	anim.seek(start, true)


## Makes both looks' materials for every surface under `n`. Flames keep their own glow in both.
func _paint(n: Node, photo: Texture2D, photo_size: float, in_world := false) -> void:
	for m: MeshInstance3D in ([n] if n is MeshInstance3D else n.find_children("*", "MeshInstance3D", true, false)):
		for i in m.mesh.get_surface_count():
			var a: BaseMaterial3D = m.mesh.surface_get_material(i).duplicate()
			a.vertex_color_use_as_albedo = true  # Polyfork paints its colours on the corners
			if m.name.contains("flame"):
				m.set_surface_override_material(i, a)
				continue
			RetroLook.paint(a, in_world)
			_paints.append([m, i, a, _b_mat(photo, photo_size, a.albedo_color, in_world)])


func _b_mat(photo: Texture2D, photo_size: float, tint: Color, in_world: bool) -> ShaderMaterial:
	var key := [photo, photo_size, tint, in_world]
	if not _b_mats.has(key):
		var img := photo.get_image()
		if img.is_compressed():
			img.decompress()
		img.resize(1, 1, Image.INTERPOLATE_LANCZOS)
		var mean := img.get_pixel(0, 0).srgb_to_linear()
		var mat := ShaderMaterial.new()
		mat.shader = SURFACE
		mat.set_shader_parameter("photo", photo)
		mat.set_shader_parameter("photo_size", photo_size)
		mat.set_shader_parameter("photo_mean", mean.r * 0.3 + mean.g * 0.6 + mean.b * 0.1)
		mat.set_shader_parameter("tint", tint)
		mat.set_shader_parameter("in_world", in_world)
		_b_mats[key] = mat
	return _b_mats[key]


func _view(i: int) -> void:
	_cam.look_at_from_position(VIEWS[i][0], VIEWS[i][1])


func _shots(out: String) -> void:
	for a: AnimationPlayer in find_children("*", "AnimationPlayer", true, false):
		a.pause()  # the same moment in every picture
	for i in VIEWS.size():
		_view(i)
		for l in ["a", "b"]:
			for w in [false, true]:
				look = l
				warm = w
				apply()
				for f in 4:
					await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/view%d_%s%s.png" % [out, i + 1, l, "_warm" if w else ""])
	get_tree().quit()
