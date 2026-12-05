class_name FieldBattle
extends Arena
## Field battle (user, 2026-11-28): your small band holds a valley against a horde. A river runs
## across the valley (along x, at z = 0); the enemy comes from the north (-z) in regiments that
## march over the stone bridge or wade the two shallow fords. Each soldier fights the nearest foe
## (Enemy.team); rout their army to win.

const SCENE := "res://scenes/field_battle.tscn"
## The maps to pick from (start menu): id -> its button's name. Each id is a branch in _build_level and height().
const MAPS := {"river": "River Valley", "plain": "Open Plain", "pass": "Mountain Pass", "village": "Burning Village", "beach": "Beach"}
static var map := "river"  ## the one picked; the start menu sets it before the scene loads
const ALLIES := 20  ## soldiers per block of yours
## Your army: LINE_BLOCKS blocks in a battle line across the valley, LINE_GAP apart; the middle one
## follows you, the others hold their place until a foe comes within LINE_ENGAGE of it.
const LINE_BLOCKS := 5
const LINE_GAP := 14.0
const LINE_ENGAGE := 25.0
const ALLY := "human_man_at_arms"
const FOES := ["horde_skeleton_warrior", "orc_axe_warrior"]
## Who fills each kind of regiment (taken in turn), and how far apart its men stand.
const KINDS := {
	"foot": {"units": FOES, "spacing": SPACING},
	"archers": {"units": ["horde_goblin_archer"], "spacing": SPACING},
	"mages": {"units": ["monster_gorgon"], "spacing": 2.4},
	"large": {"units": ["horde_troll", "monster_cyclops"], "spacing": 3.6},
}
## The enemy's regiments, five to a line from the front (user, 2026-11-28: 400, with archers, mages and large units).
const ORDER := [
	"foot", "foot", "large", "foot", "foot",
	"foot", "foot", "foot", "foot", "foot",
	"archers", "mages", "foot", "mages", "archers",
	"archers", "foot", "archers", "foot", "archers",
]
## The enemy: REGIMENTS blocks of REG_COLS x REG_ROWS soldiers.
const REGIMENTS := 20
const REG_COLS := 5
const REG_ROWS := 4
const SPACING := 1.8  ## metres between soldiers in a block
## Soldiers nearest you that think every tick; the rest take turns.
const FULL_FIGHTERS := 24
## Their army breaks and runs once this share of it has fallen.
const ROUT_AT := 0.8
## Seconds the routed run before they are gone.
const FLEE_TIME := 6.0

## The valley (user, 2026-11-28: thin and long): FIELD_W metres across (x) by FIELD_L long (z),
## flat within VALLEY_FLOOR of the middle, hills HILL_HIGH tall at the sides.
const FIELD_W := 160.0
const FIELD_L := 700.0
const VALLEY_FLOOR := 35.0
const HILL_HIGH := 30.0
## The river: RIVER_HALF wide each side of z = 0, RIVER_DEPTH deep, water at WATER_Y.
const RIVER_HALF := 9.0
const RIVER_DEPTH := -3.5
const WATER_Y := -0.4
## Two fords at x = +-FORD_X, FORD_HALF wide each side, only FORD_DEPTH deep (you wade, slowly).
const FORD_X := 25.0
const FORD_HALF := 7.0
const FORD_DEPTH := -0.9
## The bridge: BRIDGE_HALF wide each side of x = 0, deck level with the banks.
const BRIDGE_HALF := 6.0
## Mountain Pass: a floor GORGE_HALF wide each side of x = 0, walls rising 1 m per m (steep) to GORGE_HIGH.
const GORGE_HALF := 20.0
const GORGE_HIGH := 40.0
## Beach: the sea (RIVER_DEPTH deep) lies north of SHORE_Z; the sand rises to dry land 10 m past it.
const SHORE_Z := -95.0
## Where the regiments cross (x), in turn: most take the bridge.
const CROSSINGS := [0.0, 0.0, -FORD_X, 0.0, FORD_X, 0.0, 0.0, -FORD_X, 0.0, FORD_X]

