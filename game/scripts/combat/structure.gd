class_name Structure
extends StaticBody3D
## Something built of blocks (data/structures/<id>.json) that breaks in steps (plans/modular-destruction):
## a hit knocks out the blocks it is strong enough for, the ones around them hold firm a few seconds, and
## whatever no longer reaches the ground through standing blocks falls. Hits come from Breakable.smash_near.
## Until models/own/kit/<piece>.glb exists the blocks are plain grey boxes, for the Test arena only.

const DEBRIS_LAYER := 1 << 7
const TOUCH := 0.01  ## m: faces this close are joined (D348)
const HOLD_STEPS := 2  ## how many blocks out from a break hold firm
const WAKE_PER_TICK := 12  ## falling blocks that start moving each physics tick
const KIT := "res://models/own/kit/"

var _size: Vector3
var _mass: float
var _material: Dictionary
var _at := PackedVector3Array()  ## each block's middle (local)
var _joined: Array[PackedInt32Array] = []  ## the blocks each one touches
var _standing := PackedByteArray()
var _held_until := PackedInt32Array()  ## Combat.now_msec() until which a block can't be knocked out
var _shapes: Array[CollisionShape3D] = []
var _blocks: MultiMesh
# shortcut: each structure has a loose body ready per block; one shared pool and rubble cap (the plan's
# Debris budget) when there is more than one structure.
var _bodies: Array[RigidBody3D] = []
var _queue: Array = []  ## [block, velocity] waiting to come loose
var _moving := {}  ## loose RigidBody3D -> its velocity before this tick's collisions
var _hits: Array = []  ## [body, who it hit, speed]


static func make(parent: Node3D, id: String, at: Vector3) -> Structure:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/structures/%s.json" % id))
	var s := Structure.new()
	s._build(data)
	parent.add_child(s)
	s.global_position = at
	return s


func _build(data: Dictionary) -> void:
	add_to_group("structures")
	collision_layer = 0b001
	collision_mask = 0
	_size = Vector3(data.size[0], data.size[1], data.size[2])
	_material = GameData.row("materials", data.material)
	_mass = GameData.num(_material, "density", 1.0) * 1000.0 * _size.x * _size.y * _size.z
	for p: Array in data.pieces:
		_at.append(Vector3(p[0], p[1], p[2]))
	_standing.resize(_at.size())
	_standing.fill(1)
	_held_until.resize(_at.size())
	var mesh := _piece_mesh(data.piece)
	_blocks = MultiMesh.new()
	_blocks.transform_format = MultiMesh.TRANSFORM_3D
	_blocks.mesh = mesh
	_blocks.instance_count = _at.size()
	var drawn := MultiMeshInstance3D.new()
	drawn.multimesh = _blocks
	add_child(drawn)
	var box := BoxShape3D.new()
	box.size = _size
	var loose_box := BoxShape3D.new()
	loose_box.size = _size * 0.96  # a little play, so blocks don't jam against the ones still standing
	for i in _at.size():
		_blocks.set_instance_transform(i, Transform3D(Basis.IDENTITY, _at[i]))
		var shape := CollisionShape3D.new()
		shape.shape = box
		shape.position = _at[i]
		add_child(shape)
		_shapes.append(shape)
		var near := PackedInt32Array()
		for j in _at.size():
			if j != i and _touch(_at[i], _at[j]):
				near.append(j)
		_joined.append(near)
		_bodies.append(_loose_body(mesh, loose_box, _at[i]))


## Made ahead of time, so nothing is built mid-fight; out of the physics until its block comes loose.
func _loose_body(mesh: Mesh, box: BoxShape3D, at: Vector3) -> RigidBody3D:
	var body := RigidBody3D.new()
	body.process_mode = Node.PROCESS_MODE_DISABLED
	body.visible = false
	body.mass = _mass
	body.collision_layer = DEBRIS_LAYER
	body.collision_mask = 0b111 | DEBRIS_LAYER  # the ground, you, enemies (D324) and each other, so they pile up
	body.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	body.contact_monitor = true
	body.max_contacts_reported = 4
	var shape := CollisionShape3D.new()
	shape.shape = box
	body.add_child(shape)
	var drawn := MeshInstance3D.new()
	drawn.mesh = mesh
	body.add_child(drawn)
	body.body_entered.connect(_on_block_hit.bind(body))
	body.sleeping_state_changed.connect(_on_block_rests.bind(body), CONNECT_DEFERRED)
	add_child(body)
	body.position = at
	return body


func _piece_mesh(piece: String) -> Mesh:
	var path := KIT + piece + ".glb"
	if ResourceLoader.exists(path):
		var model := (load(path) as PackedScene).instantiate()
		var mesh: Mesh = (model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		model.free()
		return mesh
	var grey := BoxMesh.new()
	grey.size = _size - Vector3.ONE * 0.02  # the gap shows where one block ends
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.55, 0.55)
	grey.material = mat
	return grey


## Two blocks whose faces meet (an edge or a corner doesn't count).
func _touch(a: Vector3, b: Vector3) -> bool:
	var gap := (a - b).abs() - _size
	var apart := 0
	for axis in 3:
		if gap[axis] > TOUCH:
			return false
		if gap[axis] >= -TOUCH:
			apart += 1
	return apart == 1


func standing() -> int:
	return _standing.count(1)


