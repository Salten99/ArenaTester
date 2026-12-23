class_name Player
extends CharacterBody3D
## The player character: movement, dodge, the god's weapon moveset and abilities.
## Reads a PlayerIntent each physics frame (see PlayerInput); never reads keys itself.
##
## Weapon movesets are per weapon class (Fists, Heavy, Blade, Twin, Polearm). You start with your
## fists and the chain; weapons are picked up in the arena and thrown (user, 2026-11-20).

signal died

enum State { FREE, LIGHT, HEAVY, DODGE, CAST, PARRY, DEAD, GRAB, CHAIN }

@export var race_id := "dwarf"
@export var god_id := "forge_god"
## Picked with the race at run start; pledging to a new god keeps it.
@export var weapon_id := GameData.FISTS  ## what's in your hand: fists, or a weapon you picked up


var stats := PlayerStats.new()
var health := HealthComponent.new()
var statuses := StatusEffects.new()
var abilities := AbilityRunner.new()
var god_moves := GodMoves.new()  ## your god's moves built into dodge, finisher, heavy and hits
var dodge_speed_mult := 1.0  ## 0 when the god's dash moves you its own way (Ice Slide, Storm teleport; GodMoves)
var _sprinting := false
var _crosshair := Vector3.INF  ## what you're aiming at (PlayerIntent.crosshair)
## How far a throw is wound up (0..1) while you hold the throw key; -1 = not throwing.
var throw_charge := -1.0
var _cast_clip := "Throw"
var _cast_slow := 1.0  ## the cast animation plays this many times longer (ultimates, the magma pull)
var input_source: Object  ## anything with read() -> PlayerIntent
var is_large := false
var god_mode := false
## God mode (F6) also flies: Space up, Ctrl down, Shift fast. No gravity.
var flying := false
const FLY_SPEED := 30.0

var state: State = State.FREE
var facing := Vector3.FORWARD
var stamina := 100.0
var winded := false  ## ran out: no sprinting until sprint_recover_pct (else Shift keeps regen at 0)
var _stamina_used_msec := -100000
## How far the current heavy attack is charged (0..1); sets its damage (heavy_mult).
var heavy_charge := 0.0
var _heavy_hit_at := 0.0
var _fall_speed := 0.0  ## how fast you're falling (m/s), for the landing dust
var _ghost_at := 0.0  ## when in the dash the next after-image is left (s)
var max_stamina := 100.0

var _race: Dictionary
var _god: Dictionary
var _weapon: Dictionary
var _state_time := 0.0
var _hit_done := false
var _combo_index := 0
var _combo_timer := 0.0
var _queued_light := false
var _dodge_dir := Vector3.ZERO
var _weapon_pivot: Node3D
## The animated character model, or null when using the capsule fallback.
var visual: CharacterModel
var _body := ""  ## the model file `visual` was built from
## The weapon type's attacks (Fists, Heavy, Blade, Twin, Polearm).
var moveset: WeaponMoveset = WeaponMoveset.new()
var _weapon_hits := 0
var _knock := Vector3.ZERO
var _thrown := false  ## a charger threw you: you fall until you land
var _thrown_time := 0.0
var _getup := 0.0  ## seconds left getting back up after the throw
var is_sliding := false
var is_crouching := false
var _slide_timer := 0.0
var _slide_dir := Vector3.ZERO
var _wall_jump_timer := 0.0
## Walls (user, 2026-11-20): running along one, or climbing a rough (mossy) one.
var wall_running := false
var climbing := false
var _wall_run_left := 0.0  ## s of wall run left until you touch the ground again
var _wall_normal := Vector3.ZERO  ## the wall last touched, facing out, flat
var _wall_climbable := false
var _wall_grace := 0.0  ## s since touching it still counts: a jump just after leaving a wall still works

## The Guardian's shield (generated in Pantheon Valley; your own models/own/gear_shield.glb wins).
const SHIELD := "gear_shield.glb"


func _ready() -> void:
	add_to_group("player")
	collision_layer = 0b10      # layer 2: player
	collision_mask = 0b101      # world + enemies
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	add_child(shape)
	_build_visuals()
	add_child(cleave)
	god_moves.player = self
	for c in [health, statuses, godly_gifts, abilities, god_moves]:
		add_child(c)
	if input_source == null:
		input_source = PlayerInput.new()
		add_child(input_source)
	health.died.connect(_on_died)
	mount = Mount.new()
	mount.name = "Mount"
	add_child(mount)
	stats.stats_changed.connect(_on_stats_changed)
	Combat.element_hit.connect(_on_element_hit)
	setup(race_id, god_id, weapon_id)


## Applies race, god and weapon data. Safe to call again (pledging swaps only the god).
## p_race only picks the body file slot now (races give no skills or stats since 2026-11-24).
func setup(p_race: String, p_god: String, p_weapon := "", p_sidearm := "") -> void:
	race_id = p_race
	god_id = p_god
	_race = GameData.race(race_id)
	_god = GameData.god(god_id)
	var t: CombatTuning = GameData.tuning
	health.setup(t.base_health * stats.mult("max_hp_pct"))
	max_stamina = t.base_stamina * stats.mult("stamina_pct")
	stamina = max_stamina
	abilities.load_for(god_id)
	if mount != null and mount.is_inside_tree():
		if mount.riding:
			mount.dismount()
		mount.refresh()
	equip(p_weapon if p_weapon != "" else weapon_id, p_sidearm if p_sidearm != "" else sidearm_id)
	if visual != null:
		visual.set_weapon_aura(god_id)
		if _body.get_file() == ModelRegistry.PLAYER_BODY:
			visual.set_head_ball(element())
			visual.set_element_skin(element())
		visual.set_god_colors(race_id, god_id)  # shortcut: a saved run reloads in the pledged god's colors, not the starting god's


## Makes the player match the fight's state: race, god, weapon. Used on fight start.
func apply_run_state(state: RunState) -> void:
	if state.race_id != race_id or state.god_id != god_id:
		setup(state.race_id, state.god_id, state.weapon_id, state.sidearm_id)
	elif state.weapon_id != weapon_id or state.sidearm_id != sidearm_id:
		equip(state.weapon_id, state.sidearm_id)
	godly_gifts.load_from(state)
	LevelSystem.apply_all(state, stats)
	if state.hp >= 0.0:
		health.hp = clampf(state.hp, 1.0, health.max_hp)
		health.changed.emit(health.hp, health.max_hp)


## Stat sources change max health and stamina: keep the current fraction.
func _on_stats_changed() -> void:
	var t: CombatTuning = GameData.tuning
	var new_max := t.base_health * stats.mult("max_hp_pct")
	if not is_equal_approx(new_max, health.max_hp) and health.max_hp > 0.0:
		health.hp = health.hp / health.max_hp * new_max
		health.max_hp = new_max
	max_stamina = t.base_stamina * stats.mult("stamina_pct")


## Takes `id` in hand (a weapon picked up, or your fists once it's thrown). The weapon's row gives
## its damage, attack speed, reach and moveset, nothing else (user, 2026-11-20: no stat effects;
## the sword and shield still parries). Your body stays as it was built.
func equip(id: String, side := "") -> void:
	weapon_id = id
	if side != "":
		sidearm_id = side
	_main = GameData.weapon(id)
	_side = GameData.weapon(sidearm_id)
	_main_moveset = WeaponMoveset.for_class(GameData.text(_main, "weapon_class", "Fists"))
	_side_moveset = WeaponMoveset.for_class(GameData.text(_side, "weapon_class", "Ranged"), race_id)
	_weapon = _side if using_sidearm and not _side.is_empty() else _main
	moveset = _side_moveset if using_sidearm and not _side.is_empty() else _main_moveset
	_combo_index = 0
	if visual != null:
		visual.weapon_bone = moveset.weapon_bone()
		visual.set_weapon(ModelRegistry.weapon_model(sidearm_id, race_id) if using_sidearm else _hand_model())
		var shield := ModelRegistry.class_part(race_id, class_id(), "shield")
		visual.set_offhand((shield if shield != "" else ModelRegistry.own(SHIELD)) if parries() else "")


## The model in your hand: the same one that lay on the ground (not your race's version of it,
## user 2026-11-20), or none for bare fists.
func _hand_model() -> String:
	return "" if weapon_id == GameData.FISTS else ModelRegistry.weapon_model(weapon_id)


func weapon() -> Dictionary:
	return _weapon


func weapon_class() -> String:
	return GameData.text(_weapon, "weapon_class", "Heavy")


## The pledged god's element.
func element() -> String:
	return GameData.text(_god, "element", "Physical")


func is_dead() -> bool:
	return state == State.DEAD


func is_invulnerable() -> bool:
	return god_mode or (state == State.DODGE and _state_time < GameData.tuning.dodge_iframes) or abilities.invulnerable or abilities.leaping > 0 \
		or abilities.spells.riding()  # the snake keeps its own: a slide or leap ending mid-ride can't clear it


# ---------------------------------------------------------------- frame

func _physics_process(delta: float) -> void:
	var t: CombatTuning = GameData.tuning
	if state == State.DEAD:
		velocity = Vector3.ZERO
		return
	if _thrown_left > 0.0:  # thrown off a dying mount
		_update_thrown(delta)
		return
	var intent: PlayerIntent = input_source.read() if input_source != null else PlayerIntent.new()
	aiming = throw_charge >= 0.0 or (aims_with_body() and (using_sidearm or intent.light_held or intent.heavy_held))  # the arena's throw, or the valley's bow/staff
	_bull_rush(delta)
	_state_time += delta
	if _thrown:
		_thrown_time += delta
		if is_on_floor() and _thrown_time > 0.1:
			_thrown = false
			_getup = t.charge_getup_time
	else:
		_getup -= delta
	_combo_timer -= delta
	if Combat.now_msec() - _stamina_used_msec > t.stamina_regen_delay * 1000.0:
		stamina = minf(max_stamina, stamina + t.stamina_regen * stats.mult("stamina_regen_pct") * delta)
	# Out of a fight, wounds heal once you haven't been hit for a moment.
	if not Run.in_fight and health.hp < health.max_hp and Combat.now_msec() - _last_hurt_msec > t.rest_regen_delay * 1000.0:
		health.heal(health.max_hp * t.rest_regen_pct / 100.0 * delta)

	_crosshair = intent.crosshair
	_aim_yaw = intent.aim_yaw
	_aim_pitch = intent.aim_pitch
	if visual != null:
		# Holding a minion or item, or the Lightning beam, your upper body aims it (user, 2026-11-19).
		var held_aim := state == State.GRAB or abilities.beaming()
		visual.set_aim_pitch(intent.aim_pitch if aims_with_body() or held_aim else 0.0)
	var move_dir := _world_dir(intent.move, intent.aim_yaw)
	var riding := mount != null and mount.riding
	_update_swimming()
	if swimming:
		# No fighting in deep water: swim to a bank or a bridge.
		intent.light = false
		intent.heavy = false
		intent.dodge = false
		intent.signature = false
		intent.special = false
		intent.ultimate = false
		intent.throw_knife = false
		intent.throw = false
		if state in [State.LIGHT, State.HEAVY, State.CAST]:
			_set_state(State.FREE)
	if flying:
		intent.dodge = false  # Ctrl flies down instead
	spying = intent.spyglass_held and not swimming
	# C or the wheel switches to your bow or staff and back (Pantheon Valley). Between attacks, never mid-swing.
	if state == State.CHAIN:  # the wheel reels the chain in, it doesn't switch weapons
		intent.switch_weapon = false
		intent.sidearm = false
	if intent.sidearm or intent.switch_weapon:
		_sidearm_out = not _sidearm_out
	if state == State.FREE and _sidearm_out != using_sidearm:
		_use_sidearm(_sidearm_out and not swimming)
	if abilities.spells.placing():  # Kaminari: a click places a pillar, not an attack (user, 2026-11-20)
		_update_pillar_aim(intent)
		intent.light = false
		intent.light_held = false
		intent.heavy = false
		intent.heavy_held = false
	elif _aim_slot == "" and _aim_ring != null:  # placing ran out of time
		_stop_aiming()
	if abilities.spells.riding() or abilities.spells.in_demon():  # riding (user, 2026-12-05): no swings, dash or jump
		if intent.light and abilities.spells.riding():
			abilities.spells.snake_breath()  # on the Ice Snake a click breathes icicles instead
		intent.light = false
		intent.light_held = false
		intent.heavy = false
		intent.dodge = false
		intent.jump = false
	var light_now := intent.light
	# Hold light attack to grab (combat feel plan, 2026-11-18): a held click waits grab_hold_time,
	# then grabs a minion in reach or swings; let go sooner and it swings right away.
	if _light_hold >= 0.0:
		light_now = false
		if state not in [State.FREE, State.LIGHT]:
			_light_hold = -1.0
		elif intent.light_held:
			_light_hold += delta
			if _light_hold >= t.grab_hold_time:
				_light_hold = -1.0
				if not _try_grab(intent):
					light_now = true
		else:
			_light_hold = -1.0
			light_now = true
	elif intent.light and intent.light_held and (state == State.FREE or (state == State.LIGHT and _hit_done)):
		_light_hold = 0.0
		light_now = false
	if mount != null and state == State.FREE and (intent.mount or _mount_hold >= 0.0):
		_mount_key(intent, riding)
	elif intent.dodge and riding:
		pass  # dodge does nothing while riding (user, 2026-11-08): you stay on
	elif intent.dodge and (parries() or (parry_for_all and not intent.dash and move_dir.length() < 0.1)):
		if state != State.PARRY and stamina >= t.parry_stamina_cost:
			_start_parry(intent.aim_yaw)
	elif intent.dodge and state != State.DODGE and stamina >= t.dodge_stamina_cost:
		_start_dodge(move_dir if move_dir.length() > 0.1 else -facing)
	elif (state == State.FREE or (state == State.LIGHT and _hit_done)) and throw_charge < 0.0:
		if light_now:
			if state == State.LIGHT:
				_queued_light = true
			else:
				_start_light(intent.aim_yaw)
		elif intent.heavy:
			_queued_light = false
			_start_heavy(intent.aim_yaw)
	_update_throw(delta, intent)
	_knife_left = maxf(0.0, _knife_left - delta)
	if intent.throw_knife and state == State.FREE:
		throw_knife(intent.aim_yaw)
	if state == State.FREE and _aim_slot == "":
		# Every spell (user, 2026-11-20): hold its key to aim (a circle on the ground where it lands),
		# as long as you like; let go to cast it there. Without an aim point (scripted) it casts at once.
		for slot in ["Signature", "Special", "Ultimate"]:
			var pressed: bool = {"Signature": intent.signature, "Special": intent.special, "Ultimate": intent.ultimate}[slot]
			if not pressed or abilities.ready_in(slot) > 0.0:
				continue
			var def: Dictionary = abilities.defs.get(slot, {})
			if slot == "Ultimate" and GameData.text(def, "shape") == "Cage" and intent.aim_point != Vector3.INF:
				if not no_stamina and stamina < GameData.tuning.ultimate_stamina:
					continue  # too tired to start a cage it couldn't pay for
				abilities.spells.begin_placing(def, self)  # press R once, then click to place each pillar
			elif _slot_held(intent, slot) and intent.aim_point != Vector3.INF:
				_aim_slot = slot
			else:  # a tap shorter than a tick, or scripted: the same range as aiming (user, 2026-12-18)
				_cast(slot, intent.aim_yaw, aim_target(intent.aim_point, slot) if intent.aim_point != Vector3.INF else Vector3.INF)
			break
	_update_aim(intent)

	_update_state(delta, intent)
	_move(delta, intent, move_dir)
	_unstick()
	_update_animation()