var armies := [[], []]  ## team -> its soldiers
var regiments: Array[Regiment] = []
var _regroup := 0.0
var morale := 0.0  ## share of their army already broken by rally banners: they rout that much sooner


## A block of soldiers that thinks as one: a center, a facing, and each man's slot offset in it.
class Regiment:
	var team := 0
	var men: Array = []  ## Enemy
	var offsets: Array = []  ## Vector3 slot per man, in block space (-z = front)
	var center := Vector3.ZERO
	var facing := Vector3.FORWARD
	var goal := Vector3.INF  ## where the block heads (the enemy group it picked), INF = hold
	var hold := Vector3.INF  ## a line block's place in the battle line, INF = none

	func living() -> Array:
		return men.filter(func(e): return is_instance_valid(e) and not e.is_dead())

	func centroid() -> Vector3:
		var sum := Vector3.ZERO
		var alive := living()
		for e: Enemy in alive:
			sum += e.global_position
		return sum / alive.size() if not alive.is_empty() else center

	## Slots follow the moving center, turned to the facing.
	func place() -> void:
		var turn := Basis(Vector3.UP, atan2(-facing.x, -facing.z))
		for i in men.size():
			if is_instance_valid(men[i]):  # check before typing it: a freed man in an Enemy variable is an error every tick
				(men[i] as Enemy).slot = center + turn * (offsets[i] as Vector3)


var won := false
var menu: ArenaMenu


func _init() -> void:
	world_scene = null  # the valley, built in code
	player_start = Vector3(0.0, 1.0, RIVER_HALF + 12.0)  # on the south bank, at the bridge's foot


func _exit_tree() -> void:
	super()
	Enemy.wade_below = -INF  # only this valley has a river
	Engine.max_physics_steps_per_frame = ProjectSettings.get_setting("physics/common/max_physics_steps_per_frame")


func _begin() -> void:
	super()
	Enemy.wade_below = WATER_Y + 0.1 if _has_water() else -INF
	director.full_fighters = FULL_FIGHTERS
	Engine.max_physics_steps_per_frame = 2  # a slow frame slows the battle a little instead of piling up ticks (8) that slow the next
	menu = ArenaMenu.new()  # Esc: pause, restart, change element, controls, main menu
	menu.arena = self
	add_child(menu)
	menu.loadout_chosen.connect(_on_loadout_chosen)
	hud.idle_text = ""  # the waves line counts the wave director's units, which this battle doesn't use
	if auto_start and not loadout_picked:
		menu.open_loadout(player.god_id)
		return  # the game is paused and Fight! starts the scene over: no need to raise the armies yet
	var mid := LINE_BLOCKS / 2
	for b in [mid] + range(LINE_BLOCKS).filter(func(k): return k != mid):  # your band (behind you) first
		var block := Regiment.new()
		block.team = 1
		block.center = Vector3((b - mid) * LINE_GAP, 0.0, player_start.z + 3.0)
		if b != mid:
			block.hold = block.center
		for i in ALLIES:
			var off := Vector3((i % 5 - 2) * SPACING, 0.0, float(i / 5) * SPACING)
			block.men.append(spawn_soldier(1, ALLY, block.center + off))
			block.offsets.append(off)
		armies[1].append_array(block.men)
		regiments.append(block)
	for r in REGIMENTS:
		var center := Vector3((r % 5 - 2) * 16.0, 0.0, -100.0 - float(r / 5) * 40.0)
		var cross: float = CROSSINGS[r % CROSSINGS.size()]
		var kind: Dictionary = KINDS[ORDER[r]]
		var units: Array = kind.units
		var gap: float = kind.spacing
		var reg := Regiment.new()
		reg.center = center
		reg.facing = Vector3.BACK  # toward the south bank
		for i in REG_COLS * REG_ROWS:
			var slot := Vector3((i % REG_COLS - (REG_COLS - 1) * 0.5) * gap, 0.0, -float(i / REG_COLS) * gap)
			var e := spawn_soldier(0, units[i % units.size()], center + slot)
			# In step over the river: to the near bank, then across, keeping their place in the block.
			e.march = [Vector3(cross, 0.0, -RIVER_HALF - 6.0) + slot, Vector3(cross, 0.0, RIVER_HALF + 6.0) + slot]
			armies[0].append(e)
			reg.men.append(e)
			reg.offsets.append(Vector3(-slot.x, 0.0, -slot.z))  # the spawn slot seen from a block that faces +z
		regiments.append(reg)
	var far := FarCrowd.new()
	add_child(far)
	far.build(armies[0] + armies[1])
	hud.show_message("Hold the valley! Their army is crossing the river. Rout them.", 5.0)


