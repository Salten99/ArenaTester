class_name Ballista
extends Node3D
## A siege ballista (user, 2026-12-05): walk up to it and interact (F) to man it. Your camera aims it,
## the attack key looses a bolt along the aim. A bolt pierces every foe in its line and launches them,
## and breaks the props in it. It reloads for ballista_reload seconds. Interact again to climb off.

const REACH := 2.5  ## m from the ballista to mount it
const SEAT := Vector3(0.0, 0.0, 1.2)  ## where the gunner stands: behind it, by the stock
const MUZZLE := 1.2  ## m up the bolt starts from

var _reload := 0.0
var _player: Player
var _manned := false


func _ready() -> void:
	add_to_group("ballistae")
	var wood := Color(0.42, 0.3, 0.18)
	var iron := Color(0.3, 0.3, 0.32)
	_part(Vector3(0.0, 0.5, 0.0), Vector3(1.6, 0.4, 2.4), wood)  # base
	_part(Vector3(0.0, 1.2, -0.2), Vector3(0.5, 0.5, 2.8), wood)  # stock, pointing forward (-z)
	_part(Vector3(0.0, 1.2, -1.6), Vector3(2.8, 0.2, 0.3), iron)  # the bow across the front
	_part(Vector3(0.0, MUZZLE, -1.0), Vector3(0.12, 0.12, 1.6), iron)  # the bolt on its rail


func _part(at: Vector3, size: Vector3, color: Color) -> void:
	var m := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	m.mesh = box
	m.material_override = Vfx.material(color)
	m.position = at
	add_child(m)


func _physics_process(delta: float) -> void:
	_reload = maxf(0.0, _reload - delta)
	if _manned:
		var cam := Combat.camera_rig as CameraRig
		if _player == null or _player.is_dead() or cam == null:
			_manned = false
			return
		rotation.y = cam.yaw  # the gun turns with the camera; -z is forward, as the camera's is
		_player.global_position = to_global(SEAT)
		if Input.is_action_just_pressed("interact"):
			dismount()
		elif Input.is_action_just_pressed("attack_light"):
			fire(_aim(cam))
		return
	var p: Node = Combat.camera_rig.target if is_instance_valid(Combat.camera_rig) else null
	if Input.is_action_just_pressed("interact") and p is Player and not p.is_dead() \
			and (p as Node3D).global_position.distance_to(to_global(SEAT)) <= REACH:
		mount(p)


## The bolt's direction: the camera's, pitch and all.
func _aim(cam: CameraRig) -> Vector3:
	var c := cos(cam.pitch)
	return Vector3(-sin(cam.yaw) * c, sin(cam.pitch), -cos(cam.yaw) * c)


func mount(p: Player) -> void:
	_player = p
	_manned = true
	p.set_physics_process(false)  # the gunner doesn't walk or swing: the ballista does
	p.visible = false
	p.global_position = to_global(SEAT)


func dismount() -> void:
	_manned = false
	_player.set_physics_process(true)
	_player.visible = true
	_player.velocity = Vector3.ZERO
	_player.global_position = to_global(Vector3(1.6, 0.0, 1.2))


## One bolt along `dir`: it hits every foe within ballista_width of its line out to ballista_range,
## and breaks the props in the line. Returns the foes it hit (0 while reloading).
func fire(dir: Vector3) -> int:
	if _reload > 0.0:
		return 0
	var t: CombatTuning = GameData.tuning
	_reload = t.ballista_reload
	var from := global_position + Vector3.UP * MUZZLE
	var hits := 0
	for e: Node3D in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(e) or e.is_dead():
			continue
		var rel := e.global_position + Vector3.UP - from
		var along := rel.dot(dir)
		if along < 0.0 or along > t.ballista_range or (rel - dir * along).length() > t.ballista_width:
			continue
		var info := DamageInfo.make(t.ballista_damage, "Physical", DamageInfo.Kind.HEAVY, _player)
		info.knockback = t.knockback_heavy * t.ballista_launch
		info.knockback_dir = dir
		Combat.deal(e, info)
		hits += 1
	Breakable.smash_line(get_tree(), from, dir, t.ballista_range, t.ballista_width)
	Vfx.bolt(from, from + dir * t.ballista_range, Color(0.55, 0.4, 0.2), 0.2)
	Combat.shake(t.shake_light)
	return hits
