class_name Spells
extends Node
## The arena's spells that aren't a plain blast (Arena Magic Attacks sheet, user 2026-11-20). A child
## of the AbilityRunner; the God Abilities `shape` column picks one:
##   Rings   rings roll out from you to radius_m; the nearer, the harder (Lava Ripple)
##   IceFan  rows of icicles burst up over 90 degrees ahead, big near you, smaller out to radius_m (Avalanche)
##   Fists   giant sand fists carry your blows for a while (Sand Q, GodMoves.start_fists)
##   Strike  one big bolt on the spot range_m ahead, throwing what's near (Thunder Crash)
##   Fan     hits_or_projectiles bolts fan across fan_arc_deg in front, range_m long (Bolt Fan)
##   Cage    press R, fly up, click to place pillars; bolts bounce between them on lightning hawks (Kaminari)
##   Slide   slide range_m on a trail of ice that slows (Ice Slide)
##   Snake   a giant ice snake you ride; it freezes what it touches, shatters what it kills (Ice Snake)
##   Demon   a sand tornado under you that you steer; it flings those near, a sand crocodile head bites (Sand Demon)
##   Crush   two stone rams charge and headbutt on the aimed spot (Crushing Pillars)
##   Magma   reach into the ground, pull out a magma ball and hurl it at the aimed spot (Magma Ball)
## E Specials (user, 2026-12-05):
##   Barrage a magic circle before you fires hits_or_projectiles icicles where you aim (Ice)
##   Clap    hits_or_projectiles bolts lock onto the nearest enemies ahead within range_m, each jumping on once (Storm)
##   Pillar  a stone pillar bursts up at the aimed spot, launching what's on it (Earth)
##   Waves   3 waves of sand roll forward over a 90 degree arc, knocking back (Sand)
## The looks are built in code; your models/own/fx/<ability_id>.tscn plays instead once you make it.
## The numbers are in combat_tuning.tres, group Spells.

const RAM := "res://models/own/mount_war_ram.glb"  # the Crush rams
const RAM_HOOF := Vector3(0.0, 0.0, -0.55)  # its hind hooves standing still (measured in Blender)
const RAM_REAR_DEG := 55.0  # how far it rears up (the user's photo, 2026-11-20)
static var STONE_SKIN := _stone_skin()  # solid and two-sided like the model's own material, so no see-through holes


static func _stone_skin() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = UltimateFx.STONE
	m.roughness = 0.9
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


var _cages := []  # Kaminari cages while they're on
const SNAKE_HEAD := "res://models/fx/ice_snake_head.glb"  # the user's model
var _snake := {}  # the Ice Snake while you ride it
var _demon := {}  # the Sand Demon while you're in it
var _waves := []  # Sand Special waves rolling out


func _runner() -> AbilityRunner:
	return get_parent() as AbilityRunner


## Casts `a` if its shape is one of these; false if it isn't. `at`: the aimed spot (ultimates).
func cast(a: Dictionary, player: Node, dir: Vector3, at: Vector3) -> bool:
	var t: CombatTuning = GameData.tuning
	dir = Vector3(dir.x, 0.0, dir.z).normalized() if Vector3(dir.x, 0.0, dir.z).length() > 0.01 else Vector3.FORWARD
	match GameData.text(a, "shape"):
		"Rings":
			_later(t.spell_release_delay, _rings.bind(a, player))
		"Strike":
			var spot: Vector3 = at if at != Vector3.INF else player.global_position + dir * GameData.num(a, "range_m", 4.0)
			if not _own(a):  # the mark on the ground while the blade comes down
				UltimateFx.circle("Lightning", spot + Vector3.UP * 0.06, Vector3.UP, GameData.num(a, "radius_m", 3.0) * 0.6, t.spell_release_delay + 0.3)
			_later(t.spell_release_delay, _strike_down.bind(a, player, spot))
		"Fan":
			_later(t.spell_release_delay, _fan.bind(a, player, dir))
		"Cage":
			_cage(a, player, at)
		"Slide":
			_slide(a, player, dir, at)
		"Magma":
			_magma(a, player, at if at != Vector3.INF else player.global_position + dir * GameData.num(a, "range_m", 15.0))
		"Snake":
			_snake_ride(a, player)
		"Demon":
			_demon_ride(a, player)
		"Crush":
			_crush(a, player, dir, at)
		"IceFan":
			_later(t.spell_release_delay, _ice_fan.bind(a, player, dir))
		"Fists":
			player.god_moves.start_fists()
		"Barrage":
			_barrage(a, player, dir)
		"Clap":
			_later(t.spell_release_delay, _clap.bind(a, player, dir))
		"Pillar":
			var spot: Vector3 = _runner()._erupt_spot(player, dir, at, GameData.num(a, "range_m", 14.0))
			player.god_moves._pillar(spot, GameData.num(a, "radius_m", 2.5), GameData.num(a, "base_damage", 30.0))
		"Waves":
			for i in 3:
				_later(t.spell_release_delay + i * 0.25, _wave.bind(a, player, dir))
		"Rocket":  # Rocket Jump (GodMoves, 2026-11-25)
			player.god_moves.rocket_jump(dir)
		_:
			return false
	return true


func _later(seconds: float, f: Callable) -> void:
	if seconds <= 0.0:
		f.call()
	else:
		var timer := Timer.new()  # a child, so it goes with us: a tree timer would call into a freed Spells
		timer.one_shot = true
		timer.wait_time = seconds
		timer.timeout.connect(f)
		timer.timeout.connect(timer.queue_free)
		add_child(timer)
		timer.start()


func _own(a: Dictionary) -> bool:
	return ElementFx.own_scene(GameData.text(a, "ability_id")) != null


func _alive(n: Node) -> bool:
	return is_instance_valid(n) and not n.is_dead()


## `a` with its damage times `k`.
func _scaled(a: Dictionary, k: float) -> Dictionary:
	var each := a.duplicate()
	each["base_damage"] = GameData.num(a, "base_damage") * k
	return each


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


# ---------------------------------------------------------------- Rings: Lava Ripple, Ring of Ice

func _rings(a: Dictionary, player: Node) -> void:
	if not _alive(player):
		return
	var t: CombatTuning = GameData.tuning
	var center: Vector3 = player.global_position
	var radius := GameData.num(a, "radius_m", 4.0)
	var element := GameData.text(a, "damage_type", "Fire")
	if not _own(a):
		ElementFx.area(element, center, 1.2)  # the slam
		UltimateFx.circle(element, center + Vector3.UP * 0.06, Vector3.UP, 1.5, 0.6)
		UltimateFx._cracks(center, Vector3.UP, radius * 0.6)
		for i in t.ripple_rings:  # each ring a little smaller, fainter and slower than the one before
			var col := Color(ElementFx.color(element), 0.85 - 0.2 * i)
			var r := radius * (1.0 - 0.12 * i)
			var time := r / t.ripple_speed * (1.0 + 0.5 * i)
			_later(t.ripple_ring_gap * i, func(): Vfx.ring(center, r, col, time))
		if element == "Ice":
			for k in 3:  # rings of icicles, one after another, out to the edge
				var r := radius * (k + 1) / 3.0
				_later(r / t.ripple_speed, _icicles.bind(center, r, 6 + 4 * k))
	Combat.shake(t.shake_explosion)
	HitStop.trigger(t.hitstop_light)
	for e in Combat.enemies_in_radius(center, radius):
		var d := _flat(e.global_position - center).length()
		_later(d / t.ripple_speed, _ring_hit.bind(a, player, e, center, lerpf(1.0, t.ripple_edge_strength, clampf(d / radius, 0.0, 1.0))))


## The rolling ring reaches `e`: it hits as hard as `k` of the spell; ice freezes it once it's thrown.
func _ring_hit(a: Dictionary, player: Node, e: Node, center: Vector3, k: float) -> void:
	if not _alive(player) or not _alive(e):
		return
	_runner()._strike(_scaled(a, k), player, e, center, k > 0.7)
	if GameData.text(a, "damage_type") == "Ice":
		_later(0.35, _freeze_one.bind(e, GameData.tuning.ice_ring_freeze))


func _freeze_one(e, seconds: float) -> void:  # untyped: it may be freed by now
	if _alive(e):
		e.freeze(seconds)


# ---------------------------------------------------------------- Magma: Fire Q

var _magma_balls := []  # in your hand or in the air
## The Fireball is the Pyrolux one (addons/pyrolux_fx, MIT; credits in its CREDITS.txt), in red and orange: the same
## ball in your hand, in the air and bursting. Nothing else is drawn for the spell (user, 2026-12-23).
const FIREBALL_FX := preload("res://addons/pyrolux_fx/presets/3d/fireball.tscn")
const FIREBALL_PALETTE := preload("res://addons/pyrolux_fx/palettes/fireball_red.tres")
const BURN_SHARE := 0.6  # how much of the blast's radius burns on


