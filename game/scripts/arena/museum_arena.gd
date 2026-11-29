class_name MuseumArena
extends TestArena
## The jail (user, 2026-11-26): Test mode's arena ringed with iron-barred cells, one per enemy Play can send.
## A cell stays empty until you defeat that enemy (Jail); then it stands inside, frozen in its idle, its name
## above the door.

const MUSEUM_SCENE := "res://scenes/museum_arena.tscn"  # TestArena already owns SCENE
const RING := 9.0  # the cells' doors, inside the castle houses (11 m)
const CELL := Vector3(2.9, 3.4, 2.6)  # width, height, depth: room for a large enemy (1.7x)
const BAR_GAP := 0.32
const IRON := Color(0.16, 0.16, 0.18)

var _iron := StandardMaterial3D.new()


func start_test() -> void:
	player.god_mode = true
	_iron.albedo_color = IRON
	_iron.metallic = 0.6
	var ids: Array = EndlessArena.HITS_TO_KILL.keys()
	var have := Jail.unlocked()
	var caught := 0
	for i in ids.size():
		cell(TAU * i / ids.size(), ids[i], ids[i] in have)
		caught += int(ids[i] in have)
	hud.idle_text = ""  # the caged ones aren't the wave director's: no "Practice · 0 enemies"
	hud.show_message("The jail: %d of %d enemies caught. Defeat one in Play to lock it up here." % [caught, ids.size()], 6.0)


## Builds the cell at angle `a`, its door facing the middle, with the enemy `id` inside if caught.
func cell(a: float, id: String, caught: bool) -> Node3D:
	var out := Vector3(cos(a), 0.0, sin(a))
	var c := Node3D.new()
	add_child(c)
	var at := out * (RING + CELL.z * 0.5)
	at.y = waves.ground_y(at.x, at.z)
	c.global_position = at
	c.rotation.y = -a + PI / 2.0  # local -Z (the door) toward the middle
	var w := CELL.x * 0.5
	var d := CELL.z * 0.5
	_plate(c, Vector3(0, 0.05, 0), Vector3(CELL.x, 0.1, CELL.z))  # floor
	_plate(c, Vector3(0, CELL.y, 0), Vector3(CELL.x + 0.1, 0.15, CELL.z + 0.1))  # roof
	_bars(c, Vector3(-w, 0, -d), Vector3(w, 0, -d))  # door side
	_bars(c, Vector3(-w, 0, d), Vector3(w, 0, d))  # back
	_bars(c, Vector3(-w, 0, -d), Vector3(-w, 0, d))
	_bars(c, Vector3(w, 0, -d), Vector3(w, 0, d))
	for y in [0.4, CELL.y - 0.4]:  # cross bands holding the door bars
		_plate(c, Vector3(0, y, -d), Vector3(CELL.x, 0.08, 0.08))
	var sign := Label3D.new()
	sign.text = GameData.text(GameData.unit(id), "display_name", id) if caught else "?"
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.font_size = 48
	sign.position = Vector3(0, CELL.y + 0.4, -d)
	c.add_child(sign)
	if caught:
		exhibit(id, at, a)
	return c


## Stands the enemy `id` at `at`, facing the middle (angle `a` on the ring), frozen in its idle.
func exhibit(id: String, at: Vector3, a: float) -> Enemy:
	var e := Enemy.new()
	e.setup(id, player, waves.director)
	add_child(e)
	e.set_physics_process(false)  # no AI: it only stands
	e.global_position = at + Vector3.UP * 0.1
	e.rotation.y = atan2(-cos(a), -sin(a))  # face the middle, the way Enemy turns to a target
	if e.model != null:
		e.model.play("Idle_A")
	return e


func _bars(c: Node3D, from: Vector3, to: Vector3) -> void:
	var wall := StaticBody3D.new()  # one solid box per side (layer 1, the world): you can't walk through the bars
	var box := CollisionShape3D.new()
	box.shape = BoxShape3D.new()
	box.shape.size = Vector3(from.distance_to(to) + 0.1, CELL.y, 0.1)
	wall.add_child(box)
	wall.position = from.lerp(to, 0.5) + Vector3.UP * CELL.y * 0.5
	wall.rotation.y = atan2(-(to - from).z, (to - from).x)
	c.add_child(wall)
	var n := int(from.distance_to(to) / BAR_GAP)
	for k in n + 1:
		var bar := MeshInstance3D.new()
		var m := CylinderMesh.new()
		m.top_radius = 0.035
		m.bottom_radius = 0.035
		m.height = CELL.y
		m.radial_segments = 6
		m.material = _iron
		bar.mesh = m
		bar.position = from.lerp(to, float(k) / n) + Vector3.UP * CELL.y * 0.5
		c.add_child(bar)


func _plate(c: Node3D, pos: Vector3, size: Vector3) -> void:
	var s := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = size
	m.material = _iron
	s.mesh = m
	s.position = pos
	c.add_child(s)