func _update_state(delta: float, intent: PlayerIntent) -> void:
	var t: CombatTuning = GameData.tuning
	match state:
		State.LIGHT:
			var duration := _light_duration()
			if not _hit_done and _state_time >= duration * t.light_windup_fraction:
				_hit_done = true
				_do_light_hit()
			if _state_time >= duration:
				var finished_combo := _combo_index >= _combo_hits() - 1
				_combo_index = 0 if finished_combo else _combo_index + 1
				_combo_timer = 0.0 if finished_combo else t.combo_window
				_set_state(State.FREE)
				if _queued_light:
					_queued_light = false
					_start_light(intent.aim_yaw)
		State.HEAVY:
			var windup := _heavy_windup()
			if cleave.aiming:
				pass  # Cleave lets go of the swing itself (cleave_released)
			elif not _hit_done and _state_time >= windup:
				# Held past the windup: charge (stamina) until released, full or out.
				var charging := intent.heavy_held and stamina > 0.0 and heavy_charge < 1.0 and t.heavy_charge_time > 0.0
				if charging:
					heavy_charge = minf(1.0, heavy_charge + delta / t.heavy_charge_time)
					spend_stamina(t.heavy_charge_stamina * delta)
				elif intent.heavy_held and heavy_charge >= 1.0 and cleave.usable():
					cleave.start()  # full and still held with a blade or axe: aim a Cleave
				else:
					_hit_done = true
					_heavy_hit_at = _state_time
					_do_heavy_hit()
			if _hit_done and _state_time >= _heavy_hit_at + _heavy_recovery():
				_set_state(State.FREE)
		State.DODGE:
			if visual != null and _state_time >= _ghost_at:
				Vfx.ghost(visual, t.dash_ghost_color, t.dash_ghost_fade)
				_ghost_at += t.dash_ghost_every
			if _state_time >= t.dodge_duration:
				collision_mask = 0b101
				_set_state(State.FREE)
		State.CAST:
			if _state_time >= GameData.tuning.cast_hold_time * _cast_slow and not abilities.beaming():
				_set_state(State.FREE)
		State.PARRY:
			if _state_time >= t.parry_duration:
				_set_state(State.FREE)
		State.GRAB:
			if not grabber.update(delta, intent):
				_set_state(State.FREE)
		State.CHAIN:
			if not chain.update(delta, intent) and state == State.CHAIN:
				_set_state(State.FREE)


## Movement ported from sam-movement (character_body_test.gd): walk/sprint with
## momentum that fades, jumps that scale with speed, a slide that adds speed,
## wall-jumps, crouch, and a hard speed cap. Numbers live in the tuning resource.
## Jumping, sliding and sprinting are only available outside attacks and casts.
func _move(delta: float, intent: PlayerIntent, move_dir: Vector3) -> void:
	var t: CombatTuning = GameData.tuning
	var on_floor := is_on_floor()
	# Solid to enemies again after a dodge cut short (a parry) or the Ice Snake's ride.
	if not abilities.spells.riding() and state not in [State.DODGE, State.CHAIN]:
		collision_mask = 0b101
	if flying:
		var fly := FLY_SPEED * (3.0 if intent.sprint else 1.0)
		velocity = move_dir.normalized() * fly
		velocity.y = fly * 0.7 * (float(intent.jump_held) - float(intent.dodge_held))
		_finish_move(delta)
		return
	if swimming:
		_swim(delta, intent, move_dir)
		return
	if abilities.lance_push() != Vector3.ZERO:  # a beam at the ground in mid-air carries you
		velocity = abilities.lance_push()
		_finish_move(delta)
		return
	if abilities.levitating():  # the Fire ultimate lifts you, eased up toward its top, and holds you there
		velocity = Vector3(0.0, clampf((abilities.hover_y - global_position.y) / maxf(t.ult_lift_time * 0.5, 0.05), -20.0, 20.0), 0.0)
		_finish_move(delta)
		velocity.y = 0.0  # you drop from rest when it lets go
		return
	if abilities.spells.riding():  # the Ice Snake carries you: it never stops; WASD steers, the look climbs or dives
		var look := look_direction()
		# WASD steers it, camera-relative (user, 2026-12-05); with no key held it keeps straight on.
		facing = _turn_toward(move_dir if move_dir.length() > 0.1 else facing, t.ice_snake_turn * delta)
		velocity = facing * t.ice_snake_speed * sqrt(1.0 - look.y * look.y) + Vector3.UP * look.y * t.ice_snake_speed
		var low := abilities.spells.ride_floor()
		var high := abilities.spells.ride_ceiling()
		if global_position.y < low:  # never down into the ground
			velocity.y = maxf(velocity.y, (low - global_position.y) / 0.15)
		elif global_position.y > high:
			velocity.y = minf(velocity.y, 0.0)
		collision_mask = 0b001  # over the enemies, not into them
		_finish_move(delta)
		return
	if not on_floor:
		velocity.y -= t.gravity * delta * (t.fall_gravity_mult if velocity.y < 0.0 else 1.0)  # heavier on the way down: less float
		if race_id in GLIDERS and _thrown_left <= 0.0:
			velocity.y = maxf(velocity.y, -t.glide_fall_speed)  # a slow glide down
		_fall_speed = maxf(-velocity.y, 0.0)
	elif _fall_speed > 0.0:  # just touched down
		if _fall_speed >= t.landing_fx_speed:
			ElementFx.play_own("landing", global_position)
		_fall_speed = 0.0
	_wall_jump_timer = maxf(_wall_jump_timer - delta, 0.0)
	_touch_wall(delta)
	var speed_mult := stats.mult("move_speed_pct") * (1.0 - statuses.slow_fraction())
	var h := Vector2(velocity.x, velocity.z)

	if state == State.CHAIN and chain.mode in [Chain.Mode.PULL, Chain.Mode.SLING, Chain.Mode.ORBIT, Chain.Mode.PENDULUM, Chain.Mode.ZIP]:  # the chain hauls you to a big one, or up a wall
		velocity = chain.pull_velocity()
		_finish_move(delta)
		return
	if state == State.DODGE:
		velocity.x = _dodge_dir.x * t.dodge_speed * dodge_speed_mult
		velocity.z = _dodge_dir.z * t.dodge_speed * dodge_speed_mult
		_finish_move(delta)
		return

	var free := state == State.FREE
	var nimble := free or state in [State.GRAB, State.CHAIN]  # you can jump and slide with something on your hand or chain
	var chained := state == State.CHAIN  # the chain never slows you (user, 2026-11-19)
	var factor := 1.0 if free or chained else (t.attack_move_factor if state in [State.LIGHT, State.CAST] else (t.heavy_move_factor if state == State.HEAVY else (t.grab_move_factor * (t.large_carry_factor if grabber.carrying_large() else 1.0) if state == State.GRAB else 0.0)))
	var riding := mount != null and mount.riding
	if riding:
		factor = 1.0 if free else 0.6  # a mount keeps moving while you swing
	var sprinting := intent.sprint and (free or chained or riding) and (riding or _can_sprint())
	_sprinting = sprinting and not riding and move_dir.length() > 0.1
	_was_sprinting = sprinting and not riding
	if sprinting and not riding and move_dir.length() > 0.1:
		spend_stamina(t.sprint_stamina * delta)
	var skip_update := false
	var jumped := false
	if on_floor:
		_wall_run_left = t.wall_run_time

	if riding:
		# A mount jumps (no sliding or wall-jumps), as high as its own jump; some jump again in the air.
		if on_floor:
			_mount_air_jump = true
		if intent.jump and (on_floor or (_mount_air_jump and mount.double_jump())):
			if not on_floor:
				_mount_air_jump = false
			velocity.y = mount.jump_speed() * (t.glide_jump_mult if race_id in GLIDERS else 1.0)
	elif nimble and _jump_now(intent, delta, on_floor):
		jumped = true
		# Ground jump, with a small speed boost if it cancels a slide.
		if is_sliding:
			var boosted := minf(h.length() + t.slide_jump_speed_gain, t.max_speed)
			var hd := h.normalized()
			velocity.x = hd.x * boosted
			velocity.z = hd.y * boosted
			skip_update = true
		var current := Vector2(velocity.x, velocity.z).length()
		velocity.y = minf(t.jump_velocity_base + current * t.jump_speed_scale, t.jump_velocity_max) * _jump_power
		if race_id in GLIDERS:
			velocity.y *= t.glide_jump_mult
		is_sliding = false
		is_crouching = false
	elif nimble and intent.jump and not on_floor and _wall_grace > 0.0 and _wall_jump_timer <= 0.0:
		# Wall jump (user, 2026-11-20): up and out off the wall, keeping speed along it, and the wall run back.
		var horizontal := Vector3(velocity.x, 0.0, velocity.z)
		var along := horizontal - _wall_normal * horizontal.dot(_wall_normal)
		velocity.y = t.wall_jump_up
		var out := along + _wall_normal * t.wall_jump_push
		velocity.x = out.x
		velocity.z = out.z
		_wall_jump_timer = t.wall_jump_cooldown
		_wall_grace = 0.0
		_wall_run_left = t.wall_run_time
		wall_running = false
		climbing = false
		is_sliding = false
		is_crouching = false
		skip_update = true
		jumped = true

	elif nimble and intent.jump and not on_floor and not _double_jumped and god_moves.has_double_jump():
		# The god's double jump (user, 2026-12-05): once in the air until you land, however you got there.
		_double_jumped = true
		jumped = true
		god_moves.on_double_jump(move_dir if move_dir.length() > 0.1 else facing)
	if on_floor:
		_double_jumped = false

	if _wall_move(delta, intent, move_dir, nimble and not jumped, on_floor, speed_mult):
		return
	if _wall_jump_timer > 0.0 and not on_floor:
		skip_update = true  # just off a wall: its push carries you a moment before you steer again

	if nimble and intent.slide and on_floor and not is_sliding and not is_crouching:
		if move_dir.length() > 0.0:
			is_sliding = true
			_slide_time = 0.0
			_slide_timer = t.slide_duration_sprint if sprinting else t.slide_duration
			_slide_dir = move_dir.normalized()
			var boosted_speed := minf(h.length() + t.slide_speed_gain, t.max_speed)
			velocity.x = _slide_dir.x * boosted_speed
			velocity.z = _slide_dir.z * boosted_speed
		else:
			is_crouching = true
	if is_crouching and (not intent.slide_held or not on_floor or not free):
		is_crouching = false

	if not skip_update:
		if is_sliding:
			_slide_timer -= delta
			var slide_speed := maxf(Vector2(velocity.x, velocity.z).length() - t.slide_friction * delta, 0.0)
			velocity.x = _slide_dir.x * slide_speed
			velocity.z = _slide_dir.z * slide_speed
			if _slide_timer <= 0.0 or not on_floor or slide_speed <= 0.5:
				is_sliding = false
		elif is_crouching:  # sneaking: slow
			velocity.x = move_dir.x * t.crouch_speed
			velocity.z = move_dir.z * t.crouch_speed
		else:
			var base_speed: float = mount.speed(sprinting) * _road_factor() if riding else (t.sprint_speed if sprinting else t.move_speed)
			var target := base_speed * speed_mult * factor
			var current := Vector2(velocity.x, velocity.z).length()
			if move_dir.length() > 0.0 and factor > 0.0:
				var d := move_dir.normalized()
				# Above target speed (momentum from a slide or wall jump): keep steering, let it fade:
				# quickly on the ground, the way feet grip (user, 2026-11-09: no sliding), slowly in the air.
				var decay := t.ground_friction if on_floor else t.momentum_decay
				if current > target or not on_floor:
					var new_speed := maxf(current - decay * delta, target) if current > target else target
					velocity.x = d.x * new_speed
					velocity.z = d.z * new_speed
				else:  # weight (user, 2026-11-24): feet push up to speed and through turns, not instantly
					var v := Vector2(velocity.x, velocity.z).move_toward(Vector2(d.x, d.z) * target, t.ground_accel * delta)
					velocity.x = v.x
					velocity.z = v.y
			elif on_floor:
				# No input on the ground: friction to a stop.
				var hd := Vector2(velocity.x, velocity.z).normalized()
				var slowed := maxf(current - t.ground_friction * delta, 0.0)
				velocity.x = hd.x * slowed
				velocity.z = hd.y * slowed
			# Airborne with no input: keep momentum.

	var cap := Vector2(velocity.x, velocity.z)
	if cap.length() > t.max_speed:
		cap = cap.normalized() * t.max_speed
		velocity.x = cap.x
		velocity.z = cap.y
	if free and Vector2(velocity.x, velocity.z).length() > 0.5 and move_dir.length() > 0.1:
		facing = _turn_toward(move_dir, 14.0 * delta)
	if free and _first_person():
		# First person (user, 2026-11-19): you face where you look and strafe, so a swing lands on what's in view.
		facing = _turn_toward(Vector3(-sin(intent.aim_yaw), 0.0, -cos(intent.aim_yaw)), 20.0 * delta)
	if abilities.beaming():  # the beam turns with your aim while the legs keep walking
		facing = _turn_toward(Vector3(-sin(intent.aim_yaw), 0.0, -cos(intent.aim_yaw)), 12.0 * delta)
	_finish_move(delta)


