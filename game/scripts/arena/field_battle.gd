class_name FieldBattle
extends Arena
## Field battle (user, 2026-11-28): your small band holds a valley against a horde. A river runs
## across the valley (along x, at z = 0); the enemy comes from the north (-z) in regiments that
## march over the stone bridge or wade the two shallow fords. Each soldier fights the nearest foe
## (Enemy.team); rout their army to win.

const SCENE := "res://scenes/field_battle.tscn"
const ALLIES := 20
const ALLY := "human_man_at_arms"
const FOES := ["horde_skeleton_warrior", "orc_axe_warrior"]
## The enemy: REGIMENTS blocks of REG_COLS x REG_ROWS soldiers.
const REGIMENTS := 10
const REG_COLS := 5
const REG_ROWS := 4
const SPACING := 1.8  ## metres between soldiers in a block
## Their army breaks and runs once this share of it has fallen.
const ROUT_AT := 0.8
## Seconds the routed run before they are gone.
const FLEE_TIME := 6.0

## The valley: FIELD metres square, flat within VALLEY_FLOOR of the middle, hills HILL_HIGH tall at the edge.
const FIELD := 400.0
const VALLEY_FLOOR := 70.0
const HILL_HIGH := 30.0
## The river: RIVER_HALF wide each side of z = 0, RIVER_DEPTH deep, water at WATER_Y.
const RIVER_HALF := 9.0
const RIVER_DEPTH := -3.5
const WATER_Y := -0.4
## Two fords at x = +-FORD_X, FORD_HALF wide each side, only FORD_DEPTH deep (you wade, slowly).
const FORD_X := 60.0
const FORD_HALF := 7.0
const FORD_DEPTH := -0.9
## The bridge: BRIDGE_HALF wide each side of x = 0, deck level with the banks.
const BRIDGE_HALF := 6.0
## Where the regiments cross (x), in turn: most take the bridge.
const CROSSINGS := [0.0, 0.0, -FORD_X, 0.0, FORD_X, 0.0, 0.0, -FORD_X, 0.0, FORD_X]

var armies := [[], []]  ## team -> its soldiers
var won := false


func _init() -> void:
	world_scene = null  # the valley, built in code
	player_start = Vector3(0.0, 1.0, RIVER_HALF + 12.0)  # on the south bank, at the bridge's foot


func _exit_tree() -> void:
	super()
	Enemy.wade_below = -INF  # only this valley has a river


func _begin() -> void:
	super()
	Enemy.wade_below = WATER_Y + 0.1
	for i in ALLIES:  # your band, in a block behind you
		var at := Vector3((i % 5 - 2) * SPACING, 0.0, player_start.z + 3.0 + float(i / 5) * SPACING)
		armies[1].append(spawn_soldier(1, ALLY, at))
	for r in REGIMENTS:
		var center := Vector3((r % 5 - 2) * 30.0, 0.0, -60.0 - float(r / 5) * 25.0)
		var cross: float = CROSSINGS[r]
		for i in REG_COLS * REG_ROWS:
			var slot := Vector3((i % REG_COLS - (REG_COLS - 1) * 0.5) * SPACING, 0.0, -float(i / REG_COLS) * SPACING)
			var e := spawn_soldier(0, FOES[r % FOES.size()], center + slot)
			# In step over the river: to the near bank, then across, keeping their place in the block.
			e.march = [Vector3(cross, 0.0, -RIVER_HALF - 6.0) + slot, Vector3(cross, 0.0, RIVER_HALF + 6.0) + slot]
			armies[0].append(e)
	hud.show_message("Hold the valley! Their army is crossing the river. Rout them.", 5.0)


func spawn_soldier(team: int, unit_id: String, at: Vector3) -> Enemy:
	var e := Enemy.new()
	e.team = team
	e.setup(unit_id, player, director)
	add_child(e)
	at.y = height(at.x, at.z) + 0.1
	e.global_position = at
	e.rotation.y = 0.0 if team == 1 else PI  # facing the other army
	e.add_child(_side_disc(team))
	return e


## Ground height of the valley at (x, z): hills at the sides, the river trench, the fords.
static func height(x: float, z: float) -> float:
	var ground := smoothstep(VALLEY_FLOOR, FIELD * 0.5, absf(x)) * HILL_HIGH
	var ford := 1.0 - smoothstep(FORD_HALF - 3.0, FORD_HALF, absf(absf(x) - FORD_X))
	var bed := lerpf(RIVER_DEPTH, FORD_DEPTH, ford)
	return lerpf(ground, bed, 1.0 - smoothstep(RIVER_HALF - 3.0, RIVER_HALF, absf(z)))


func _build_level() -> void:
	_build_sky()
	_build_ground()
	_build_bridge()
	_add_motes()
	scatter_weapons()


