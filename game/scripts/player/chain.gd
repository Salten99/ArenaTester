class_name Chain
extends RefCounted
## The chain grab (combat feel plan, user 2026-11-18). The same held light attack as the hand grab:
## with no minion in reach but a target in the cone within chain_range, a chain shoots from your free
## hand, even mid-air. No cooldown. Enemies in the cone come first (the one nearest the crosshair), then
## items, weapons (empty hands) and gold rings, then any bare surface (a Spot). The hook lands a light
## hit in your element; a kill pierces on to the next enemy or surface in line, within chain_range.
##
## The rope (chain rework, user 2026-11-27): a hooked minion or item is a real body on a rope, no set
## moves. It goes limp (a ragdoll) the moment it's hooked; the chain's near end sits chain_lever m out
## along your aim, and the body may get no farther from it than the chain that's out. Whip your view and
## that end whips, and the rope hauls the body after it: circles swing it, a flick down slams it, walking
## off drags it. Heavier units (size_scale) answer the pull slower. Holding light attack:
##   - scroll the wheel: reel the rope in; all the way in, it's in your hand (or punched apart);
##   - right click: a hard yank toward you, and a kick if it arrives in reach;
##   - let go: it flies off with the speed it has, hurting what it hits by impact speed;
##   - sweep your view sideways a quarter turn (chain_swing_start_deg): a small enemy spins round you on its own,
##     faster every turn, hitting all it sweeps; let go to fling it where you look (SWING);
##   - swing it round you chain_bind_turns times first and it lies tied up where it lands.
## On a Large unit or boss the chain holds fast; right click (or the wheel) pulls you to it for a drop kick.
## On a gold ring on a tall wall's lip (a LedgeAnchor) it slings you up and over onto the top; on a ring on
## a column (LedgeAnchor.swing) it swings you around the column. On a bare surface above you, you swing from
## it (PENDULUM, wheel back to ZIP to it); below you, ZIP straight there. A colossus takes the chain at a hook
## point on its shoulders or arms, nearest your aim; you swing from that point as it moves, and let go to fly
## off faster (colossus_release_boost).
enum Mode { OFF, FLYING, ROPE, YANK, PULL, KICK, ANCHOR, SLING, ORBIT, PENDULUM, ZIP, SWING }
const CATCH_LAYER := 1 << 6  ## what only the chain catches on (a tree's branches): bodies and the camera pass through
const RING_CONE_DEG := 5.0  ## a ring is taken only this near your aim, so the wall round it can be hooked too

var player: Player
var mode := Mode.OFF
var target: Node3D  ## what the chain is after (a hooked minion or item, or the big one pulling you)
var _time := 0.0
var _swing_hit: Array = []  ## what the hook has already hit this throw (pierced bodies)
var _line: MultiMeshInstance3D
var _kick_started := false
var _length := 0.0  ## m of rope out, from its near end to the body
var _last_anchor := Vector3.INF  ## the rope's near end last frame
var _turned := 0.0  ## radians the body has gone round you on the rope (signed)
var _last_angle := INF
var _wind := 0.0  ## 0-1: how far the swing has wound up (chain_windup)
var _orbit_r := 0.0  ## m from the column you swing around
var _orbit_dir := 1.0  ## which way round
var _pv := Vector3.ZERO  ## your velocity swinging from a surface
var _anchor_len := 0.0  ## m of chain to that surface
var _last_yaw := INF
var _sweep := 0.0  ## radians swept fast one way so far
var _spin := 0.0  ## the swing's spin now (radians/s)
var _swing_angle := 0.0
var _swing_dir := 1.0
var _hold_at := Vector3.ZERO  ## where the spun body is
var _hold_vel := Vector3.ZERO
var _hook_at := Vector3.ZERO  ## a colossus: the hook point on its body, local to it
const GRAVITY := 20.0  ## the same fall as thrown things
## A colossus's hook points, in units of its size on its body: shoulders, arms, back. Placeholder until its model has them.
const COLOSSUS_HOOKS := [Vector3(-0.9, 1.4, 0.0), Vector3(0.9, 1.4, 0.0), Vector3(-1.2, 1.0, 0.0), Vector3(1.2, 1.0, 0.0), Vector3(0.0, 1.5, 0.5)]


func kicking() -> bool:
	return _kick_started


func _init(p: Player) -> void:
	player = p


func active() -> bool:
	return mode != Mode.OFF


## Whether `e` pulls you to it instead of being hooked: a unit too big to grab.
static func pulls_you(e: Node) -> bool:
	return e is Enemy and not Grabber.grabbable(e)