## Remembers the wall (world, not an enemy) the last move touched, for wall_grace s.
func _touch_wall(delta: float) -> void:
	_wall_grace = maxf(_wall_grace - delta, 0.0)
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var n := c.get_normal()
		var body := c.get_collider() as CollisionObject3D
		if absf(n.y) < 0.3 and body != null and body.collision_layer & 0b001:
			_wall_normal = Vector3(n.x, 0.0, n.z).normalized()
			_wall_climbable = body.is_in_group("climbable")
			_wall_grace = GameData.tuning.wall_grace
			return


## Climbing and wall running (user, 2026-11-20). Push into a rough wall and you climb it, popping
## up over the top; in the air, move along any wall fast enough and you run on it a while.
## True when it moved you this frame.
func _wall_move(delta: float, intent: PlayerIntent, move_dir: Vector3, can: bool, on_floor: bool, speed_mult: float) -> bool:
	var t: CombatTuning = GameData.tuning
	var was_climbing := climbing
	var was_running := wall_running
	climbing = false
	wall_running = false
	var touching := can and _wall_grace > 0.0 and move_dir.length() > 0.1
	var into := move_dir.normalized().dot(-_wall_normal) if touching else 0.0
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	var along := flat - _wall_normal * flat.dot(_wall_normal)
	if touching and _wall_climbable and into > 0.5:
		climbing = true
		velocity = -_wall_normal * 1.5 + Vector3.UP * t.climb_speed * speed_mult  # pressed to it, going up
		facing = _turn_toward(-_wall_normal, 14.0 * delta)
	elif touching and not on_floor and into > -0.3 and _wall_run_left > 0.0 and (was_running or along.length() >= t.wall_run_min_speed):
		wall_running = true
		_wall_run_left -= delta
		if not was_running:
			velocity.y = t.wall_run_lift  # level out: a jump's rise doesn't carry you up over the wall
		else:
			velocity.y += t.gravity * (1.0 - t.wall_run_gravity) * delta  # most of this frame's fall taken back
		var run := along.normalized() if along.length() > 0.1 else move_dir.normalized()
		var speed := maxf(along.length(), t.wall_run_speed * speed_mult)
		velocity.x = run.x * speed - _wall_normal.x * 1.5
		velocity.z = run.z * speed - _wall_normal.z * 1.5
		facing = _turn_toward(run, 14.0 * delta)
	elif was_climbing and not on_floor and not intent.jump:
		velocity.y = maxf(velocity.y, t.climb_top_pop)  # over the top
		return false
	else:
		return false
	is_sliding = false
	is_crouching = false
	_finish_move(delta)
	return true


func _first_person() -> bool:
	return is_instance_valid(Combat.camera_rig) and Combat.camera_rig.get("first_person") == true and Combat.camera_rig.get("target") == self


## Turns `facing` toward `dir` by the fraction `amount` (works for any turn,
## including a full about-face, which a vector slerp can't do).
func _turn_toward(dir: Vector3, amount: float) -> Vector3:
	var from := atan2(facing.x, facing.z)
	var to := atan2(dir.x, dir.z)
	var a := lerp_angle(from, to, clampf(amount, 0.0, 1.0))
	return Vector3(sin(a), 0.0, cos(a))


## Adds knockback, moves, and turns the body to face `facing`.
## Height of the first solid floor (terrain, bridge, roof) under (x, z), casting
## down from `from_y`; -INF if there is none.
## From `from` to what the crosshair is on. Straight ahead if it's unknown, or behind you
## (the crosshair on something between the camera and you).
## Where a shot from `from` should head to land on the crosshair (user, 2026-11-05: you aim,
## nothing aims for you). A shot that drops (`drop` m/s², arrows) at `speed` m/s is aimed that
## much higher, so it falls onto the point you picked.
func aim_direction(from: Vector3, speed := 0.0, drop := 0.0) -> Vector3:
	if _crosshair == Vector3.INF or (_crosshair - from).length() < 0.5:
		return facing
	var at := _crosshair
	if drop > 0.0 and speed > 0.0:
		var t := from.distance_to(at) / speed
		at += Vector3.UP * 0.5 * drop * t * t
	var to := (at - from).normalized()
	return to if to.dot(facing) > 0.1 else facing


var _aim_yaw := 0.0
var _aim_pitch := 0.0


## Straight where the camera looks, up and down too.
func look_direction() -> Vector3:
	return Vector3(-sin(_aim_yaw) * cos(_aim_pitch), sin(_aim_pitch), -cos(_aim_yaw) * cos(_aim_pitch))


## Winding up a throw, you lean with where you look: the crosshair shows and the view narrows.
func aims_with_body() -> bool:
	return throw_charge >= 0.0 or GameData.text(_weapon, "weapon_class") in GameData.SIDEARM_CLASSES  # a bow or staff too (Pantheon Valley)


## The throw key (G, user 2026-11-20): press it with a weapon in hand to wind up, hold it to put
## more force in (weapon_throw_charge_time), let go to throw.
func _update_throw(delta: float, intent: PlayerIntent) -> void:
	if intent.throw and state == State.FREE and weapon_id != GameData.FISTS:
		throw_charge = 0.0
		if visual != null:  # draws back on the weapon's throw clip and waits there until you let go
			var wind := GameData.tuning.weapon_throw_charge_time
			visual.play_strike(_throw_clip(), wind, wind + GameData.tuning.cast_clip_time, true)
	if throw_charge < 0.0:
		return
	if state != State.FREE or weapon_id == GameData.FISTS:
		throw_charge = -1.0
	elif intent.throw_held:
		throw_charge = minf(1.0, throw_charge + delta / GameData.tuning.weapon_throw_charge_time)
	else:
		throw_weapon(intent.aim_yaw)


## Throws the weapon in your hand where the crosshair is, with the wound-up force: it goes through
## every enemy in its path, pins them to walls like the old bow's bolt (Enemy.launch_from_hit: a
## heavy Missile hit), and lies where it lands to be picked up again, or sticks in the wall it hits. Your hands are empty after.
func throw_weapon(aim_yaw: float) -> Projectile:
	if weapon_id == GameData.FISTS:
		return null
	var t: CombatTuning = GameData.tuning
	var force := clampf(throw_charge, 0.0, 1.0)
	throw_charge = -1.0
	_face_yaw(aim_yaw)
	var speed := lerpf(t.weapon_throw_speed, t.weapon_throw_speed_max, force)
	var info := make_hit(moveset._base(self) * t.weapon_throw_damage_mult * (1.0 + force), "Physical", "Missile", null, DamageInfo.Kind.HEAVY)
	info.knockback = t.knockback_heavy
	info.hitstop = t.hitstop_heavy
	info.shake = t.shake_light
	info.pin_weapon = weapon_id
	var from := global_position + Vector3.UP * 1.3 + facing * 0.6
	var p := Projectile.fire(from, aim_direction(from, speed, t.weapon_throw_drop), speed, info, Color.WHITE, 999)
	if p == null:
		return null
	p.aimed = true
	p.drop = t.weapon_throw_drop
	p.radius = 0.8
	p.lifetime = 8.0
	p.on_hit = _after_weapon_hit
	var thrown := weapon_id
	var root: Node = Combat.effects_root
	var dir := p.velocity.normalized()
	p.on_land = func(at: Vector3, normal: Vector3) -> void:
		if normal.y > 0.7:  # on the floor: it lies there to be taken again
			WeaponPickup.make(thrown, root, at)
			return
		WeaponPickup.stick(thrown, root, at, dir)  # in a wall it stays (user, 2026-11-20), and a new one is laid out
		if root is Arena:
			root.spawn_weapon(thrown)
	p._mesh.queue_free()  # the weapon itself flies, not a bolt
	p._mesh = null
	var spin := WeaponPickup.add_model(p, weapon_id)
	if spin != null and GameData.text(_weapon, "weapon_class") != "Polearm":  # a spear flies point first; the rest turn end over end
		spin.create_tween().set_loops().tween_property(spin, "rotation:x", -TAU, 0.3).from(0.0)
	_cast_clip = _throw_clip()
	_cast_slow = 1.0
	if visual != null:
		visual.release_strike()
	equip(GameData.FISTS)
	_set_state(State.CAST)
	return p


## The weapon in hand's throw clip (WeaponMoveset.throw_anim), or the shared Throw if the rig lacks it.
func _throw_clip() -> String:
	var clip := moveset.throw_anim()
	return clip if visual != null and visual.anim != null and visual.anim.has_animation(clip) else "Throw"


## Where the camera looks.
func camera_focus() -> Vector3:
	if _thrown_left > 0.0 and visual != null:
		var hips: PhysicsBody3D = visual.ragdoll_hips()
		if hips != null:
			return hips.global_position - Vector3.UP * 0.9
	if mount != null and mount.riding:  # the view (and the crosshair) rise with the saddle
		return global_position + Vector3.UP * maxf(mount.seat_height() - 1.0, 0.0)
	return global_position


## A hit draws blood.
func bleeds() -> bool:
	return true


func floor_below(x: float, z: float, from_y: float) -> float:
	if not is_inside_tree():
		return -INF
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, from_y, z), Vector3(x, from_y - 200.0, z), 0b001)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return hit.position.y if hit else -INF