## A hit of `force` at `at`, reaching `radius` m. Returns whether it knocked anything out.
func strike(at: Vector3, from: Vector3, radius: float, force: float) -> bool:
	var t: CombatTuning = GameData.tuning
	var local := to_local(at)
	var spot := Vector3.INF  # the nearest point on what still stands
	for i in _at.size():
		if _standing[i]:
			var p := local.clamp(_at[i] - _size * 0.5, _at[i] + _size * 0.5)
			if p.distance_squared_to(local) < spot.distance_squared_to(local):
				spot = p
	if spot.distance_to(local) > radius:
		return false
	var now := Combat.now_msec()
	var reach := minf(radius, t.structure_reach)
	var toughness := GameData.num(_material, "toughness", 1.0)
	var out: Array[int] = []
	for i in _at.size():
		if _standing[i] and now >= _held_until[i] and force * (1.0 - _at[i].distance_to(spot) / reach) >= toughness:
			out.append(i)
	if out.is_empty():
		return false
	var origin := to_local(from)
	for i in out:
		var away := _at[i] - origin
		away.y = 0.0
		away = away.normalized()
		if _backed(i, away, out):
			away = -away  # stone behind it: it bursts back out of the hole
		_release(i, away * t.structure_push * randf_range(0.6, 1.2) + Vector3.UP * randf_range(0.5, 1.5))
	_hold_around(out, now + int(t.structure_hold * 1000.0))
	var lean := spot - origin
	lean.y = 0.0
	_drop_unsupported(lean.normalized(), spot.y)
	_wake_rubble()
	Sfx.play(GameData.text(_material, "sound"), to_global(spot))
	Combat.shake(t.shake_heavy)
	return true


## Is there standing stone behind block `i`, the way it would fly?
func _backed(i: int, dir: Vector3, out: Array[int]) -> bool:
	for j in _at.size():
		var to := _at[j] - _at[i]
		var along := to.dot(dir)
		if _standing[j] and not j in out and along > 0.0 and (to - dir * along).length() < _size.x * 0.6:
			return true
	return false


func _hold_around(broken: Array[int], until: int) -> void:
	var ring := broken
	for step in HOLD_STEPS:
		var next: Array[int] = []
		for i in ring:
			for j in _joined[i]:
				if _standing[j] and _held_until[j] < until:
					_held_until[j] = until
					next.append(j)
		ring = next


## Everything that can't reach the ground through standing blocks comes loose. Only runs after a break.
## It tips over toward `lean`, faster the higher above the break (`foot`), so it doesn't drop straight down in a stack.
func _drop_unsupported(lean: Vector3, foot: float) -> void:
	var safe := PackedByteArray()
	safe.resize(_at.size())
	var todo: Array[int] = []
	for i in _at.size():
		if _standing[i] and _at[i].y - _size.y * 0.5 <= TOUCH:
			safe[i] = 1
			todo.append(i)
	while not todo.is_empty():
		for j in _joined[todo.pop_back()]:
			if _standing[j] and not safe[j]:
				safe[j] = 1
				todo.append(j)
	for i in _at.size():  # the file lists blocks from the ground up, so the lowest go first
		if _standing[i] and not safe[i]:
			_release(i, lean * GameData.tuning.structure_topple * maxf(_at[i].y - foot, 0.0))


## Rubble that came to rest on something may have just lost it, so all of it off the ground moves again.
func _wake_rubble() -> void:
	for body in _bodies:
		if body.freeze and body.position.y > _size.y:
			body.freeze = false
			body.sleeping = false
			body.collision_layer = DEBRIS_LAYER
			_moving[body] = Vector3.ZERO


func _release(i: int, vel: Vector3) -> void:
	_standing[i] = 0
	_queue.append([i, vel])


func _physics_process(_delta: float) -> void:
	for h in _hits:
		_hurt(h[0], h[1], h[2])
	_hits.clear()
	for n in mini(WAKE_PER_TICK, _queue.size()):
		var next: Array = _queue.pop_front()
		var i: int = next[0]
		_shapes[i].disabled = true
		_blocks.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), _at[i]))
		var body := _bodies[i]
		body.visible = true
		body.process_mode = Node.PROCESS_MODE_INHERIT
		body.linear_velocity = global_basis * (next[1] as Vector3)
		_moving[body] = body.linear_velocity
	for body: RigidBody3D in _moving:
		_moving[body] = body.linear_velocity


## Runs while the physics is busy, so the hit itself waits for the next tick.
func _on_block_hit(who: Node, body: RigidBody3D) -> void:
	if (who is Enemy or who is Player) and _moving.has(body):
		_hits.append([body, who, (_moving[body] as Vector3).length()])


func _hurt(body: RigidBody3D, who: Node, speed: float) -> void:
	var t: CombatTuning = GameData.tuning
	var impact := body.mass * speed
	if not is_instance_valid(who) or impact < t.debris_min_impact or (who is Player and body.mass < t.debris_player_mass):
		return
	var info := DamageInfo.make(impact / 1000.0 * t.debris_damage, "Physical", DamageInfo.Kind.STATUS, null)
	info.knockdown = body.mass >= t.debris_heavy_mass
	Combat.deal(who, info)


## Come to rest: it stays as rubble (D20), solid like the ground.
func _on_block_rests(body: RigidBody3D) -> void:
	if body.sleeping and _moving.erase(body):
		body.collision_layer = 0b001
		body.freeze = true
