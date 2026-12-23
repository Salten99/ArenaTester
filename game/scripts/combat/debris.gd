class_name Debris
extends Node3D
## Every loose block in the level: one pool, made when the level loads so nothing is built mid-fight, and one
## cap (tuning.debris_max). A block falls, hurts what it lands on, comes to rest and stays as solid rubble (D20).
## When the pool is empty the oldest rubble goes first (D343).

const LAYER := 1 << 7
const STILL := 0.4  ## m/s: a block slower than this for STILL_TICKS has settled, even if it still jiggles
const STILL_TICKS := 45
const FELL_OFF := 60.0  ## m/s down: only a block that fell off the map gets this fast, so it goes back in the pool

var _free: Array[RigidBody3D] = []
var _moving := {}  ## RigidBody3D -> its velocity before this tick's collisions
var _resting: Array[RigidBody3D] = []  ## oldest first
var _hits: Array = []  ## [body, who it hit, velocity]
var _blasted := {}  ## the ones a hit sent flying, until they rest: they knock enemies away
var _still := {}  ## a slow moving block -> how many ticks it has been
var _gone := {}  ## the metre cells rubble was taken from this tick: what lay on it falls


## The level's debris, made on first use.
static func of(level: Node3D) -> Debris:
	for c in level.get_children():
		if c is Debris:
			return c
	var d := Debris.new()
	d.add_to_group("debris")
	level.add_child(d)
	for i in GameData.tuning.debris_max:
		d._free.append(d._make_body())
	return d


func _make_body() -> RigidBody3D:
	var body := RigidBody3D.new()
	body.process_mode = Node.PROCESS_MODE_DISABLED  # out of the physics until it's needed
	body.visible = false
	body.collision_layer = LAYER
	body.collision_mask = 0b111 | LAYER  # the ground, you, enemies (D324) and each other, so they pile up
	body.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	body.physics_material_override = PhysicsMaterial.new()
	body.physics_material_override.friction = 0.6  # so a stone slides out of its hole instead of jamming
	body.gravity_scale = GameData.tuning.gravity / float(ProjectSettings.get_setting("physics/3d/default_gravity"))  # falls as fast as you
	body.contact_monitor = true
	body.max_contacts_reported = 4
	body.add_child(CollisionShape3D.new())
	body.add_child(MeshInstance3D.new())
	body.body_entered.connect(_on_block_hit.bind(body))
	body.sleeping_state_changed.connect(_on_block_rests.bind(body), CONNECT_DEFERRED)
	add_child(body)
	return body


## Drops a block. With everything in the pool still falling, it just crumbles where it was.
func drop(mesh: Mesh, turn: Basis, box: BoxShape3D, mass: float, at: Transform3D, vel: Vector3, blasted := false) -> void:
	var body: RigidBody3D
	if not _free.is_empty():
		body = _free.pop_back()
	elif not _resting.is_empty():
		body = _resting.pop_front()
		body.process_mode = Node.PROCESS_MODE_DISABLED
		body.freeze = false
		_gone[Vector3i(body.global_position.floor())] = true
	else:
		return
	(body.get_child(0) as CollisionShape3D).shape = box
	(body.get_child(1) as MeshInstance3D).mesh = mesh
	(body.get_child(1) as MeshInstance3D).basis = turn
	body.mass = mass
	body.global_transform = at
	body.collision_layer = LAYER
	body.visible = true
	body.process_mode = Node.PROCESS_MODE_INHERIT
	body.linear_velocity = vel
	body.angular_velocity = _spin(vel) if blasted else Vector3.ZERO
	_moving[body] = vel
	_blasted.erase(body)
	if blasted:
		_blasted[body] = true


func _spin(vel: Vector3) -> Vector3:
	return Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * vel.length()


## Rubble in `box` (world) higher than `above` may have lost what it lay on, so it moves again.
func wake(box: AABB, above: float) -> void:
	for body: RigidBody3D in _resting.filter(func(b): return b.global_position.y > above and box.has_point(b.global_position)):
		_loosen(body, Vector3.ZERO)