func _finish_move(delta: float) -> void:
	velocity += _knock
	_knock = _knock.move_toward(Vector3.ZERO, GameData.tuning.knockback_friction * delta * 2.0)
	var going := velocity
	_kick_rubble(going)
	move_and_slide()
	_step_up(going)
	velocity -= _knock
	_try_vault()
	rotation.y = atan2(-facing.x, -facing.z)
	var body := get_node_or_null("Body") as Node3D
	if body != null:
		var low := 0.6 if (is_sliding or is_crouching) else 1.0
		body.scale.y = lerpf(body.scale.y, low, clampf(12.0 * delta, 0.0, 1.0))


## True while sliding or crouching (the camera lowers).
func is_low() -> bool:
	return is_sliding or is_crouching


# ---------------------------------------------------------------- weapon

func _combo_hits() -> int:
	return maxi(1, int(GameData.num(_weapon, "light_combo_hits", 3)))


func _light_duration() -> float:
	var aps := GameData.num(_weapon, "weapon_attacks_per_sec", 1.2)
	# Melee light attacks are light_speed_mult faster (combat feel plan, 2026-11-18); each class keeps
	# its own pace from the sheet (Twin fastest, Heavy slowest).
	var quick: float = GameData.tuning.light_speed_mult
	return 1.0 / maxf(aps * stats.mult("attack_speed_pct") * moveset.swing_speed() * quick, 0.01)  # a 0 in the data can't stall the swing


## 0..1 while you're charging a heavy or winding up a throw (the HUD's charge bar), -1 otherwise.
func charge_shown() -> float:
	if throw_charge >= 0.0:
		return throw_charge
	return heavy_charge if state == State.HEAVY and not _hit_done and heavy_charge > 0.0 else -1.0


## The heavy's windup and recovery, quicker with a quicker moveset (swords).
func _heavy_windup() -> float:
	return GameData.tuning.heavy_windup / maxf(stats.mult("attack_speed_pct") * moveset.swing_speed(), 0.01)


func _heavy_recovery() -> float:
	return GameData.tuning.heavy_recovery / maxf(moveset.swing_speed(), 0.01)


var grabber := Grabber.new(self)
var chain := Chain.new(self)
var cleave := Cleave.new(self)  ## the blades' charged heavy (Small Magic overhaul)


## Where `e` should be while you hold it (in your hand or on the chain), or INF if you don't.
func hold_point_for(e: Node3D) -> Vector3:
	if grabber.held == e:
		return grabber.hold_point()
	return chain._hold_at if chain.mode == Chain.Mode.SWING and chain.target == e else Vector3.INF  # on the rope it's a loose body, not held


## A minion the chain reeled in lands in your hand: the hand grab from here on.
func _take_into_hand(e: Node3D) -> void:
	state = State.FREE  # not through _set_state: the chain has already let go
	if e is Enemy and e.health.hp <= _boosted(moveset._base(self), "Physical", _category(), e):
		_punch_apart(e)  # a light hit would kill it: one punch and it bursts (user, 2026-11-19)
		return
	grabber.grab(e)
	_set_state(State.GRAB)


## A reeled-in minion a light hit would kill: you punch it and it bursts apart, chunks and blood.
func _punch_apart(e: Enemy) -> void:
	var t: CombatTuning = GameData.tuning
	if visual != null:
		visual.play_strike("Melee_Unarmed_Attack_Punch_A", 0.05, 0.3)
	var at: Vector3 = e.global_position + Vector3.UP * e.size_scale
	var info := DamageInfo.make(e.health.hp + 1.0, "Physical", DamageInfo.Kind.HEAVY, self)
	info.no_launch = true
	info.hitstop = t.hitstop_heavy
	info.shake = t.shake_heavy
	Combat.deal(e, info)
	e.visible = false  # nothing left of it but the pieces
	var color: Color = Color(0.55, 0.03, 0.04) if e.bleeds() else Color(0.8, 0.78, 0.7)
	for k in 8:
		var out := Vector3(cos(k * TAU / 8.0), 0.6 + 0.3 * (k % 2), sin(k * TAU / 8.0)) + facing
		Vfx.chunk(at, out * 5.0, color, 0.18)
	Vfx.burst(at, 1.3, Color(color, 0.85), 0.2)
	if e.bleeds():
		Vfx.blood(at, facing, t.blood_kill_drops * 3)
		Vfx.blood_stains(e.global_position, facing, t.blood_stains_per_hit * 2, 1.6)


var _light_hold := -1.0  ## seconds light attack has been held since its press (a grab?), -1 = not waiting


## Grabs the minion in reach, if there is one; else fires the chain at what's in the crosshair.
func _try_grab(intent: PlayerIntent = null) -> bool:
	var e := grabber.target()
	if e is Enemy and (e as Enemy).is_broken():
		_finisher(e)
		return true
	if e == null:
		var far: Node3D = chain.find_target(intent) if intent != null else null
		if far == null:
			return false
		var aim: Vector3 = far.global_position - global_position
		_face_yaw(atan2(-aim.x, -aim.z))
		_set_state(State.CHAIN)
		chain.fire(far, intent)
		if visual != null:  # the arm thrown out and held there while the chain flies and holds
			visual.play_strike("Melee_Unarmed_Attack_Punch_A", 0.06, 0.3, true)
		return true
	var to: Vector3 = e.global_position - global_position
	_face_yaw(atan2(-to.x, -to.z))
	grabber.grab(e)
	_set_state(State.GRAB)
	if visual != null:  # the lunging punch, its hands landing within 0.1 s (the horde puncher's grab)
		visual.play_strike("Melee_Unarmed_Attack_Punch_A", GameData.tuning.grab_clamp_time, GameData.tuning.grab_clamp_time + 0.1)
	return true


func _start_light(aim_yaw: float) -> void:
	if _combo_timer <= 0.0:
		_combo_index = 0
	_face_yaw(aim_yaw)
	_set_state(State.LIGHT)
	Sfx.play("swing", global_position + Vector3.UP)
	_lunge_to_target()
	_swing_visual(_light_duration() * GameData.tuning.light_windup_fraction, _combo_index % 2 == 0)


## Steps you toward the nearest enemy in your swing's arc, up to hit_lunge_m, stopping hit_lunge_stop short.
func _lunge_to_target() -> void:
	var t: CombatTuning = GameData.tuning
	if t.hit_lunge_m <= 0.0 or moveset == null:
		return
	var best: Node3D = null
	var best_d := INF
	for e in enemies_in_arc(moveset._reach(self) + t.hit_lunge_m, t.light_arc_degrees):
		var d: float = ((e.global_position - global_position) * Vector3(1, 0, 1)).length()
		if d < best_d:
			best_d = d
			best = e
	var gap := best_d - t.hit_lunge_stop
	if best != null and gap > 0.1:
		lunge(((best.global_position - global_position) * Vector3(1, 0, 1)).normalized() * minf(gap, t.hit_lunge_m))


func _start_heavy(aim_yaw: float) -> void:
	heavy_charge = 0.0
	_face_yaw(aim_yaw)
	_set_state(State.HEAVY)
	_raise_visual(_heavy_windup())


func _do_light_hit() -> void:
	var finisher := _combo_index >= _combo_hits() - 1
	moveset.light_hit(self, finisher)
	if finisher:
		god_moves.on_finisher()


func _do_heavy_hit() -> void:
	if visual != null:
		visual.release_strike()
	Sfx.play("swing_heavy", global_position + Vector3.UP)
	moveset.heavy_hit(self)
	god_moves.on_heavy(global_position + facing * 2.0)


## Whether you're sprinting and moving this frame (Storm Caller's Static Charge builds on it).
func is_sprinting() -> bool:
	return _sprinting


## Cleave let go: the swing plays out and recovers like a heavy, but the cut (Cleave.release) is the hit.
func cleave_released() -> void:
	_hit_done = true
	_heavy_hit_at = _state_time
	if visual != null:
		visual.release_strike()
	Sfx.play("swing_heavy", global_position + Vector3.UP)


## Heavy damage multiplier, with the charge.
func heavy_mult() -> float:
	var t: CombatTuning = GameData.tuning
	return t.heavy_multiplier * (1.0 + heavy_charge * t.heavy_charge_bonus)


func _can_sprint() -> bool:
	if stamina <= 0.0:
		winded = true
	elif winded and stamina >= max_stamina * GameData.tuning.sprint_recover_pct / 100.0:
		winded = false
	return not winded


func spend_stamina(amount: float) -> void:
	if no_stamina:
		return  # the arena: no stamina for now (user, 2026-11-19), a pure fight and movement ground
	stamina = maxf(0.0, stamina - amount)
	_stamina_used_msec = Combat.now_msec()


## Deals one swing's damage to every target. Used by every weapon moveset.
func hit_targets(targets: Array, base: float, kind: DamageInfo.Kind, knockback: float, knockdown: bool,
		hitstop: float, shake: float, impact: Vector3, damage_type := "Physical", explosive := false, god_blast := true, launch := true, with_element := false, events: Variant = null, knock_on := false) -> void:
	if kind == DamageInfo.Kind.HEAVY:  # a charged heavy hits harder and knocks farther (user, 2026-11-05)
		knockback *= 1.0 + heavy_charge * GameData.tuning.heavy_charge_knockback
		if damage_type == "Physical" and god_blast:  # your god's explosion where a weapon heavy lands, hit or miss (user, 2026-11-08); not for spells, thrown bodies or items (2026-11-19)
			ElementFx.area(element(), impact, 2.0)  # yours (fire_explosion.tscn ...) as built, else a burst in its color
	var landed: Array = []
	var weapon_hit := damage_type == "Physical" and god_blast  # a weapon or fist swing, not a spell, body or item
	if weapon_hit:
		base *= GameData.tuning.weapon_damage_mult
	for e in targets:
		var info := make_hit(base, damage_type, _category(), e, kind)
		info.knockback = knockback
		info.knockdown = knockdown
		info.explosive = explosive
		info.no_launch = not launch
		info.knock_on = knock_on
		var away: Vector3 = e.global_position - global_position
		away.y = 0.0
		info.knockback_dir = away.normalized() if away.length() > 0.05 else facing
		info.hitstop = hitstop if landed.is_empty() else 0.0
		info.shake = shake if landed.is_empty() else 0.0
		var dealt := Combat.deal(e, info)
		if not knock_on:  # a body you threw doesn't carry your god's fire (user, 2026-12-23)
			_after_weapon_hit(e, info, dealt)
		if weapon_hit or with_element:  # the chain carries your element too (user, 2026-11-27)
			_element_hit(e, info)
		if weapon_hit:
			god_moves.on_weapon_hit(e, info)
		landed.append(e)
	if landed.is_empty():
		return
	# Godly gifts (Pantheon Valley): each landed swing fires its events, per enemy and once per swing.
	if events == null:  # not given: from the kind of blow ([] = none)
		events = []
		if kind == DamageInfo.Kind.LIGHT:
			events = ["on_light_hit", "on_combo_finisher"] if state == State.LIGHT and _combo_index >= _combo_hits() - 1 else ["on_light_hit"]
		elif kind == DamageInfo.Kind.HEAVY:
			events = ["on_heavy_hit"]
	for event in events:
		for e in landed:
			godly_gifts.trigger(event, {"target": e, "position": e.global_position, "phase": "target"})
		godly_gifts.trigger(event, {"target": landed[0], "position": impact, "phase": "swing", "targets": landed})


## The element riding a weapon hit: a share of its damage in your god's element, its burst and status.
func _element_hit(e: Node, hit: DamageInfo) -> void:
	var el := element()
	var share := GameData.tuning.element_hit_share
	if el == "" or share <= 0.0 or not is_instance_valid(e) or e.is_dead():
		return
	var info := DamageInfo.make(hit.amount * share, el, DamageInfo.Kind.ABILITY, self)
	info.category = "Magic"
	info.no_launch = true
	if not GameData.status(el.to_lower()).is_empty():
		info.with_status(el.to_lower())
	Combat.deal(e, info)


var _jump_charging := false
var _jump_hold := 0.0
var _jump_power := 1.0


## Holding jump jumps higher (user, 2026-11-05): a tap is 100%, held it rises to jump_charge_max
## at jump_charge_time; you jump when you let go (or at the top). True on the tick to jump.
var _jump_tapped := false
var _double_jumped := false  ## the god's double jump is spent until you land


func _jump_now(intent: PlayerIntent, delta: float, on_floor: bool) -> bool:
	var t: CombatTuning = GameData.tuning
	if intent.jump and on_floor:
		_jump_charging = true
		_jump_hold = 0.0
		_jump_tapped = false
	if not _jump_charging:
		return false
	if not on_floor:
		_jump_charging = false
		return false
	if not intent.jump_held:
		_jump_tapped = _jump_tapped or _jump_hold < t.jump_crouch_min  # let go during the knee bend: a normal jump
	if (intent.jump_held and _jump_hold < t.jump_charge_time) or _jump_hold < t.jump_crouch_min:
		_jump_hold += delta  # crouched, gathering the jump (a tap still bends the knees for a moment)
		return false
	_jump_charging = false
	_jump_power = 1.0 if _jump_tapped else lerpf(1.0, t.jump_charge_max, clampf(_jump_hold / maxf(t.jump_charge_time, 0.01), 0.0, 1.0))
	_pick_jump_clips()
	return true


