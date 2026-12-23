class_name Cleave
extends Node3D
## Cleave (Small Magic overhaul, ticket 22; first build 2026-12-18): a blade, twin or axe heavy charged
## full and still held aims a cut. The world slows to cleave_aim_scale; turn to aim, mouse up and down
## tilts the line; let go and the world stops a beat, enemies on the line take a big hit, and trees, rocks
## and props on it split along the line into two halves (the top one falls).
## shortcut: halves are convex hulls and cut faces are glowing back faces, no real caps; fine for
## props and trees, upgrade when buildings get the support graph (tickets 18-20).

const CLASSES := ["Blade", "Twin", "Heavy"]
const MAX_HALVES := 6  ## live cut halves; older ones shrink away early (council, 2026-12-18)
const SHADER := preload("res://shaders/cleave_half.gdshader")

static var _halves: Array[RigidBody3D] = []

var aiming := false
var tilt := 0.0  ## the line's tilt from upright (radians)
var _p: Player
var _line: MeshInstance3D


func _init(p: Player) -> void:
	_p = p


func _ready() -> void:
	_line = MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.03, 3.0, 1.0)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(GameData.tuning.cleave_glow, 0.6)
	box.material = mat
	_line.mesh = box
	_line.top_level = true
	_line.visible = false
	add_child(_line)


## Whether the weapon in hand can Cleave.
func usable() -> bool:
	return GameData.text(_p._weapon, "weapon_class", "Fists") in CLASSES


func start() -> void:
	aiming = true
	tilt = 0.0
	_line.visible = true
	HitStop.hold(GameData.tuning.cleave_aim_scale)


func cancel() -> void:
	aiming = false
	_line.visible = false
	HitStop.hold(1.0)


func _input(event: InputEvent) -> void:
	if aiming and event is InputEventMouseMotion:
		tilt = clampf(tilt + deg_to_rad(event.screen_relative.y * GameData.tuning.cleave_tilt_per_px), -1.4, 1.4)


func _process(_delta: float) -> void:
	if not aiming:
		return
	if _p.state != Player.State.HEAVY:
		cancel()
		return
	_p._face_yaw(_yaw())
	var b := cut_basis()
	var reach: float = GameData.tuning.cleave_reach
	(_line.mesh as BoxMesh).size.z = reach
	_line.global_transform = Transform3D(b, _origin() + b * Vector3(0, 0, -reach * 0.5))
	if not Input.is_action_pressed("attack_heavy"):
		release()


func _yaw() -> float:
	return Combat.camera_rig.yaw if is_instance_valid(Combat.camera_rig) else _p.rotation.y


func _origin() -> Vector3:
	return _p.global_position + Vector3.UP


## The cut's frame: -z ahead, x the plane's normal (tilted by `tilt` about ahead).
func cut_basis() -> Basis:
	return Basis.from_euler(Vector3(0.0, _yaw(), tilt))


## Lets the cut go: the world stops a beat, then enemies and things on the line are cut.
func release() -> void:
	if not aiming:
		return
	cancel()
	var t: CombatTuning = GameData.tuning
	var b := cut_basis()
	var ahead := -b.z
	var normal := b.x
	var origin := _origin()
	_p.cleave_released()
	HitStop.trigger(t.cleave_freeze)
	var flat_side := Vector3(normal.x, 0.0, normal.z).normalized() if absf(normal.y) < 0.99 else Vector3(-ahead.z, 0, ahead.x)
	var hit: Array = []
	for e in Combat.enemies_in_radius(origin + ahead * t.cleave_reach * 0.5, t.cleave_reach * 0.5 + t.cleave_width):
		var d: Vector3 = e.global_position - origin
		if d.dot(ahead) >= 0.0 and absf(d.dot(flat_side)) <= t.cleave_width:
			hit.append(e)
	_p.hit_targets(hit, _p.moveset._base(_p) * _p.heavy_mult() * t.cleave_damage_mult, DamageInfo.Kind.HEAVY,
			t.knockback_heavy, true, t.cleave_freeze, t.shake_heavy, origin + ahead * 2.0)
	for m: Node3D in get_tree().get_nodes_in_group("cleavable"):
		var d := m.global_position - origin
		var along := d.dot(ahead)
		var r := _radius(m)
		if along >= -r and along <= t.cleave_reach + r and absf((d + Vector3.UP).dot(normal)) <= r:
			split(m, origin, normal)
	# shortcut: block structures take one deep bite where the cut meets them, whatever its tilt.
	for s: Structure in get_tree().get_nodes_in_group("structures"):
		for k in ceili(t.cleave_reach / t.cleave_width) + 1:
			if s.strike(origin + ahead * k * t.cleave_width, _p.global_position, t.cleave_width, t.structure_force_heavy * t.cleave_damage_mult, t.structure_blast):
				break


## A model's flat reach (m).
static func _radius(m: Node3D) -> float:
	var box := AABB()
	for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		var a := mi.global_transform * mi.get_aabb()
		box = a if box.size == Vector3.ZERO else box.merge(a)
	return maxf(box.size.x, box.size.z) * 0.5


