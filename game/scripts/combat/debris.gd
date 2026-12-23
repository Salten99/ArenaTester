class_name Debris
extends Node3D
## Every loose block in the level: one pool, made when the level loads so nothing is built mid-fight, and one
## cap (tuning.debris_max). A block falls, hurts what it lands on, comes to rest and stays as solid rubble (D20).
## When the pool is empty the oldest rubble goes first (D343).

const LAYER := 1 << 7
const FELL_OFF := 60.0  ## m/s down: only a block that fell off the map gets this fast, so it goes back in the pool

var _free: Array[RigidBody3D] = []
var _moving := {}  ## RigidBody3D -> its velocity before this tick's collisions
var _resting: Array[RigidBody3D] = []  ## oldest first
var _hits: Array = []  ## [body, who it hit, speed]


## The level's debris, made on first use.
static func of(level: Node3D) -> Debris:
	for c in level.get_children():
		if c is Debris:
			return c
	var d := Debris.new()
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
	body.contact_monitor = true
	body.max_contacts_reported = 4
	body.add_child(CollisionShape3D.new())
	body.add_child(MeshInstance3D.new())
	body.body_entered.connect(_on_block_hit.bind(body))
	body.sleeping_state_changed.connect(_on_block_rests.bind(body), CONNECT_DEFERRED)
	add_child(body)
	return body


## Drops a block. With everything in the pool still falling, it just crumbles where it was.
func drop(mesh: Mesh, turn: Basis, box: BoxShape3D, mass: float, at: Transform3D, vel: Vector3) -> void:
	var body: RigidBody3D
	if not _free.is_empty():
		body = _free.pop_back()
	elif not _resting.is_empty():
		body = _resting.pop_front()
		body.process_mode = Node.PROCESS_MODE_DISABLED
		body.freeze = false
		wake(AABB(body.global_position, Vector3.ZERO).grow(1.0), body.global_position.y)  # what lay on it falls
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
	body.angular_velocity = Vector3.ZERO
	_moving[body] = vel


## Rubble in `box` (world) higher than `above` may have lost what it lay on, so it moves again.
func wake(box: AABB, above: float) -> void:
	for body: RigidBody3D in _resting.filter(func(b): return b.global_position.y > above and box.has_point(b.global_position)):
		_resting.erase(body)
		body.freeze = false
		body.sleeping = false
		body.collision_layer = LAYER
		_moving[body] = Vector3.ZERO


func _physics_process(_delta: float) -> void:
	for h in _hits:
		hurt(h[0], h[1], h[2])
	_hits.clear()
	for body: RigidBody3D in _moving.keys():
		_moving[body] = body.linear_velocity
		if body.linear_velocity.y < -FELL_OFF:
			_moving.erase(body)
			body.process_mode = Node.PROCESS_MODE_DISABLED
			body.visible = false
			_free.append(body)


## Runs while the physics is busy, so the hit itself waits for the next tick.
func _on_block_hit(who: Node, body: RigidBody3D) -> void:
	if (who is Enemy or who is Player) and _moving.has(body):
		_hits.append([body, who, (_moving[body] as Vector3).length()])


func hurt(body: RigidBody3D, who: Node, speed: float) -> void:
	var t: CombatTuning = GameData.tuning
	var impact := body.mass * speed
	if not is_instance_valid(who) or impact < t.debris_min_impact or (who is Player and body.mass < t.debris_player_mass):
		return
	var info := DamageInfo.make(impact / 1000.0 * t.debris_damage, "Physical", DamageInfo.Kind.STATUS, null)
	info.knockdown = body.mass >= t.debris_heavy_mass
	Combat.deal(who, info)


func _on_block_rests(body: RigidBody3D) -> void:
	if body.sleeping and _moving.erase(body):
		body.collision_layer = 0b001
		body.freeze = true
		_resting.append(body)