## True while you wind up a throw: the crosshair shows and the view narrows.
var aiming := false


## The god's on-hit passive, for any weapon hit.
func _after_weapon_hit(target: Node, _info: DamageInfo, _dealt: float) -> void:
	_weapon_hits += 1
	_god_passive_on_hit(target)


## Moves the player by `offset`, stopping at walls (Blade dash-slash).
## A quick dash by `offset` (the sword's heavy), over lunge_time rather than in one frame
## (playtest 2026-11-08: it looked like a teleport); walls stop it, enemies don't.
var _lunge_done := 0.0
var _lunge: Tween


func lunge(offset: Vector3) -> void:
	if _lunge != null:
		_lunge.kill()  # a new lunge takes over from where you are; the old one's leftover would throw you
	_lunge_done = 0.0
	_lunge = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_lunge.tween_method(_lunge_step.bind(offset), 0.0, 1.0, GameData.tuning.lunge_time)


func _lunge_step(f: float, offset: Vector3) -> void:
	var mask := collision_mask  # a dodge during the lunge keeps passing through enemies
	collision_mask = 0b001
	move_and_collide(offset * (f - _lunge_done))
	collision_mask = mask
	_lunge_done = f


## Builds outgoing damage with race, god and crit modifiers.
## `base` with your damage bonuses for this kind of hit on `target` (no crit).
func _boosted(base: float, damage_type: String, category: String, target: Node) -> float:
	var pct := stats.get_stat("damage_pct") + stats.get_stat(category.to_lower() + "_pct")
	if damage_type == "Physical":
		pct += GameData.num(_god, "dmg_physical_pct")
	elif damage_type == GameData.text(_god, "element"):
		pct += GameData.num(_god, "dmg_element_pct")
	elif damage_type == GameData.text(_god, "weak_element"):
		pct += GameData.num(_god, "weak_element_pct")
	pct += godly_gifts.damage_bonus_pct(target)
	return base * maxf(0.1, 1.0 + pct / 100.0)


func make_hit(base: float, damage_type: String, category: String, target: Node, kind: DamageInfo.Kind) -> DamageInfo:
	var info := DamageInfo.make(_boosted(base, damage_type, category, target), damage_type, kind, self)
	info.category = category
	return roll_crit(info)


## Your crit roll on a hit of yours: base_crit_chance % for base_crit_damage %, raised by godly gifts and
## level-ups. Every hit you deal rolls it, god moves and the ground you set burning included (user, 2026-12-18).
func roll_crit(info: DamageInfo) -> DamageInfo:
	var t: CombatTuning = GameData.tuning
	if RunRng.chance(t.base_crit_chance + stats.get_stat("crit_chance")):
		info.is_crit = true
		info.amount *= (t.base_crit_damage + stats.get_stat("crit_damage_pct")) / 100.0
	return info


func _category() -> String:
	return GameData.text(_weapon, "attack_category", "Melee")


## God passives that react to weapon hits. Each god gets one entry as it's built.
func _god_passive_on_hit(target: Node) -> void:
	match god_id:
		"forge_god":  # Fire Passive: every 3rd hit sets the target on Fire
			if _weapon_hits % 3 == 0:
				Combat.apply_status(target, "fire", 1, self)


func enemies_in_arc(reach: float, half_angle_deg: float) -> Array:
	var out: Array = []
	var cos_limit := cos(deg_to_rad(half_angle_deg))
	for e in Combat.weapon_targets(global_position, reach):
		var to: Vector3 = e.global_position - global_position
		to.y = 0.0
		if to.length() < 0.8 or to.normalized().dot(facing) >= cos_limit:
			out.append(e)
	return out


# ---------------------------------------------------------------- dodge and abilities

# ---------------------------------------------------------------- arena tactics (user, 2026-11-19)
## The endless arena turns these on: a dodge just as a blow lands slows time and powers up your
## next hits; the dodge key with no direction parries, whatever your weapon.
var perfect_dodge := false
var parry_for_all := false
var no_stamina := false  ## nothing costs stamina
var _perfect_done := false


func _perfect_dodge() -> void:
	_perfect_done = true
	HitStop.slow(GameData.tuning.perfect_dodge_slow_time, GameData.tuning.perfect_dodge_slow_scale)
	stats.add_timed("perfect_dodge", "damage_pct", GameData.tuning.perfect_dodge_bonus, GameData.tuning.perfect_dodge_buff_time)
	Vfx.ring(global_position + Vector3.UP * 0.1, 2.2, Color(0.5, 0.85, 1.0), 0.35)
	_flash(Color(0.55, 0.85, 1.0))
	stamina = minf(max_stamina, stamina + GameData.tuning.dodge_stamina_cost)  # the dodge was free


## A grab on a broken enemy (its gold "!"): finished on the spot, whatever its size.
func _finisher(e: Enemy) -> void:
	var to: Vector3 = e.global_position - global_position
	_face_yaw(atan2(-to.x, -to.z))
	if visual != null:
		visual.play_strike("Melee_Unarmed_Attack_Punch_A", GameData.tuning.grab_clamp_time, GameData.tuning.grab_clamp_time + 0.1)
	HitStop.slow(GameData.tuning.finisher_slow_time, GameData.tuning.finisher_slow_scale)
	var info := DamageInfo.make(e.health.hp + 1.0, "Physical", DamageInfo.Kind.HEAVY, self)
	info.knockback = GameData.tuning.knockback_heavy
	info.knockback_dir = to.normalized() if to.length() > 0.05 else facing
	info.shake = GameData.tuning.shake_heavy
	Combat.deal(e, info)
	screen_flash(Color(1.0, 0.8, 0.3, 0.35))
	Vfx.ring(e.global_position + Vector3.UP * 0.1, 2.0, Color(1.0, 0.8, 0.25), 0.35)
	health.heal(health.max_hp * 0.05)  # a little back for every finisher


func _start_dodge(dir: Vector3) -> void:
	_perfect_done = false
	spend_stamina(GameData.tuning.dodge_stamina_cost)
	_dodge_dir = dir.normalized()
	_ghost_at = 0.0
	_dodge_clip = dodge_clip(facing, _dodge_dir)
	if _dodge_clip == "Dodge_Forward":
		facing = _dodge_dir  # sideways and back you keep facing your foe
	_queued_light = false
	_set_state(State.DODGE)
	collision_mask = 0b001  # pass through enemies while dodging (after: a cancelled chain pull restores it)
	_reset_visual()
	statuses.consume("void")  # dodging shakes off one Void stack
	_slow_near()
	god_moves.on_dodge(_dodge_dir)


## Your dash slows the enemies and enemy shots within dash_slow_radius for dash_enemy_slow_time (user, 2026-11-20).
func _slow_near() -> void:
	var t: CombatTuning = GameData.tuning
	var until := Engine.get_physics_frames() + roundi(t.dash_enemy_slow_time * Engine.physics_ticks_per_second)
	for n in get_tree().get_nodes_in_group("enemies") + get_tree().get_nodes_in_group("projectiles"):
		if (n is Enemy or (n is Projectile and n.hostile)) 				and ((n.global_position - global_position) * Vector3(1, 0, 1)).length() <= t.dash_slow_radius:
			n.dash_slow_until = until


## The Guardian's signature move (DECISIONS 2026-11-16): the dodge key raises the shield
## instead of rolling. Only with the main weapon out: the shield is on the melee arm.
func parries() -> bool:
	return class_id() == "Guardian"


## Your class (Barbarian, Guardian, Rogue, Lancer): the main weapon's class_name.
func class_id() -> String:
	return GameData.text(_weapon, "class_name")


func _start_parry(aim_yaw: float) -> void:
	spend_stamina(GameData.tuning.parry_stamina_cost)
	_face_yaw(aim_yaw)  # the shield faces where you look
	_queued_light = false
	_set_state(State.PARRY)


## Whether the shield turns this hit (called while the shield is up): an enemy's blow or shot,
## from the front, early in the raise.
func _parries_hit(info: DamageInfo) -> bool:
	return info.kind == DamageInfo.Kind.ENEMY and _state_time < GameData.tuning.parry_window \
		and facing.dot(info.knockback_dir) < 0.0


## A parried blow: the attacker reels, and you get a short window of faster, harder light attacks.
func _parry(attacker: Node) -> void:
	var t: CombatTuning = GameData.tuning
	if is_instance_valid(attacker) and attacker.has_method("parried"):
		attacker.parried()
	stats.add_timed("riposte_speed", "attack_speed_pct", t.riposte_speed_pct, t.riposte_time)
	stats.add_timed("riposte_damage", "melee_pct", t.riposte_damage_pct, t.riposte_time)
	_combo_index = 0  # the follow-up starts a fresh combo
	_set_state(State.FREE)  # attack right away
	Sfx.play("parry", global_position + Vector3.UP * 1.2, 2.0)
	Combat.shake(t.shake_player_hit * 0.5)
	_flash(Color(1.0, 0.9, 0.5))


# ---------------------------------------------------------------- aiming spells

var _aim_slot := ""  ## the spell whose key you hold to aim it ("" = none)
var _aim_ring: MeshInstance3D


func _slot_held(intent: PlayerIntent, slot: String) -> bool:
	return {"Signature": intent.signature_held, "Special": intent.special_held, "Ultimate": intent.ultimate_held}[slot]


## While a spell's key is held: a ring on the ground shows where it will land (at your feet for one
## that goes off around you); release casts it there.
func _update_aim(intent: PlayerIntent) -> void:
	if _aim_slot == "":
		return
	var slot := _aim_slot
	if is_dead() or state == State.DODGE or abilities.ready_in(slot) > 0.0:
		_stop_aiming()
		return
	var point := aim_target(intent.aim_point, slot)
	if GameData.text(abilities.defs.get(slot, {}), "shape") != "Magma":  # the Fireball aims by the crosshair, no ground ring
		_show_aim_ring(slot, point)
	if not _slot_held(intent, slot):
		_stop_aiming()
		if state == State.FREE:
			var to := point - global_position
			_cast(slot, atan2(-to.x, -to.z) if Vector2(to.x, to.z).length() > 0.5 else intent.aim_yaw, point)


## The ring on the ground where spell `slot` will land, at `point`.
func _show_aim_ring(slot: String, point: Vector3) -> void:
	if _aim_ring == null:
		_aim_ring = MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.9
		torus.outer_radius = 1.0
		_aim_ring.mesh = torus
		_aim_ring.material_override = Vfx.material(Color(ElementFx.color(GameData.text(abilities.defs.get(slot, {}), "damage_type", "Fire")), 0.8))
		_aim_ring.top_level = true
		add_child(_aim_ring)
	var r := abilities.aim_radius(slot)
	_aim_ring.global_position = point + Vector3.UP * 0.15
	_aim_ring.scale = Vector3(r, 1.0, r)


## Placing Kaminari's pillars: the ring shows where the next goes; a click puts it there, and the
## last one casts the ultimate.
func _update_pillar_aim(intent: PlayerIntent) -> void:
	var point := aim_target(intent.aim_point, "Ultimate")
	_show_aim_ring("Ultimate", point)
	if not intent.light:
		return
	if abilities.spells.pillars_placed() + 1 >= GameData.tuning.cage_pillars and stamina < GameData.tuning.ultimate_stamina:
		return  # too tired for the last pillar: placing it would start the cage unpaid
	var to := point - global_position
	var yaw := atan2(-to.x, -to.z) if Vector2(to.x, to.z).length() > 0.5 else intent.aim_yaw
	if not abilities.spells.place_pillar(point):
		_stop_aiming()
		_cast("Ultimate", yaw, point)
	# You throw each bolt down where you clicked (user, 2026-11-20).
	_face_yaw(yaw)
	var t: CombatTuning = GameData.tuning
	cast_again("Throw", t.cage_throw_windup, t.cage_throw_windup + 0.3)


func _stop_aiming() -> void:
	_aim_slot = ""
	if _aim_ring != null:
		_aim_ring.queue_free()
		_aim_ring = null


## Whether a spell aimed now shoots forward (a beam, a thrown ball, a fan): the crosshair shows.
func aiming_a_shot() -> bool:
	return _aim_slot != "" and GameData.text(abilities.defs.get(_aim_slot, {}), "shape") in ["Beam", "Magma", "Fan"]