func _loosen(body: RigidBody3D, vel: Vector3) -> void:
	_resting.erase(body)
	body.freeze = false
	body.sleeping = false
	body.collision_layer = LAYER
	body.linear_velocity = vel
	_moving[body] = vel


## Sends settled rubble within `radius` of `at` flying away from `from` at about `speed`, heavy stones slower, none over
## `max_mass` kg. Returns how many.
func scatter(at: Vector3, radius: float, from: Vector3, speed: float, max_mass := INF) -> int:
	var hit := _resting.filter(func(b): return b.mass <= max_mass and b.global_position.distance_squared_to(at) < radius * radius)
	if hit.is_empty():
		return 0
	for body: RigidBody3D in hit:
		var away := body.global_position - from
		away.y = 0.0
		_loosen(body, (away.normalized() + Vector3.UP * randf_range(0.2, 0.7)) * speed * clampf(150.0 / body.mass, 0.3, 1.0) * randf_range(0.7, 1.2))
		body.angular_velocity = _spin(body.linear_velocity)
		_blasted[body] = true
	wake(AABB(at, Vector3.ZERO).grow(radius + 0.5), at.y)  # what lay on it falls
	return hit.size()


func _physics_process(_delta: float) -> void:
	for h in _hits:
		hurt(h[0], h[1], h[2].length(), h[2] if _blasted.has(h[0]) else Vector3.ZERO)
	_hits.clear()
	if not _gone.is_empty():
		for body: RigidBody3D in _resting.filter(func(b):
				var cell := Vector3i(b.global_position.floor())
				return _gone.has(cell) or _gone.has(cell + Vector3i.DOWN)):
			_loosen(body, Vector3.ZERO)
		_gone.clear()
	for body: RigidBody3D in _moving.keys():
		_moving[body] = body.linear_velocity
		if body.linear_velocity.length_squared() > STILL * STILL:
			_still.erase(body)
		else:
			_still[body] = _still.get(body, 0) + 1
			if _still[body] >= STILL_TICKS:
				body.sleeping = true
				_on_block_rests(body)
				continue
		if body.linear_velocity.y < -FELL_OFF:
			_moving.erase(body)
			_blasted.erase(body)
			body.process_mode = Node.PROCESS_MODE_DISABLED
			body.visible = false
			_free.append(body)


## Runs while the physics is busy, so the hit itself waits for the next tick.
func _on_block_hit(who: Node, body: RigidBody3D) -> void:
	if (who is Enemy or who is Player) and _moving.has(body):
		_hits.append([body, who, _moving[body]])


## `flying`: the velocity of a stone a hit sent off, which also knocks an enemy away.
func hurt(body: RigidBody3D, who: Node, speed: float, flying := Vector3.ZERO) -> void:
	var t: CombatTuning = GameData.tuning
	var impact := body.mass * speed
	if not is_instance_valid(who) or impact < t.debris_min_impact or (who is Player and body.mass < t.debris_player_mass):
		return
	var info := DamageInfo.make(impact / 1000.0 * t.debris_damage, "Physical", DamageInfo.Kind.STATUS, null)
	info.knockdown = body.mass >= t.debris_heavy_mass
	Combat.deal(who, info)
	if who is Enemy and flying != Vector3.ZERO and not who.is_large and not who.thrown:
		who.throw(Vector3(flying.x, 0.0, flying.z).normalized() * t.debris_launch + Vector3.UP * t.debris_launch * 0.4, null)
		who._knocked_on = true  # the stone did it, not you: no blood


func _on_block_rests(body: RigidBody3D) -> void:
	if body.sleeping and _moving.erase(body):
		_still.erase(body)
		_blasted.erase(body)
		body.collision_layer = 0b001
		body.freeze = true
		_resting.append(body)
