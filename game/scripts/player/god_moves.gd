class_name GodMoves
extends Node
## Each god's elemental moves built into the actions you already use (user, 2026-11-25: magic in every
## second of a fight, no new keys; the ultimates stay as they are). A child of the Player.
##   Lord of the Forge  dodge: Ember Dash (a burning trail)    finisher: Flame Uppercut (a fire pillar launches them)
##                      heavy: Overheat (hits charge a blast) E: Rocket Jump (flame launches you; land in a shockwave)
##   Warden of Winter   dodge: Frost Dash (chills; a chilled one shatters)  finisher: Flash Freeze (a zone that freezes)
##                      heavy: Glacier Wall (an ice wall bursts up ahead and throws them back)
##   Storm Caller       dodge: Bolt Step (farther, faster, shocks what you pass)  light hits mark; finisher: Marked
##                      Strike (lightning on every marked one)  sprinting builds Static Charge; a hooked enemy shocks those near it
##   Lord of Beasts     dodge: Stone Pillar (launches you and them) + Rock Armor (no knockback, hits stagger)  finisher: Fissure Stomp (a crack launches a line)
##                      heavy: Pillar Vault (a pillar launches them)
## Double jump (user, 2026-12-05; the god's "Double Jump" row): Forge Rocket Jump, Ice icicles from your
## feet, Storm a bolt from your feet, Earth a stone pillar under you, Sand a sand blast.
## Every number is in the tuning (god_move_*).

var player: Player
var _dash_hit: Array = []  ## enemies this dodge already touched
var _overheat := 0  ## Forge: weapon hits since the last Overheat blast
var _static := 0.0  ## Storm: 0..1, built by sprinting, spent by the next hit
var _armor_left := 0.0  ## Beasts: seconds of Rock Armor left
var _rocket := false  ## Forge: in the air from a Rocket Jump
var _rocket_time := 0.0
var _shock_tick := 0.0
var _trail_at := Vector3.ZERO  ## where the dash last left a patch or spike
const QUICKSAND := preload("res://shaders/quicksand.gdshader")
var _sunk: Array = []  ## enemies sunk into quicksand (their model is lowered)
var _quicksand: Array = []  ## Sand dash: {at, left, r, a}
var _fists_left := 0.0  ## Sand Q: seconds of Sand Fists left
var _fists_haze: CPUParticles3D  ## the dust round your arms while they last
const MARK := "storm_mark"  ## meta on an enemy your light hits marked


func element() -> String:
	return player.element() if player != null else ""


func _t() -> CombatTuning:
	return GameData.tuning


## Your blow of `base` in `el` on `e`: your bonuses apply, it can launch (lift) and leaves the element's status.
func _hit(e: Node, base: float, el: String, lift := 0.0, status := true) -> void:
	if not is_instance_valid(e) or e.is_dead():
		return
	var info := DamageInfo.make(player._boosted(base, el, "Magic", e), el, DamageInfo.Kind.ABILITY, player)
	info.category = "Magic"
	info.no_launch = lift <= 0.0
	info.launch_scale = maxf(lift, 0.01)
	var away: Vector3 = (e.global_position - player.global_position) * Vector3(1, 0, 1)
	info.knockback_dir = away.normalized() if away.length() > 0.05 else player.facing
	info.knockback = 4.0 if lift > 0.0 else 0.0
	if status and not GameData.status(el.to_lower()).is_empty():
		info.with_status(el.to_lower())
	Combat.deal(e, info)


func _near(at: Vector3, radius: float) -> Array:
	return Combat.enemies_in_radius(at, radius)


# ---------------------------------------------------------------- the double jump

func _row(slot: String) -> Dictionary:
	return player.abilities.defs.get(slot, {})


func has_double_jump() -> bool:
	return not _row("Double Jump").is_empty()