## The enemy nearest your aim within chain_range (any size), or null.
func find_target(intent: PlayerIntent) -> Node3D:
	var t: CombatTuning = GameData.tuning
	var eye := player.global_position + Vector3.UP * 1.4
	var aim := _aim(intent)
	var best: Node3D = null
	var best_angle := INF
	var pool: Array = Combat.enemies_in_radius(player.global_position, t.chain_range)
	pool.append_array(Grabber.items_near(player, t.chain_range))  # items too: whatever is nearest the crosshair
	if player.weapon_id == GameData.FISTS:  # and weapons, lying or stuck in a wall, for empty hands
		for w in player.get_tree().get_nodes_in_group("chain_weapons"):
			if (w as Node3D).global_position.distance_to(player.global_position) <= t.chain_range:
				pool.append(w)
	for a in player.get_tree().get_nodes_in_group("ledge_anchors"):  # and the rings on tall walls, farther off
		if (a as Node3D).global_position.distance_to(player.global_position) <= t.sling_range:
			pool.append(a)
	for e in pool:
		if not is_instance_valid(e) or e.is_dead() or (e is Enemy and e.held_by != null):
			continue
		# Anywhere on its body counts, feet to head, plus its width: a big one is a big target.
		var feet: Vector3 = e.global_position
		var near := Geometry3D.get_closest_point_to_segment(eye + aim * eye.distance_to(feet), feet, feet + Vector3.UP * e.aim_height() * 2.0)
		if hooks_colossus(e):  # a colossus takes the chain at the hook point nearest your aim, within reach
			near = colossus_hook(e, eye, aim)
			if near.distance_to(eye) > t.colossus_hook_reach:
				continue
		var to: Vector3 = near - eye
		if to.length() > (t.sling_range if e is LedgeAnchor else t.chain_range) + 1.0:
			continue
		var width: float = 0.4 * e.size_scale if e is Enemy else (0.8 if e is LedgeAnchor else 0.3)
		var angle := aim.angle_to(to) - atan2(width, maxf(to.length(), 0.5))  # below 0: the aim passes through it; lower is more dead-on
		if angle > deg_to_rad(minf(t.chain_cone_deg, RING_CONE_DEG) if e is LedgeAnchor else t.chain_cone_deg):
			continue
		angle += 0.0 if e is Enemy else 10.0  # enemies first (user, 2026-11-27)
		if angle <= best_angle:
			best_angle = angle
			best = e
	if best != null:
		return best
	# Nothing in the cone: any surface under the crosshair (user, 2026-11-27).
	var q := PhysicsRayQueryParameters3D.create(eye + aim * 1.0, eye + aim * t.chain_range, 0b001 | CATCH_LAYER)  # from 1 m out: clear of your own body
	q.exclude = [player.get_rid()]
	var hit := player.get_world_3d().direct_space_state.intersect_ray(q)
	return _spot(hit.position, hit.collider) if not hit.is_empty() else null


func _eye() -> Vector3:
	return player.global_position + Vector3.UP * 1.4


## Where you aim from your eye: the chain point or crosshair, else where you face.
func _aim(intent: PlayerIntent) -> Vector3:
	var at := intent.chain_point if intent.chain_point != Vector3.INF else intent.crosshair
	return (at - _eye()).normalized() if at != Vector3.INF and at.distance_to(_eye()) > 0.5 else player.facing


## A colossus (a giant boss) takes the chain on its body, not at its feet.
static func hooks_colossus(e) -> bool:
	return e is Enemy and Enemy.is_colossus(e.unit)


## The colossus's hook point nearest your aim (world space).
static func colossus_hook(e, eye: Vector3, aim: Vector3) -> Vector3:
	var best: Vector3 = e.global_position
	var best_angle := INF
	for p in COLOSSUS_HOOKS:
		var at: Vector3 = e.to_global(p * e.size_scale)
		var angle := aim.angle_to(at - eye)
		if angle < best_angle:
			best_angle = angle
			best = at
	return best


## Where the chain is tied on its target: a colossus's hook point (it moves with the body), else its middle.
func _anchor_point() -> Vector3:
	return target.to_global(_hook_at) if hooks_colossus(target) else target.global_position


## A bare point on a wall, floor or pillar the chain bites into. Freed when the chain lets go.
## Bitten into a block (a Structure's, or rubble), it's dead once that block comes loose, so the chain lets go.
class Spot extends Node3D:
	var on: Node
	var block := -1
	func is_dead() -> bool:
		if block >= 0:
			return not is_instance_valid(on) or not (on as Structure).stands(block)
		return is_instance_valid(on) and on is RigidBody3D and not (on as RigidBody3D).freeze
	func aim_height() -> float:
		return 0.0


## shortcut: a Spot from find_target that's never fired stays in the tree; harmless, free it if they pile up.
func _spot(at: Vector3, on: Node) -> Spot:
	var s := Spot.new()
	player.get_parent().add_child(s)
	s.global_position = at
	s.on = on
	if on is Structure:
		s.block = (on as Structure).block_at(at)
	return s