## Cuts `model` along the plane through `point` with `normal` into two falling halves; the lower one
## stays put if the model is rooted (trees, rocks). Returns the halves.
static func split(model: Node3D, point: Vector3, normal: Vector3) -> Array[RigidBody3D]:
	var made: Array[RigidBody3D] = []
	if not model.is_inside_tree():
		return made
	model.remove_from_group("cleavable")
	var holder := model.get_parent()
	var xf := model.global_transform
	var p_b := point - xf.origin  # the plane in the halves' own space (unrotated, at the model)
	var meshes: Array = model.find_children("*", "MeshInstance3D", true, false)
	var t: CombatTuning = GameData.tuning
	var lows := {}
	for side: float in [1.0, -1.0]:
		var body := RigidBody3D.new()
		body.collision_layer = CharacterModel.RAGDOLL_LAYER
		body.collision_mask = 0b001
		var points := PackedVector3Array()
		var low := INF
		for mi: MeshInstance3D in meshes:
			if not mi.is_visible_in_tree() or mi.mesh == null:
				continue
			var tr := Transform3D(xf.basis, Vector3.ZERO) * Breakable.local_transform(mi, model)
			var copy := MeshInstance3D.new()
			copy.mesh = mi.mesh
			copy.transform = tr
			var n_l := tr.basis.transposed() * normal
			var w := normal.dot(p_b - tr.origin)
			for s in mi.mesh.get_surface_count():
				copy.set_surface_override_material(s, _half_material(mi.get_active_material(s), Vector4(n_l.x, n_l.y, n_l.z, w), side))
				var verts: PackedVector3Array = mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
				var step := maxi(1, verts.size() / 200)
				for k in range(0, verts.size(), step):
					var v := tr * verts[k]
					var off := normal.dot(v - p_b)
					if off * side < 0.0:
						v -= normal * off  # a point across the cut, moved onto it: the hull gets a flat cut face
					points.append(v)
					low = minf(low, v.y)
			body.add_child(copy)
		if points.size() < 4:
			body.free()
			continue
		var shape := CollisionShape3D.new()
		var hull := ConvexPolygonShape3D.new()
		hull.points = points
		shape.shape = hull
		body.add_child(shape)
		holder.add_child(body)
		body.global_position = xf.origin
		lows[body] = low
		made.append(body)
	if made.size() == 2:
		var upper := made[0] if lows[made[0]] > lows[made[1]] else made[1]
		var lower := made[1] if upper == made[0] else made[0]
		if model.get_meta("rooted", false):
			lower.freeze = true
		else:
			lower.linear_velocity = -normal * 0.5 * (1.0 if upper == made[0] else -1.0)
		upper.linear_velocity = normal * 1.5 * (1.0 if upper == made[0] else -1.0) + Vector3.UP
		upper.angular_velocity = ahead_spin(normal)
	for body in made:
		for mi: MeshInstance3D in body.find_children("*", "MeshInstance3D", false, false):
			for s in mi.mesh.get_surface_count():
				var mat := mi.get_surface_override_material(s) as ShaderMaterial
				body.create_tween().tween_property(mat, "shader_parameter/glow_energy", 0.0, 1.5)
		_halves.append(body)
		var tw := body.create_tween()
		tw.tween_interval(t.cleave_half_life)
		tw.tween_callback(_fade.bind(body))
	_halves.assign(_halves.filter(func(h): return is_instance_valid(h) and not h.is_queued_for_deletion() and not h.has_meta("fading")))
	while _halves.size() > MAX_HALVES:
		_fade(_halves.pop_front())
	model.queue_free()
	return made


## A small tumble about the cut's normal, so the top half tips over its cut.
static func ahead_spin(normal: Vector3) -> Vector3:
	return normal.cross(Vector3.UP) * 1.5


static func _fade(body: RigidBody3D) -> void:
	if not is_instance_valid(body) or body.has_meta("fading"):
		return
	body.set_meta("fading", true)
	var tw := body.create_tween().set_parallel()
	for mi in body.find_children("*", "MeshInstance3D", false, false):
		tw.tween_property(mi, "scale", mi.scale * 0.01, 0.6)
	tw.chain().tween_callback(body.queue_free)


## The original surface look on the clip shader, keeping the side of the plane given by `side`.
static func _half_material(src: Material, plane: Vector4, side: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("plane", plane)
	mat.set_shader_parameter("side", side)
	mat.set_shader_parameter("glow", GameData.tuning.cleave_glow)
	mat.set_shader_parameter("glow_energy", 3.0)  # set, so the fade tween finds it
	if src is BaseMaterial3D:
		var b := src as BaseMaterial3D
		mat.set_shader_parameter("albedo", b.albedo_color)
		mat.set_shader_parameter("use_vertex_color", b.vertex_color_use_as_albedo)
		if b.albedo_texture != null:
			mat.set_shader_parameter("albedo_tex", b.albedo_texture)
	return mat
