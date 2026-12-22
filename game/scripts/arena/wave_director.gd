class_name WaveDirector
extends Node
## Runs a fight's waves: spawn a wave, wait until it's cleared, spawn the next.
## The endless arena plans the waves (plan_waves, reserve).

signal wave_started(index: int, total: int)
signal wave_cleared(index: int)

## Unit ids from the sheets: the arena's mythical roster (fantasy pivot, 2026-11-19).
const BASIC_UNIT := "horde_skeleton_warrior"
const TOUGH_UNIT := "barb_berserker"
const LARGE_UNIT := "monster_cyclops"
const DARTER_UNIT := "arcadian_beastman"
## At most this many reinforcements join every quarter second, so they come in a stream, not a heap.
const REINFORCE_PER_CHECK := 3

var arena: Node3D
var director: CrowdDirector
var player: Node3D
var wave := -1
## Enemies appear in a ring this far from the arena center (the gladiator arena is ~50 m to the walls).
var spawn_radius := 36.0
## Where enemies come in (an arena's gates, rooftops, wall walks); empty: anywhere on the spawn ring.
var spawn_points: Array = []
## Where waves appear around (the arena's center).
var center := Vector3.ZERO
## Ground raycasts start this far above the reference height.
var ray_height := 20.0
var running := false
## Planned waves ([[unit_id, ...], ...]).
var plan_waves: Array = []
## Hostile units this fight is waiting on (the ones it spawned).
var members: Array = []
## Reinforcements (unit tokens): one joins whenever fewer than battle_size are fighting.
var reserve: Array = []
## Reinforcements wait while this many fight (0 = the tuning's battle_size).
var battle_size := 0
## Arena tactics (the endless arena): hostile units get Enemy.tactics, a "#shield" token a shield,
## and a caster (role Magic) one of WITCH_ELEMENTS.
var tactics := false
const SHIELD_TAG := "#shield"
const WITCH_ELEMENTS := ["fire", "ice", "poison", "water"]
## Health by hits (the endless arena): a hostile unit listed here gets hit_damage x its count.
var hit_damage := 0.0
var hits_to_kill := {}
var _alive_check := 0.0


func start() -> void:
	running = true
	wave = -1
	_boss_spawned = false
	next_wave()


func total() -> int:
	return plan_waves.size()


func next_wave() -> void:
	wave += 1
	if wave >= total():
		running = false
		all_waves_cleared.emit()
		return
	for id in plan_waves[wave]:
		spawn(id, Vector3.INF, foe_team, false, army_mult)
	_wave_size = alive()
	wave_started.emit(wave, total())


## `token` is a unit id.
## team, mini_boss and army: the valley's fights (Enemy.Team; -1 an arena foe).
func spawn(token: String, near: Vector3 = Vector3.INF, team := -1, mini_boss := false, army := 1.0, giant := false) -> Enemy:
	var shield := token.ends_with(SHIELD_TAG)  # "horde_skeleton_warrior#shield": one with a shield (arena tactics)
	token = token.trim_suffix(SHIELD_TAG)
	var e := Enemy.new()
	e.setup(token, player, director, team)
	if mini_boss:
		e.make_mini_boss()
	if giant:
		e.make_giant()
	e.peaceful = false  # called into a fight, it fights
	if team >= 0:
		e.corrupted = corrupted and team == Enemy.Team.HOSTILE
	if team <= Enemy.Team.HOSTILE:
		e.health_mult = health_mult * army
		e.set_meta("xp_mult", army)
	if tactics:
		e.tactics = true
		e.shielded = shield
		if GameData.text(e.unit, "role") == "Magic":
			e.element_status = RunRng.pick(WITCH_ELEMENTS)
	arena.add_child(e)
	if team <= Enemy.Team.HOSTILE:
		members.append(e)
	if hit_damage > 0.0 and hits_to_kill.has(token):
		e.health.setup(hit_damage * float(hits_to_kill[token]))
	if e.shielded and e.model != null:
		e.model.set_offhand(ModelRegistry.own(Player.SHIELD))
	if e.element_status != "":  # a caster wears her element
		var aura := ElementFx.aura(GameData.text(GameData.status(e.element_status), "damage_type", "Physical"), 0.7)
		if aura != null:
			e.add_child(aura)
			aura.emitting = true
	var near_player := near != Vector3.INF
	var origin := near if near_player else center
	var angle := RunRng.randf_range(0.0, TAU)
	var dist := RunRng.randf_range(4.0, 9.0) if near_player else RunRng.randf_range(spawn_radius * 0.5, spawn_radius)
	if not near_player and not spawn_points.is_empty():  # one of the arena's ways in, a little apart from the last
		origin = RunRng.pick(spawn_points)
		dist = RunRng.randf_range(0.0, 1.2)
	var pos := origin + Vector3(cos(angle) * dist, 0.0, sin(angle) * dist)
	pos.y = ground_y(pos.x, pos.z)
	for attempt in 11:  # the valley: on open ground, not on a roof, a tree or a wall top, not in the water
		if _open_ground(pos):
			break
		angle = RunRng.randf_range(0.0, TAU)
		var at := origin + Vector3(cos(angle) * dist, 0.0, sin(angle) * dist)
		at.y = ground_y(at.x, at.z)
		if _open_ground(at):
			pos = at
	pos.y += 0.1
	e.global_position = pos
	return e


