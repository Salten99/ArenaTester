class_name Breakable
extends Node3D
## A wooden prop (barrel, crate, hay, cart, market stand) that breaks when hit (user,
## 2026-11-08): it's swapped for its chunks (models/gen/world/<name>_broken.glb, made by
## Pantheon Valley's tools/blender/make_props.py), which fly off from the hit, lie a while, then shrink away.
## Hits come from your swings, abilities and blasts (smash_near).

const KINDS := ["barrel", "crate", "hay", "cart", "market_stand", "amphora"]  # amphora: Sculta, tools/sculta
const PIECES_LAST := 5.0  ## seconds the chunks lie about before they shrink away
const PUSH := 5.0  ## m/s the chunks fly from the hit
const UP := 3.0  ## and up

var kind := ""
var explosive := false  ## an oil barrel: it bursts into a fire blast when it breaks
var _model: Node3D
var _radius := -1.0  ## flat reach of a prop (m, measured on first use)


## Makes `model` (a placed prop) breakable if it's one of KINDS with chunks made.
static func attach(model: Node3D, prop: String, explosive := false) -> void:
	if not prop in KINDS or not ResourceLoader.exists(_broken_path(prop)):
		return
	var b := Breakable.new()
	b.kind = prop
	b.explosive = explosive
	b._model = model
	model.add_child(b)
	model.add_to_group("cleavable")  # a Cleave splits it instead (Cleave.split)


## The props' models (barrels, crates, rocks) and their broken versions.
const PROPS := "res://models/gen/world/"


static func _broken_path(prop: String) -> String:
	return PROPS + prop + "_broken.glb"


## `node`'s transform relative to `top` (top's own transform not included).
static func local_transform(node: Node, top: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	var cur := node
	while cur != null and cur != top:
		if cur is Node3D:
			t = (cur as Node3D).transform * t
		cur = cur.get_parent()
	return t


func _ready() -> void:
	add_to_group("breakables")


## Breaks every prop within `radius` m (flat) of `at`; the chunks fly away from `from`.
## Returns how many broke.
static func smash_near(tree: SceneTree, at: Vector3, radius: float, from: Vector3) -> int:
	var n := 0
	for b: Breakable in tree.get_nodes_in_group("breakables"):
		var d := b.global_position - at
		d.y = 0.0
		if d.length() <= radius + b.reach():
			b.smash(from)
			n += 1
	return n


## Breaks props in a strip `width` m either side of the line from `start` along `dir`.
static func smash_line(tree: SceneTree, start: Vector3, dir: Vector3, length: float, width: float) -> int:
	var n := 0
	var steps := ceili(length / maxf(width, 0.25))
	for k in steps + 1:
		n += smash_near(tree, start + dir * length * k / steps, width, start)
	return n


## The chain treats a barrel or crate like a thrown item (Chain.find_target asks these).
func is_dead() -> bool:
	return false


func aim_height() -> float:
	return 0.5


func reach() -> float:
	if _radius < 0.0:
		var box := AABB()
		for m: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
			box = box.merge(m.global_transform * m.get_aabb()) if box.size != Vector3.ZERO else m.global_transform * m.get_aabb()
		_radius = maxf(box.size.x, box.size.z) * 0.5
	return _radius


func smash(from: Vector3) -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	remove_from_group("breakables")
	if explosive:
		ArenaHazard.fire_blast(global_position, GameData.tuning.barrel_blast_radius, null)
	var broken :=(load(_broken_path(kind)) as PackedScene).instantiate() as Node3D
	CharacterModel.use_vertex_colors(broken)
	var holder := _model.get_parent()
	var xf := _model.global_transform
	for m: MeshInstance3D in broken.find_children("*", "MeshInstance3D", true, false):
		var local := local_transform(m, broken)
		var basis := xf.basis * local.basis  # rotation and the prop's scale go on the mesh: bodies stay unscaled
		var body := RigidBody3D.new()
		body.collision_layer = CharacterModel.RAGDOLL_LAYER
		body.collision_mask = 0b001  # the ground and buildings, nobody's feet
		var shape := CollisionShape3D.new()
		var points := PackedVector3Array()
		for p in (m.mesh.create_convex_shape(true, false) as ConvexPolygonShape3D).points:
			points.append(basis * p)
		var convex := ConvexPolygonShape3D.new()
		convex.points = points
		shape.shape = convex
		body.add_child(shape)
		m.owner = null
		m.get_parent().remove_child(m)
		body.add_child(m)
		m.transform = Transform3D(basis, Vector3.ZERO)
		holder.add_child(body)
		body.global_position = xf * local.origin
		var out := body.global_position - from
		out.y = 0.0
		var dir := out.normalized() if out.length() > 0.01 else Vector3.FORWARD
		body.linear_velocity = dir * PUSH * randf_range(0.6, 1.2) + Vector3.UP * UP * randf_range(0.6, 1.3)
		body.angular_velocity = Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6))
		var tw := body.create_tween()
		tw.tween_interval(PIECES_LAST * randf_range(0.8, 1.2))
		tw.tween_property(m, "scale", Vector3.ONE * 0.01, 0.6)
		tw.tween_callback(body.queue_free)
	broken.queue_free()
	_model.queue_free()