func fire(e: Node3D, intent: PlayerIntent = null) -> void:
	if Throwable.is_prop(e):
		e = Throwable.from_prop(e)
	target = e
	if hooks_colossus(e):  # the hook point nearest your aim, kept on its body
		_hook_at = e.to_local(colossus_hook(e, _eye(), _aim(intent) if intent != null else player.facing))
	mode = Mode.FLYING
	_time = 0.0
	_kick_started = false
	_swing_hit = [e]
	_show_line(true)


## One frame. Returns false once the chain is done (the player goes back to free).
func update(delta: float, intent: PlayerIntent) -> bool:
	var t: CombatTuning = GameData.tuning
	_time += delta
	if not is_instance_valid(target) or (target.is_dead() and mode not in [Mode.KICK]):
		return _end()
	match mode:
		Mode.FLYING:
			var reach := hand().distance_to(_target_point())
			if _time * t.chain_speed >= reach:
				Sfx.play("chain_hook", _target_point())
				if target is Spot or hooks_colossus(target):
					Vfx.sparks(_target_point(), hand() - _target_point(), 6)
					_pv = player.velocity
					_anchor_len = player.global_position.distance_to(_anchor_point())
					mode = Mode.PENDULUM if hooks_colossus(target) or target.global_position.y > player.global_position.y + 1.5 else Mode.ZIP
					_time = 0.0
					return true
				if target is WeaponPickup:  # a weapon: yanked straight into your hand
					player.equip(target.weapon_id)
					Vfx.sparks(_target_point(), hand() - _target_point(), 6)
					target.queue_free()
					return _end()
				if target is LedgeAnchor and target.swing:  # a ring on a column: round you go
					mode = Mode.ORBIT
					_time = 0.0
					var out := _flat(player.global_position - target.global_position)
					_orbit_r = clampf(out.length(), 2.5, 8.0)
					_orbit_dir = 1.0 if Vector3.UP.cross(out.normalized()).dot(player.facing) >= 0.0 else -1.0
					return true
				if target is LedgeAnchor:  # a ring on a wall: up you go
					mode = Mode.SLING
					_time = 0.0
					player.collision_mask = 0b001  # past anyone in the way
					Vfx.sparks(_target_point(), hand() - _target_point(), 6)
					return true
				if pulls_you(target):
					mode = Mode.ANCHOR  # it holds on a big one until you pull yourself in
				else:
					_hook(intent)
					Vfx.sparks(_target_point(), hand() - _target_point(), 6)
					Combat.shake(t.shake_heavy * 0.3)  # the jolt as the chain goes taut on its weight
				Vfx.burst(_target_point() - Vector3.UP * 0.6, 0.7, Color(1, 1, 1, 0.85), 0.08)  # the white flash where it hooks
		Mode.ROPE, Mode.YANK:
			if not intent.light_held:
				return _end()  # it flies off with the speed it has
			if intent.wheel_back:
				_length = maxf(_length - t.chain_reel_speed * delta, 0.0)
			if mode == Mode.ROPE and intent.heavy:  # right click: a hard yank toward you
				mode = Mode.YANK
				_time = 0.0
				var v := _body_vel()
				_set_body_vel(v + (hand() - _body_pos()).normalized() * t.chain_yank_speed / _weight() + Vector3.UP * 2.0)
				if player.visual != null:
					player.visual.play_strike("Melee_Unarmed_Attack_Kick", 0.1, 0.45)
			_pull_rope(delta, intent)
			if mode == Mode.ROPE and target is Enemy and _swept(delta, intent):
				_start_swing()
				return true
			var gap := _flat_gap(_body_pos())
			if mode == Mode.YANK:
				_length = minf(_length, _anchor(intent).distance_to(_body_pos()))  # what it gains, it keeps
				if gap <= t.chain_kick_reach + t.chain_lever:  # it arrived (the rope's near end is chain_lever out): the kick
					var e := target
					_let_go()
					_stop()
					if is_instance_valid(e) and not e.is_dead():
						kick(e)
					return false
				if _time > GameData.tuning.chain_yank_time:
					mode = Mode.ROPE
			elif _length <= 0.5 and _body_pos().distance_to(_anchor(intent)) < 1.5:  # reeled all the way in: it's in your hand
				var e := target
				_let_go(false)
				_stop()
				player._take_into_hand(e)
				return true
		Mode.SWING:
			if not intent.light_held:
				_fling(intent)
				return false
			if not _swing(delta):
				return false
		Mode.ANCHOR:
			if not intent.light_held:
				return _end()
			if intent.heavy or intent.wheel_back:  # right click (user, 2026-11-19) or the wheel: in for the drop kick
				mode = Mode.PULL
				_time = 0.0
				player.collision_mask = 0b001  # hauled through the crowd, so nobody stops you short
		Mode.PULL:
			var to: Vector3 = target.global_position - player.global_position
			var gap := Vector2(to.x, to.z).length()  # along the ground: a tall one's middle is no farther
			if not _kick_started and gap <= t.chain_kick_reach + t.chain_pull_speed * _surge() * GameData.tuning.chain_kick_lead:
				_kick_started = true
				if player.visual != null:
					player.visual.play_strike("Melee_Unarmed_Attack_Kick", GameData.tuning.chain_kick_lead, GameData.tuning.chain_kick_lead + 0.35)
			if gap <= t.chain_kick_reach or (_time > 1.5 and gap <= t.chain_kick_reach * 2.0):  # stopped close by: kick anyway
				mode = Mode.KICK
				_time = 0.0
				_show_line(false)
				player.velocity = Vector3.ZERO
				player.collision_mask = 0b101
				kick(target)
			elif _time > 2.0:
				return _end()  # something's in the way
		Mode.KICK:
			if _time >= 0.35:
				return _end()
		Mode.ORBIT:
			if not intent.light_held or _time > 4.0:  # let go: off along the swing, a little up
				player.velocity = pull_velocity() + Vector3.UP * t.column_fling_lift
				return _end()
		Mode.PENDULUM:  # hanging from a surface or a colossus: gravity swings you, move keys pump it, let go to fling
			if not intent.light_held:
				player.velocity = _pv * (t.colossus_release_boost if hooks_colossus(target) else 1.0)
				return _end()
			if intent.wheel_back and not hooks_colossus(target):
				mode = Mode.ZIP
				_time = 0.0
			else:
				_pv.y -= GRAVITY * delta
				_pv += player._world_dir(intent.move, intent.aim_yaw) * (t.colossus_swing_pump if hooks_colossus(target) else t.chain_pendulum_pump) * delta
				var out := player.global_position + _pv * delta - _anchor_point()
				if out.length() > _anchor_len:  # the chain is taut: no moving farther out, and back onto its length
					var n := out.normalized()
					_pv -= n * maxf(_pv.dot(n), 0.0) + n * (out.length() - _anchor_len) * 0.5 / maxf(delta, 0.001)
		Mode.ZIP:
			if not intent.light_held or _time > 2.0 or player.global_position.distance_to(target.global_position) < 1.2:
				return _end()
		Mode.SLING:
			var land: Vector3 = (target as LedgeAnchor).landing()
			if player.global_position.distance_to(land) < 0.8 or _time > 2.0:
				player.velocity = (land - player.global_position).normalized() * 3.0  # a soft drop onto the top
				return _end()
	_update_line(delta)
	return true