## Space in the air: your god's double jump throws you up and hits what's near (below) you.
func on_double_jump(dir: Vector3) -> void:
	var a := _row("Double Jump")
	var at := player.global_position
	var r := GameData.num(a, "radius_m", 3.0)
	var dmg := GameData.num(a, "base_damage", 20.0)
	match element():
		"Fire":
			rocket_jump(dir)
			return
		"Stone":  # a pillar bursts up under you
			_pillar(at, r, dmg)
			return
		"Ice":
			player.abilities.spells._icicles(at, 1.0, 6)
		"Lightning":
			var ground := Vector3(at.x, at.y - 6.0, at.z)
			ElementFx.lightning(at, ground)
			ElementFx.area("Lightning", at, r)
		_:  # Sand
			_sand_burst(at)
	player.velocity.y = _t().double_jump_up
	for e in _near(at, r):
		_hit(e, dmg, element())


## Sand double jump (sand overhaul step 8): a ring of dust spreads on the ground under you (grains fall
## out of it) and a column of dust trails below you for a moment as you blast up.
func _sand_burst(at: Vector3) -> void:
	var hit := player.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at, at + Vector3.DOWN * 8.0, 0b001))
	var ground: Vector3 = hit.position if not hit.is_empty() else at + Vector3.DOWN
	var ring := ElementFx._particles("Sand", 22, 0.8)
	ring.one_shot = true
	ring.explosiveness = 0.95
	ring.direction = Vector3.RIGHT
	ring.spread = 180.0
	ring.flatness = 1.0  # out along the ground in every direction
	ring.initial_velocity_min = 6.0
	ring.initial_velocity_max = 8.0
	ring.damping_min = 6.0
	ring.damping_max = 9.0
	ring.gravity = Vector3.ZERO
	ElementFx._place(ring, ground + Vector3.UP * 0.2)
	var column := ElementFx._particles("Sand", 16, 0.8)
	column.name = "SandColumn"
	column.local_coords = false  # left hanging in the air behind you
	column.initial_velocity_max = 0.5
	column.gravity = Vector3(0, 1.0, 0)
	player.add_child(column)
	column.emitting = true
	var tw := column.create_tween()  # on the column: gone with it if you are
	tw.tween_interval(GameData.tuning.sand_column_time)
	tw.tween_callback(ElementFx.stop_aura.bind(column))


## A stone pillar bursts up at `at`: it throws you (if you stand there) and those near it up and out.
func _pillar(at: Vector3, r: float, dmg: float) -> void:
	Vfx.chunk(at, Vector3.UP * 7.0, ElementFx.color("Stone"), 0.6)
	Combat.shake(0.2)
	if player.global_position.distance_to(at) < r:
		player.velocity.y = _t().god_move_pillar_up
	for e in _near(at, r):
		_hit(e, dmg, "Stone", _t().god_move_launch * 1.3)


# ---------------------------------------------------------------- the dodge

## The dash (user, 2026-12-05; the god's "Dash" row): Forge leaves burning ground, Ice slides on ice,
## Storm teleports, Earth raises spikes along the way (and keeps Rock Armor), Sand leaves quicksand.
func on_dodge(dir: Vector3) -> void:
	_dash_hit = []
	_trail_at = player.global_position
	player.dodge_speed_mult = 1.0
	var a := _row("Dash")
	match element():
		"Stone":
			_armor_left = _t().god_move_armor_time
		"Ice":  # Ice Slide carries you; the dodge itself stands still
			player.dodge_speed_mult = 0.0
			player.abilities.spells._slide(a, player, Vector3(dir.x, 0.0, dir.z).normalized())
		"Lightning":
			player.dodge_speed_mult = 0.0
			_teleport(a, Vector3(dir.x, 0.0, dir.z).normalized())
		"Sand":
			_quicksand.append({"at": player.global_position, "left": _t().quicksand_time, "r": GameData.num(a, "radius_m", 3.0), "a": a})
			var info := DamageInfo.make(player._boosted(GameData.num(a, "base_damage", 6.0), "Sand", "Magic", null), "Sand", DamageInfo.Kind.STATUS, player).with_status("sand")
			_quicksand_look(Hazard.spawn(player.global_position, GameData.num(a, "radius_m", 3.0), _t().quicksand_time, 0.5, info, ElementFx.color("Sand")), GameData.num(a, "radius_m", 3.0))


