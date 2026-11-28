class_name ArenaCourse
extends RefCounted
## The stone blocks the endless arena is built from (user, 2026-11-20): plain stone to run along and
## jump off, mossy walls to climb. Grey boxes until the user models them.

const STONE := Color(0.55, 0.5, 0.44)
const MOSS := Color(0.32, 0.42, 0.24)


## A solid box (world layer) centered at `pos`. `climbable` makes it a mossy wall you climb by pushing into it.
static func block(parent: Node3D, pos: Vector3, size: Vector3, yaw: float, climbable := false) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 0b001
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	var mesh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mesh.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = MOSS if climbable else STONE
	mat.roughness = 0.95
	mesh.material_override = mat
	body.add_child(mesh)
	if climbable:
		body.add_to_group("climbable")
		for y in range(1, int(size.y)):  # handholds, so it reads as climbable
			var hold := MeshInstance3D.new()
			var hm := BoxMesh.new()
			hm.size = Vector3(size.x * 0.8, 0.12, size.z + 0.16)
			hold.mesh = hm
			hold.material_override = mat
			hold.position.y = -size.y * 0.5 + y
			body.add_child(hold)
	body.add_to_group("arena_course")
	parent.add_child(body)
	body.position = pos
	body.rotation.y = yaw
	return body
