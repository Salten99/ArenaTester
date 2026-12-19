class_name FoodPickup
extends Node3D
## A piece of food on the ground (user, 2026-11-19): beasts and animals drop it, barrels and
## crates hold it. Walk over it to heal CombatTuning.food_heal_pct; it spoils after LIFETIME.
## shortcut: a coloured box stands in for the food model; swap in a generated one when the art pass gets here.

const RANGE := 1.8
const LIFETIME := 60.0

var _left := LIFETIME


static func drop(parent: Node, at: Vector3) -> FoodPickup:
	var f := FoodPickup.new()
	parent.add_child(f)
	f.global_position = at + Vector3.UP * 0.4
	return f


func _ready() -> void:
	add_to_group("food")
	var m := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.45, 0.3, 0.3)
	m.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.75, 0.3, 0.2)
	mat.emission_enabled = true
	mat.emission = Color(0.5, 0.15, 0.1)
	m.material_override = mat
	add_child(m)


func _physics_process(delta: float) -> void:
	_left -= delta
	rotation.y += delta * 2.0
	if _left <= 0.0:
		queue_free()
		return
	var player: Node3D = Run.player
	if player == null or not is_instance_valid(player) or player.is_dead():
		return
	if player.global_position.distance_to(global_position) < RANGE and player.health.hp < player.health.max_hp:
		player.health.heal(player.health.max_hp * GameData.tuning.food_heal_pct / 100.0)
		Vfx.burst(global_position, 0.8, Color(1.0, 0.6, 0.3, 0.7), 0.25)
		queue_free()