## Storm: you vanish and reappear range_m ahead (short of a wall), shocking all on the line between.
func _teleport(a: Dictionary, dir: Vector3) -> void:
	var from := player.global_position
	var to := from + dir * GameData.num(a, "range_m", 5.0)
	var q := PhysicsRayQueryParameters3D.create(from + Vector3.UP, to + Vector3.UP, 1)
	var wall := player.get_world_3d().direct_space_state.intersect_ray(q)
	if not wall.is_empty():
		to = Vector3(wall.position.x, from.y, wall.position.z) - dir * 0.5
	ElementFx.lightning(from + Vector3.UP, to + Vector3.UP)
	for e in Combat.enemies_in_radius((from + to) * 0.5, from.distance_to(to) * 0.5 + 1.0):
		var p: Vector3 = e.global_position
		var along := clampf((p - from).dot(dir), 0.0, from.distance_to(to))
		if Vector2(p.x - (from + dir * along).x, p.z - (from + dir * along).z).length() <= GameData.num(a, "radius_m", 1.2):
			_dash_hit.append(e)
			_hit(e, GameData.num(a, "base_damage", 12.0), "Lightning")
	player.global_position = to


func _update_dash() -> void:
	var el := element()
	var a := _row("Dash")
	var step := player.global_position.distance_to(_trail_at)
	if el == "Fire" and step >= 1.0:  # the burning trail: ground that sets on Fire whoever walks in
		_trail_at = player.global_position
		var burn := DamageInfo.make(player._boosted(GameData.num(a, "base_damage", 5.0), "Fire", "Magic", null), "Fire", DamageInfo.Kind.STATUS, player).with_status("fire")
		Hazard.spawn(_trail_at, GameData.num(a, "radius_m", 1.0), _t().fire_trail_time, 0.5, burn, ElementFx.color("Fire"))
		ElementFx.area("Fire", _trail_at, 0.8)
	if el == "Stone" and step >= 1.5:  # spikes burst up along your way
		_trail_at = player.global_position
		Vfx.chunk(_trail_at, Vector3.UP * 6.0, ElementFx.color("Stone"), 0.4)
		for e in _near(_trail_at, GameData.num(a, "radius_m", 1.2)):
			if not e in _dash_hit:
				_dash_hit.append(e)
				_hit(e, GameData.num(a, "base_damage", 10.0), "Stone", _t().god_move_launch)
	if el in ["Stone", "Lightning", "Sand"]:
		return
	for e in _near(player.global_position, _t().god_move_dash_radius):
		if e in _dash_hit:
			continue
		_dash_hit.append(e)
		match el:
			"Fire":  # Ember Dash
				_hit(e, _t().god_move_dash_damage, "Fire")
			"Ice":  # Frost Dash: a chilled one shatters
				if e.statuses.has("ice"):
					e.statuses.remove("ice")
					_hit(e, _t().god_move_dash_damage * _t().god_move_shatter_mult, "Ice", 0.6, false)  # the shatter spends the chill
					ElementFx.kill("Ice", e.global_position + Vector3.UP)
				else:
					_hit(e, _t().god_move_dash_damage, "Ice")


## Sand: each quicksand pulls those in it toward its middle (the Hazard deals the damage and the status).
## shortcut: a kill in it doesn't sink the body yet; add once the sinking look exists.
func _update_quicksand(delta: float) -> void:
	for q in _quicksand.duplicate():
		q.left -= delta
		if q.left <= 0.0:
			_quicksand.erase(q)
			continue
		var caught := _near(q.at, q.r)
		for e in caught:
			var to: Vector3 = q.at - e.global_position
			to.y = 0.0
			if to.length() > 0.2:
				e.global_position += to.normalized() * minf(_t().quicksand_pull * delta, to.length())
			_sink(e, _t().quicksand_sink)
	for e in _sunk.duplicate():  # out of every quicksand: back up
		if not is_instance_valid(e) or not _quicksand.any(func(o): return e in _near(o.at, o.r)):
			_sink(e, 0.0)


