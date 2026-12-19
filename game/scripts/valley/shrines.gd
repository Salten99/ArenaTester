class_name Shrines
extends Node
## Rest shrines (user, 2026-11-19): a standing stone and a fire beside every village, your camp's
## included. Level-ups don't stop the fight any more; they wait until you rest at a shrine (F):
## full health, your potions refilled, one upgrade menu per level-up waiting, and an autosave.
## Fall in the valley and you wake at the last shrine you rested at (Count Fuckula's region has none).

const USE_RANGE := 5.0
const GLOW := Color(1.0, 0.82, 0.45)

var valley: Node  ## the Valley scene
var spots: Array = []  ## [{id: region id, pos: Vector3}]


## Where a region's shrine stands: between two of its encounter spots on the levelled ground
## around the village, the first such place that isn't under water. Vector2.INF if none.
static func spot_for(terrain: ValleyTerrain, region_id: String) -> Vector2:
	var c := ValleyTerrain.region_center(region_id)
	var turn := float(hash(region_id) % 360) / 360.0 * TAU
	for k in ValleyTerrain.SLOTS:
		var p := ValleyTerrain.clamp_inside(c + Vector2.from_angle(turn + (k + 0.5) * TAU / ValleyTerrain.SLOTS) * ValleyTerrain.SLOT_DIST)
		if terrain.water_surface(p.x, p.y) == -INF:
			return p
	return Vector2.INF


func _ready() -> void:
	var held: Array = Run.state.evil.get("territories", [])
	var evil_home: String = held[0] if not held.is_empty() else ""  # where Count Fuckula started
	for r in valley.terrain.regions:
		if r.id == evil_home:
			continue
		var p := spot_for(valley.terrain, r.id)
		if p == Vector2.INF:
			continue
		var at := Vector3(p.x, valley.terrain.height(p.x, p.y), p.y)
		spots.append({"id": r.id, "pos": at})
		_build(at)


func _build(at: Vector3) -> void:
	var root := Node3D.new()
	add_child(root)
	root.global_position = at
	valley.world._building(root, "rock_d", Vector3(0.0, 0.0, -1.5), 0.0, false, 0.0, false)
	valley.world._building(root, "bonfire", Vector3(0.0, 0.0, 1.5), 0.0, false, 0.0, false)
	var orb := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.35
	s.height = 0.7
	orb.mesh = s
	orb.material_override = EncounterSite._glow(Color(GLOW, 0.9))
	orb.position = Vector3(0.0, 4.0, -1.5)
	root.add_child(orb)
	var light := OmniLight3D.new()
	light.light_color = GLOW
	light.light_energy = 2.5
	light.omni_range = 14.0
	light.position = Vector3(0.0, 3.0, 0.0)
	root.add_child(light)


func nearest() -> Dictionary:
	var p: Vector3 = valley.player.global_position
	for spot in spots:
		if (spot.pos as Vector3).distance_to(p) < USE_RANGE:
			return spot
	return {}


func prompt() -> String:
	if Run.in_fight or valley.hud.is_choosing() or nearest().is_empty():
		return ""
	var owed: int = Run.state.pending_level_ups
	return "[F]  Rest at the shrine" + ("  (%d level-up%s to choose)" % [owed, "" if owed == 1 else "s"] if owed > 0 else "")


## Rests at the shrine you're standing at. False if there's none.
func interact() -> bool:
	var spot := nearest()
	if spot.is_empty() or Run.in_fight:
		return false
	rest(spot)
	return true


func rest(spot: Dictionary) -> void:
	var player: Node = valley.player
	player.health.heal(player.health.max_hp)
	Run.state.potions = GameData.tuning.potion_max
	Run.state.flags["shrine"] = spot.id
	Vfx.burst(spot.pos + Vector3.UP * 2.0, 2.0, Color(GLOW, 0.7), 0.5)
	valley.hud.show_message("You rest by the fire. Health and potions restored.", 2.5)
	valley.remember_position()
	Run.checkpoint("shrine_" + str(spot.id))
	valley.resting = true
	valley._offer_level_up()


## Where you wake after falling: the last shrine you rested at, else your camp's.
func respawn_point() -> Vector3:
	var want: String = Run.state.flags.get("shrine", valley.home_region())
	for spot in spots:
		if spot.id == want:
			return spot.pos
	for spot in spots:
		if spot.id == valley.home_region():
			return spot.pos
	return Vector3.INF