## A Fireball at `at`, hanging there until it's launched; null with no effects layer.
func _fireball(at: Vector3, amount := 1.0) -> PyroluxFireball3D:
	var root := Vfx._root()
	if root == null:
		return null
	var t: CombatTuning = GameData.tuning
	var ball: PyroluxFireball3D = FIREBALL_FX.instantiate()
	ball.autoplay = false
	ball.free_when_done = true
	ball.amount = amount
	ball.ball_radius = t.magma_ball_size
	ball.travel_range = t.magma_speed * 5.0  # never ends its own flight: the spell says where it bursts
	ball.palette = FIREBALL_PALETTE
	root.add_child(ball)
	ball.launch_direction(at, Vector3.DOWN, 0.01)  # as good as still, its flames streaming up
	return ball


## Draws the Fireball too faint to see for a moment, so the graphics card is ready and the first throw doesn't stutter.
func warm_up_fireball() -> void:
	var player := _runner().get_parent() as Node3D
	var ball := _fireball(player.global_position + Vector3.UP, 0.001) if player != null and player.is_inside_tree() else null
	if ball != null:
		get_tree().create_timer(0.5).timeout.connect(ball.queue_free)


## You reach down into the ground (user, 2026-11-20) and pull out a ball of magma, then hurl it at
## `spot`: it bursts there (the spell's damage over radius_m) and the ground burns.
func _magma(a: Dictionary, player: Node, spot: Vector3) -> void:
	var feet: Vector3 = player.global_position
	var ground: Vector3 = feet + player.facing * 0.7 + (player.facing as Vector3).cross(Vector3.UP) * 0.3
	_magma_balls.append({"a": a, "player": player, "spot": spot, "ball": _fireball(ground), "from": ground, "time": 0.0, "thrown": false, "at": Vector3.ZERO, "vel": Vector3.ZERO})


## Where the ball sits: in the model's right hand, or about there without a model.
func _hand(player: Node) -> Vector3:
	var f: Vector3 = player.facing
	var about: Vector3 = player.global_position + Vector3.UP * 1.7 + f.cross(Vector3.UP) * 0.35 - f * 0.2
	return player.visual.bone_position("handslot.r", about) if player.visual != null else about


func _update_magma(m: Dictionary, delta: float) -> void:
	var t: CombatTuning = GameData.tuning
	var player: Node = m.player
	m.time += delta
	var ball: PyroluxFireball3D = m.ball if is_instance_valid(m.ball) else null
	if not m.thrown:
		if not _alive(player) or player.state != Player.State.CAST:  # knocked out of it: the ball is gone
			if ball != null:
				ball.queue_free()
			_magma_balls.erase(m)
			return
		if ball != null:  # up out of the ground into your hand
			var up := clampf(m.time / t.magma_pull_time, 0.0, 1.0)
			ball._from = (m.from as Vector3).lerp(_hand(player), up * up)
		if m.time >= t.magma_pull_time + t.magma_hold_time:
			m.thrown = true
			m.time = 0.0
			var to: Vector3 = m.spot - player.global_position
			player._face_yaw(atan2(-to.x, -to.z))
			player.cast_again("Throw", t.magma_throw_windup, t.magma_throw_windup + 0.3)
		return
	if m.time < t.magma_throw_windup:  # drawn back for the throw
		var from: Vector3 = _hand(player) if _alive(player) else m.from
		m.from = from
		if ball != null:
			ball._from = from
		# Hurled hard and nearly flat (user, 2026-11-20), aimed just high enough that its slight drop lands it on the spot.
		var fly := from.distance_to(m.spot) / t.magma_speed
		var aim: Vector3 = m.spot + Vector3.UP * (0.5 * t.magma_drop * fly * fly)
		m.at = from
		m.vel = (aim - from).normalized() * t.magma_speed
		return
	if not m.has("flying"):  # it leaves your hand, on the same path as the hit test below
		m.flying = true
		if ball != null:
			ball.arc_gravity = t.magma_drop
			ball.launch_direction(m.at, m.vel, t.magma_speed)
	# It flies on until it touches something: an enemy, the ground or a wall, and bursts there.
	var at: Vector3 = m.at
	m.vel = (m.vel as Vector3) + Vector3.DOWN * t.magma_drop * delta
	var next: Vector3 = at + m.vel * delta
	var burst := Vector3.INF
	var hit := get_viewport().get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at, next, 0b001)) if is_inside_tree() else {}
	if not hit.is_empty():
		burst = hit.position
	for e in Combat.enemies_in_radius(next, t.magma_ball_size + 0.6) if hit.is_empty() else []:
		if e.global_position.y + e.aim_height() * 2.0 > next.y - t.magma_ball_size:  # under its head, not passing over it
			burst = next
			break
	m.at = next
	if burst != Vector3.INF or m.time > 4.0:
		_magma_balls.erase(m)
		var spot: Vector3 = burst if burst != Vector3.INF else next
		if ball != null:
			# On the wall or ground it hit, else the ground under the enemy it hit.
			var under := hit if not hit.is_empty() else get_viewport().get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(spot + Vector3.UP * 0.3, spot + Vector3.DOWN * 2.5, 0b001))
			if under.is_empty():  # high in the air: no scorch mark to hang there
				ball.set_layer_enabled(ball._scorch_mat, false)
			elif under.normal.y > 0.7:  # the scorch mark shows where the ground burns, and for how long
				ball.scorch_radius = GameData.num(m.a, "radius_m", 3.0) * BURN_SHARE
				ball.scorch_time = (t.ult_fire_ground_time + 1.0) * t.magma_burst_speed  # + 1 s to fade out
			ball.time_scale = t.magma_burst_speed  # only now: in flight it keeps time with the hit test
			ball._do_hit(under.position if not under.is_empty() else spot, under.normal if not under.is_empty() else Vector3.UP, ball.get_age())
		_magma_burst(m.a, player, spot)


func _magma_burst(a: Dictionary, player: Node, spot: Vector3) -> void:
	if not _alive(player):
		return
	var radius := GameData.num(a, "radius_m", 3.0)
	ElementFx.quiet = true  # only the Pyrolux burst is drawn; the damage and shake stay
	ElementFx.bare = true
	_runner()._blast_now(a, player, spot, radius)  # damage, the throw outward, shake, hit-stop (_blast would reset quiet)
	_runner()._burn_ground(a, player, spot, radius * BURN_SHARE)
	ElementFx.quiet = false
	ElementFx.bare = false


func holding_magma() -> bool:
	return not _magma_balls.is_empty()


## `n` icicles shoot up round a circle of radius `r`, leaning out; they stand, then shatter.
func _icicles(center: Vector3, r: float, n: int) -> void:
	var t: CombatTuning = GameData.tuning
	var col := Color(ElementFx.color("Ice"), 0.9)
	for i in n:
		var out := UltimateFx._around(i, n, r) + UltimateFx._in_disc(0.3)
		_icicle(center + out, t.icicle_height * randf_range(0.6, 1.1), out, col)


