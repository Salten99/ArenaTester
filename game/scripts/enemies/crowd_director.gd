class_name CrowdDirector
extends Node
## Keeps big crowds fair: only `max_attackers` enemies may wind up or strike at
## once (attack tokens). Everyone else circles at a distance, waiting their turn.

var enemies: Array = []
var _holders: Array = []
## Enemies that may attack you at once; 0 = the tuning's max_attackers (the endless arena sets it).
var max_attackers := 0


func attacker_limit() -> int:
	return max_attackers if max_attackers > 0 else GameData.tuning.max_attackers


func register(e: Node) -> void:
	enemies.append(e)
	_grid_frame = -1  # a unit spawned this frame is found by this frame's searches too


## Units whose cell lies within `radius` of `center` (a superset: callers check the
## real distance). Combat's hit searches use it instead of walking every unit
## (measured 2026-11-16: 0.27 ms per search over 1100 units).
## team: only that side (the valley); -2 every unit.
func near(center: Vector3, radius: float, team := -2) -> Array:
	if _grid_frame != Engine.get_physics_frames():
		_build_grid()
	var cells: Dictionary = _far
	var c := Vector2i(floori(center.x / FAR_CELL), floori(center.z / FAR_CELL))
	var r := ceili((radius + 1.0) / FAR_CELL)  # +1 m: units moved since the grid was built
	var out: Array = []
	for dx in range(-r, r + 1):
		for dz in range(-r, r + 1):
			out.append_array(cells.get(c + Vector2i(dx, dz), []))
	return out if team == -2 else out.filter(func(u): return u.get("team") == team)


func unregister(e: Node) -> void:
	enemies.erase(e)
	release(e)


func request_token(e: Node) -> bool:
	_holders = _holders.filter(func(h): return is_instance_valid(h) and not h.is_dead())
	if e in _holders:
		return true
	if max_attackers > 0:
		# The arena's pacing (user, 2026-11-19): max_attackers fighters close in, and shooters
		# take their own turns beside them (max_ranged_attackers), so one melee foe at a time.
		var shooting: bool = e.is_ranged()
		var same := _holders.filter(func(h): return h.is_ranged() == shooting).size()
		if same >= (GameData.tuning.max_ranged_attackers if shooting else max_attackers):
			return false
		_holders.append(e)
		return true
	if _holders.size() >= attacker_limit():
		return false
	# Shooters and casters hit from range and can't be crowded out, so fewer of
	# them may fire at you at once (first playtest: they did most of the damage).
	if e.is_ranged() and _holders.filter(func(h): return h.is_ranged()).size() >= GameData.tuning.max_ranged_attackers:
		return false
	_holders.append(e)
	return true


func release(e: Node) -> void:
	_holders.erase(e)


func attackers() -> int:
	# A holder freed without dying never releases its token: don't count it.
	return _holders.filter(func(h): return is_instance_valid(h) and not h.is_dead()).size()


## True when no more fighters may close in on you: the rest wait on the ring.
func full() -> bool:
	if max_attackers > 0:
		return _holders.filter(func(h): return is_instance_valid(h) and not h.is_ranged()).size() >= max_attackers
	return attackers() >= attacker_limit()


## Push-apart vector so enemies don't stack on top of each other. Only units in
## the 3x3 grid cells around it count: checking everyone against everyone cost
## 30 ms a frame at 120 enemies (user wants bigger fights, 2026-10-30).
const CELL := 4.0
## A unit is pushed by at most this many neighbours, the ring of units that can touch it.
const MAX_TOUCHING := 6
## Up to this many units, everyone thinks every tick; above it far units take turns (Enemy.crowd_stride).
const FULL_RATE_UNITS := 100
## The fewest thinks: one in this many ticks (10 a second; between them Enemy._set_glide walks the visual).
const MAX_STRIDE := 6
var _grid := {}  ## Vector2i -> [[unit, position, size_scale]]
var _grid_frame := -1
## Coarse cells for hit searches (near).
const FAR_CELL := 16.0
var _far := {}  ## Vector2i -> [unit]


func separation(e: Node3D) -> Vector3:
	if _grid_frame != Engine.get_physics_frames():
		_build_grid()
	var push := Vector3.ZERO
	var r: float = GameData.tuning.separation_radius
	var here: Vector3 = e.global_position
	var cell := Vector2i(floori(here.x / CELL), floori(here.z / CELL))
	var touching := 0
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for entry in _grid.get(cell + Vector2i(dx, dz), []):
				if entry[0] == e:
					continue
				var d: Vector3 = here - entry[1]
				d.y = 0.0
				var dist := d.length()
				var min_dist: float = r * (entry[2] + e.size_scale) * 0.5
				if dist < min_dist and dist > 0.001:
					push += d / dist * (min_dist - dist) / min_dist
					touching += 1
					if touching >= MAX_TOUCHING:
						return push  # only the ones pressed right against it (user, 2026-11-12)
	return push