## Lowers `e`'s model `depth` m into the sand (0: back up). Only its look moves, not its body.
func _sink(e: Node, depth: float) -> void:
	if not is_instance_valid(e):
		_sunk.erase(e)
		return
	var m: Node3D = e.get("model")
	if m != null:
		m.position.y = -depth
	if depth > 0.0 and not e in _sunk:
		_sunk.append(e)
	elif depth <= 0.0:
		_sunk.erase(e)


## Quicksand's look (sand overhaul step 9): a sunken disc with a turning spiral, grains sliding in from
## its edge and dust rising slowly from its middle. Your models/own/fx/sand_quicksand.tscn (built at
## 1 m radius) replaces the disc.
func _quicksand_look(h: Hazard, r: float) -> void:
	if h == null:
		return
	var disc := h.get_child(0) as MeshInstance3D
	var own := ElementFx.own_scene("sand_quicksand")
	if own != null:
		disc.visible = false
		var n: Node3D = own.instantiate()
		n.scale = Vector3.ONE * r
		h.add_child(n)
	else:
		var plane := PlaneMesh.new()
		plane.size = Vector2.ONE * r * 2.0
		disc.mesh = plane
		var mat := ShaderMaterial.new()
		mat.shader = QUICKSAND
		disc.material_override = mat
	var from := ElementFx._particles("Sand", 24, 0.8)  # only to copy the grain settings from
	var grains := ElementFx._grains(from)
	from.free()
	grains.local_coords = true
	grains.lifetime = 0.9
	grains.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	grains.emission_ring_axis = Vector3.UP
	grains.emission_ring_radius = r
	grains.emission_ring_inner_radius = r * 0.8
	grains.emission_ring_height = 0.0
	grains.spread = 0.0
	grains.initial_velocity_min = 0.0
	grains.initial_velocity_max = 0.0
	grains.gravity = Vector3.ZERO
	grains.radial_accel_min = -r * 3.0
	grains.radial_accel_max = -r * 2.0
	grains.tangential_accel_min = 2.0
	grains.tangential_accel_max = 4.0
	h.add_child(grains)
	var rising := ElementFx._particles("Sand", 8, 1.6)
	rising.local_coords = true
	rising.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	rising.emission_sphere_radius = r * 0.3
	rising.direction = Vector3.UP
	rising.spread = 20.0
	rising.initial_velocity_min = 0.3
	rising.initial_velocity_max = 0.8
	rising.gravity = Vector3.ZERO
	h.add_child(rising)


## Sand Q (user, 2026-12-05): for sand_fists_time s giant sand fists carry your blows.
## shortcut: no extra reach yet; add a longer hitbox if the fists feel short.
func start_fists() -> void:
	_fists_left = _t().sand_fists_time
	var chest: Vector3 = player.global_position + Vector3.UP * 1.2
	var gather := ElementFx._particles("Sand", 20, 0.6)  # sand rushes in to your hands
	gather.one_shot = true
	gather.explosiveness = 0.9
	gather.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	gather.emission_sphere_radius = 1.6
	gather.radial_accel_min = -14.0
	gather.radial_accel_max = -10.0
	ElementFx._place(gather, chest)
	if not is_instance_valid(_fists_haze):
		_fists_haze = ElementFx.aura("Sand", 0.5)
		player.add_child(_fists_haze)
		_fists_haze.position = Vector3.UP * 1.2


func fists() -> bool:
	return _fists_left > 0.0