func spawn_soldier(team: int, unit_id: String, at: Vector3) -> Enemy:
	var e := Enemy.new()
	e.team = team
	e.setup(unit_id, player, director)
	add_child(e)
	at.y = height(at.x, at.z) + 0.1
	e.global_position = at
	e.rotation.y = 0.0 if team == 1 else PI  # facing the other army
	e.side_disc = _side_disc(team)
	e.add_child(e.side_disc)
	return e


## Ground height of the valley at (x, z): hills at the sides, the river trench, the fords.
static func height(x: float, z: float) -> float:
	match map:
		"plain", "village":
			return 0.0
		"pass":
			return clampf(absf(x) - GORGE_HALF, 0.0, GORGE_HIGH)
		"beach":
			return lerpf(RIVER_DEPTH, 0.0, smoothstep(SHORE_Z - 10.0, SHORE_Z + 10.0, z))
	var ground := smoothstep(VALLEY_FLOOR, FIELD_W * 0.5, absf(x)) * HILL_HIGH
	var ford := 1.0 - smoothstep(FORD_HALF - 3.0, FORD_HALF, absf(absf(x) - FORD_X))
	var bed := lerpf(RIVER_DEPTH, FORD_DEPTH, ford)
	return lerpf(ground, bed, 1.0 - smoothstep(RIVER_HALF - 3.0, RIVER_HALF, absf(z)))


func _build_level() -> void:
	_build_sky()
	_build_ground()
	if map == "river":
		_build_bridge()
	if map == "river" or map == "plain":
		_build_fort()
		_build_trees()
	if map == "village":
		_build_village()
	_add_motes()
	scatter_weapons()
	_place_objects()


## The battle's objects on your bank, all in this one place: two ballistae, two weapon racks, two
## rally banners, and four oil barrels by the bridge.
func _place_objects() -> void:
	var objects := [[Ballista.new(), -8.0, RIVER_HALF + 8.0], [Ballista.new(), 8.0, RIVER_HALF + 8.0],
		[WeaponRack.new(), -14.0, RIVER_HALF + 14.0], [WeaponRack.new(), 14.0, RIVER_HALF + 14.0],
		[RallyBanner.new(), -22.0, RIVER_HALF + 10.0], [RallyBanner.new(), 22.0, RIVER_HALF + 10.0]]
	for o: Array in objects:
		var n := o[0] as Node3D
		add_child(n)
		n.global_position = Vector3(o[1], height(o[1], o[2]), o[2])
	for at: Vector2 in [Vector2(-4.0, 24.0), Vector2(4.0, 26.0), Vector2(-18.0, 30.0), Vector2(18.0, 30.0)]:
		var barrel := (load(Breakable.PROPS + "barrel.glb") as PackedScene).instantiate() as Node3D
		add_child(barrel)
		barrel.global_position = Vector3(at.x, height(at.x, at.y), at.y)
		CharacterModel.use_vertex_colors(barrel)
		Breakable.attach(barrel, "barrel", true)  # oil: it bursts into fire when broken


func _has_water() -> bool:
	return map == "river" or map == "beach"