## Units that fight at full rate; 0 = the tuning's crowd_full_fighters (the field battle sets it).
var full_fighters := 0
const RANK_EVERY := 8  ## ticks between rankings (sorting 500 every tick cost 1 ms)
var _ranked_frame := -RANK_EVERY
var _ranked_count := 0


## The crowd split (combat feel plan, user 2026-11-18; Council X Phase 2, the cheap half): in a
## crowd bigger than crowd_full_fighters, only that many nearest you are full fighters. The rest
## are the crowd (Enemy.in_crowd): they take turns thinking and walk without collisions like far
## units, and their animation steps as often. shortcut: the same models, ranked by distance;
## upgrade to a MultiMesh crowd with GPU-baked animation if 500 must run at 60.
func _rank_crowd() -> void:
	var n: int = full_fighters if full_fighters > 0 else GameData.tuning.crowd_full_fighters
	if enemies.size() <= n or not is_instance_valid(enemies[0].player):
		for u in enemies:
			u.in_crowd = false
		return
	var you: Node3D = enemies[0].player
	var at := you.global_position
	var by_distance: Array = []
	for u in enemies:
		by_distance.append([u.global_position.distance_squared_to(at), u])
	by_distance.sort_custom(func(a, b): return a[0] < b[0])
	for i in by_distance.size():
		by_distance[i][1].in_crowd = i >= n


func _build_grid() -> void:
	_grid_frame = Engine.get_physics_frames()
	_grid.clear()
	_far.clear()
	# Units freed without dying (warriors heading home, a camp's sentries) never unregister: drop them,
	# or they pile up all session and the stride below counts them as a crowd.
	enemies = enemies.filter(func(u): return is_instance_valid(u))
	Enemy.crowd_stride = clampi(ceili(enemies.size() / float(FULL_RATE_UNITS)), 1, MAX_STRIDE)
	if enemies.size() != _ranked_count or _grid_frame - _ranked_frame >= RANK_EVERY:
		_ranked_frame = _grid_frame
		_ranked_count = enemies.size()
		_rank_crowd()
	for u in enemies:
		var p: Vector3 = u.global_position
		var key := Vector2i(floori(p.x / CELL), floori(p.z / CELL))
		if not _grid.has(key):
			_grid[key] = []
		_grid[key].append([u, p, u.size_scale])
		var far := Vector2i(floori(p.x / FAR_CELL), floori(p.z / FAR_CELL))
		if not _far.has(far):
			_far[far] = []
		_far[far].append(u)


# ---------------------------------------------------------------- from Pantheon Valley (2026-12-18)
## Attackers per friendly warrior (the player's limit is max_attackers in the tuning).
const ALLY_ATTACKERS := 2


var _ally_holders := {}  # target instance id -> [attackers]


## A token to attack a friendly warrior: at most ALLY_ATTACKERS at once each.
func request_ally_token(e: Node, target: Node) -> bool:
	var key := target.get_instance_id()
	var list: Array = _ally_holders.get(key, []).filter(func(h): return is_instance_valid(h) and not h.is_dead() and h.target == target)
	_ally_holders[key] = list
	if e in list:
		return true
	if list.size() < ALLY_ATTACKERS:
		list.append(e)
		return true
	return false


## The unit of `team` within `radius` of `e` with the lowest score(unit, distance); INF skips a unit.
## Searches outward ring by ring and stops once no nearer ring can win, so in a 500-unit
## battle a unit looks at its neighbours, not at everyone (that cost 34 ms a re-pick).
## score must be >= distance, or the early stop could miss the best unit.
func best_near(e: Node3D, team: int, radius: float, score: Callable) -> Node3D:
	if _grid_frame != Engine.get_physics_frames():
		_build_grid()
	var here: Vector3 = e.global_position
	var c := Vector2i(floori(here.x / FAR_CELL), floori(here.z / FAR_CELL))
	var cells: Dictionary = _far  # from Pantheon Valley: the arena's grid is not split by team, so skip the others below
	var best: Node3D = null
	var best_s := INF
	for ring in ceili(radius / FAR_CELL) + 1:
		if (ring - 1) * FAR_CELL > minf(best_s, radius):
			break  # every cell from here on is farther than the best so far
		for dx in range(-ring, ring + 1):
			for dz in range(-ring, ring + 1):
				if maxi(absi(dx), absi(dz)) != ring:
					continue  # inner rings were searched already
				for u in cells.get(c + Vector2i(dx, dz), []):
					if u == e or not is_instance_valid(u) or u.get("team") != team:
						continue
					var d: float = here.distance_to(u.global_position)
					if d > radius:
						continue
					var s: float = score.call(u, d)
					if s < best_s:
						best_s = s
						best = u
	return best


## Units in the crowd right now (tests, the benchmark).
func crowd_count() -> int:
	return enemies.filter(func(u): return is_instance_valid(u) and u.in_crowd).size()
