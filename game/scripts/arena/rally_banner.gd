class_name RallyBanner
extends Node3D
## A rally banner (user, 2026-12-05): walk up to the pole and interact (F) to plant it. Planted, it
## flies for banner_time seconds: your soldiers within banner_radius hit harder and march faster, and
## foes in its reach push their army toward routing (FieldBattle.morale). Planted once.

const REACH := 3.0

var planted_left := 0.0  ## seconds the banner still flies (0 = not planted)
var spent := false  ## it has flown its time: it stands there, done
var _flag: MeshInstance3D
var _buffed: Array = []  ## the soldiers this banner has buffed


func _ready() -> void:
	add_to_group("rally_banners")
	var pole := MeshInstance3D.new()
	var rod := CylinderMesh.new()
	rod.top_radius = 0.06
	rod.bottom_radius = 0.06
	rod.height = 3.4
	pole.mesh = rod
	pole.material_override = Vfx.material(Color(0.38, 0.28, 0.18))
	pole.position.y = 1.7
	add_child(pole)
	_flag = MeshInstance3D.new()
	var cloth := BoxMesh.new()
	cloth.size = Vector3(1.2, 0.8, 0.04)
	_flag.mesh = cloth
	_flag.material_override = Vfx.material(Color(0.8, 0.15, 0.1))
	_flag.position = Vector3(0.6, 2.9, 0.0)
	add_child(_flag)


func _physics_process(delta: float) -> void:
	if planted_left > 0.0:
		_fly(delta)
	elif not spent and Input.is_action_just_pressed("interact"):
		var p: Node = Combat.camera_rig.target if is_instance_valid(Combat.camera_rig) else null
		if p is Player and not p.is_dead() and (p as Node3D).global_position.distance_to(global_position) <= REACH:
			plant()


## Plants the banner if it's still to be planted. Returns whether it was.
func plant() -> bool:
	if planted_left > 0.0 or spent:
		return false
	planted_left = GameData.tuning.banner_time
	_flag.material_override = Vfx.material(Color(1.0, 0.8, 0.2))
	return true


func _fly(delta: float) -> void:
	var t: CombatTuning = GameData.tuning
	planted_left -= delta
	var near := _near(get_tree().get_nodes_in_group("allies"), t.banner_radius)
	for a in _buffed:  # untyped: a soldier who fell is freed
		if is_instance_valid(a) and a not in near:
			_unbuff(a)
	for a: Enemy in near:
		a.damage_mult = t.banner_damage_mult
		a.speed_mult = t.banner_speed_mult
	_buffed = near
	var foes := _near(get_tree().get_nodes_in_group("enemies"), t.banner_radius)
	var field := get_parent() as FieldBattle
	if field != null and not foes.is_empty():
		field.morale = minf(field.morale + t.banner_rout_per_sec * delta, t.banner_rout_cap)
	if planted_left <= 0.0:
		for a in _buffed:
			if is_instance_valid(a):
				_unbuff(a)
		_buffed.clear()
		spent = true
		_flag.material_override = Vfx.material(Color(0.3, 0.3, 0.3))


func _unbuff(a) -> void:
	a.damage_mult = 1.0
	a.speed_mult = 1.0


## The living ones among `pool` within `radius` m of the banner (flat).
func _near(pool: Array, radius: float) -> Array:
	var out: Array = []
	for n in pool:
		var e := n as Enemy
		if e == null or e.is_dead():
			continue
		var d := e.global_position - global_position
		d.y = 0.0
		if d.length() <= radius:
			out.append(e)
	return out