## The crosshair shows whenever something is aimed (user, 2026-11-20): your weapon wound up to throw,
## a minion or item in your hand or swinging on the chain, a spell that shoots forward, a beam firing.
func crosshair_shown() -> bool:
	return aims_with_body() or state == State.GRAB or aiming_a_shot() or abilities.beaming() or abilities.spells.holding_magma() \
		or (state == State.CHAIN and chain.mode in [Chain.Mode.ROPE, Chain.Mode.YANK, Chain.Mode.SWING])


## A spell's second move (the Magma ball's throw): you stay casting `seconds` more, the clip's
## blow landing `windup` s in.
func cast_again(clip: String, windup: float, seconds: float) -> void:
	_cast_clip = clip if visual != null and visual.anim != null and visual.anim.has_animation(clip) else "Throw"
	_cast_slow = seconds / GameData.tuning.cast_hold_time
	_set_state(State.CAST)
	if visual != null:
		visual.play_strike(_cast_clip, windup, seconds)


## Where an aimed spell lands: the camera's ground point, pulled in to its reach (none: at your
## feet) and dropped onto the floor below it.
func aim_target(camera_point: Vector3, slot := "Ultimate") -> Vector3:
	var p := camera_point if camera_point != Vector3.INF else global_position + facing * 6.0
	var flat := Vector3(p.x - global_position.x, 0.0, p.z - global_position.z)
	var reach := abilities.aim_reach(slot)
	if flat.length() > reach:
		flat = flat.normalized() * reach
	p = global_position + flat
	var ground := floor_below(p.x, p.z, global_position.y + 30.0)
	p.y = ground if ground != -INF else global_position.y
	return p


func _cast(slot: String, aim_yaw: float, at := Vector3.INF) -> void:
	var t: CombatTuning = GameData.tuning
	var cost: float = {"Signature": t.signature_stamina, "Special": t.movement_stamina, "Ultimate": t.ultimate_stamina}[slot]
	if stamina < cost:
		return  # too tired to cast (the stamina bar shows it)
	_face_yaw(aim_yaw)
	if abilities.cast(slot, self, facing, at):
		spend_stamina(cost)
		var clip := GameData.text(abilities.defs.get(slot, {}), "animation_name")
		if slot == "Ultimate" and not (visual != null and visual.anim != null and visual.anim.has_animation(clip)):
			clip = "Ranged_Magic_Raise"  # you raise your weapon to open the magic circle (user, 2026-11-10)
		_cast_clip = clip if visual != null and visual.anim != null and visual.anim.has_animation(clip) else "Throw"
		_cast_slow = 1.0
		if slot == "Ultimate":
			_cast_slow = GameData.tuning.ult_raise_time / GameData.tuning.cast_hold_time
		if GameData.text(abilities.defs.get(slot, {}), "shape") == "Magma":  # bent down pulling the ball out, until the throw
			_cast_slow = (GameData.tuning.magma_pull_time + GameData.tuning.magma_hold_time + 0.1) / GameData.tuning.cast_hold_time
		_set_state(State.CAST)


# ---------------------------------------------------------------- taking damage

var _last_hurt_msec := -100000


func take_hit(info: DamageInfo) -> float:
	if is_invulnerable():
		if perfect_dodge and state == State.DODGE and _state_time <= GameData.tuning.perfect_dodge_window and not _perfect_done \
				and info.kind == DamageInfo.Kind.ENEMY:
			_perfect_dodge()
		return 0.0
	if state == State.GRAB and grabber.shields(info):
		return 0.0  # the minion in your hand takes the blow
	if state == State.PARRY and _parries_hit(info):
		if info.shot:
			_flash(Color(1.0, 0.9, 0.5))  # a blocked arrow: the shooter is untouched, no follow-up
		else:
			_parry(info.source)
		return 0.0
	var amount := info.amount * maxf(0.1, 1.0 - stats.get_stat("armor_pct") / 100.0)
	# Enemy hits, and the poison or burning they leave on you, are scaled down
	# (first playtest: a Witch's poison alone did most of the damage).
	var own := is_instance_valid(info.source) and info.source == self
	if info.kind == DamageInfo.Kind.ENEMY or (info.kind == DamageInfo.Kind.STATUS and not own):
		amount *= GameData.tuning.enemy_damage_scale
	if mount != null and mount.riding and mount.max_hp > 0.0:
		Combat.shake(GameData.tuning.shake_player_hit * 0.5)
		return mount.absorb(amount)  # the mount takes the hit
	if health.fraction() >= LOW_HEALTH:
		_low_health_fired = false  # healed back up: the low-health gift can fire again
	var dealt := health.take(amount)
	if dealt > 0.0:
		Run.note("damage_taken", dealt)
		godly_gifts.trigger("on_take_damage", {"attacker": info.source, "position": global_position})
		if not _low_health_fired and health.fraction() < LOW_HEALTH:
			_low_health_fired = true
			godly_gifts.trigger("on_low_health", {"position": global_position})
		_last_hurt_msec = Combat.now_msec()
		_knock = info.knockback_dir * info.knockback * (0.0 if god_moves.armored() else 0.5)  # Rock Armor stands firm
		if info.knockdown and not god_moves.armored():  # only a charge knocks you down: it throws you the way it ran
			var away := Vector3(info.knockback_dir.x, 0.0, info.knockback_dir.z).normalized()
			if away == Vector3.ZERO:
				away = -facing  # a knockdown with no direction throws you backward
			_knock = away * GameData.tuning.charge_throw_speed
			facing = -away  # facing the charger, so the fall goes backward along the throw
			_thrown = true
			_thrown_time = 0.0
			velocity.y = GameData.tuning.charge_throw_up
		Combat.shake(GameData.tuning.shake_player_hit)
		_flash(Color(1, 0.3, 0.3))
		if visual != null and bleeds():
			visual.set_blood(1.0 - health.fraction())  # bloodier with every hit
	return dealt


func _on_died() -> void:
	if mount != null and mount.riding:
		mount.dismount()
	_set_state(State.DEAD)
	_stop_aiming()
	throw_charge = -1.0
	if visual != null:
		visual.play("Death_A")
	died.emit()


# ---------------------------------------------------------------- helpers

func _set_state(s: State) -> void:
	if state == State.GRAB and s != State.GRAB and grabber.holding():
		grabber.drop()  # a dodge, a hit that ends the grab, death: you let go
	if state == State.CHAIN and s != State.CHAIN:
		chain.cancel()
	if s != State.FREE:
		if s not in [State.GRAB, State.CHAIN]:  # grabbing or chaining keeps your slide going (user, 2026-11-19)
			is_sliding = false
		is_crouching = false
		_jump_charging = false  # a jump gathered before an attack or dodge doesn't fire after it
	state = s
	_state_time = 0.0
	_hit_done = false
	if s == State.FREE or s == State.DODGE:
		_reset_visual()


func _face_yaw(aim_yaw: float) -> void:
	facing = Vector3(-sin(aim_yaw), 0.0, -cos(aim_yaw))


func _world_dir(move: Vector2, aim_yaw: float) -> Vector3:
	var fwd := Vector3(-sin(aim_yaw), 0.0, -cos(aim_yaw))
	var right := Vector3(cos(aim_yaw), 0.0, -sin(aim_yaw))
	return fwd * move.y + right * move.x


func _build_visuals() -> void:
	var m := CharacterModel.new()
	m.name = "Model"
	add_child(m)
	_body = ModelRegistry.for_race(race_id, class_id())
	if m.setup(_body, _hand_model()):
		visual = m
		visual.set_body_layer(CameraRig.BODY_LAYER)  # first person shows only what you hold
		visual.play("Melee_2H_Idle")
		return
	m.queue_free()
	_build_capsule()


## Fallback look (capsule + box hammer) when no model is available.
func _build_capsule() -> void:
	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.4
	mesh.height = 1.8
	body.mesh = mesh
	body.position.y = 0.9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.55, 0.3)
	body.material_override = mat
	body.name = "Body"
	add_child(body)
	_weapon_pivot = Node3D.new()
	_weapon_pivot.position = Vector3(0.45, 1.2, 0.0)
	add_child(_weapon_pivot)
	var handle := MeshInstance3D.new()
	var hm := BoxMesh.new()
	hm.size = Vector3(0.08, 0.08, 1.1)
	handle.mesh = hm
	handle.position = Vector3(0, 0, -0.55)
	_weapon_pivot.add_child(handle)
	var head := MeshInstance3D.new()
	var head_mesh := BoxMesh.new()
	head_mesh.size = Vector3(0.45, 0.3, 0.3)
	head.mesh = head_mesh
	head.position = Vector3(0, 0, -1.1)
	var head_mat := StandardMaterial3D.new()
	head_mat.albedo_color = Color(0.35, 0.33, 0.32)
	head_mat.emission_enabled = true
	head_mat.emission = Color(1.0, 0.4, 0.1)
	head_mat.emission_energy_multiplier = 0.6
	head.material_override = head_mat
	_weapon_pivot.add_child(head)
	_reset_visual()


func _swing_visual(time: float, left_to_right: bool) -> void:
	if visual != null:
		var anims := moveset.light_anims()
		var i := mini(_combo_index, anims.size() - 1)
		if _combo_index >= _combo_hits() - 1:
			i = anims.size() - 1
		# The blow lands on the clip's own strike frame, right when the hit does (reels, 2026-11-18).
		visual.play_strike(anims[i], _light_duration() * GameData.tuning.light_windup_fraction, _light_duration())
		return
	var from := deg_to_rad(70.0 if left_to_right else -70.0)
	_weapon_pivot.rotation = Vector3(deg_to_rad(-20.0), from, 0.0)
	var tw := create_tween()
	tw.tween_property(_weapon_pivot, "rotation:y", -from, maxf(0.05, time))


func _raise_visual(time: float) -> void:
	if visual != null:
		visual.play_strike(moveset.heavy_anim(), time, time + _heavy_recovery(), true)  # waits drawn back while you charge
		return
	var tw := create_tween()
	tw.tween_property(_weapon_pivot, "rotation:x", deg_to_rad(80.0), time * 0.8)
	tw.tween_property(_weapon_pivot, "rotation:x", deg_to_rad(-60.0), time * 0.2)


func _reset_visual() -> void:
	if _weapon_pivot != null:
		_weapon_pivot.rotation = Vector3(deg_to_rad(-30.0), 0.0, 0.0)


## Picks the looping animation for movement states; attacks and dodges start their own.
var trail: SwingTrail  ## the ribbon your melee weapon leaves while it swings (user, 2026-11-18)


var _was_on_floor := true


func _update_animation() -> void:
	var dt := get_physics_process_delta_time()
	_emote_left = maxf(0.0, _emote_left - dt)
	_vault_left = maxf(0.0, _vault_left - dt)
	_slide_time += dt
	var on_floor := is_on_floor()
	if on_floor and not _was_on_floor and _air_time > 0.3 and state == State.FREE:
		_land()
	if on_floor:
		_air_time = 0.0
		if not _jump_charging:
			_jump_clip = ""
			_jump_set = -1
	else:
		_air_time += dt
	_was_on_floor = on_floor
	if visual == null:
		return
	if trail == null:
		trail = SwingTrail.new()
		add_child(trail)
	trail.model = visual
	trail.active = state in [State.LIGHT, State.HEAVY] and weapon_id != GameData.FISTS and not using_sidearm
	if trail.active:
		trail.tint(element())
	# The body split (combat feel plan, 2026-11-18): moving during any move, the legs keep walking.
	var flat_speed := Vector2(velocity.x, velocity.z).length()
	var acting := throw_charge >= 0.0 or state in [State.LIGHT, State.HEAVY, State.CAST, State.PARRY, State.GRAB] 		or (state == State.CHAIN and chain.mode not in [Chain.Mode.PULL, Chain.Mode.KICK, Chain.Mode.SLING, Chain.Mode.ORBIT, Chain.Mode.PENDULUM, Chain.Mode.ZIP])
	if acting and flat_speed > 0.6 and is_on_floor() and not swimming and not (mount != null and mount.riding):
		visual.set_split(_legs_clip(flat_speed))
	else:
		visual.set_split("")
	match state:
		State.DEAD:
			visual.play("Death_A")
		State.DODGE:
			visual.play("Dodge_Forward", GameData.tuning.dodge_duration)
		State.CAST:
			visual.play(_cast_clip, GameData.tuning.cast_clip_time * _cast_slow)
		State.PARRY:
			visual.play("Melee_Block", GameData.tuning.parry_duration)
		State.GRAB:
			if not grabber.throwing() and _state_time > GameData.tuning.grab_clamp_time + 0.1:
				visual.play("Melee_Blocking")  # both arms in front, holding it
		State.CHAIN:
			match chain.mode:
				Chain.Mode.PULL:
					if not chain.kicking():
						visual.play("Jump_Idle")
				Chain.Mode.SLING, Chain.Mode.ORBIT, Chain.Mode.PENDULUM, Chain.Mode.ZIP:
					visual.play("Jump_Idle")
				Chain.Mode.SWING:
					visual.play("Melee_2H_Attack_Spinning")
		State.FREE:
			var speed := Vector2(velocity.x, velocity.z).length()
			visual.flapping = not is_on_floor() and not swimming and not (mount != null and mount.riding)  # winged races beat their wings
			if mount != null and mount.riding:
				return  # the mount poses the rider
			if swimming:
				visual.play("Swim" if speed > 0.3 else "Swim_Idle")
				return
			if _vault_left > 0.0:
				return  # the climb over plays out (_try_vault)
			if _thrown:
				visual.play("Death_A")  # the rig has no fall clip: the backward death fall stands in
			elif _getup > 0.0:
				visual.play("Spawn_Ground", GameData.tuning.charge_getup_time)  # getting up off the ground
			elif throw_charge >= 0.0:
				pass  # drawn back on the throw clip (_update_throw)
			elif _jump_charging and is_on_floor():
				visual.play("Crouching")
			elif is_crouching:
				visual.play("Sneaking" if speed > 0.3 else "Crouching")
			elif is_sliding:
				visual.play("Dodge_Forward", 0.6)
			elif wall_running:
				visual.play("Running_B")
			elif not is_on_floor():
				visual.play("Jump_Idle")
			elif _emote_left > 0.0 and speed < GameData.tuning.move_speed * 0.6:
				visual.play(_emote)
			elif speed > GameData.tuning.move_speed * 1.6:
				visual.play("Running_B")
			elif speed > GameData.tuning.move_speed * 0.6:
				visual.play("Running_A")
			elif speed > 0.3:
				visual.play("Walking_A")
			else:
				visual.play(moveset.idle_anim())