## Floor height under a point (falls back to the player's height if nothing is hit).
func ground_y(x: float, z: float) -> float:
	var fallback: float = player.global_position.y if is_instance_valid(player) else center.y
	if not arena.is_inside_tree():
		return fallback
	var from := Vector3(x, fallback + ray_height, z)
	var q := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * (ray_height + 60.0), 0b001)
	var hit := arena.get_world_3d().direct_space_state.intersect_ray(q)
	return hit.position.y if hit else fallback


func alive() -> int:
	members = members.filter(func(e): return is_instance_valid(e) and not e.is_dead())
	return members.size()


func _physics_process(delta: float) -> void:
	if not running or wave < 0:
		return
	_alive_check -= delta
	if _alive_check > 0.0:
		return
	_alive_check = 0.25
	if is_instance_valid(_boss_node):
		_boss_at = _boss_node.global_position
	var last := wave >= total() - 1
	var left := alive()
	for i in mini(REINFORCE_PER_CHECK, mini(reserve.size(), (battle_size if battle_size > 0 else GameData.tuning.battle_size) - left)):
		spawn(reserve.pop_front(), reserve_at, foe_team)
		left += 1
	left += reserve.size()  # the fight isn't nearly over while reinforcements are still coming
	# The mini boss comes in while the battle still rages, at boss_when_left (user, 2026-11-09).
	var boss_due := last and boss != "" and not _boss_spawned and left <= (GameData.tuning.boss_when_left if not plan_waves.is_empty() else 0)
	if boss_due or left <= (0 if last else floori(_wave_size * overlap)):
		if last and boss != "" and not _boss_spawned:
			_boss_spawned = true
			var b := spawn(boss, Vector3.INF, foe_team, not boss.begins_with("champ_") and second_boss == "")
			_boss_node = b
			boss_started.emit(b)
			return
		if last and second_boss != "":
			var next := spawn(second_boss, _boss_at, foe_team)
			second_boss = ""
			boss_started.emit(next)
			return
		running = false
		wave_cleared.emit(wave)


func resume() -> void:
	running = true
	next_wave()


# ---------------------------------------------------------------- from Pantheon Valley (2026-12-18)
signal all_waves_cleared


## The mini boss (or champion) arrived after the last wave.
signal boss_started(enemy: Enemy)


## Arrives once the last wave is down; the fight ends when it falls. A unit
## token ("unit_id" or "unit_id@race"); "" = none. Not counted as a wave.
var boss := ""


## Comes where the boss fell, once everyone else is down (Count Fuckula after his dragon).
var second_boss := ""


var _boss_spawned := false


var _boss_node: Enemy


var _boss_at := Vector3.INF


## Units spawned for Count Fuckula's tribe use Void attacks and count as corrupted.
var corrupted := false


## Every hostile unit spawned gets this x its health (your allies' share, EncounterSystem.plan).
var health_mult := 1.0


## The planned waves' share of health and XP for each enemy of the one battle (Arena._one_battle);
## not the boss's, whose health the plan budgets on its own.
var army_mult := 1.0


## Next wave when this fraction of the current one is left (0 = when all are dead).
var overlap := 0.0


## Where reinforcements come from (Vector3.INF = the ring around the center).
var reserve_at := Vector3.INF
## The team of the planned and reserve foes: -1 the arena's own, the valley's encounters use HOSTILE.
var foe_team := -1


var _wave_size := 0


## True if `at` (from ground_y) is the land itself, not something standing on it.
func _open_ground(at: Vector3) -> bool:
	var land: Object = Combat.water
	if land == null or not land.has_method("height"):
		return true  # the arena: its floor is all there is
	return at.y < land.height(at.x, at.z) + 0.6 and Combat.water_surface(at) == -INF


## Back to idle after an encounter in the valley.
func reset() -> void:
	running = false
	wave = -1
	plan_waves = []
	boss = ""
	second_boss = ""
	_boss_spawned = false
	_boss_node = null
	_boss_at = Vector3.INF
	corrupted = false
	health_mult = 1.0
	army_mult = 1.0
	members = []
	reserve = []
	reserve_at = Vector3.INF
	battle_size = 0