## On the rope from here on: an enemy goes limp, an item takes to the air; the rope is as long as the gap now.
func _hook(intent: PlayerIntent) -> void:
	mode = Mode.ROPE
	_time = 0.0
	_turned = 0.0
	_wind = 0.0
	_sweep = 0.0
	_last_yaw = INF
	_last_angle = INF
	_last_anchor = Vector3.INF
	if target is Enemy:
		var e: Enemy = target
		e.throw(Vector3.UP * 0.5, player)
		e.chain_flung(player)
	else:
		target.hurl(Vector3.ZERO, player, GameData.tuning.chain_damage)
		target.roped = true
	_length = _anchor(intent).distance_to(_body_pos())


## The rope's near end: chain_lever m out from your hand along where you look, so whipping your view whips it.
func _anchor(intent: PlayerIntent) -> Vector3:
	var look := Vector3(-sin(intent.aim_yaw) * cos(intent.aim_pitch), sin(intent.aim_pitch), -cos(intent.aim_yaw) * cos(intent.aim_pitch))
	return hand() + look * GameData.tuning.chain_lever


## The rope's pull on the body this frame. It never gets farther from the near end than the rope that's
## out: any speed outward (against the near end's own motion) is taken away, and a stretched rope hauls
## it back in, a heavy body slower.
func _pull_rope(delta: float, intent: PlayerIntent) -> void:
	var t: CombatTuning = GameData.tuning
	var a := _anchor(intent)
	var a_vel := Vector3.ZERO if _last_anchor == Vector3.INF else (a - _last_anchor) / maxf(delta, 0.001)
	_last_anchor = a
	var at := _body_pos()
	var v := _body_vel()
	var gap := at - a
	var d := gap.length()
	var r := a - player.global_position
	var spin := r.cross(a_vel) / maxf(r.length_squared(), 0.01)  # how fast your aim turns
	var winding := spin.length() > 1.0  # taut or not: a moment of slack doesn't lose the windup
	if d > _length and d > 0.01:
		var n := gap / d
		var w := _weight()
		var out := (v - a_vel).dot(n)
		if out > 0.0:
			v -= n * out * minf(1.0, 1.0 / w)
		v -= n * (d - _length) * t.chain_rope_pull / w
		# Exaggerated strength (user, 2026-11-28): a taut rope spins the body round you chain_whip_gain times
		# faster than your aim turns, hard and fast (chain_whip_accel), lighter ones quicker; what it hits is real.
		if r.length_squared() > 0.01:
			# It only keeps pace with your aim at first, then builds past it. (A weaker force instead would let it
			# fall behind and cut across the circle, slack.) Once your aim stops it carries on, barely held back.
			var want: Vector3 = spin.cross(at - player.global_position) * lerpf(1.0, t.chain_whip_gain, _wind * _wind)
			var diff := want - (v - n * v.dot(n))
			if winding:
				v += diff.limit_length(t.chain_whip_accel / w * delta)
			else:  # only along the swing: drift up or down is held at full force, or the body sails away
				var along := Vector3.UP.cross(n).normalized()
				along *= diff.dot(along)
				v += along.limit_length(t.chain_whip_accel * t.chain_carry / w * delta) + (diff - along).limit_length(t.chain_whip_accel / w * delta)
		v = v.limit_length(t.chain_swing_max)
		_set_body_vel(v)
	_wind = move_toward(_wind, 1.0 if winding else 0.0, delta / maxf(t.chain_windup, 0.001) * (1.0 if winding else 0.5))
	if target is Enemy:
		var e: Enemy = target
		if not e.thrown:
			e.throw(Vector3.UP, player)  # it got its feet back: limp again
		e.chain_flung(player)
		e._throw_time = minf(e._throw_time, 1.0)  # and it doesn't get up while it's on the rope
		e._throw_speed = v.length()  # only what it hits slows it, not the rope's pull
		var speed := Vector2(v.x, v.z).length()
		if speed > 1.5 and at.y < player.global_position.y + 0.6 and e.bleeds() and randf() < delta * 4.0:  # scraping along the ground: marks only, no damage
			Vfx.blood_stains(Vector3(at.x, player.global_position.y, at.z), Vector3(v.x, 0.0, v.z), 1, 0.6)
	var angle := atan2(at.x - player.global_position.x, at.z - player.global_position.z)
	if _last_angle != INF:
		_turned += angle_difference(_last_angle, angle)
	_last_angle = angle