## The valley floor: a mesh every CELL metres, and a 1 m heightmap for collision.
const CELL := 2.0
func _build_ground() -> void:
	var half := FIELD * 0.5
	var n := int(FIELD / CELL)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iz in n:
		for ix in n:
			var x0 := -half + ix * CELL
			var z0 := -half + iz * CELL
			for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
				var x := x0 + c.x * CELL
				var z := z0 + c.y * CELL
				var h := height(x, z)
				st.set_color(_ground_color(h))
				st.add_vertex(Vector3(x, h, z))
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	st.set_material(mat)
	var mesh := MeshInstance3D.new()
	mesh.mesh = st.commit()
	add_child(mesh)

	var size := int(FIELD) + 1
	var map := PackedFloat32Array()
	map.resize(size * size)
	for iz in size:
		for ix in size:
			map[iz * size + ix] = height(ix - half, iz - half)
	var shape := HeightMapShape3D.new()
	shape.map_width = size
	shape.map_depth = size
	shape.map_data = map
	var body := StaticBody3D.new()
	body.collision_layer = 0b001
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)
	add_child(body)

	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(FIELD, RIVER_HALF * 2.0)
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.15, 0.35, 0.55, 0.7)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wmat.roughness = 0.1
	plane.material = wmat
	water.mesh = plane
	add_child(water)
	water.position.y = WATER_Y

	# The deep river can't be walked into: an unseen wall along both banks, open at the bridge and the fords.
	for g: Array in [[-half, -FORD_X - FORD_HALF], [-FORD_X + FORD_HALF, -BRIDGE_HALF], [BRIDGE_HALF, FORD_X - FORD_HALF], [FORD_X + FORD_HALF, half]]:
		for side in [-1.0, 1.0]:
			var w := _box(Vector3((g[0] + g[1]) * 0.5, 1.0, side * RIVER_HALF), Vector3(g[1] - g[0], 4.0, 0.5), Color.WHITE)
			w.get_child(1).queue_free()  # its mesh: the wall is unseen


func _ground_color(h: float) -> Color:
	if h < WATER_Y:
		return Color(0.35, 0.3, 0.22)  # river bed
	if h > 6.0:
		return Color(0.4, 0.42, 0.3).lerp(Color(0.5, 0.48, 0.45), clampf((h - 6.0) / 20.0, 0.0, 1.0))  # stony hillsides
	return Color(0.36, 0.5, 0.26)


## A wide stone bridge over the river, its deck level with the banks, railed and on piers.
func _build_bridge() -> void:
	var stone := Color(0.55, 0.52, 0.47)
	var length := RIVER_HALF * 2.0 + 6.0
	_box(Vector3(0.0, -0.3, 0.0), Vector3(BRIDGE_HALF * 2.0, 0.6, length), stone)
	for side in [-1.0, 1.0]:
		_box(Vector3(side * (BRIDGE_HALF - 0.3), 0.6, 0.0), Vector3(0.6, 1.2, length), stone.darkened(0.1))
		for z in [-4.0, 4.0]:
			_box(Vector3(side * (BRIDGE_HALF - 2.0), (RIVER_DEPTH - 0.6) * 0.5, z), Vector3(2.0, -RIVER_DEPTH, 2.0), stone.darkened(0.2))


## A flat disc under a soldier's feet in its side's color, so you can tell the armies apart.
static var _discs := {}
static func _side_disc(team: int) -> MeshInstance3D:
	if not _discs.has(team):
		var m := CylinderMesh.new()
		m.top_radius = 0.5
		m.bottom_radius = 0.5
		m.height = 0.02
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(0.2, 0.45, 1.0) if team == 1 else Color(0.9, 0.15, 0.1)
		m.material = mat
		_discs[team] = m
	var disc := MeshInstance3D.new()
	disc.mesh = _discs[team]
	disc.position.y = 0.03
	return disc


func alive(team: int) -> Array:
	return armies[team].filter(func(e): return is_instance_valid(e) and not e.is_dead())


func _physics_process(_delta: float) -> void:
	if won or player.is_dead():
		return
	var left := alive(0)
	if left.size() <= roundi(armies[0].size() * (1.0 - ROUT_AT)):
		rout(left)


## Their army breaks: the rest run off and are gone after FLEE_TIME. You win.
func rout(left: Array) -> void:
	won = true
	for e: Enemy in left:
		e.fleeing = true
		e.march.clear()
		e.target = null
		get_tree().create_timer(FLEE_TIME, false).timeout.connect(func(): if is_instance_valid(e): e.queue_free())
	hud.show_message("Victory! Their army breaks and runs.", 0.0)
	hud.show_action("Fight again", restart)
