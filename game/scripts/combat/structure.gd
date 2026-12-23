class_name Structure
extends StaticBody3D
## Something built of blocks (data/structures/<id>.json, laid by dev/build_structures.gd) that breaks in steps
## (plans/modular-destruction): a hit knocks out the blocks it is strong enough for, the ones around them hold
## firm a few seconds, and whatever no longer reaches the ground through standing blocks falls (Debris).
## Hits come from Breakable.smash_near. A group's blocks are models/own/kit/<piece>.glb, stretched to fit, if that file exists. Else, with
## a "uv", they are boxes wearing that part of their material's picture; without, plain boxes in the "box" colour (tests only).

const TOUCH := 0.01  ## m: faces this close are joined (D348)
const HOLD_STEPS := 4  ## how many blocks out from a break hold firm
const WAKE_PER_TICK := 36  ## falling blocks (or chunks) that start moving each physics tick
const CHUNK := 0.28  ## m: about the size a struck stone shatters into
const HALF_BLOCK := 0.25  ## m from a 0.5 m block's face to its middle
const CELL := 1.0  ## m: the grid that finds which blocks could touch
const KIT := "res://models/own/kit/"

var _pictures := {}  ## picture -> the one material that shows it
var _kinds: Array[Dictionary] = []  ## one per group in the file: mesh, turn, box, mass, material, drawn (MultiMesh)
var _kind := PackedInt32Array()  ## each block's group
var _slot := PackedInt32Array()  ## and its place in that group's MultiMesh
var _at := PackedVector3Array()  ## each block's middle (local)
var _half := PackedVector3Array()
var _joined: Array[PackedInt32Array] = []  ## the blocks each one touches
var _standing := PackedByteArray()
var _held_until := PackedInt32Array()  ## Combat.now_msec() until which a block can't be knocked out
var _shape := PackedInt32Array()  ## each block's shape owner
var _bounds: AABB
var _debris: Debris
var _queue: Array = []  ## [block, velocity, speed of the blast that shatters it (0: it falls whole)] waiting to come loose


static func make(level: Node3D, id: String, at: Vector3, yaw := 0.0) -> Structure:
	var s := Structure.new()
	s.name = id
	s._debris = Debris.of(level)
	s._build(JSON.parse_string(FileAccess.get_file_as_string("res://data/structures/%s.json" % id)))
	level.add_child(s, true)
	s.global_position = at
	s.rotation.y = yaw
	return s


func _build(data: Dictionary) -> void:
	add_to_group("structures")
	collision_layer = 0b001
	collision_mask = 0
	for g: Dictionary in data.groups:
		_add_group(g)
	_standing.resize(_at.size())
	_standing.fill(1)
	_held_until.resize(_at.size())
	_join()
	set_physics_process(false)


func _add_group(g: Dictionary) -> void:
	var size := Vector3(g.size[0], g.size[1], g.size[2])
	var material := GameData.row("materials", g.material)
	var turn := Basis(Vector3.UP, deg_to_rad(g.get("turn", 0.0)))
	var rot := turn
	var mesh := _kit_mesh(g.piece)
	var kit := mesh != null
	if mesh == null:
		if not g.uv.is_empty():
			mesh = _cut_stone(turn.inverse() * size, g.uv, load(material.texture))
		else:
			mesh = _plain_box(size, Color(g.box))
			turn = Basis.IDENTITY
	else:
		turn *= _fit(mesh, turn.inverse() * size)
	var box := BoxShape3D.new()
	box.size = size
	var loose := BoxShape3D.new()
	loose.size = size - Vector3.ONE * 0.02  # a little play, so blocks don't jam against the ones still standing
	var drawn := MultiMesh.new()
	drawn.transform_format = MultiMesh.TRANSFORM_3D
	drawn.mesh = mesh
	drawn.instance_count = g.pieces.size()
	var node := MultiMeshInstance3D.new()
	node.multimesh = drawn
	add_child(node)
	for i in g.pieces.size():
		var p: Array = g.pieces[i]
		var at := Vector3(p[0], p[1], p[2])
		drawn.set_instance_transform(i, Transform3D(turn, at))
		var owner_id := create_shape_owner(self)
		shape_owner_add_shape(owner_id, box)
		shape_owner_set_transform(owner_id, Transform3D(Basis.IDENTITY, at))
		_shape.append(owner_id)
		_bounds = AABB(at - size * 0.5, size) if _at.is_empty() else _bounds.merge(AABB(at - size * 0.5, size))
		_kind.append(_kinds.size())
		_slot.append(i)
		_at.append(at)
		_half.append(size * 0.5)
	_kinds.append({"mesh": mesh, "turn": turn, "box": loose, "material": material, "drawn": drawn,
		"size": size, "rot": rot, "uv": g.uv, "kit": kit,
		"mass": GameData.num(material, "density", 1.0) * 1000.0 * size.x * size.y * size.z,
		"toughness": GameData.num(material, "toughness", 1.0)})