## Whether your view has swept sideways fast enough, far enough, to start the spin.
func _swept(delta: float, intent: PlayerIntent) -> bool:
	var t: CombatTuning = GameData.tuning
	var turn := 0.0 if _last_yaw == INF else angle_difference(_last_yaw, intent.aim_yaw)
	_last_yaw = intent.aim_yaw
	if absf(turn) >= t.chain_swing_rate * delta:
		_sweep = turn if turn * _sweep < 0.0 else _sweep + turn
	else:
		_sweep = move_toward(_sweep, 0.0, 6.0 * delta)
	return absf(_sweep) >= deg_to_rad(t.chain_swing_start_deg)


func _start_swing() -> void:
	_swing_dir = signf(_sweep)
	_hold_at = _body_pos() - Vector3.UP
	mode = Mode.SWING
	_spin = 0.0
	_turned = 0.0
	_hold_vel = Vector3.ZERO
	_swing_hit = [target]
	_swing_angle = atan2(_hold_at.x - player.global_position.x, _hold_at.z - player.global_position.z)
	target.grab_by(player)


## One frame of the spin, faster every full turn. False if it smashed into a wall.
func _swing(delta: float) -> bool:
	var t: CombatTuning = GameData.tuning
	var top := minf(t.chain_swing_spin + t.chain_swing_spin_per_turn * floorf(_turned / TAU), t.chain_swing_spin_max)
	_spin = move_toward(_spin, top, t.chain_swing_windup * delta)
	_swing_angle += _swing_dir * _spin * delta
	_turned += _spin * delta
	var circle := player.global_position + Vector3(sin(_swing_angle), 0.0, cos(_swing_angle)) * t.chain_swing_radius + Vector3.UP
	var swung := _hold_at.lerp(circle, 1.0 - exp(-t.chain_swing_pull * delta))  # it trails behind the pull, as a weight does
	var wall := _wall_between(_hold_at, swung)
	if wall.is_empty():
		wall = _wall_between(player.global_position + Vector3.UP, swung)
	if not wall.is_empty():
		_wall_slam(wall.position, wall.normal, (swung - _hold_at).normalized())
		return false
	_hold_vel = (swung - _hold_at) / maxf(delta, 0.001)
	_hold_at = swung
	var fresh: Array = Combat.enemies_in_radius(_hold_at, 1.3, _swing_hit)
	if not fresh.is_empty():
		_swing_hit.append_array(fresh)
		player.hit_targets(fresh, player.moveset._base(player) * t.heavy_multiplier * t.chain_damage * swing_power(), DamageInfo.Kind.HEAVY,
			t.knockback_heavy * swing_power(), false, t.hitstop_heavy, t.shake_heavy * 0.5, _hold_at, "Physical", false, false, true, true)
	return true


