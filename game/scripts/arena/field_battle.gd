class_name FieldBattle
extends Arena
## Field battle (user, 2026-11-28): your army against theirs on a big open field. Each soldier
## fights the nearest foe (Enemy.team); rout their army to win. Step 1 of the battle plan:
## squads and cheaper far units come next.

const SCENE := "res://scenes/field_battle.tscn"
const PER_SIDE := 100
const ROW := 20  ## soldiers in a rank
const SPACING := 2.0  ## metres between soldiers
const ALLY := "human_man_at_arms"
const FOES := ["horde_skeleton_warrior", "orc_axe_warrior"]
const ALLY_LINE := 6.0  ## your front rank forms this far behind you (+z)
const FOE_LINE := -40.0  ## theirs faces you from here
## Their army breaks and runs once this share of it has fallen.
const ROUT_AT := 0.8
## Seconds the routed run before they are gone.
const FLEE_TIME := 6.0

var armies := [[], []]  ## team -> its soldiers
var won := false


func _init() -> void:
	world_scene = null  # the plain box level, as a big field
	floor_size = 240.0
	walls = false


func _begin() -> void:
	super()
	for team in 2:
		for i in PER_SIDE:
			var x := (i % ROW - (ROW - 1) * 0.5) * SPACING
			var rank := float(i / ROW) * SPACING
			armies[team].append(spawn_soldier(team, ALLY if team == 1 else FOES[i % FOES.size()],
				Vector3(x, 0.0, ALLY_LINE + rank if team == 1 else FOE_LINE - rank)))
	hud.show_message("Field battle: your army against theirs. Rout them!", 4.0)


func spawn_soldier(team: int, unit_id: String, at: Vector3) -> Enemy:
	var e := Enemy.new()
	e.team = team
	e.setup(unit_id, player, director)
	add_child(e)
	at.y = waves.ground_y(at.x, at.z) + 0.1
	e.global_position = at
	e.rotation.y = 0.0 if team == 1 else PI  # facing the other army
	e.add_child(_side_disc(team))
	return e


## A flat disc under a soldier's feet in its side's color, so you can tell the armies apart.
static var _discs := {}
static func _side_disc(team: int) -> MeshInstance3D:
	if not _discs.has(team):
		var m := CylinderMesh.new()
		m.top_radius = 0.5
		m.bottom_radius = 0.5
		m.height = 0.02
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(0.2, 0.45, 1.0) if team == 1 else Color(0.9, 0.15, 0.1)
		m.material = mat
		_discs[team] = m
	var disc := MeshInstance3D.new()
	disc.mesh = _discs[team]
	disc.position.y = 0.03
	return disc


func alive(team: int) -> Array:
	return armies[team].filter(func(e): return is_instance_valid(e) and not e.is_dead())


func _physics_process(_delta: float) -> void:
	if won or player.is_dead():
		return
	var left := alive(0)
	if left.size() <= roundi(PER_SIDE * (1.0 - ROUT_AT)):
		rout(left)


## Their army breaks: the rest run off and are gone after FLEE_TIME. You win.
func rout(left: Array) -> void:
	won = true
	for e: Enemy in left:
		e.fleeing = true
		e.target = null
		get_tree().create_timer(FLEE_TIME, false).timeout.connect(func(): if is_instance_valid(e): e.queue_free())
	hud.show_message("Victory! Their army breaks and runs.", 0.0)
	hud.show_action("Fight again", restart)