## The valley floor: a mesh every CELL metres, and a 1 m heightmap for collision.
const CELL := 2.0
func _build_ground() -> void:
	var half := FIELD_W * 0.5
	var half_l := FIELD_L * 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iz in int(FIELD_L / CELL):
		for ix in int(FIELD_W / CELL):
			var x0 := -half + ix * CELL
			var z0 := -half_l + iz * CELL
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

	var map_w := int(FIELD_W) + 1
	var d := int(FIELD_L) + 1
	var hmap := PackedFloat32Array()
	hmap.resize(map_w * d)
	for iz in d:
		for ix in map_w:
			hmap[iz * map_w + ix] = height(ix - half, iz - half_l)
	var shape := HeightMapShape3D.new()
	shape.map_width = map_w
	shape.map_depth = d
	shape.map_data = hmap
	var body := StaticBody3D.new()
	body.collision_layer = 0b001
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)
	add_child(body)

	if _has_water():  # the river strip, or the beach's sea filling the valley north of the shore
		var water := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = Vector2(FIELD_W, RIVER_HALF * 2.0) if map == "river" else Vector2(FIELD_W, SHORE_Z + half_l)
		var wmat := StandardMaterial3D.new()
		wmat.albedo_color = Color(0.15, 0.35, 0.55, 0.7)
		wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wmat.roughness = 0.1
		plane.material = wmat
		water.mesh = plane
		add_child(water)
		water.position = Vector3(0.0, WATER_Y, 0.0 if map == "river" else (SHORE_Z - half_l) * 0.5)

	# The deep river can't be walked into: an unseen wall along both banks, open at the bridge and the fords.
	if map == "river":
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

	for z in [-9.0, 9.0]:  # an arch over each end, to swing from
		_arch(Vector3(0.0, 0.0, z), 7.0, 11.0, stone.darkened(0.1))


## Two pillars `half` metres each side of `at` with a beam across them `high` metres up.
func _arch(at: Vector3, half: float, high: float, color: Color) -> void:
	for side in [-1.0, 1.0]:
		_box(at + Vector3(side * half, (high - 4.0) * 0.5, 0.0), Vector3(1.8, high + 4.0, 1.8), color)  # 4 m into the ground or river bed
	_box(at + Vector3.UP * (high + 0.7), Vector3(half * 2.0 + 3.0, 1.4, 1.8), color)


## A ruined fort behind your line, and two lone watchtowers on their side, clear of the regiments' paths.
## The towers have a ring to be slung up by; the arches and broken walls are for swinging from.
func _build_fort() -> void:
	var stone := Color(0.5, 0.48, 0.44)
	for t: Array in [[-20.0, 60.0, 14.0], [20.0, 60.0, 10.0], [-20.0, 94.0, 8.0], [20.0, 94.0, 15.0], [-38.0, -38.0, 12.0], [38.0, -38.0, 14.0]]:
		_tower(Vector3(t[0], 0.0, t[1]), t[2], stone)
	for z in [60.0, 77.0, 94.0]:  # the gate, the hall and the back gate
		_arch(Vector3(0.0, 0.0, z), 5.0, 10.0, stone.darkened(0.08))
	# What's left of the walls: x, z, width, height, depth.
	for w: Array in [[-14.0, 60.0, 6.0, 7.0, 1.6], [13.0, 60.0, 4.0, 4.0, 1.6], [-20.0, 68.0, 1.6, 6.0, 8.0], [-20.0, 85.0, 1.6, 3.0, 7.0],
			[20.0, 72.0, 1.6, 7.5, 6.0], [20.0, 87.0, 1.6, 5.0, 6.0], [-12.0, 94.0, 5.0, 4.5, 1.6], [12.0, 94.0, 7.0, 7.0, 1.6]]:
		_box(Vector3(w[0], w[3] * 0.5 - 0.2, w[1]), Vector3(w[2], w[3], w[4]), stone)
		for i in 3:  # fallen stones at its foot
			var s := 1.3 - 0.3 * i
			var b := _box(Vector3(w[0] + 1.8 + i * 0.7, s * 0.3, w[1] + 1.8 - i * 1.6), Vector3(s, s, s), stone.darkened(0.1))
			b.rotation = Vector3(0.4 * i, w[0] + i, 0.3)