## How hard the spin hits and throws: 1 at the starting spin, 1 + chain_swing_speed_bonus at the cap.
func swing_power() -> float:
	var t: CombatTuning = GameData.tuning
	var u := clampf((_spin - t.chain_swing_spin) / maxf(t.chain_swing_spin_max - t.chain_swing_spin, 0.01), 0.0, 1.0)
	return 1.0 + t.chain_swing_speed_bonus * u


## Let go mid-spin: off where you look, up and down too.
func _fling(intent: PlayerIntent) -> void:
	var t: CombatTuning = GameData.tuning
	var e: Enemy = target
	var look := Vector3(-sin(intent.aim_yaw) * cos(intent.aim_pitch), sin(intent.aim_pitch), -cos(intent.aim_yaw) * cos(intent.aim_pitch))
	e.release_grab()
	if _turned >= TAU * t.chain_bind_turns:
		e.bound = t.chain_bind_time
	e.hurl((look * t.hurl_speed + Vector3.UP * t.hurl_lift) * GameData.tuning.hurl_boost * t.chain_swing_throw_scale * swing_power(), player, t.chain_damage)
	_stop()


func _wall_between(a: Vector3, b: Vector3) -> Dictionary:
	if a.distance_to(b) < 0.01:
		return {}
	var q := PhysicsRayQueryParameters3D.create(a, b, 0b001)
	q.exclude = [player.get_rid()]
	var hit := player.get_world_3d().direct_space_state.intersect_ray(q)
	return hit if not hit.is_empty() and hit.normal.y < 0.5 else {}


## Spun into a wall: a heavy blow, and it bounces off limp.
func _wall_slam(at: Vector3, normal: Vector3, moving: Vector3) -> void:
	var t: CombatTuning = GameData.tuning
	var e: Enemy = target
	var power := swing_power()  # how fast it hit the wall
	e.release_grab()
	_stop()
	e.global_position = at + normal * 0.5 - Vector3.UP
	var info := player.make_hit(player.moveset._base(player) * t.heavy_multiplier * t.chain_damage * GameData.tuning.chain_wall_slam_damage * power, "Physical", "Melee", e, DamageInfo.Kind.HEAVY)
	info.no_launch = true
	info.hitstop = t.hitstop_heavy
	info.shake = t.shake_heavy
	info.sound = "slam"
	Combat.deal(e, info)
	player._element_hit(e, info)
	if e.bleeds():
		Vfx.blood(at, normal, t.blood_kill_drops)
		Vfx.blood_stains(e.global_position, moving, t.blood_stains_per_hit * 2, 1.4)
	e.throw(normal * maxf(4.0, _hold_vel.length() * 0.5) + Vector3.UP * 2.0, player)
	e._hurl_damage = t.chain_damage
	Enemy.bowled_over(Combat.enemies_in_radius(at, 1.5, [e]))
	Vfx.burst(at, 1.0, Color(0.9, 0.85, 0.75, 0.9), 0.12)


## How heavy the body is to the rope: 1 for a man-sized unit, by size_scale squared; items 1.
func _weight() -> float:
	return maxf(0.2, target.size_scale * target.size_scale) if target is Enemy else 1.0


## The hooked body's limp hips, or null.
func _hips() -> PhysicsBody3D:
	var e := target as Enemy
	return e.model.ragdoll_hips() if e != null and e.model != null and e.model.is_ragdoll() else null


func _body_pos() -> Vector3:
	var hips := _hips()
	if hips != null:
		return hips.global_position
	return target.global_position + Vector3.UP * (1.0 if target is Enemy else 0.0)


func _body_vel() -> Vector3:
	var hips := _hips()
	if hips != null:
		return hips.linear_velocity
	return target._throw_vel if target is Enemy else target._vel


## The whole body takes the change, every bone alike, or the limbs would drag the hips back.
func _set_body_vel(v: Vector3) -> void:
	var hips := _hips()
	if hips != null:
		var dv: Vector3 = v - hips.linear_velocity
		var bones: Node = target.model.get("_ragdoll")  # a person's bones; a beast is one body
		if bones == null:
			hips.linear_velocity = v
		for pb in bones.get_children() if bones != null else []:
			if pb is PhysicalBone3D:
				pb.linear_velocity += dv
	elif target is Enemy:
		target._throw_vel = v
	else:
		target._vel = v


## Off the rope: it flies on with whatever speed it has. Wound round you enough and it lands tied up.
func _let_go(flying := true) -> void:
	if not is_instance_valid(target) or mode not in [Mode.ROPE, Mode.YANK]:
		return
	if target is Enemy:
		if flying and absf(_turned) >= TAU * GameData.tuning.chain_bind_turns:
			target.bound = GameData.tuning.chain_bind_time
	else:
		target.roped = false


