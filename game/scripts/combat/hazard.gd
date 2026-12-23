class_name Hazard
extends Node3D
## A lingering damage zone (e.g. Slag Trail): pulses damage and statuses on
## enemies standing in it until it expires.

var radius := 1.5
var lifetime := 2.0
var tick := 0.5
var template: DamageInfo
var _tick_left := 0.0
var silent := false  ## set when spawned with drawn = false


static func spawn(center: Vector3, p_radius: float, p_lifetime: float, p_tick: float, p_template: DamageInfo, color: Color, drawn := true) -> Hazard:
	var root: Node3D = Combat.effects_root
	if root == null or not is_instance_valid(root):
		return null
	var h := Hazard.new()
	h.add_to_group("hazards")
	h.radius = p_radius
	h.lifetime = p_lifetime
	h.tick = p_tick
	h.template = p_template
	h.silent = not drawn
	if drawn:  # off for the Fireball's ground: only its Pyrolux ball is drawn
		var disc := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = p_radius
		mesh.bottom_radius = p_radius
		mesh.height = 0.05
		disc.mesh = mesh
		disc.material_override = Vfx.material(Color(color, 0.45))
		h.add_child(disc)
	root.add_child(h)
	h.global_position = center + Vector3.UP * 0.05
	return h


func _physics_process(delta: float) -> void:
	lifetime -= delta
	_tick_left -= delta
	if _tick_left <= 0.0:
		_tick_left = tick
		# Ground you set (a burning trail, ice, quicksand) rolls your crit on each pulse, not once for its life.
		var was := ElementFx.quiet
		ElementFx.quiet = silent
		ElementFx.bare = silent  # a ground with no drawing (the Fireball's) adds no code-made fire to what it hits
		Combat.area(global_position, radius, (template.source as Player).roll_crit(Combat._copy(template)) if Combat._is_player(template.source) else template)
		ElementFx.quiet = was
		ElementFx.bare = false
	if lifetime <= 0.0:
		queue_free()
