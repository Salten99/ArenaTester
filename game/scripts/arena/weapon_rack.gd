class_name WeaponRack
extends Node3D
## A weapon rack of throwing spears (user, 2026-12-05): walk up and interact (F) to take a spear into
## your hand, then hurl it like any item (right click). rack_spears spears a rack; each one taken
## leaves it.


var _spears: Array[Node3D] = []  ## the spears still on the rack


func _ready() -> void:
	add_to_group("weapon_racks")
	var wood := Color(0.42, 0.3, 0.18)
	for x in [-0.9, 0.9]:
		Vfx.box(self, Vector3(x, 0.9, 0.0), Vector3(0.12, 1.8, 0.12), wood)  # uprights
	Vfx.box(self, Vector3(0.0, 1.5, 0.0), Vector3(2.0, 0.12, 0.12), wood)  # the bar the spears lean on
	var n := GameData.tuning.rack_spears
	var gap := minf(0.3, 1.6 / maxi(1, n - 1))  # many spears crowd closer so they all stay on the bar
	for i in n:
		var spear := MeshInstance3D.new()
		var rod := CylinderMesh.new()
		rod.top_radius = 0.03
		rod.bottom_radius = 0.03
		rod.height = 2.2
		spear.mesh = rod
		spear.material_override = Vfx.material(Color(0.4, 0.28, 0.16))
		spear.position = Vector3(-gap * (n - 1) * 0.5 + i * gap, 1.1, 0.2)
		spear.rotation.x = -0.5
		add_child(spear)
		_spears.append(spear)


func _physics_process(_delta: float) -> void:
	var p := Combat.interacting(global_position, GameData.tuning.rack_reach)
	if p != null:
		take(p)


## Takes a spear off the rack into `p`'s hand. False when the rack is bare.
func take(p: Player) -> bool:
	if _spears.is_empty():
		return false
	_spears.pop_back().queue_free()
	var spear := Throwable.make("spear", get_parent(), global_position + Vector3.UP * 1.2)
	p._take_into_hand(spear)
	return true