## A ruined tower, its broken top stepped, with a ring on the lip of its field side.
func _tower(at: Vector3, high: float, color: Color) -> void:
	_box(at + Vector3.UP * (high * 0.5 - 0.5), Vector3(5.0, high + 1.0, 5.0), color.darkened(0.06))
	var out := signf(at.x)
	for m: Array in [[2.1, -2.1, 1.8], [2.1, 0.0, 1.0], [2.1, 2.1, 2.6], [-2.1, -2.1, 0.8]]:
		_box(at + Vector3(out * m[0], high + m[2] * 0.5, m[1]), Vector3(0.8, m[2], 0.8), color)
	LedgeAnchor.make(self, at + Vector3(-out * 2.6, high - 0.4, 0.0), -out * PI * 0.5)


## Woods down both sides of the valley, and lone trees on the river's banks, all off the regiments' paths.
func _build_trees() -> void:
	var spots: Array[Vector2] = []
	for x in [-36.0, -13.0, 13.0, 36.0]:
		for z in [-17.0, 17.0]:
			spots.append(Vector2(x, z))
	for side in [-1.0, 1.0]:
		for i in 30:
			spots.append(Vector2(side * (43.0 + fmod(i * 7.7, 20.0)), -145.0 + i * 10.0 + fmod(i * 3.1, 4.0)))
	for i in spots.size():
		if absf(spots[i].y) > RIVER_HALF + 3.0:  # none stand in the river
			_tree(i, spots[i])


## One tree. Its trunk is solid; its branches and leaves only to the chain (_catch_chain), so you swing through them.
func _tree(i: int, spot: Vector2) -> void:
	var kind: String = ["Ancient_A", "Oak_A", "Ancient_B", "Oak_B", "Ancient_C"][i % 5]
	var size := 2.8 + 0.3 * (i % 3)
	var m := (load(Breakable.PROPS + "Tree_%s.glb" % kind) as PackedScene).instantiate() as Node3D
	add_child(m)
	m.position = Vector3(spot.x, height(spot.x, spot.y), spot.y)
	m.rotation.y = i * 2.4
	m.scale = Vector3.ONE * size
	m.add_to_group("trees")
	CharacterModel.use_vertex_colors(m)
	var trunk := CylinderShape3D.new()
	trunk.radius = 0.35 * size
	trunk.height = 8.0
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	col.shape = trunk
	body.add_child(col)
	add_child(body)
	body.position = m.position + Vector3.UP * 3.0


## Burning Village: timber houses along the lanes, stalls, carts and barrels to smash, and fires in the lanes.
const HOUSES := [[-34.0, -40.0], [34.0, -40.0], [-34.0, 10.0], [34.0, 10.0], [-14.0, 62.0], [14.0, 62.0]]
const VILLAGE_PROPS := [["market_stand", -12.0, -4.0, 0.3], ["cart", 12.0, -4.0, -0.4], ["hay", -10.0, 30.0, 0.0], ["barrel", 10.0, 30.0, 1.0], ["crate", -6.0, 52.0, 0.2], ["barrel", 6.0, 52.0, 0.0]]
const VILLAGE_FIRES := [Vector3(-12.0, 0.0, -14.0), Vector3(12.0, 0.0, -14.0), Vector3(0.0, 0.0, 40.0)]