## A giant fist of sand punches into `e` from your side and bursts into dust blown on through it.
## Your models/own/fx/sand_fist.tscn (punching along -Z) replaces the code's.
func _sand_fist(e: Node) -> void:
	var root := Vfx._root()
	if root == null or not is_instance_valid(e):
		return
	var at: Vector3 = e.global_position + Vector3.UP
	var dir := Vector3(at.x - player.global_position.x, 0.0, at.z - player.global_position.z)
	dir = dir.normalized() if dir.length() > 0.05 else player.facing
	var own := ElementFx.own_scene("sand_fist")
	var fist: Node3D = own.instantiate() if own != null else MeshInstance3D.new()
	if own == null:
		var box := BoxMesh.new()
		box.size = Vector3(0.9, 0.8, 1.0) * _t().sand_fist_size
		fist.mesh = box
		fist.material_override = Vfx.material(Color(ElementFx.color("Sand"), 0.85))
	fist.name = "SandFist"
	root.add_child(fist)
	fist.global_position = at - dir * 1.5
	fist.look_at(at, Vector3.UP)
	var tw := fist.create_tween()
	tw.tween_property(fist, "global_position", at, GameData.tuning.sand_fist_punch_time)
	tw.tween_callback(ElementFx.dust.bind(at, 0.9, dir))
	tw.tween_callback(fist.queue_free)


## Rock Armor: no knockback, and your hits stagger harder.
func armored() -> bool:
	return _armor_left > 0.0


# ---------------------------------------------------------------- weapon hits, finishers, heavies

## Every weapon hit: Storm marks it and spends Static Charge; Forge counts toward Overheat.
func on_weapon_hit(e: Node, hit: DamageInfo) -> void:
	match element():
		"Lightning":
			if hit.kind == DamageInfo.Kind.LIGHT and is_instance_valid(e):
				e.set_meta(MARK, true)
			if _static >= 1.0:  # Static Charge lets go
				_static = 0.0
				ElementFx.area("Lightning", e.global_position, _t().god_move_burst_radius)
				for n in _near(e.global_position, _t().god_move_burst_radius):
					_hit(n, _t().god_move_burst_damage, "Lightning")
		"Fire":
			_overheat += 1
		"Stone":
			if armored() and is_instance_valid(e) and e is Enemy and not e.is_dead():
				e.knock_down()  # Rock Armor: your blows stagger
		"Sand":  # Sand Fists: a giant fist of sand lands with the blow, harder, throwing them and sanding them
			if _fists_left > 0.0:
				_sand_fist(e)
				_hit(e, hit.amount * (_t().sand_fists_mult - 1.0), "Sand", 0.6)


## The last hit of a light combo.
func on_finisher() -> void:
	var t := _t()
	var front := player.global_position + player.facing * 2.0
	match element():
		"Fire":  # Flame Uppercut: a pillar of fire launches what's in front of you
			ElementFx.area("Fire", front, 1.8)
			for e in _near(front, 2.2):
				_hit(e, t.god_move_finisher_damage, "Fire", t.god_move_launch)
		"Ice":  # Flash Freeze: a zone that freezes what it chills
			ElementFx.area("Ice", front, t.god_move_zone_radius)
			for e in _near(front, t.god_move_zone_radius):
				var chilled: bool = e.statuses.has("ice")
				_hit(e, t.god_move_finisher_damage, "Ice")
				if chilled and is_instance_valid(e) and not e.is_dead():
					e.freeze(t.god_move_freeze_time)
		"Lightning":  # Marked Strike: lightning on every marked enemy
			for e in _near(player.global_position, 18.0):
				if e.has_meta(MARK):
					e.remove_meta(MARK)
					ElementFx.lightning(e.global_position + Vector3.UP * 12.0, e.global_position)
					_hit(e, t.god_move_finisher_damage, "Lightning")
		"Stone":  # Fissure Stomp: a crack runs forward and launches a line of them
			var steps := 6
			for k in steps:
				var at := player.global_position + player.facing * (1.5 + k * t.god_move_fissure_length / steps)
				Vfx.chunk(at, Vector3.UP * 4.0 + player.facing, ElementFx.color("Stone"), 0.3)
			for e in _near(player.global_position, t.god_move_fissure_length + 1.0):
				var to: Vector3 = (e.global_position - player.global_position) * Vector3(1, 0, 1)
				var along := to.dot(player.facing)
				if along > 0.0 and (to - player.facing * along).length() < 1.5:
					_hit(e, t.god_move_finisher_damage, "Stone", t.god_move_launch)