## One icicle `h` tall bursting up at `ground`, leaning `out`; it stands, then shatters.
func _icicle(ground: Vector3, h: float, out: Vector3, col: Color) -> void:
	var t: CombatTuning = GameData.tuning
	var c := CylinderMesh.new()
	c.top_radius = 0.0
	c.bottom_radius = h * 0.14
	c.height = h
	c.radial_segments = 5
	c.rings = 1
	var spike := Vfx._spawn(c, col, ground - Vector3.UP * h * 0.5)
	if spike == null:
		return
	var up := (Vector3.UP + _flat(out).normalized() * 0.4).normalized()
	spike.basis = Basis(Quaternion(Vector3.UP, up))
	var tw := spike.create_tween()
	tw.tween_property(spike, "global_position", ground + up * h * 0.5, 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(t.icicle_stay * randf_range(0.8, 1.2))
	tw.tween_callback(func(): ElementFx.hit("Ice", spike.global_position, 0.6))  # it shatters
	tw.tween_callback(spike.queue_free)


# ---------------------------------------------------------------- IceFan: Avalanche

## Strike the ground (user, 2026-12-05): rows of icicles burst up over 90 degrees ahead, big near you and
## smaller as they go, out to radius_m; what they hit is frozen once it's thrown.
func _ice_fan(a: Dictionary, player: Node, dir: Vector3) -> void:
	if not _alive(player):
		return
	var t: CombatTuning = GameData.tuning
	var feet: Vector3 = player.global_position
	var reach := GameData.num(a, "radius_m", 5.0)
	var half := deg_to_rad(45.0)
	if not _own(a):
		var col := Color(ElementFx.color("Ice"), 0.9)
		for k in 5:  # one row a metre
			var r := reach * (k + 1) / 5.0
			var h := t.icicle_height * lerpf(1.4, 0.5, k / 4.0)
			for i in 3 + k:
				var d := dir.rotated(Vector3.UP, lerpf(-half, half, float(i) / (2 + k)))
				_later(r / t.ripple_speed, _icicle.bind(feet + d * r, h, d, col))
	Combat.shake(t.shake_explosion)
	for e in Combat.enemies_in_radius(feet, reach):
		var to := _flat(e.global_position - feet)
		if to.length() < 0.5 or absf(dir.signed_angle_to(to.normalized(), Vector3.UP)) <= half:
			_later(to.length() / t.ripple_speed, _ring_hit.bind(a, player, e, feet, lerpf(1.0, t.ripple_edge_strength, clampf(to.length() / reach, 0.0, 1.0))))


# ---------------------------------------------------------------- Strike: Thunder Crash

func _strike_down(a: Dictionary, player: Node, spot: Vector3) -> void:
	if not _alive(player):
		return
	if not _own(a):
		var sky := spot + Vector3.UP * 18.0
		for i in 3:  # three bolts on top of each other make one thick one
			ElementFx.lightning(sky + UltimateFx._in_disc(0.6), spot)
		Vfx.burst(spot, 2.0, Color(1, 1, 1, 0.7), 0.12)  # the white flash
		UltimateFx._cracks(spot, Vector3.UP, GameData.num(a, "radius_m", 3.0))
	_runner()._blast(a, player, spot, GameData.num(a, "radius_m", 3.0))  # damage, the throw outward, shake, hit-stop


# ---------------------------------------------------------------- Fan: Bolt Fan

func _fan(a: Dictionary, player: Node, dir: Vector3) -> void:
	if not _alive(player):
		return
	var t: CombatTuning = GameData.tuning
	var feet: Vector3 = player.global_position
	var hand := feet + Vector3.UP * 1.3 + dir * 0.5
	var reach := GameData.num(a, "range_m", 8.0)
	var n := maxi(2, int(GameData.num(a, "hits_or_projectiles", 7)))
	var half := deg_to_rad(t.fan_arc_deg) * 0.5
	if not _own(a):
		for i in n:
			var d := dir.rotated(Vector3.UP, lerpf(-half, half, float(i) / (n - 1)))
			var end := feet + Vector3.UP * 0.8 + d * reach
			ElementFx.lightning(hand, end)
	for e in Combat.enemies_in_radius(feet, reach):
		var to := _flat(e.global_position - feet)
		if to.length() < 0.5 or absf(dir.signed_angle_to(to.normalized(), Vector3.UP)) <= half:
			_runner()._strike(a, player, e, feet, true)
	Combat.shake(t.shake_explosion)
	HitStop.trigger(t.hitstop_light)


# ---------------------------------------------------------------- E Specials (2026-12-05)

## Ice: a circle opens before you and icicles stream out of it where you aim, like a minigun.
func _barrage(a: Dictionary, player: Node, dir: Vector3) -> void:
	var n := maxi(1, int(GameData.num(a, "hits_or_projectiles", 20)))
	var from: Vector3 = player.global_position + Vector3.UP * 1.3 + dir * 0.8
	UltimateFx.circle("Ice", from, dir, 0.6, n * 0.075 + 0.3)
	for i in n:
		_later(i * 0.075, func():
			if not _alive(player):
				return
			var aim: Vector3 = (player.facing as Vector3).rotated(Vector3.UP, RunRng.randf_range(-0.05, 0.05))
			var info: DamageInfo = player.make_hit(GameData.num(a, "base_damage", 6.0), "Ice", "Magic", null, DamageInfo.Kind.ABILITY)
			_runner()._add_status(a, info)
			var shot := Projectile.fire(player.global_position + Vector3.UP * 1.3 + aim * 0.8, aim, 40.0, info, ElementFx.color("Ice"))
			if shot != null:
				shot.lifetime = GameData.num(a, "range_m", 25.0) / 40.0)


## Storm: bolts arc out to the nearest enemies in front (one each), then each jumps on to one more.
func _clap(a: Dictionary, player: Node, dir: Vector3) -> void:
	if not _alive(player):
		return
	var feet: Vector3 = player.global_position
	var chest := feet + Vector3.UP * 1.3 + dir * 0.5
	var reach := GameData.num(a, "range_m", 15.0)
	UltimateFx.circle("Lightning", chest, dir, 0.6, 0.5)
	var ahead: Array = Combat.enemies_in_radius(feet, reach).filter(func(e):
		var to := _flat(e.global_position - feet)
		return to.length() < 0.5 or absf(dir.signed_angle_to(to.normalized(), Vector3.UP)) <= deg_to_rad(30.0))
	ahead.sort_custom(func(x, y): return feet.distance_to(x.global_position) < feet.distance_to(y.global_position))
	var struck: Array = []
	for e in ahead.slice(0, int(GameData.num(a, "hits_or_projectiles", 5))):
		ElementFx.lightning(chest, e.global_position + Vector3.UP)
		_runner()._strike(a, player, e, feet)
		struck.append(e)
	for e in struck.duplicate():  # each jumps on once, at 60 %
		if not is_instance_valid(e):
			continue
		for n in Combat.enemies_in_radius(e.global_position, GameData.tuning.lightning_jump_radius):
			if not n in struck:
				struck.append(n)
				ElementFx.lightning(e.global_position + Vector3.UP, n.global_position + Vector3.UP)
				_runner()._strike(_scaled(a, 0.6), player, n, e.global_position)
				break
	if ahead.is_empty():  # nothing to lock on: the bolts fan out ahead
		_fan(a, player, dir)


## Sand: one wave rolling out over a 90 degree arc ahead at sand_wave_speed m/s, range_m long; each
## enemy in the arc is hit once, when the front reaches it (sand overhaul, user 2026-12-05).
func _wave(a: Dictionary, player: Node, dir: Vector3) -> void:
	if _alive(player):
		_waves.append({"a": a, "player": player, "feet": player.global_position, "dir": dir, "d": 0.0, "drawn": 0.0, "struck": []})


func _update_wave(w: Dictionary, delta: float) -> void:
	var reach := GameData.num(w.a, "range_m", 10.0)
	w.d = minf(w.d + GameData.tuning.sand_wave_speed * delta, reach)
	var feet: Vector3 = w.feet
	var dir: Vector3 = w.dir
	if w.d - w.drawn >= 1.5 or w.d >= reach:  # a low wall of dust along the front, blown outward
		w.drawn = w.d
		for k in 5:
			var out := dir.rotated(Vector3.UP, deg_to_rad(-40.0 + 20.0 * k))
			ElementFx.dust(feet + out * w.d, 0.8 + w.d * 0.08, out)
	if _alive(w.player):
		for e in Combat.enemies_in_radius(feet, w.d):
			var to := _flat(e.global_position - feet)
			if not e in w.struck and (to.length() < 0.5 or absf(dir.signed_angle_to(to.normalized(), Vector3.UP)) <= deg_to_rad(45.0)):
				w.struck.append(e)
				_runner()._strike(w.a, w.player, e, feet)
	if w.d >= reach:
		_waves.erase(w)


# ---------------------------------------------------------------- Demon: Sand Demon

## A sand tornado rises under you (user, 2026-12-05). For sand_demon_time s you walk it where you like
## (WASD, no swings): it pulls in and flings those within radius_m, and a spectral sand crocodile head
## over you lunges at the nearest enemy every sand_demon_snap s and bites (sand overhaul step 7).
## The tornado is a funnel of dust; your models/own/fx/sand_crocodile.tscn replaces the code's head
## (its jaw opens if it has a node called Jaw).
## shortcut: you move at your walking speed.
func _demon_ride(a: Dictionary, player: Node) -> void:
	if not _demon.is_empty():  # cast again mid-ride: the old demon goes first
		for n in [_demon.node, _demon.head]:
			if is_instance_valid(n):
				n.queue_free()
		_demon = {}
	var t: CombatTuning = GameData.tuning
	var root := Vfx._root()
	if root == null:
		return
	var node := Node3D.new()
	root.add_child(node)
	var r := GameData.num(a, "radius_m", 4.0)
	var shell := CylinderMesh.new()  # faint, so the funnel still reads from far away
	shell.top_radius = r
	shell.bottom_radius = 0.6
	shell.height = 6.0
	shell.radial_segments = 12
	var m := MeshInstance3D.new()
	m.mesh = shell
	m.material_override = Vfx.material(Color(0.88, 0.74, 0.46, 0.18))
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = Vector3.UP * 3.0
	node.add_child(m)
	var funnel := ElementFx._particles("Sand", ElementFx.PUFFS_MAX, 1.3)  # dust spiralling up, widening
	funnel.local_coords = true
	funnel.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	funnel.emission_ring_axis = Vector3.UP
	funnel.emission_ring_radius = 0.6
	funnel.emission_ring_inner_radius = 0.3
	funnel.emission_ring_height = 0.2
	funnel.direction = Vector3.UP
	funnel.spread = 8.0
	funnel.initial_velocity_min = 4.0
	funnel.initial_velocity_max = 5.0
	funnel.gravity = Vector3.ZERO
	funnel.radial_accel_min = r * 0.8
	funnel.radial_accel_max = r * 1.2
	funnel.tangential_accel_min = 10.0
	funnel.tangential_accel_max = 16.0
	node.add_child(funnel)
	var base := ElementFx._particles("Sand", 16, 0.7)  # a dense dark band at the foot, kicking up grains
	base.local_coords = true
	base.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	base.emission_sphere_radius = 1.2
	base.direction = Vector3.UP
	base.spread = 70.0
	base.initial_velocity_max = 2.0
	base.tangential_accel_min = 6.0
	base.tangential_accel_max = 9.0
	base.color_ramp = base.color_ramp.duplicate()
	base.color_ramp.set_color(0, ElementFx.STYLES.Sand[1])
	base.add_child(ElementFx._grains(base))
	node.add_child(base)
	var head := _croc_head()
	root.add_child(head)
	_demon = {"a": a, "player": player, "left": t.sand_demon_time, "tick": 0.0, "snap": t.sand_demon_snap, "node": node, "head": head, "lunging": false}


## The spectral sand crocodile head: yours if you made one, else a snout and a jaw hinged at the back.
func _croc_head() -> Node3D:
	var own := ElementFx.own_scene("sand_crocodile")
	if own != null:
		return own.instantiate()
	var head := Node3D.new()
	var mat := Vfx.material(Color(0.9, 0.78, 0.5, 0.65))
	var snout := MeshInstance3D.new()
	var top := BoxMesh.new()
	top.size = Vector3(1.0, 0.55, 2.4)
	snout.mesh = top
	snout.material_override = mat
	head.add_child(snout)
	var jaw := Node3D.new()  # the hinge, at the back of the head
	jaw.name = "Jaw"
	jaw.position = Vector3(0, -0.35, 1.1)
	head.add_child(jaw)
	var lower := MeshInstance3D.new()
	var low := BoxMesh.new()
	low.size = Vector3(0.9, 0.25, 2.2)
	lower.mesh = low
	lower.material_override = mat
	lower.position = Vector3(0, 0, -1.1)
	jaw.add_child(lower)
	var haze := ElementFx.aura("Sand", 0.6)  # dust trailing off it
	haze.position = Vector3.ZERO
	head.add_child(haze)
	return head


func in_demon() -> bool:
	return not _demon.is_empty()


func _update_demon(delta: float) -> void:
	var t: CombatTuning = GameData.tuning
	var d := _demon
	var player: Node = d.player
	var feet: Vector3 = player.global_position if _alive(player) else (d.node as Node3D).global_position
	d.left -= delta
	if d.left <= 0.0 or not _alive(player):  # it collapses into a ring of dust
		var r := GameData.num(d.a, "radius_m", 4.0)
		for k in 8:
			var out := Vector3.FORWARD.rotated(Vector3.UP, TAU * k / 8.0)
			ElementFx.dust(feet + out * r * 0.6, 1.2, out)
		for n in [d.node, d.head]:
			if is_instance_valid(n):
				n.queue_free()
		_demon = {}
		return
	d.node.global_position = feet
	d.node.rotation.y += delta * 9.0
	var head: Node3D = d.head
	if not d.lunging:
		head.global_position = feet + Vector3.UP * 7.0
	d.tick -= delta
	if d.tick <= 0.0:  # in it: pulled in, spun round and flung out upward
		d.tick = t.sand_demon_tick
		for e in Combat.enemies_in_radius(feet, GameData.num(d.a, "radius_m", 4.0)):
			ElementFx.dust(e.global_position, 0.6)
			_runner()._strike(d.a, player, e, feet + Vector3(RunRng.randf_range(-1, 1), -2.0, RunRng.randf_range(-1, 1)), true)
	d.snap -= delta
	if d.snap <= 0.0 and not d.lunging:  # the crocodile head lunges at the nearest
		d.snap = t.sand_demon_snap
		var near: Array = Combat.enemies_in_radius(feet, 10.0)
		near.sort_custom(func(x, y): return feet.distance_to(x.global_position) < feet.distance_to(y.global_position))
		if not near.is_empty():
			_lunge(d, near[0])


## The head flies at `e` with its jaw open, snaps shut on it (the bite) and flies back.
func _lunge(d: Dictionary, e: Node3D) -> void:
	var head: Node3D = d.head
	var jaw := head.find_child("Jaw", true, false) as Node3D
	var half := GameData.tuning.sand_demon_bite_lunge * 0.5
	var at := e.global_position + Vector3.UP
	d.lunging = true
	if _flat(at - head.global_position).length() > 0.1:  # straight below: look_at can't turn to it
		head.look_at(at, Vector3.UP)
	var tw := head.create_tween()
	tw.tween_property(head, "global_position", at, half)
	if jaw != null:
		tw.parallel().tween_property(jaw, "rotation:x", GameData.tuning.sand_jaw_open, half)
		tw.tween_property(jaw, "rotation:x", 0.0, GameData.tuning.sand_jaw_snap)
	tw.tween_callback(_bite.bind(d.a, d.player, e))
	tw.tween_property(head, "global_position", head.global_position, half)
	tw.tween_callback(func(): d.lunging = false)


func _bite(a: Dictionary, player: Node, e: Node3D) -> void:
	if not is_instance_valid(e) or not _alive(player):
		return
	ElementFx.dust(e.global_position + Vector3.UP, 0.8)
	_runner()._strike(_scaled(a, GameData.tuning.sand_demon_bite / maxf(GameData.num(a, "base_damage", 8.0), 1.0)), player, e, player.global_position)


# ---------------------------------------------------------------- Cage: Kaminari

const HAWK := "res://models/gen/beast_hawk.glb"
const HAWK_WINGSPAN := 4.11  ## m across beast_hawk.glb's wings at scale 1
const CAGE_HOLD := preload("res://scripts/player/cage_hold.gd")

var _placing := {}  ## Kaminari's pillars placed so far, before its bolts start


## Press R once (user, 2026-11-20): you fly cage_lift_height up and have cage_place_time s to place
## cage_pillars pillars where you aim, one per click (Player._update_pillar_aim). Time's up: the rest
## stand at random round the ones you placed, and the bolts start.
func begin_placing(a: Dictionary, player: Node) -> void:
	if not _placing.is_empty():
		return
	var t: CombatTuning = GameData.tuning
	var feet: Vector3 = player.global_position
	_placing = {"a": a, "player": player, "pillars": [], "glows": [], "left": t.cage_place_time,
		"feet": feet, "lift": feet.y + t.cage_lift_height}
	_hover(_placing.lift, 0.2)  # _update_placing renews it each frame, so it ends with the placing


func placing() -> bool:
	return not _placing.is_empty()


## A pillar where you clicked. True while more are to come; false for the last, which casts the
## ultimate (_cage puts it there and starts the bolts).
func place_pillar(at: Vector3) -> bool:
	if _placing.is_empty() or _placing.pillars.size() + 1 >= GameData.tuning.cage_pillars:
		return false
	_add_pillar(_placing, at)
	return true


func pillars_placed() -> int:
	return _placing.get("pillars", []).size()


## Holds you `y` high for `seconds` more (Player._move).
func _hover(y: float, seconds: float) -> void:
	var r := _runner()
	r.hover_y = y
	r._hover_left = maxf(r._hover_left, seconds)


## A pillar at `p` in `holder`: struck down from the sky, a large lightning bolt standing there till
## it ends (user, 2026-11-20): your bolt pictures, cage_pillar_height tall, flickering through them.
func _add_pillar(holder: Dictionary, p: Vector3) -> void:
	holder.pillars.append(p)
	if _own(holder.a):
		return
	var t: CombatTuning = GameData.tuning
	var frames := ElementFx.bolt_frames()
	var root := Vfx._root()
	if not frames.is_empty() and root != null:
		var quad := QuadMesh.new()
		quad.size = Vector2(t.cage_pillar_width, t.cage_pillar_height)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y  # upright, turned to the camera
		mat.albedo_color = Color(0.85, 0.92, 1.0)
		mat.albedo_texture = frames[0]
		var bolt := MeshInstance3D.new()
		bolt.mesh = quad
		bolt.material_override = mat
		bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(bolt)
		bolt.global_position = p + Vector3.UP * t.cage_pillar_height * 0.5
		var tw := bolt.create_tween().set_loops()
		tw.tween_callback(func() -> void: mat.albedo_texture = frames[randi() % frames.size()])
		tw.tween_interval(t.cage_pillar_frame)
		holder.glows.append(bolt)
	else:
		var col := CylinderMesh.new()
		col.top_radius = 0.18
		col.bottom_radius = 0.18
		col.height = 14.0
		col.radial_segments = 6
		var glow := Vfx._spawn(col, Color(ElementFx.color("Lightning"), 0.75), p + Vector3.UP * 7.0)
		if glow != null:
			holder.glows.append(glow)
	ElementFx.lightning(p + Vector3.UP * 18.0, p)
	Combat.shake(t.shake_light)


## The last pillar goes at `spot` and the bolts start. Cast without placing (scripted), the pillars
## stand round the spot, radius_m out.
func _cage(a: Dictionary, player: Node, spot: Vector3) -> void:
	var t: CombatTuning = GameData.tuning
	var held: Dictionary = _placing if not _placing.is_empty() else {"a": a, "player": player, "pillars": [], "glows": []}
	_placing = {}
	if held.pillars.is_empty() and not held.has("lift"):
		for i in t.cage_pillars:
			_add_pillar(held, spot + UltimateFx._around(i, t.cage_pillars, GameData.num(a, "radius_m", 6.0)))
	else:
		_add_pillar(held, spot)
		_fill_round(held)
	_start_cage(a, player, held.pillars, held.glows, held.get("lift", INF))


## The pillars not placed stand at random round a circle radius_m out from the middle of the
## placed ones (from where you rose if none).
func _fill_round(held: Dictionary) -> void:
	var t: CombatTuning = GameData.tuning
	var player: Node = held.player
	var mid: Vector3 = held.feet
	if not held.pillars.is_empty():
		mid = Vector3.ZERO
		for p: Vector3 in held.pillars:
			mid += p
		mid /= held.pillars.size()
	var radius := GameData.num(held.a, "radius_m", 4.0)
	while held.pillars.size() < t.cage_pillars:
		var p := mid + Vector3.FORWARD.rotated(Vector3.UP, RunRng.randf_range(0.0, TAU)) * radius * RunRng.randf_range(0.7, 1.2)
		var ground: float = player.floor_below(p.x, p.z, mid.y + 30.0) if _alive(player) and player.has_method("floor_below") else -INF
		p.y = ground if ground != -INF else mid.y
		_add_pillar(held, p)


## While you place them you stay up; once cage_place_time runs out, the rest are placed for you and
## the bolts start (the ultimate's cooldown with them).
func _update_placing(delta: float) -> void:
	var player: Node = _placing.player
	var broke: bool = _alive(player) and _placing.left <= delta and not player.no_stamina and player.stamina < GameData.tuning.ultimate_stamina
	if not _alive(player) or broke:  # gone, or too tired by the time it would fire: nothing is placed or paid
		for g in _placing.glows:
			if is_instance_valid(g):
				g.queue_free()
		_placing = {}
		return
	_placing.left -= delta
	_hover(_placing.lift, 0.2)
	if _placing.left > 0.0:
		return
	var held := _placing
	_placing = {}
	_fill_round(held)
	var r := _runner()
	r.remaining["Ultimate"] = r.cooldown_of("Ultimate", player)
	player.spend_stamina(GameData.tuning.ultimate_stamina)  # paid like a cast with the last click
	_start_cage(held.a, player, held.pillars, held.glows, held.lift)


## Bolts bounce between `pillars` for cage_time, each carried by a lightning hawk; who stands
## inside them when it starts is caught there, struck again and again; you float above.
func _start_cage(a: Dictionary, player: Node, pillars: Array, glows: Array, lift := INF) -> void:
	var t: CombatTuning = GameData.tuning
	var spot := Vector3.ZERO
	for p: Vector3 in pillars:
		spot += p
	spot /= maxf(pillars.size(), 1)
	var radius := 0.0  # inside: within the pillars' average distance from their middle
	for p: Vector3 in pillars:
		radius += _flat(p - spot).length() / pillars.size()
	radius = maxf(radius, 1.5)
	var hold := CAGE_HOLD.new()
	add_child(hold)
	hold.global_position = spot
	var c := {"a": a, "player": player, "spot": spot, "radius": radius, "pillars": pillars, "glows": glows,
		"left": t.cage_time, "flicker": 0.0, "bolts": [], "struck": {}, "own": _own(a), "trapped": [], "hold": hold, "fly": {}}
	for e in Combat.enemies_in_radius(spot, radius):
		_catch(c, e)
	# Your bolt, thrown from your hand to the first pillar, and the rest of the cage_max_bolts
	# already bouncing off the pillars (user, 2026-11-20: three hawks in all).
	var hand: Vector3 = player.global_position + Vector3.UP * 1.3 if _alive(player) else pillars[0]
	_add_bolt(c, hand, 0, t.cage_bolt_speed)
	for i in t.cage_max_bolts - 1:
		var from: int = i % pillars.size()
		_add_bolt(c, pillars[from] + Vector3.UP * _bolt_height(), _other_pillar(c, from), t.cage_bolt_speed)
	_cages.append(c)
	Combat.shake(t.shake_heavy)
	if _alive(player):  # you stay cage_lift_height up (already up, if you placed them), then fall cage_fall_delay s after the last pillar
		_hover(lift if lift != INF else player.global_position.y + t.cage_lift_height, t.cage_fall_delay)


## A bolt flying from `from` to pillar `to` at `speed`, carried by a lightning hawk (user,
## 2026-11-20): beast_hawk.glb in lightning colour, beating its wings (BeastModel).
func _add_bolt(c: Dictionary, from: Vector3, to: int, speed: float) -> void:
	var t: CombatTuning = GameData.tuning
	var hawk: BeastModel = null
	var root := Vfx._root()
	if not c.own and root != null:
		hawk = BeastModel.new()
		root.add_child(hawk)
		if hawk.setup_beast(HAWK, t.cage_hawk_size / HAWK_WINGSPAN):
			hawk.play("Running_A")
			var mat := StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color = ElementFx.color("Lightning").lightened(0.4)
			for m: MeshInstance3D in hawk.find_children("*", "MeshInstance3D", true, false):
				m.material_override = mat
			var sparks := ElementFx.trail("Lightning")
			if sparks != null:
				hawk.add_child(sparks)
				sparks.emitting = true
			hawk.global_position = from
		else:
			hawk.queue_free()
			hawk = null
	c.bolts.append({"from": from, "to": to, "h": _bolt_height(), "f": 0.0, "speed": speed, "hawk": hawk})


## How high up its next pillar a bolt flies to (user, 2026-11-20: they climb and dive, not only level).
func _bolt_height() -> float:
	return RunRng.randf_range(1.0, GameData.tuning.cage_bolt_top)


## Where bolt `b` is headed: its pillar, b.h up.
func _bolt_target(c: Dictionary, b: Dictionary) -> Vector3:
	return c.pillars[b.to] + Vector3.UP * float(b.h)


## Caught (user, 2026-11-20): it's held in the cage and flung off at cage_fling_speed, bouncing
## round inside till it ends (_hold_trapped moves it).
func _catch(c: Dictionary, e: Node) -> void:
	if not _alive(e) or c.trapped.has(e) or not e.has_method("grab_by") or e.held_by != null:
		return
	e.grab_by(c.hold)
	c.trapped.append(e)
	c.hold.spots[e] = e.global_position + Vector3.UP * 0.5
	_fling(c, e)


## Sent off in a new direction, always partly upward, at cage_fling_speed.
func _fling(c: Dictionary, e: Node) -> void:
	var way := Vector3(RunRng.randf_range(-1.0, 1.0), RunRng.randf_range(0.3, 1.0), RunRng.randf_range(-1.0, 1.0)).normalized()
	c.fly[e] = way * GameData.tuning.cage_fling_speed


## A pillar other than `i`, picked at random.
func _other_pillar(c: Dictionary, i: int) -> int:
	var n: int = c.pillars.size()
	return (i + RunRng.randi_range(1, n - 1)) % n


func _physics_process(delta: float) -> void:
	if not _placing.is_empty():
		_update_placing(delta)
	for c: Dictionary in _cages.duplicate():
		_update_cage(c, delta)
	for m: Dictionary in _magma_balls.duplicate():
		_update_magma(m, delta)
	if not _snake.is_empty():
		_update_snake(delta)
	if not _demon.is_empty():
		_update_demon(delta)
	for w: Dictionary in _waves.duplicate():
		_update_wave(w, delta)


func _update_cage(c: Dictionary, delta: float) -> void:
	var t: CombatTuning = GameData.tuning
	var player: Node = c.player
	c.left -= delta
	if c.left <= 0.0 or not _alive(player):
		_end_cage(c)
		return
	_hold_trapped(c, delta)
	c.flicker -= delta
	if c.flicker <= 0.0 and not c.own:  # the pillars crackle
		c.flicker = 0.15
		var p: Vector3 = c.pillars[randi() % c.pillars.size()]  # visual only: the global random
		ElementFx.bolt_arc(p + Vector3.UP * 14.0, p)
	for b: Dictionary in c.bolts:
		var target := _bolt_target(c, b)
		var length := maxf(0.5, (b.from as Vector3).distance_to(target))
		b.f += b.speed * delta / length
		var at: Vector3 = (b.from as Vector3).lerp(target, minf(b.f, 1.0))
		if is_instance_valid(b.hawk):
			b.hawk.global_position = at
		for e in Combat.enemies_in_radius(at, 1.3):  # what it passes is caught and flung (a caught one: flung again)
			if Combat.time - float(c.struck.get(e, -99.0)) >= t.cage_rehit:
				c.struck[e] = Combat.time
				if c.trapped.has(e):
					_shock(c, e)
					_fling(c, e)
				else:
					_catch(c, e)
					_runner()._strike(c.a, player, e, at, true)
		if b.f >= 1.0:  # it bounces off the pillar, faster (the cage starts with all cage_max_bolts)
			var from: int = b.to
			b.from = target
			b.to = _other_pillar(c, from)
			b.h = _bolt_height()
			b.f = 0.0
			b.speed *= t.cage_speedup
			if not c.own:
				ElementFx.lightning(target, _bolt_target(c, b))
		if is_instance_valid(b.hawk):  # faced after the bounce, so it turns at the pillar, not a frame late
			var way: Vector3 = _bolt_target(c, b) - b.hawk.global_position
			if way.length() > 0.01 and absf(way.normalized().y) < 0.99:
				b.hawk.look_at(b.hawk.global_position + way, Vector3.UP)


## The caught ones fly round inside, bouncing off the pillars' bounds, the ground and cage_bolt_top,
## struck every cage_rehit s whether a bolt passes or not, never thrown out.
func _hold_trapped(c: Dictionary, delta: float) -> void:
	var t: CombatTuning = GameData.tuning
	var spot: Vector3 = c.spot
	var inside: float = maxf(c.radius - 0.8, 0.5)
	var spots: Dictionary = c.hold.spots
	for e in c.trapped.duplicate():
		if not is_instance_valid(e) or e.is_dead():
			c.trapped.erase(e)
			spots.erase(e)
			continue
		var v: Vector3 = c.fly[e]
		var p: Vector3 = spots[e] + v * delta
		var out := _flat(p - spot)
		if out.length() > inside:  # off the edge: back in, bounced
			var n := out.normalized()
			p = Vector3(spot.x, p.y, spot.z) + n * inside
			if v.dot(n) > 0.0:
				v -= 2.0 * v.dot(n) * n
		if p.y < spot.y:
			p.y = spot.y
			v.y = absf(v.y)
		elif p.y > spot.y + t.cage_bolt_top:
			p.y = spot.y + t.cage_bolt_top
			v.y = -absf(v.y)
		spots[e] = p
		c.fly[e] = v
		if Combat.time - float(c.struck.get(e, -99.0)) >= t.cage_rehit:
			c.struck[e] = Combat.time
			_shock(c, e)
			if not c.own:
				var pillar: Vector3 = c.pillars[randi() % c.pillars.size()] + Vector3.UP * 1.2
				ElementFx.lightning(pillar, e.global_position + Vector3.UP)


## A caught one is struck where it stands: cage_trap_damage of the spell, no throw.
func _shock(c: Dictionary, e: Node) -> void:
	var player: Node = c.player
	var info: DamageInfo = player.make_hit(GameData.num(c.a, "base_damage") * GameData.tuning.cage_trap_damage, "Lightning", "Magic", e, DamageInfo.Kind.ABILITY)
	info.no_launch = true
	info.knockback = 0.0
	_runner()._add_status(c.a, info)
	Combat.deal(e, info)


## The pillars collapse in one big burst.
func _end_cage(c: Dictionary) -> void:
	_cages.erase(c)
	for e in c.trapped:  # let go, so the burst can throw them
		if is_instance_valid(e) and e.held_by == c.hold:
			e.release_grab()
	c.hold.queue_free()
	for b: Dictionary in c.bolts:
		if is_instance_valid(b.hawk):
			b.hawk.queue_free()
	for g in c.glows:
		if is_instance_valid(g):
			g.queue_free()
	if _alive(c.player):
		ElementFx.quiet = c.own
		_runner()._blast(c.a, c.player, c.spot, c.radius)
		ElementFx.quiet = false


func caging() -> bool:
	return not _cages.is_empty()


# ---------------------------------------------------------------- Slide: Ice Slide

func _slide(a: Dictionary, player: Node, dir: Vector3, at := Vector3.INF) -> void:
	var t: CombatTuning = GameData.tuning
	var r := _runner()
	r.leaping += 1
	var start: Vector3 = player.global_position
	var goal := at if at != Vector3.INF else start + dir * GameData.num(a, "range_m", 9.0)
	var trail := {"last": start}
	_ice_patch(a, player, start)
	var tw := create_tween()
	tw.tween_method(_slide_step.bind(a, player, start, goal, trail), 0.0, 1.0, t.slide_time)
	tw.tween_callback(func(): r.leaping = maxi(r.leaping - 1, 0))


## One step of the slide; a patch of ice every 1.5 m.
func _slide_step(f: float, a: Dictionary, player: Node, start: Vector3, goal: Vector3, trail: Dictionary) -> void:
	_runner()._leap_step(f, player, start, goal, 0.0)
	if _alive(player) and _flat(player.global_position - trail.last).length() >= 1.5:
		trail.last = player.global_position
		_ice_patch(a, player, trail.last)


## A patch of the ice trail at `p`: it slows (Ice) and nicks whoever stands on it, then melts.
func _ice_patch(a: Dictionary, player: Node, p: Vector3) -> void:
	if not _alive(player):
		return
	var t: CombatTuning = GameData.tuning
	var chill := DamageInfo.make(player._boosted(GameData.num(a, "base_damage", 1.0), "Ice", "Magic", null), "Ice", DamageInfo.Kind.STATUS, player).with_status("ice")
	var col := Color(0.75, 0.93, 1.0) if not _own(a) else Color(0, 0, 0, 0)
	Hazard.spawn(p, GameData.num(a, "radius_m", 1.5), t.ice_trail_time, 0.5, chill, col)
	if not _own(a):
		ElementFx.hit("Ice", p + Vector3.UP * 0.3, 0.5)  # frost mist puffing behind


# ---------------------------------------------------------------- Snake: Ice Snake

## A giant ice snake rises out of the ground under you (user, 2026-11-20). You ride it for
## ice_snake_time s; it never stops and flies where you look (Player._move); a click breathes
## icicles (snake_breath). Its body freezes what it touches; what that touch kills shatters.
func _snake_ride(a: Dictionary, player: Node) -> void:
	if not _snake.is_empty():  # cast again mid-ride: the old snake breaks up first
		_end_snake()
	var t: CombatTuning = GameData.tuning
	var feet: Vector3 = player.global_position
	var gap := t.ice_snake_size * 0.45  # meters between pieces: they overlap into one smooth body
	var trail: Array[Vector3] = []
	for i in t.ice_snake_segments:  # standing straight down into the ground: it pours up out of it
		trail.append(feet - Vector3.UP * gap * (t.ice_snake_segments - i))
	_snake = {"a": a, "player": player, "left": t.ice_snake_time, "ground": feet.y, "trail": trail,
		"gap": gap, "touched": {}, "node": null, "pieces": [] as Array[Node3D], "breath_at": 0}
	_sit(player, true)
	var root := Vfx._root()
	if not _own(a) and root != null:
		var node := Node3D.new()
		root.add_child(node)
		_snake.node = node
		_snake.pieces = _snake_body(node, t.ice_snake_segments, t.ice_snake_size)
		UltimateFx._cracks(feet, Vector3.UP, 3.0)
		ElementFx.area("Ice", feet, 3.0)
	Combat.shake(t.shake_heavy)


## The snake (user, 2026-11-21): their head model (models/fx/ice_snake_head.glb) and a body of ice
## tube thinning to the tail, all in the ice snake skin. Hidden until they're out of the ground.
func _snake_body(parent: Node3D, n: int, size: float) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var ice: Material = load("res://materials/ice_snake_skin.tres")  # scales, frost rims, pale belly
	var body := MeshInstance3D.new()  # one smooth tube through every piece, rebuilt each frame (_snake_tube)
	body.mesh = ImmediateMesh.new()
	body.material_override = ice
	body.top_level = true
	parent.add_child(body)
	_snake.tube = body
	var head_scene: PackedScene = load(SNAKE_HEAD)
	for i in n:
		var piece := Node3D.new()
		var k := float(i) / maxi(n - 1, 1)  # 0 at the head, 1 at the tail
		if i == 0 and head_scene != null:
			var holder := Node3D.new()  # the model is 4.3 m long off its origin, snout toward +Z
			holder.rotation.y = PI
			holder.scale = Vector3.ONE * 0.46
			piece.add_child(holder)
			var model := head_scene.instantiate() as Node3D
			model.position = -Vector3(-0.68, 2.72, -0.65)  # its middle onto the piece's
			holder.add_child(model)
			for m in model.find_children("*", "MeshInstance3D", true, false):
				(m as MeshInstance3D).material_override = ice  # the same material as the body (user, 2026-11-21)
		piece.scale = Vector3.ONE * size * (1.0 if i == 0 else lerpf(0.8, 0.15, k))
		piece.visible = false
		parent.add_child(piece)
		out.append(piece)
	return out


## The point `dist` meters back from `head` along the path it left (`trail`, oldest first).
func _along_trail(head: Vector3, trail: Array[Vector3], dist: float) -> Vector3:
	var at := head
	for j in range(trail.size() - 1, -1, -1):
		var step := at.distance_to(trail[j])
		if step >= dist:
			return at.lerp(trail[j], dist / maxf(step, 0.001))
		dist -= step
		at = trail[j]
	return at - Vector3.UP * dist  # past the tail end: on down into the ground it rose from


## The body: rings round each spot, each as wide as its piece, stitched into one mesh.
func _snake_tube(spots: Array[Vector3], pieces: Array[Node3D]) -> void:
	var body: MeshInstance3D = _snake.get("tube")
	if body == null or not is_instance_valid(body):
		return
	const SIDES := 14
	var im := body.mesh as ImmediateMesh
	im.clear_surfaces()
	var rings: Array = []
	for i in spots.size():
		var f: Vector3 = (spots[maxi(i - 1, 0)] - spots[mini(i + 1, spots.size() - 1)]).normalized()
		if f.length() < 0.5:
			f = Vector3.FORWARD
		var right := f.cross(Vector3.UP).normalized() if absf(f.y) < 0.99 else Vector3.RIGHT
		var up := right.cross(f).normalized()
		var along := float(i) / maxi(spots.size() - 1, 1)  # 0 head, 1 tail
		# A slim neck, a fat middle a third of the way down, a thin tail (user, 2026-11-21).
		var r := GameData.tuning.ice_snake_size * (lerpf(0.28, 0.62, smoothstep(0.0, 0.3, along)) if along < 0.3 else lerpf(0.62, 0.08, smoothstep(0.3, 1.0, along)))
		var ring: Array[Vector3] = []
		for k in SIDES + 1:
			var a := TAU * k / SIDES
			ring.append(up * cos(a) + right * sin(a))  # the outward normal; the point is spot + normal * r
		rings.append([spots[i], r, ring])
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rings.size() - 1:
		var A: Array = rings[i]
		var B: Array = rings[i + 1]
		for k in SIDES:
			var quad := [[A, k, 0.0], [B, k, 1.0], [A, k + 1, 0.0], [A, k + 1, 0.0], [B, k, 1.0], [B, k + 1, 1.0]]
			for q in quad:
				var R: Array = q[0]
				var n: Vector3 = R[2][q[1]]
				im.surface_set_normal(n)
				im.surface_set_uv(Vector2(float(q[1]) / SIDES, (i + q[2]) / 6.0))
				im.surface_add_vertex(R[0] + n * R[1])
	im.surface_end()


func riding() -> bool:
	return not _snake.is_empty()


## The lowest and highest the rider can fly.
func ride_floor() -> float:
	return _snake.ground + GameData.tuning.ice_snake_height


func ride_ceiling() -> float:
	return _snake.ground + GameData.tuning.ice_snake_max_height


## Where the snake's head is and which way it looks.
func _snake_head(player: Node) -> Array:
	var v: Vector3 = player.velocity
	var ahead: Vector3 = v.normalized() if v.length() > 0.5 else player.facing
	# Right under you: you sit on top of its head (user, 2026-11-21).
	return [player.global_position - Vector3.UP * GameData.tuning.ice_snake_size * 0.2, ahead]


func _update_snake(delta: float) -> void:
	var t: CombatTuning = GameData.tuning
	var player: Node = _snake.player
	_snake.left -= delta
	if _snake.left <= 0.0 or not _alive(player):
		_end_snake()
		return
	var hd := _snake_head(player)
	var head: Vector3 = hd[0]
	var trail: Array[Vector3] = _snake.trail
	if head.distance_to(trail[-1]) >= _snake.gap:
		trail.append(head)
		if trail.size() > t.ice_snake_segments:
			trail.pop_front()
	var pieces: Array[Node3D] = _snake.pieces
	var spots: Array[Vector3] = []  # the head where you're going, the body down the way you came
	for i in pieces.size():
		var here: Vector3 = _along_trail(head, trail, i * _snake.gap)  # glides along the head's path, no jumps
		var toward: Vector3 = hd[1] if i == 0 else _along_trail(head, trail, (i - 1) * _snake.gap) - here
		var side := toward.cross(Vector3.UP)
		if i > 1 and side.length() > 0.001:  # a wide slow S-wave down the body, still at the neck; only the look, not the speed
			here += side.normalized() * sin(Time.get_ticks_msec() * 0.004 - i * 0.35) * minf(i * 0.15, 1.5) * t.ice_snake_size
		spots.append(here)
	for i in pieces.size():
		var toward: Vector3 = hd[1] if i == 0 else spots[i - 1] - spots[i]
		pieces[i].visible = i == 0 and spots[i].y > _snake.ground - 0.5
		pieces[i].global_position = spots[i]
		if toward.length() > 0.001 and absf(toward.normalized().y) < 0.999:
			pieces[i].look_at(spots[i] + toward, Vector3.UP)
	_snake_tube(spots, pieces)
	var touched: Dictionary = _snake.touched
	for p: Vector3 in trail + [head]:
		if p.y < _snake.ground - 0.5:
			continue  # still in the ground
		for e in Combat.enemies_in_radius(p, t.ice_snake_reach):
			if p.y - e.global_position.y > t.ice_snake_reach + e.aim_height():
				continue  # flying over its head
			if not touched.has(e.get_instance_id()):
				touched[e.get_instance_id()] = true
				_snake_touch(_snake.a, player, e)


## The snake's body touches `e`: it's hurt and frozen; if that kills it, it shatters.
func _snake_touch(a: Dictionary, player: Node, e: Node) -> void:
	var info: DamageInfo = player.make_hit(GameData.num(a, "base_damage"), "Ice", "Magic", e, DamageInfo.Kind.ABILITY)
	info.no_launch = true
	Combat.deal(e, info)
	if not e.is_dead():
		e.freeze(GameData.tuning.ice_snake_freeze)
		return
	var at: Vector3 = e.global_position + Vector3.UP * e.aim_height()
	var col := ElementFx.color("Ice")
	e.visible = false  # nothing left of it but the shards
	for k in 8:
		Vfx.chunk(at, Vector3(cos(k * TAU / 8.0), randf_range(0.5, 1.2), sin(k * TAU / 8.0)) * 5.0, col, 0.2)
	Vfx.burst(at, 1.3, Color(col, 0.85), 0.2)
	ElementFx.hit("Ice", at, 1.5)


## A click while riding (user, 2026-11-20): the snake breathes a fan of icicles where you look. They
## knock what they hit back hard and pin it to the wall behind (a heavy Missile hit: Enemy.launch_from_hit).
func snake_breath() -> void:
	var t: CombatTuning = GameData.tuning
	if not riding() or Combat.now_msec() < _snake.breath_at:
		return
	_snake.breath_at = Combat.now_msec() + int(t.ice_breath_gap * 1000.0)
	var player: Node = _snake.player
	var hd := _snake_head(player)
	var mouth: Vector3 = hd[0] + (hd[1] as Vector3) * t.ice_snake_size * 0.9  # the snout, in front of you
	var look: Vector3 = player.look_direction()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.12
	cone.height = 0.9
	cone.radial_segments = 6
	for i in t.ice_breath_icicles:
		var f := (float(i) / maxi(t.ice_breath_icicles - 1, 1) - 0.5) * 2.0  # -1..1 across the fan
		var dir := look.rotated(Vector3.UP, deg_to_rad(t.ice_breath_spread_deg * 0.5 * f))
		var info: DamageInfo = player.make_hit(t.ice_breath_damage, "Ice", "Missile", null, DamageInfo.Kind.HEAVY)
		info.knockback = t.knockback_heavy
		info.pin_weapon = "icicle"
		info.launch_scale = 2.0  # thrown hard enough to reach a wall and stick there
		var shot := Projectile.fire(mouth, dir, t.ice_breath_speed, info, ElementFx.color("Ice").lightened(0.4), 2)
		if shot == null:
			continue
		shot.radius = 0.6
		shot._mesh.mesh = cone
		shot._mesh.rotation.x = -PI * 0.5  # the point leads
	if not _own(_snake.a):
		ElementFx.hit("Ice", mouth + look, 1.0)  # the frost puff from its mouth
	Combat.shake(t.shake_light)


## Time's up: the snake bursts into ice under you and you drop.
func _end_snake() -> void:
	var player: Node = _snake.player
	if is_instance_valid(player):
		player.collision_mask = 0b101  # Player._move let you pass through enemies while riding
	for piece: Node3D in _snake.pieces:
		if is_instance_valid(piece) and piece.global_position.y > _snake.ground - 0.5:
			ElementFx.hit("Ice", piece.global_position, 0.8)
			Vfx.chunk(piece.global_position, Vector3(randf_range(-3, 3), randf_range(2, 5), randf_range(-3, 3)), ElementFx.color("Ice"), 0.25)
	if is_instance_valid(_snake.node):
		_snake.node.queue_free()
	_sit(_snake.player, false)
	Combat.shake(GameData.tuning.shake_heavy)
	_snake = {}


## Cross-legged on the snake's head while riding (CharacterModel.set_sitting).
static func _sit(player: Node, on: bool) -> void:
	if is_instance_valid(player) and player.get("visual") != null and player.visual.has_method("set_sitting"):
		player.visual.set_sitting(on)


# ---------------------------------------------------------------- Crush: Crushing Pillars

func _crush(a: Dictionary, player: Node, dir: Vector3, spot: Vector3) -> void:
	var t: CombatTuning = GameData.tuning
	var right := dir.cross(Vector3.UP).normalized()
	var half := t.pillar_gap * 0.5
	if not _own(a):
		var ram_scene := load(RAM) as PackedScene
		for s in [-1.0, 1.0]:
			# each rises a body length from the spot and rears up right there, no charge (user 2026-11-20)
			var at: Vector3 = spot + right * s * 1.97 * t.ram_size
			UltimateFx.circle("Stone", at + Vector3.UP * t.ram_size, -right * s, t.ram_size * 1.1, t.pillar_delay + t.ram_rear_time)
			var ram := _stone_ram(ram_scene, at, -right * s)
			if ram == null:
				continue
			var size := Vector3.ONE * t.ram_size
			ram.scale = size * 0.05  # still inside the circle
			_still_pose(ram)
			var tw := ram.create_tween()
			tw.tween_property(ram, "scale", size, t.pillar_delay * 0.5).set_delay(t.pillar_delay * 0.5)
			var face := ram.basis.orthonormalized()
			var k := t.ram_size
			# rears up on its hind hooves, front legs curling up, shedding stone bits
			var hoof: Vector3 = at + face * RAM_HOOF * k
			tw.tween_callback(_curl_front_legs.bind(ram))
			tw.tween_method(func(d: float): _lean(ram, face, k, d, hoof), 0.0, RAM_REAR_DEG, t.ram_rear_time * 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_method(_shed.bind(ram), 0, int(t.ram_rear_time * 9.0), t.ram_rear_time * 0.45)
			tw.tween_method(_shed.bind(ram), 0, int(t.ram_rear_time * 11.0), t.ram_rear_time * 0.55)
			# then drops forward into the clash: horns locked, the front 15 degrees up, hind hooves on the
			# ground (measured in Blender: with the head twisted the horns reach 1.18 m ahead of its middle)
			tw.tween_callback(_head_down.bind(ram))
			var hoof_meet: Vector3 = spot + right * s * 1.18 * k + (face * Basis(Vector3.RIGHT, deg_to_rad(-15.0))) * RAM_HOOF * k
			hoof_meet.y = spot.y
			tw.tween_method(func(f: float): _lean(ram, face, k, lerpf(RAM_REAR_DEG, 15.0, f), hoof.lerp(hoof_meet, f)), 0.0, 1.0, t.ram_lunge_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_interval(0.35)
			tw.tween_property(ram, "scale", size * 0.3, 0.3)
			tw.tween_callback(ram.queue_free)
	_later(t.pillar_delay + t.ram_rear_time + t.ram_lunge_time, _slam.bind(a, player, spot, right, half))


## Your war ram model, all stone, standing at `at` and facing `facing`.
func _stone_ram(scene: PackedScene, at: Vector3, facing: Vector3) -> Node3D:
	var root := Vfx._root()
	if scene == null or root == null:
		return null
	var ram := scene.instantiate() as Node3D
	for m in ram.find_children("*", "MeshInstance3D", true, false):
		(m as MeshInstance3D).material_override = STONE_SKIN
	ram.add_to_group("stone_ram")
	root.add_child(ram)
	ram.global_position = at
	ram.basis = Basis.looking_at(facing, Vector3.UP, true)
	return ram


## Stone bits shaken off a rearing ram (called 20 times a second; `_tick` is the count).
func _shed(_tick: int, ram: Node3D) -> void:
	var k := ram.scale.x
	for i in GameData.tuning.ram_shed_chunks:
		Vfx.chunk(ram.global_position + Vector3.UP * k + UltimateFx._in_disc(k * 0.8), Vector3(randf_range(-2, 2), randf_range(1, 4), randf_range(-2, 2)), UltimateFx.STONE, 0.12 * k)


## The rams' legs never move (user 2026-11-20): Idle held at its first frame. Frames are Blender's, 24 a second.
func _still_pose(ram: Node3D) -> void:
	for p: AnimationPlayer in ram.find_children("*", "AnimationPlayer", true, false):
		if p.has_animation("Idle"):
			p.play("Idle")
			p.seek(0.0, true)
			p.active = false  # holds it; the head and neck are set by hand in _head_down


## Head and neck lowered for the clash, from Attack_Headbutt frame 6.
func _head_down(ram: Node3D) -> void:
	var skels := ram.find_children("*", "Skeleton3D", true, false)
	for p: AnimationPlayer in ram.find_children("*", "AnimationPlayer", true, false):
		if skels.is_empty() or not p.has_animation("Attack_Headbutt"):
			continue
		var butt := p.get_animation("Attack_Headbutt")
		var skel := skels[0] as Skeleton3D
		for i in butt.get_track_count():
			var bone := skel.find_bone(butt.track_get_path(i).get_concatenated_subnames())
			if bone < 0 or skel.get_bone_name(bone) not in ["Head", "Neck3", "Neck2", "Neck1"]:
				continue
			if butt.track_get_type(i) == Animation.TYPE_ROTATION_3D:
				skel.set_bone_pose_rotation(bone, butt.rotation_track_interpolate(i, 6.0 / 24.0))
			elif butt.track_get_type(i) == Animation.TYPE_POSITION_3D:
				skel.set_bone_pose_position(bone, butt.position_track_interpolate(i, 6.0 / 24.0))
		# twisted a little to its own left, so the two rams' horns cross (user 2026-11-20)
		_turn_bone(skel, "Head", Vector3.UP, 20.0)
		_turn_bone(skel, "Head", Vector3.BACK, -20.0)


## Front legs curled up under the chest, like a real ram rearing (tried out in Blender).
func _curl_front_legs(ram: Node3D) -> void:
	for skel: Skeleton3D in ram.find_children("*", "Skeleton3D", true, false):
		for side in ["L", "R"]:
			_turn_bone(skel, "FrontUpperLeg." + side, Vector3.RIGHT, -60.0)
			_turn_bone(skel, "FrontLowerLeg." + side, Vector3.RIGHT, 110.0)


## Turns `bone_name` `deg` about the model's own `axis`, round the bone's joint.
func _turn_bone(skel: Skeleton3D, bone_name: String, axis: Vector3, deg: float) -> void:
	var b := skel.find_bone(bone_name)
	if b < 0:
		return
	var g := skel.get_bone_global_pose(b)
	skel.set_bone_global_pose(b, Transform3D(Basis(axis, deg_to_rad(deg)) * g.basis, g.origin))


## Tips the ram `deg` nose-up about its hind hooves, which stand at `hoof`. `face`: its unscaled facing.
func _lean(ram: Node3D, face: Basis, k: float, deg: float, hoof: Vector3) -> void:
	if not is_instance_valid(ram):
		return
	var b := (face * Basis(Vector3.RIGHT, deg_to_rad(-deg))).scaled(Vector3.ONE * k)
	ram.basis = b
	ram.global_position = hoof - b * RAM_HOOF


## The rams meet: what's between them takes it all and goes down; the rest at the edges is knocked out.
func _slam(a: Dictionary, player: Node, spot: Vector3, right: Vector3, half: float) -> void:
	if not _alive(player):
		return
	var t: CombatTuning = GameData.tuning
	var radius := GameData.num(a, "radius_m", 3.0)
	ElementFx.quiet = _own(a)
	ElementFx.area("Stone", spot, radius)
	ElementFx.quiet = false
	for e in Combat.enemies_in_radius(spot, half):
		var to := _flat(e.global_position - spot)
		if absf(to.dot(right)) <= half and to.length() <= radius:
			var each := a.duplicate()
			each["slot"] = "Ultimate"  # knocked down
			_runner()._strike(each, player, e, spot, true)
		elif to.length() <= half:
			_runner()._strike(_scaled(a, 0.5), player, e, spot)
	Combat.shake(t.shake_heavy)
	HitStop.trigger(t.hitstop_heavy)