func _build_village() -> void:
	for h: Array in HOUSES:
		_box(Vector3(h[0], 2.0, h[1]), Vector3(7.0, 4.0, 6.0), Color(0.42, 0.3, 0.2))
		_box(Vector3(h[0], 4.6, h[1]), Vector3(8.0, 1.2, 7.0), Color(0.3, 0.2, 0.15))  # the roof
	for p: Array in VILLAGE_PROPS:
		var model: String = p[0]
		var m := (load(Breakable.PROPS + model + ".glb") as PackedScene).instantiate() as Node3D
		add_child(m)
		m.position = Vector3(p[1], 0.0, p[2])
		m.rotation.y = p[3]
		CharacterModel.use_vertex_colors(m)
		Breakable.attach(m, model)
	for at: Vector3 in VILLAGE_FIRES:
		ArenaHazard.make("fire", self, at, 0.0)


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
	if left.size() <= roundi(armies[0].size() * (1.0 - ROUT_AT + morale)):
		rout(left)
		return
	_update_regiments(_delta)


## Each regiment thinks once every formation_retarget seconds (not every soldier): it picks the
## nearest group of foes; between thinks its center walks there and its men keep their slots.
func _update_regiments(delta: float) -> void:
	var t: CombatTuning = GameData.tuning
	_regroup -= delta
	var think := _regroup <= 0.0
	if think:
		_regroup = t.formation_retarget
	for reg in regiments:
		if reg.living().is_empty():
			continue
		if reg == regiments[0]:  # your band holds a few steps behind you, facing their army
			if think:
				var foe := _nearest(alive(0), player.global_position)
				if foe != null:
					var to: Vector3 = foe.global_position - player.global_position
					reg.facing = Vector3(to.x, 0.0, to.z).normalized() if Vector3(to.x, 0.0, to.z).length() > 0.1 else reg.facing
			reg.center = player.global_position - reg.facing * 3.0
		else:
			if reg.men.any(func(e): return is_instance_valid(e) and not e.is_dead() and not e.march.is_empty()):
				reg.center = reg.centroid()  # still crossing in step: the march leads
				reg.goal = Vector3.INF
			elif think:
				if reg.center.distance_to(reg.centroid()) > 6.0:
					reg.center = reg.centroid()  # the men fell behind: the block waits for them
				var foes := alive(1 - reg.team)
				if reg.team == 0:
					foes.append(player)
				var foe := _nearest(foes, reg.center)
				if foe != null and reg.hold != Vector3.INF and foe.global_position.distance_to(reg.hold) > LINE_ENGAGE:
					reg.goal = reg.hold  # nothing near: back to its place in the line
				elif foe != null:
					var group := director.near(foe.global_position, 6.0).filter(func(e): return e is Enemy and e.team == 1 - reg.team and not e.is_dead())
					if not group.has(foe):
						group.append(foe)
					var sum := Vector3.ZERO
					for g: Node3D in group:
						sum += g.global_position
					reg.goal = sum / group.size()
			if reg.goal != Vector3.INF:
				var to := reg.goal - reg.center
				to.y = 0.0
				if to.length() > 0.5:
					reg.facing = to.normalized()
					reg.center += reg.facing * minf(t.formation_speed * delta, to.length())
				elif reg.goal == reg.hold:
					reg.facing = Vector3.FORWARD  # back in line: face their army
		reg.place()


func _nearest(pool: Array, from: Vector3) -> Node3D:
	var best: Node3D = null
	var best_d := INF
	for n: Node3D in pool:
		if is_instance_valid(n) and not n.is_dead():
			var d := from.distance_squared_to(n.global_position)
			if d < best_d:
				best = n
				best_d = d
	return best


## Their army breaks: the rest run off and are gone after FLEE_TIME. You win.
func rout(left: Array) -> void:
	won = true
	for e: Enemy in left:
		e.fleeing = true
		e.march.clear()
		e.slot = Vector3.INF
		e.target = null
		get_tree().create_timer(FLEE_TIME, false).timeout.connect(e.queue_free)  # bound to e: dropped if e is gone (a lambda errors)
	hud.show_message("Victory! Their army breaks and runs.", 0.0)
	hud.show_action("Fight again", restart)