## Your kick (user, 2026-11-19): a heavy hit. A small one is launched; a Large unit or boss only if
## it dies, else it's driven back at pace and stays on its feet.
func kick(e: Node3D) -> void:
	var t: CombatTuning = GameData.tuning
	var big := pulls_you(e)
	player.hit_targets([e], player.moveset._base(player) * player.heavy_mult() * t.chain_damage, DamageInfo.Kind.HEAVY,
		t.knockback_heavy * 1.5, true, t.hitstop_heavy, t.shake_heavy, e.global_position + Vector3.UP,
		"Physical", false, true, not big, true)
	if is_instance_valid(e) and e is Enemy:
		e._hurl_damage = t.chain_damage  # launched: the landing too
	Vfx.burst(e.global_position + Vector3.UP, 1.1, Color(1.0, 0.85, 0.4, 0.9), 0.1)
	if not big or not is_instance_valid(e):
		return
	var away := Vector3(e.global_position.x - player.global_position.x, 0.0, e.global_position.z - player.global_position.z)
	away = away.normalized() if away.length() > 0.05 else player.facing
	if e.is_dead():
		e.throw((away * t.launch_speed + Vector3.UP * t.launch_lift) * GameData.tuning.death_launch, player)
	else:
		e._knock = away * t.chain_kick_push


## How much of its full speed the chain hauls you at: it takes your weight, then builds (chain_pull_windup).
func _surge() -> float:
	var k := clampf(_time / maxf(GameData.tuning.chain_pull_windup, 0.001), 0.0, 1.0)
	return lerpf(0.25, 1.0, k * k)


## While the chain moves you (to a big one, up a wall, round a column, from a surface): your velocity
## (the Player's _move uses it). ZERO otherwise.
func pull_velocity() -> Vector3:
	if mode == Mode.PENDULUM:
		return _pv
	if mode == Mode.ZIP and is_instance_valid(target):
		return (target.global_position - player.global_position).normalized() * GameData.tuning.chain_pull_speed * _surge()
	if mode == Mode.ORBIT and is_instance_valid(target):
		var out := _flat(player.global_position - target.global_position)
		var dir := out.normalized() if out.length() > 0.05 else -player.facing
		# Along the circle, pulled back onto it if you drift; height held while you swing.
		return Vector3.UP.cross(dir) * _orbit_dir * GameData.tuning.column_swing_speed * _surge() + dir * (_orbit_r - out.length()) * 6.0
	if mode == Mode.SLING and is_instance_valid(target):
		# Up to just over the lip first (sliding up the wall face if you're against it), then in onto the top.
		var lip: Vector3 = target.global_position + Vector3.UP * 1.0
		var goal: Vector3 = lip if player.global_position.y < lip.y - 0.3 else (target as LedgeAnchor).landing()
		return (goal - player.global_position).normalized() * GameData.tuning.sling_speed * _surge()
	if mode != Mode.PULL or not is_instance_valid(target):
		return Vector3.ZERO
	var to: Vector3 = target.global_position + Vector3.UP * 0.5 - player.global_position
	return to.normalized() * GameData.tuning.chain_pull_speed * _surge()


func cancel() -> void:
	if mode != Mode.OFF:
		_end()


## Your free hand, where the chain starts.
func hand() -> Vector3:
	return player.global_position + Vector3.UP * 1.3 + player.facing.cross(Vector3.UP) * -0.3 + player.facing * 0.3


func _flat_gap(at: Vector3) -> float:
	return Vector2(at.x - player.global_position.x, at.z - player.global_position.z).length()


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


func _end() -> bool:
	_let_go()
	if mode == Mode.SWING and is_instance_valid(target):
		target.release_grab()
	_stop()
	return false


func _stop() -> void:
	if mode in [Mode.PULL, Mode.SLING]:
		player.collision_mask = 0b101  # solid to enemies again
	if is_instance_valid(target) and target is Spot:
		target.queue_free()
	mode = Mode.OFF
	_kick_started = false
	target = null
	_show_line(false)


func _target_point() -> Vector3:
	if mode == Mode.SWING:
		return _hold_at + Vector3.UP
	if hooks_colossus(target):
		return _anchor_point()
	if mode in [Mode.ROPE, Mode.YANK]:
		return _body_pos()
	return target.global_position + Vector3.UP * (target.aim_height() if target.has_method("aim_height") else 1.0)


# ---------------------------------------------------------------- the chain you see
# Chunky steel links from hand to hook, each turned a quarter from the last (user, 2026-11-19: the thin
# bar vanished under the retro look's big pixels). Swap in a link model when the user makes one.
const LINK_SPACING := 0.1   ## m from one link to the next
const LINK_WIDTH := 0.05    ## the ring's outer radius, m (user, 2026-11-19: thinner)
## The links' look (rework plan phase 4): an arena setting's "chain" overrides any of these.
var skin := {"color": Color(0.78, 0.8, 0.86), "metallic": 0.7, "glow": Color(0.35, 0.37, 0.42)}