## What stretches a kit model (its middle at 0, 0, 0) to a block `size`: stones come in many lengths, their models in five.
static func _fit(mesh: Mesh, size: Vector3) -> Basis:
	return Basis.from_scale(size.abs() / mesh.get_aabb().size)


func _kit_mesh(piece: String) -> Mesh:
	var path := KIT + piece + ".glb"
	if not ResourceLoader.exists(path):
		return null
	var model := (load(path) as PackedScene).instantiate()
	var mesh: Mesh = (model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	model.free()
	return mesh


func _plain_box(size: Vector3, color: Color) -> BoxMesh:
	var box := BoxMesh.new()
	box.size = size - Vector3.ONE * 0.02  # the gap shows where one block ends
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	box.material = mat
	return box


## A box `size` (its length along x) with the part `uv` [left, right, top, bottom] of `picture` on its long faces. The
## picture has no sides, so the ends reuse the same stone, and the top and bottom repeat it, every other time mirrored.
func _cut_stone(size: Vector3, uv: Array, picture: Texture2D) -> ArrayMesh:
	size = size.abs()
	var h := size * 0.5
	var long: float = uv[1] - uv[0]
	var deep := minf(long * size.z / size.x, long)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := [[Vector3.BACK, Vector3.RIGHT, h.x, h.y, uv[0], uv[1]], [Vector3.FORWARD, Vector3.LEFT, h.x, h.y, uv[1], uv[0]],
			[Vector3.RIGHT, Vector3.FORWARD, h.z, h.y, uv[1] - deep, uv[1]], [Vector3.LEFT, Vector3.BACK, h.z, h.y, uv[0], uv[0] + deep]]
	for f in sides:
		var out: Vector3 = f[0]
		var right: Vector3 = f[1]
		var up := out.cross(right)
		st.set_normal(out)
		for c in [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			st.set_uv(Vector2(f[4] if c.x < 0.0 else f[5], uv[2] if c.y > 0.0 else uv[3]))
			st.add_vertex(out * (out.abs() * h).length() + right * c.x * f[2] + up * c.y * f[3])
	var strips := maxi(1, roundi(size.z / size.y))
	var line: float = (uv[3] - uv[2]) * 0.12  # inside the dark joint lines
	for out: Vector3 in [Vector3.UP, Vector3.DOWN]:
		st.set_normal(out)
		for n in strips:
			var v := [uv[2] + line, uv[3] - line]
			if n % 2 == 1:
				v.reverse()
			for c in [Vector2(-1, 0), Vector2(1, 0), Vector2(1, 1), Vector2(-1, 0), Vector2(1, 1), Vector2(-1, 1)]:
				var z: float = -h.z + size.z * (n + c.y) / strips
				st.set_uv(Vector2(uv[0] if c.x < 0.0 else uv[1], v[int(c.y)]))
				st.add_vertex(Vector3(c.x * h.x, out.y * h.y, z * out.y))
	var mesh := st.commit()
	if not _pictures.has(picture):
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = picture
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		mat.roughness = 1.0
		_pictures[picture] = mat
	mesh.surface_set_material(0, _pictures[picture])
	return mesh


## What a stone of kind `k` shatters into: [middle, mesh, turn, box] each, wearing the stone's own part of the picture.
func _chunks(k: Dictionary) -> Array:
	if not k.has("chunks"):
		k.chunks = []
		var rot: Basis = k.rot
		var long: Vector3 = (rot.inverse() * (k.size as Vector3)).abs()
		var n := (long / CHUNK).round().max(Vector3.ONE)
		var part := long / n
		var box := BoxShape3D.new()
		box.size = (rot * part).abs() - Vector3.ONE * 0.02
		for x in int(n.x):
			var mesh: Mesh = k.mesh
			if not k.kit:
				var uv: Array = k.uv
				mesh = _cut_stone(part, [lerpf(uv[0], uv[1], x / n.x), lerpf(uv[0], uv[1], (x + 1) / n.x), uv[2], uv[3]], load(k.material.texture))
			for y in int(n.y):
				for z in int(n.z):
					var at := (Vector3(x, y, z) + Vector3.ONE * 0.5) * part - long * 0.5
					k.chunks.append([rot * at, mesh, (k.turn as Basis) * Basis.from_scale(Vector3.ONE / n) if k.kit else rot, box])
	return k.chunks


## Finds which blocks touch: only blocks sharing a grid cell are compared.
func _join() -> void:
	var cells := {}
	for i in _at.size():
		_joined.append(PackedInt32Array())
		var low := ((_at[i] - _half[i] - Vector3.ONE * TOUCH) / CELL).floor()
		var high := ((_at[i] + _half[i] + Vector3.ONE * TOUCH) / CELL).floor()
		for x in range(int(low.x), int(high.x) + 1):
			for y in range(int(low.y), int(high.y) + 1):
				for z in range(int(low.z), int(high.z) + 1):
					var key := Vector3i(x, y, z)
					var here: PackedInt32Array = cells.get(key, PackedInt32Array())
					for j in here:
						if _touch(i, j) and not j in _joined[i]:
							_joined[i].append(j)
							_joined[j].append(i)
					here.append(i)
					cells[key] = here


## Two blocks whose faces meet (an edge or a corner doesn't count).
func _touch(a: int, b: int) -> bool:
	var gap := (_at[a] - _at[b]).abs() - _half[a] - _half[b]
	var apart := 0
	for axis in 3:
		if gap[axis] > TOUCH:
			return false
		if gap[axis] >= -TOUCH:
			apart += 1
	return apart == 1


func standing() -> int:
	return _standing.count(1)


## The standing block nearest `at` (world), or -1.
func block_at(at: Vector3) -> int:
	var local := to_local(at)
	var best := -1
	for i in _at.size():
		if _standing[i] and (best < 0 or _distance(i, local) < _distance(best, local)):
			best = i
	return best


func stands(block: int) -> bool:
	return _standing[block] == 1


func _distance(i: int, local: Vector3) -> float:
	return local.distance_to(local.clamp(_at[i] - _half[i], _at[i] + _half[i]))


## A hit of `force` at `at`, reaching `radius` m: the stones nearest it shatter, and all it knocks out bursts away
## from it, `blast` x as fast. Returns whether it knocked anything out.
func strike(at: Vector3, from: Vector3, radius: float, force: float, blast := 1.0) -> bool:
	var local := to_local(at)
	if not _bounds.grow(radius).has_point(local):
		return false
	var nearest := -1
	var best := radius
	for i in _at.size():
		if _standing[i] and _distance(i, local) <= best:
			best = _distance(i, local)
			nearest = i
	if nearest < 0:
		return false
	var t: CombatTuning = GameData.tuning
	var spot := local.clamp(_at[nearest] - _half[nearest], _at[nearest] + _half[nearest])
	var now := Combat.now_msec()
	var reach := minf(radius, t.structure_reach)
	var out: Array[int] = []
	for i in _at.size():
		if _standing[i] and now >= _held_until[i] and force * (1.0 - (_distance(i, spot) + HALF_BLOCK) / reach) >= _kinds[_kind[i]].toughness:
			out.append(i)
	if out.is_empty():
		return false
	var origin := to_local(from)
	var rim := {}  ## the stones around the hole
	for i in out:
		for j in _joined[i]:
			if _standing[j] and not j in out:
				rim[j] = true
	out.sort_custom(func(a, b): return _distance(a, spot) < _distance(b, spot))
	var around := rim.keys()
	var left := t.structure_chunks
	for i in out:
		var away := _at[i] - origin
		away.y = 0.0
		away = away.normalized()
		if _backed(i, away, around):
			away = -away  # stone behind it: it bursts back out of the hole
		var push := t.structure_push * blast
		var kind := _kinds[_kind[i]]
		if left > 0 and kind.material.get("shatters", false) and not kind.uv.is_empty():
			left -= _chunks(kind).size()
			_release(i, away, push, spot)
		else:
			_release(i, _burst(away, _at[i] - spot) * push)
	_hold_around(out, now + int(t.structure_hold * 1000.0))
	var lean := spot - origin
	lean.y = 0.0
	_drop_unsupported(lean.normalized(), spot.y)
	_debris.wake(global_transform * _bounds.grow(0.5), global_position.y + 2.0 * HALF_BLOCK)
	set_physics_process(true)
	Sfx.play(GameData.text(_kinds[_kind[nearest]].material, "sound"), to_global(spot))
	Combat.shake(t.shake_heavy)
	return true


## Which way something at `off` from the hit flies: `away`, spread out from the hit, and some of it up.
func _burst(away: Vector3, off: Vector3) -> Vector3:
	var side := (off - away * off.dot(away)).limit_length(1.0)
	return (away + side * 0.9 + Vector3.UP * randf_range(0.0, 0.7) + Vector3(randf_range(-0.3, 0.3), 0.0, randf_range(-0.3, 0.3))).normalized() * randf_range(0.6, 1.3)


## Is one of the blocks in `rim` behind block `i`, the way it would fly?
func _backed(i: int, dir: Vector3, rim: Array) -> bool:
	for j: int in rim:
		if AABB(_at[j] - _half[j], _half[j] * 2.0).intersects_segment(_at[i], _at[i] + dir * 3.0):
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


## The standing blocks that can't reach the ground through other standing blocks, lowest first.
func unsupported() -> Array:
	var safe := PackedByteArray()
	safe.resize(_at.size())
	var todo: Array[int] = []
	for i in _at.size():
		if _standing[i] and _at[i].y - _half[i].y <= TOUCH:
			safe[i] = 1
			todo.append(i)
	while not todo.is_empty():
		for j in _joined[todo.pop_back()]:
			if _standing[j] and not safe[j]:
				safe[j] = 1
				todo.append(j)
	var loose := range(_at.size()).filter(func(i): return _standing[i] and not safe[i])
	loose.sort_custom(func(a, b): return _at[a].y < _at[b].y)
	return loose


## They tip over toward `lean`, faster the higher above the break (`foot`), so they don't drop straight down in a stack.
func _drop_unsupported(lean: Vector3, foot: float) -> void:
	for i: int in unsupported():
		_release(i, lean * GameData.tuning.structure_topple * maxf(_at[i].y - foot, 0.0))


## Lets block `i` go at `vel`; with a `blast` speed it shatters instead, bursting `vel`'s way from `spot`.
func _release(i: int, vel: Vector3, blast := 0.0, spot := Vector3.ZERO) -> void:
	_standing[i] = 0
	_queue.append([i, vel, blast, spot])


func _physics_process(_delta: float) -> void:
	var left := WAKE_PER_TICK
	while left > 0 and not _queue.is_empty():
		var next: Array = _queue.pop_front()
		var i: int = next[0]
		var kind := _kinds[_kind[i]]
		shape_owner_set_disabled(_shape[i], true)
		kind.drawn.set_instance_transform(_slot[i], Transform3D(Basis.from_scale(Vector3.ZERO), _at[i]))
		if next[2] > 0.0:
			var parts := _chunks(kind)
			left -= parts.size()
			for c: Array in parts:
				var at: Vector3 = _at[i] + c[0]
				_debris.drop(c[1], c[2], c[3], kind.mass / parts.size(), global_transform * Transform3D(Basis.IDENTITY, at),
					global_basis * _burst(next[1], at - next[3]) * next[2], true)
		else:
			left -= 1
			_debris.drop(kind.mesh, kind.turn, kind.box, kind.mass, global_transform * Transform3D(Basis.IDENTITY, _at[i]), global_basis * (next[1] as Vector3))
	set_physics_process(not _queue.is_empty())