## A heavy blow landing at `impact`.
func on_heavy(impact: Vector3) -> void:
	var t := _t()
	match element():
		"Fire":  # Overheat: enough hits since the last one and the heavy blows up
			if _overheat >= t.god_move_overheat_hits:
				_overheat = 0
				ElementFx.area("Fire", impact, t.god_move_burst_radius)
				for e in _near(impact, t.god_move_burst_radius):
					_hit(e, t.god_move_burst_damage, "Fire", 0.8)
		"Ice":  # Glacier Wall: ice bursts up ahead and throws them back
			var wall := player.global_position + player.facing * 2.5
			player.abilities.spells._icicles(wall, 2.0, 8)
			for e in _near(wall, 2.5):
				_hit(e, t.god_move_burst_damage, "Ice", 1.0)
		"Stone":  # Pillar Vault: a pillar launches them
			Vfx.chunk(impact, Vector3.UP * 6.0, ElementFx.color("Stone"), 0.5)
			for e in _near(impact, 2.5):
				_hit(e, t.god_move_burst_damage, "Stone", t.god_move_launch * 1.3)


# ---------------------------------------------------------------- E moves that replace the old ones

## Forge's E: Rocket Jump. Flame launches you up and ahead; you land in a fire shockwave.
func rocket_jump(dir: Vector3) -> void:
	var t := _t()
	player.velocity = Vector3(dir.x, 0.0, dir.z).normalized() * t.god_move_rocket_forward + Vector3.UP * t.god_move_rocket_up
	_rocket = true
	_rocket_time = 0.0
	ElementFx.area("Fire", player.global_position, 1.5)


# ---------------------------------------------------------------- every frame

func _physics_process(delta: float) -> void:
	if player == null:
		return
	var t := _t()
	_armor_left = maxf(0.0, _armor_left - delta)
	_fists_left = maxf(0.0, _fists_left - delta)
	if _fists_left <= 0.0 and is_instance_valid(_fists_haze):
		ElementFx.stop_aura(_fists_haze)
		_fists_haze = null
	if player.state == Player.State.DODGE:
		_update_dash()
	_update_quicksand(delta)
	if element() == "Lightning":
		if player.is_sprinting() and _static < 1.0:  # Static Charge
			_static = minf(1.0, _static + delta / t.god_move_static_time)
			if _static >= 1.0:
				Vfx.burst(player.global_position + Vector3.UP, 0.8, Color(ElementFx.color("Lightning"), 0.7), 0.2)
		_shock_tick -= delta
		var hooked: Node3D = player.chain.target if player.chain.active() else null
		if hooked is Enemy and _shock_tick <= 0.0:  # an electrified chain
			_shock_tick = 0.5
			for e in _near(hooked.global_position, 3.0):
				if e != hooked:
					ElementFx.lightning(hooked.global_position + Vector3.UP, e.global_position + Vector3.UP)
					_hit(e, t.god_move_dash_damage, "Lightning")
	if _rocket:
		_rocket_time += delta
		if _rocket_time > 0.25 and player.is_on_floor():  # landed: the shockwave
			_rocket = false
			ElementFx.area("Fire", player.global_position, t.god_move_burst_radius)
			Combat.shake(0.3)
			for e in _near(player.global_position, t.god_move_burst_radius):
				_hit(e, t.god_move_burst_damage, "Fire", 0.8)