## The walk or run the legs play while the upper body acts: backwards when you move away from
## where you face.
func _legs_clip(speed: float) -> String:
	if Vector3(velocity.x, 0.0, velocity.z).normalized().dot(facing) < -0.5:
		return "Walking_Backwards"
	if speed > GameData.tuning.move_speed * 1.6:
		return "Running_B"
	return "Running_A" if speed > GameData.tuning.move_speed * 0.9 else "Walking_A"


## A flash over the whole screen (the crush's red frame).
func screen_flash(color: Color) -> void:
	var hud = get_parent().get("hud") if get_parent() != null else null
	if hud != null and hud.has_method("flash"):
		hud.flash(color)


func _flash(color: Color) -> void:
	if visual != null:
		visual.set_tint(Color(color, 0.55))
		var tw := create_tween()
		tw.tween_method(visual.set_tint, Color(color, 0.55), Color(color, 0.0), 0.2)
		return
	var body := get_node_or_null("Body") as MeshInstance3D
	if body == null:
		return
	var mat := body.material_override as StandardMaterial3D
	var original := Color(0.85, 0.55, 0.3)
	mat.albedo_color = color
	create_tween().tween_property(mat, "albedo_color", original, 0.2)

# ---------------------------------------------------------------- status auras

## A looping effect while a status lasts (burning, frozen, poisoned...).


# ---------------------------------------------------------------- Pantheon Valley (back in after the arena merge, 2026-12-18)
## Tried to swim water only the Frogfolk can cross (rapids, deep lakes).
signal water_blocked
@export var sidearm_id := "bow"  ## held on its own key (user, 2026-11-06: a melee weapon and a sidearm, as in shooter-brawlers)
var using_sidearm := false
var spying := false  ## looking through the spyglass (the HUD names what's in the middle)
var _main: Dictionary
var _side: Dictionary
var _main_moveset: WeaponMoveset
var _side_moveset: WeaponMoveset
## These races jump much higher and glide down, on foot and mounted (user, 2026-11-01).
const GLIDERS := ["angel", "bird"]
var godly_gifts := GodlyGiftManager.new()
var _knife_left := 0.0  ## seconds until the knife can be thrown again
## The race's mount (X to ride).
var mount: Mount
## In deep water: slow, floating, no attacks (see Combat.water).
var swimming := false
var _surface := -INF
var _blocked_cooldown := 0.0
## The current's push, fixed when you enter rapids or a deep lake, so it always
## drives you back the way you came (even past the middle).
var _current := Vector2.ZERO
## Frogfolk swim this much faster than everyone else.
const SWIM_ENTER := 1.3  ## water deeper than this at your feet: you swim...
const SWIM_EXIT := 0.8   ## ...until it's shallower than this
const SWIM_FLOAT := 1.05 ## how far below the surface your feet float
## Thrown off a dying mount: limp (ragdoll) for THROWN_TIME, then you get up.
const THROWN_TIME := 2.0
## Holding the mount key this long on foot tells your mount to stay; a tap rides (or calls it back).
const MOUNT_HOLD := 0.4
var _sidearm_out := false  ## switched to your bow or staff (C or the wheel), until you switch back
var _mount_hold := -1.0  ## seconds the mount key has been held on foot, -1 when it isn't
var _thrown_left := 0.0
## In a cave or at a tower (LootSpots): your mount stays outside.
var no_mount := false
var _mount_air_jump := true
## The jump's clips (user's picks, 2026-11-19): a tap plays Jump_Full_Short, a full charge Jump_Full_Long,
## anything between a start / air / land set picked at random (JUMP_SETS). "" when not jumping.
const JUMP_SETS := [["Jump_Start", "Jump_Idle", "Jump_Land"], ["UAL1_Jump_Start", "UAL1_Jump_Loop", "UAL1_Jump_Land"]]
var _jump_clip := ""  ## the whole-jump clip, or ""
var _jump_set := -1  ## index into JUMP_SETS, or -1
var _air_time := 0.0  ## seconds since you left the ground
## A short move that plays over the idle while you stand (landing, the slide's exit, opening a chest).
var _emote := ""
var _emote_left := 0.0
var _dodge_clip := "Dodge_Forward"
var _slide_time := 0.0
var _vault_left := 0.0
var _was_sprinting := false


## Draws the sidearm (true) or goes back to the main weapon.
func _use_sidearm(on: bool, force := false) -> void:
	on = on and not _side.is_empty()
	if on == using_sidearm and not force:
		return
	using_sidearm = on
	_weapon = _side if on else _main
	moveset = _side_moveset if on else _main_moveset
	if visual != null:
		visual.weapon_bone = moveset.weapon_bone()
		visual.set_weapon(ModelRegistry.weapon_model(sidearm_id if on else weapon_id, race_id))
		var shield := ModelRegistry.class_part(race_id, class_id(), "shield")
		visual.set_offhand((shield if shield != "" else ModelRegistry.own(SHIELD)) if parries() else "")


func _update_swimming() -> void:
	_surface = Combat.water_surface(global_position)
	if _surface == -INF:
		swimming = false
		return
	var depth := _surface - global_position.y
	if not swimming and depth > SWIM_ENTER:
		swimming = true
		is_sliding = false
		is_crouching = false
	elif swimming and depth < SWIM_EXIT:
		swimming = false


## Floating at the surface, slow strokes toward where you steer. Space hops you
## up a bank. Riding? Your mount swims with you, a little faster.
func _swim(delta: float, intent: PlayerIntent, move_dir: Vector3) -> void:
	var t: CombatTuning = GameData.tuning
	var fast := intent.sprint and _can_sprint()
	if fast:
		spend_stamina(t.swim_sprint_stamina * delta)
	var speed := (t.swim_sprint_speed if fast else t.swim_speed) * stats.mult("move_speed_pct")
	if race_id == ValleyTerrain.SWIMMER_RACE:  # the Frogfolk swim as fast as they run (user, 2026-10-29)
		speed = (t.sprint_speed if fast else t.move_speed) * stats.mult("move_speed_pct")
	if mount != null and mount.riding:
		speed *= t.swim_mount_factor
	var target_y := _surface - SWIM_FLOAT
	velocity.y = clampf((target_y - global_position.y) * 4.0, -4.0, 4.0)
	if intent.jump:
		velocity.y = 5.0
	var want := move_dir.normalized() * speed if move_dir.length() > 0.1 else Vector3.ZERO
	# Rapids and deep lakes: a current pushes everyone but the Frogfolk back out.
	var push := Vector2.ZERO
	if Combat.water != null:
		push = Combat.water.current_push(global_position.x, global_position.z, race_id)
	if push == Vector2.ZERO:
		_current = Vector2.ZERO
	elif _current == Vector2.ZERO:
		_current = push
	push = _current
	_blocked_cooldown -= delta
	if push != Vector2.ZERO:
		want = Vector3(push.x, 0.0, push.y) * (speed + 4.0)
		if _blocked_cooldown <= 0.0:
			_blocked_cooldown = 4.0
			water_blocked.emit()
	velocity.x = move_toward(velocity.x, want.x, 12.0 * delta)
	velocity.z = move_toward(velocity.z, want.z, 12.0 * delta)
	if move_dir.length() > 0.1:
		facing = _turn_toward(move_dir, 6.0 * delta)
	_finish_move(delta)


## Adds knockback, moves, and turns the body to face `facing`.
## Height of the first solid floor (terrain, bridge, roof) under (x, z), casting
## down from `from_y`; -INF if there is none.
## Your mount died under you: you go limp and fly (a ragdoll), then get up where you land.
func throw_off(impulse: Vector3) -> void:
	if visual == null:
		return
	visual.ignore_ragdoll_cap = true
	if not visual.ragdoll(impulse):
		return
	_set_state(State.FREE)
	_thrown_left = THROWN_TIME


## How far this weapon's shots are sure to hit what the crosshair is on (bow 30 m, spells 45 m).
func sure_range() -> float:
	var t: CombatTuning = GameData.tuning
	if GameData.text(_weapon, "weapon_class") == "Caster":
		return t.sure_range_caster
	return t.sure_range_bow


## The enemy nearest the crosshair within `cone_deg` and `reach` of `from`, or null.
func sure_target(from: Vector3, cone_deg: float, reach: float) -> Enemy:
	if _crosshair == Vector3.INF or cone_deg <= 0.0:
		return null
	var look := (_crosshair - from).normalized()
	var best: Enemy = null
	var best_angle := deg_to_rad(cone_deg)
	for e in Combat.enemies_in_radius(from, reach):
		var to: Vector3 = e.global_position + Vector3.UP * e.aim_height() - from
		var a := look.angle_to(to)
		if a < best_angle:
			best_angle = a
			best = e
	return best


## Throws your god's homing knife at whoever you're facing most, or straight ahead if no one's near.
func throw_knife(aim_yaw: float) -> bool:
	if _knife_left > 0.0:
		return false
	var t: CombatTuning = GameData.tuning
	_face_yaw(aim_yaw)
	var aim := aim_direction(global_position + Vector3.UP * 1.3)
	var best: Node3D = null
	var best_score := INF
	for e in Combat.enemies_in_radius(global_position, t.knife_range):
		var to: Vector3 = e.global_position - global_position
		var score := to.length() * (2.0 - to.normalized().dot(aim))  # close and near the crosshair
		if score < best_score:
			best_score = score
			best = e
	if HomingKnife.fire(self, best, global_position + Vector3.UP * 1.3 + aim * 18.0) == null:
		return false
	_knife_left = t.knife_cooldown
	_cast_clip = HomingKnife.throw_clip(element())
	_cast_slow = 1.0
	_set_state(State.CAST)
	return true


func _update_thrown(delta: float) -> void:
	_thrown_left -= delta
	velocity = Vector3.ZERO
	if _thrown_left > 0.0:
		return
	var hips: PhysicsBody3D = visual.ragdoll_hips()
	var at := hips.global_position if hips != null else global_position
	visual.unragdoll()
	var ground := floor_below(at.x, at.z, at.y + 3.0)
	global_position = Vector3(at.x, ground + 0.05 if ground != -INF else global_position.y, at.z)
	visual.play("Spawn_Ground", 0.8, true)


## Roads (ValleyTerrain.roads) are quicker on a mount (user, 2026-11-05).
func _road_factor() -> float:
	var land: Object = Combat.water
	if land != null and land.has_method("near_road") and land.near_road(global_position.x, global_position.z, 1.0):
		return GameData.tuning.road_mount_speed
	return 1.0


## The mount key (user, 2026-11-16, after Far Cry Primal): riding, a press gets off. On foot,
## a tap rides (or, after an order, calls it back), a hold sends it away, and a tap through the
## spyglass sends it at the enemy you look at, or to the spot.
func _mount_key(i: PlayerIntent, riding: bool) -> void:
	if riding:
		mount.toggle()
		return
	if i.mount and spying:
		var hud = get_parent().get("hud")
		mount.order(hud.spied if hud != null else null, i.crosshair)
		return
	if i.mount:
		_mount_hold = 0.0
	if i.mount_held:
		_mount_hold += get_physics_process_delta_time()
		if _mount_hold >= MOUNT_HOLD:
			_mount_hold = -1.0
			mount.send_away()
		return
	_mount_hold = -1.0  # let go: a tap
	if mount.has_orders():
		mount.come_back()
	else:
		mount.toggle()


