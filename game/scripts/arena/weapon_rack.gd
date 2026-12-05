class_name WeaponRack
extends Node3D
## A weapon rack of throwing spears (user, 2026-12-05): walk up and interact (F) to take a spear into
## your hand, then hurl it like any item (right click). rack_spears spears a rack; each one taken
## leaves it.

const REACH := 2.2

var _spears: Array[Node3D] = []  ## the spears still on the rack


func _ready() -> void:
	add_to_group("weapon_racks")
	var wood := Color(0.42, 0.3, 0.18)
	for x in [-0.9, 0.9]:
		_part(Vector3(x, 0.9, 0.0), Vector3(0.12, 1.8, 0.12), wood)  # uprights
	_part(Vector3(0.0, 1.5, 0.0), Vector3(2.0, 0.12, 0.12), wood)  # the bar the spears lean on
	for i in GameData.tuning.rack_spears:
		var spear := MeshInstance3D.new()
		var rod := CylinderMesh.new()
		rod.top_radius = 0.03
		rod.bottom_radius = 0.03
		rod.height = 2.2
		spear.mesh = rod
		spear.material_override = Vfx.material(Color(0.4, 0.28, 0.16))
		spear.position = Vector3(-0.7 + i * 0.3, 1.1, 0.2)
		spear.rotation.x = -0.5
		add_child(spear)
		_spears.append(spear)


func _part(at: Vector3, size: Vector3, color: Color) -> void:
	var m := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	m.mesh = box
	m.material_override = Vfx.material(color)
	m.position = at
	add_child(m)


func _physics_process(_delta: float) -> void:
	if not Input.is_action_just_pressed("interact"):
		return
	var p: Node = Combat.camera_rig.target if is_instance_valid(Combat.camera_rig) else null
	if p is Player and not p.is_dead() and (p as Node3D).global_position.distance_to(global_position) <= REACH:
		take(p)


## Takes a spear off the rack into `p`'s hand. False when the rack is bare.
func take(p: Player) -> bool:
	if _spears.is_empty():
		return false
	_spears.pop_back().queue_free()
	var spear := Throwable.make("spear", get_parent(), global_position + Vector3.UP * 1.2)
	p._take_into_hand(spear)
	return true