func _show_line(on: bool) -> void:
	if on and _line == null and player.is_inside_tree():
		var link := TorusMesh.new()
		link.outer_radius = LINK_WIDTH
		link.inner_radius = LINK_WIDTH * 0.55
		link.rings = 12
		link.ring_segments = 6
		var steel := StandardMaterial3D.new()
		steel.albedo_color = skin.color
		steel.metallic = skin.metallic
		steel.roughness = 0.35
		steel.emission_enabled = true  # a faint glow so it reads against dark ground and fog
		steel.emission = skin.glow
		link.material = steel
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = link
		mm.instance_count = ceili((GameData.tuning.chain_range + 8.0) / LINK_SPACING)
		mm.visible_instance_count = 0
		_line = MultiMeshInstance3D.new()
		_line.multimesh = mm
		_line.top_level = true
		_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		player.add_child(_line)
	if _line != null:
		_line.visible = on
	if on:
		_rope.resize(ROPE_NODES)
		_rope.fill(hand())  # it uncoils from your hand
		_rope_prev = _rope.duplicate()
		_update_line()


# The chain's shape (user, 2026-11-19: make it feel like a real, heavy chain): a row of points that
# keep their speed from frame to frame and fall under gravity, held no farther apart than one
# stretch of chain. Both ends are pinned, to your hand and the hook, so it sags when slack and
# whips and trails when you or what's on it move fast.
const ROPE_NODES := 20
var _rope := PackedVector3Array()
var _rope_prev := PackedVector3Array()


func _step_rope(a: Vector3, b: Vector3, delta: float) -> void:
	var n := _rope.size()
	var slack := 1.0 if mode == Mode.FLYING else GameData.tuning.chain_slack  # flying out it's pulled straight
	var seg := a.distance_to(b) * slack / (n - 1)
	var floor_y := player.global_position.y + LINK_WIDTH  # it lies on the ground, not through it
	for i in range(1, n - 1):
		var now := _rope[i]
		_rope[i] = now + (now - _rope_prev[i]) * 0.98 + Vector3.DOWN * GRAVITY * delta * delta
		_rope_prev[i] = now
	_rope[0] = a
	_rope[n - 1] = b
	for _pass in 10:
		for i in n - 1:
			var d := _rope[i + 1] - _rope[i]
			var l := d.length()
			if l <= seg:
				continue  # a chain goes slack, it doesn't push
			var fix := d * (1.0 - seg / l)
			if i == 0:
				_rope[i + 1] -= fix
			elif i + 1 == n - 1:
				_rope[i] += fix
			else:
				_rope[i] += fix * 0.5
				_rope[i + 1] -= fix * 0.5
		for i in range(1, n - 1):
			_rope[i].y = maxf(_rope[i].y, floor_y)


func _update_line(delta := 0.0) -> void:
	# Not `not _line.visible`: the chain hides itself on its first frame (length 0, still in your hand),
	# and skipping hidden chains kept it hidden for good.
	if _line == null or mode == Mode.OFF or not is_instance_valid(target) or _rope.size() < 2:
		return
	var a := hand()
	var b := _target_point()
	if mode == Mode.FLYING:
		b = a.lerp(b, clampf(_time * GameData.tuning.chain_speed / maxf(a.distance_to(b), 0.01), 0.0, 1.0))
	if a.distance_to(b) < 0.05:
		_line.visible = false
		return
	_step_rope(a, b, delta)
	_line.visible = true
	_line.global_transform = Transform3D.IDENTITY
	var mm := _line.multimesh
	var flat := Basis(Vector3.BACK, 0.0)
	var turned := Basis(Vector3.BACK, PI * 0.5)
	var count := 0
	var next := LINK_SPACING * 0.5  # how far into this stretch the next link sits
	for i in _rope.size() - 1:
		var d := _rope[i + 1] - _rope[i]
		var l := d.length()
		if l < 0.0001:
			next -= l
			continue
		var dir := d / l
		var along := Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.99 else Vector3.RIGHT)
		while next < l and count < mm.instance_count:
			# The torus's ring lies in its XZ plane, so the chain (local Z) runs along it; stretched along Z
			# into an oval link, every other link turned a quarter about the chain.
			var ring := along * (turned if count % 2 == 1 else flat) * Basis.from_scale(Vector3(1.0, 1.0, 1.6))
			mm.set_instance_transform(count, Transform3D(ring, _rope[i] + dir * next))
			count += 1
			next += LINK_SPACING
		next -= l
	mm.visible_instance_count = count