## Fires a projectile weapon shot (Ranged and Caster movesets). Caster shots use the god's element.
func fire_projectile(dir: Vector3, speed: float, base: float, kind: DamageInfo.Kind, pierce: int,
		events: Array, elemental := false) -> Projectile:
	var t: CombatTuning = GameData.tuning
	if kind == DamageInfo.Kind.HEAVY:
		speed *= 1.0 + heavy_charge * t.heavy_charge_speed  # a charged shot flies faster
	var element := element() if elemental else "Physical"
	var info := make_hit(base, element, _category(), null, kind)
	info.knockback = GameData.tuning.knockback_light
	info.hitstop = GameData.tuning.hitstop_light
	if elemental:  # a spell lands like a heavy blow (combat feel plan, 2026-11-18): its freeze and shake
		info.hitstop = t.hitstop_heavy
		info.shake = t.shake_heavy * 0.6
	var from := global_position + Vector3.UP * 1.3 + dir * 0.6
	if _category() == "Magic" and visual != null:  # a spell leaves the staff's tip (user, 2026-11-09)
		var tip: Node3D = visual.weapon_tip()
		if tip != null and tip.global_position.distance_to(from) < 3.0:
			from = tip.global_position
	# Aim where the crosshair is, up or down too; a finisher's spread keeps its angle around that.
	var drop: float = t.missile_gravity if _category() == "Missile" else 0.0
	var shot := aim_direction(from, speed, drop).rotated(Vector3.UP, facing.signed_angle_to(dir, Vector3.UP))
	var magic := _category() == "Magic"
	var sure := sure_target(from, t.aim_cone_magic_deg if magic else t.aim_cone_missile_deg, sure_range())
	if sure != null and not magic and is_equal_approx(facing.signed_angle_to(dir, Vector3.UP), 0.0):
		var at: Vector3 = sure.global_position + Vector3.UP * sure.aim_height()
		var fly := from.distance_to(at) / speed
		shot = (at + Vector3.UP * 0.5 * drop * fly * fly - from).normalized()  # true at the one you aimed at
	elif sure != null and magic:  # a spell leaves anywhere in the wide circle, then pulls in
		shot = shot.rotated(shot.cross(Vector3.UP).normalized() if absf(shot.y) < 0.99 else Vector3.RIGHT, deg_to_rad(RunRng.randf_range(-1.0, 1.0) * t.aim_cone_magic_deg)) \
			.rotated(Vector3.UP, deg_to_rad(RunRng.randf_range(-1.0, 1.0) * t.aim_cone_magic_deg))
	var p := Projectile.fire(from, shot, speed, info,
		ElementFx.color(element) if elemental else Color(1.0, 0.95, 0.7), pierce)
	if p != null:
		p.aimed = true
		p.on_hit = _projectile_hit.bind(events)
		p.drop = drop
		p.lifetime = t.missile_range / speed  # user, 2026-11-05: 75 m
		p.bright = true
		if sure != null:
			p.homing = sure
			p.pull_deg = t.cast_pull_deg if magic else 720.0  # an arrow at the one in the crosshair can't miss
	if p != null and moveset is WeaponMoveset.Blowgun:  # a dart, not an arrow
		(p._mesh.mesh as BoxMesh).size = Vector3(0.04, 0.04, 0.35)
	if p != null and kind == DamageInfo.Kind.HEAVY and _category() == "Missile":
		var boom := element()  # a heavy arrow or bullet: your god's explosion where it lands (user, 2026-11-08)
		p.on_land = func(at: Vector3, _normal: Vector3) -> void: ElementFx.area(boom, at, 2.0)
	return p


## A slow bolt of your god's power (a staff's heavy, user 2026-11-08): it drifts toward the enemy
## in the crosshair (pull_deg a second) and bursts on the first enemy, wall or ground it touches.
func fire_burst_bolt(speed: float, pull_deg: float, on_burst: Callable) -> Projectile:
	var t: CombatTuning = GameData.tuning
	var from := global_position + Vector3.UP * 1.3 + facing * 0.6
	var info := make_hit(0.0, element(), _category(), null, DamageInfo.Kind.HEAVY)
	var p := Projectile.fire(from, aim_direction(from, speed, 0.0), speed, info, ElementFx.color(element()), 0)
	if p == null:
		return null
	p.aimed = true
	p.bright = true
	p.lifetime = t.missile_range / speed
	p.homing = sure_target(from, t.aim_cone_magic_deg, sure_range())
	p.pull_deg = pull_deg
	p.on_burst = on_burst
	p.scale = Vector3.ONE * 2.0  # a big bolt
	return p


func _projectile_hit(target: Node, info: DamageInfo, dealt: float, events: Array) -> void:
	_after_weapon_hit(target, info, dealt)
	if info.category == "Magic" and is_instance_valid(target):
		_spell_blast(target, info)
	for event in events:
		godly_gifts.trigger(event, {"target": target, "position": target.global_position, "phase": "target"})
		godly_gifts.trigger(event, {"target": target, "position": target.global_position, "phase": "swing", "targets": [target]})


## Spells burst where they land (user, 2026-11-06: spells explode, arrows pin): the ones
## around the one you hit take part of the damage.
func _spell_blast(target: Node3D, info: DamageInfo) -> void:
	var t: CombatTuning = GameData.tuning
	var at := target.global_position
	ElementFx.area(info.damage_type, at, t.spell_blast_radius, "burst")
	var around := Combat.enemies_in_radius(at, t.spell_blast_radius).filter(func(e): return e != target)
	hit_targets(around, GameData.num(_side, "weapon_base_damage", 12.0) * t.spell_blast_pct / 100.0, DamageInfo.Kind.LIGHT,
		t.knockback_explosion * 0.5, false, 0.0, 0.0, at, info.damage_type, true, true, true, false, [])


## Light or Stone damage on a corrupted enemy clears the Void mark (Council II 13).
func _on_element_hit(target: Node, element: String, source: Node) -> void:
	if source == self and element in ["Light", "Stone"] and target.get("corrupted") == true:
		statuses.remove("void")


## Plays `clip` over the idle while you stand still, for its length (or `seconds`).
func emote(clip: String, seconds := 0.0) -> void:
	if visual == null or visual.anim == null or not visual.anim.has_animation(clip):
		return
	_emote = clip
	_emote_left = seconds if seconds > 0.0 else visual.anim.get_animation(clip).length
	visual.play(clip, 0.0, true)


## Which clips this jump plays (user's picks): by how long you held it.
func _pick_jump_clips() -> void:
	var t: CombatTuning = GameData.tuning
	_jump_clip = ""
	_jump_set = -1
	_air_time = 0.0
	if _jump_tapped:
		_jump_clip = "Jump_Full_Short"
	elif _jump_power >= t.jump_charge_max - 0.01:
		_jump_clip = "Jump_Full_Long"
	else:
		_jump_set = randi() % JUMP_SETS.size()


## Your dodge's clip (user's picks): forward turns you and rolls, back and sideways keep you facing.
static func dodge_clip(face: Vector3, dir: Vector3) -> String:
	var f := Vector2(face.x, face.z).normalized()
	var d := Vector2(dir.x, dir.z).normalized()
	if f == Vector2.ZERO or d == Vector2.ZERO or f.dot(d) > 0.5:
		return "Dodge_Forward"
	if f.dot(d) < -0.5:
		return "Dodge_Backward"
	return "Dodge_Right" if f.cross(d) > 0.0 else "Dodge_Left"


## Running or dashing into settled stones kicks the small ones out of your way.
func _kick_rubble(going: Vector3) -> void:
	var t: CombatTuning = GameData.tuning
	going.y = 0.0
	if going.length() < t.debris_kick_speed:
		if not _was_sprinting:
			return
		going = facing * t.debris_kick_speed  # stones in your way keep you from getting up to speed
	for d: Debris in get_tree().get_nodes_in_group("debris"):
		d.scatter(global_position + going.normalized() * 0.5 + Vector3.UP * 0.4, 0.9, global_position, going.length(), t.debris_kick_mass)


const STEP_HEIGHT := 0.35  ## m: the tallest stair of a block structure you walk up


## Walks up a structure's stairs: a low block in your way that you can stand on. Only on structures.
## shortcut: you rise in one tick and enemies can't do it, until stairs are used in a real level.
func _step_up(going: Vector3) -> void:
	var ahead := Vector3(going.x, 0.0, going.z).normalized() * 0.15  # far enough onto the block for a round foot to stand
	if ahead == Vector3.ZERO or not is_on_floor() or not is_on_wall() or get_wall_normal().dot(ahead) >= 0.0:
		return
	if not range(get_slide_collision_count()).any(func(i): return get_slide_collision(i).get_collider() is Structure):
		return
	var up := Vector3.UP * STEP_HEIGHT
	if test_move(global_transform, up) or test_move(global_transform.translated(up), ahead):
		return
	global_position += up + ahead
	move_and_collide(-up)
	velocity = Vector3(going.x, 0.0, going.z)


## Vaulting (user's pick, 2026-11-19): sprinting into something waist-high carries you over it.
func _try_vault() -> void:
	var t: CombatTuning = GameData.tuning
	if _vault_left > 0.0 or state != State.FREE or not _was_sprinting or not is_on_floor() or not is_on_wall():
		return
	var fwd := Vector3(facing.x, 0.0, facing.z).normalized()
	if fwd == Vector3.ZERO or get_wall_normal().dot(fwd) > -0.5:
		return
	if not (_ray_hits(Vector3.UP * 0.4, fwd) and not _ray_hits(Vector3.UP * (t.vault_height + 0.15), fwd)):
		return  # nothing low ahead, or too tall to vault
	_vault_left = t.vault_time
	velocity.y = sqrt(2.0 * t.gravity * (t.vault_height + 0.25))
	var speed := maxf(Vector2(velocity.x, velocity.z).length(), t.move_speed)
	velocity.x = fwd.x * speed
	velocity.z = fwd.z * speed
	if visual != null:
		visual.play("UAL2_ClimbUp_1m", t.vault_time, true)


func _ray_hits(up: Vector3, fwd: Vector3) -> bool:
	var from := global_position + up
	var q := PhysicsRayQueryParameters3D.create(from, from + fwd * 0.9, collision_mask, [get_rid()])
	return not get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## Touching down: a set's landing (a fall lands like the KayKit set), unless a whole-jump clip already lands.
func _land() -> void:
	if _jump_clip != "":
		return
	emote(JUMP_SETS[maxi(_jump_set, 0)][2], 0.35)


## Safety net: if anything ever pushes you under the valley's ground, pop back up.
func _unstick() -> void:
	if Combat.water == null or not Combat.water.has_method("height"):
		return
	var ground: float = Combat.water.height(global_position.x, global_position.z)
	if global_position.y < ground - 0.6:
		global_position.y = ground + 0.3
		velocity.y = 0.0


var _low_health_fired := false
const LOW_HEALTH := 0.3
const RUSH_RACES := ["minotaur"]
var _rush_time := 0.0
var _rushed := {}  ## enemy instance id -> seconds before it can be trampled again


func _bull_rush(delta: float) -> void:
	for id in _rushed.keys():
		_rushed[id] -= delta
		if _rushed[id] <= 0.0:
			_rushed.erase(id)
	var t: CombatTuning = GameData.tuning
	var speed := Vector2(velocity.x, velocity.z).length()
	if not race_id in RUSH_RACES or (mount != null and mount.riding) or not is_on_floor() or speed < t.sprint_speed * 0.85:
		_rush_time = 0.0
		return
	_rush_time += delta
	var row: Dictionary = mount.data if mount != null else {}
	for e in enemies_in_arc(Mount.TRAMPLE_RANGE, 50.0):
		if _rushed.has(e.get_instance_id()):
			continue
		_rushed[e.get_instance_id()] = Mount.TRAMPLE_REPEAT
		var info := make_hit(GameData.num(row, "charge_damage", 40.0), "Physical", "Melee", e, DamageInfo.Kind.HEAVY)
		info.knockback = GameData.num(row, "attack_force", 20.0)
		info.knockback_dir = (e.global_position - global_position).normalized()
		info.knockdown = true
		info.no_launch = true
		Combat.deal(e, info)
		if _rush_time >= t.mount_throw_after:
			e.throw(info.knockback_dir * t.mount_throw_speed + Vector3.UP * t.mount_throw_lift, self)
