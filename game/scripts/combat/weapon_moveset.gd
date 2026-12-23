class_name WeaponMoveset
extends RefCounted
## The shared weapon types (Council II 5; Twin added 2026-11-06): Heavy, Blade, Twin, Polearm,
## and Fists, what you fight with until you pick a weapon up (user, 2026-11-20).
## The weapon (Weapons sheet, picked with the race) gives the stats and model; the moveset
## decides the shape of the light combo, the heavy attack, and the animations.
##
## Every moveset uses the player's helpers, so damage, crits, godly gift events and
## feedback stay identical across weapon types:
##   p.enemies_in_arc(reach, half_angle)   p.hit_targets(...)

## Light combo animations, in order; the last one is the finisher.
func light_anims() -> Array:
	return ["Melee_2H_Attack_Chop", "Melee_2H_Attack_Slice", "Melee_2H_Attack_Spin"]


func heavy_anim() -> String:
	return "Melee_1H_Attack_Jump_Chop"


func idle_anim() -> String:
	return "Melee_2H_Idle"


## The clip that throws it (G; the Human Throwing pack, user 2026-11-20): a short overhand throw
## for the hammer and the sword, a sideways whip for the khopesh, a javelin throw for the polearm.
func throw_anim() -> String:
	return "Human_ThrowWeapon"


## The bone the weapon is held by (CharacterModel.weapon_bone).
func weapon_bone() -> String:
	return "handslot.r"


## How much quicker its swings are than the weapon's attack speed says (animations and hits alike).
func swing_speed() -> float:
	return 1.0


## How hard its launching hits throw enemies (combat feel plan, 2026-11-18: each class its own):
## the hammer hardest, twin blades least. Times launch_speed and launch_lift.
func launch_scale() -> float:
	return 1.3


func light_hit(p: Player, finisher: bool) -> void:
	var t: CombatTuning = GameData.tuning
	var reach := _reach(p)
	var targets := p.enemies_in_arc(reach, t.light_arc_degrees)
	_smash_ahead(p, reach, false)
	_swing(p, targets, finisher, p.global_position + p.facing * reach * 0.6)


func heavy_hit(p: Player) -> void:
	var t: CombatTuning = GameData.tuning
	var center := p.global_position + p.facing * 1.2
	var radius := 4.0
	var punch := t.fire_heavy_punch if p.element() == "Fire" else 1.0
	if p.element() == "Fire":  # fire's explosion (hit_targets) is the look, not white streaks over it (user, 2026-12-21)
		Vfx.ring(center, radius, Color(0.75, 0.1, 0.02))
	else:
		ElementFx.play_own("hammer_slam", center, radius)  # your weapon effects (models/own/fx/weapons), built at 1 m
		Vfx.ring(center, radius, Color(1.0, 0.8, 0.5))
		Vfx.ring(center, radius * 0.6, Color(1, 1, 1, 0.9), 0.2)  # the hammer reel's white ring on the ground
	var targets := Combat.enemies_in_radius(center, radius)
	Breakable.smash_near(p.get_tree(), center, radius, center, true, _blast(p))
	p.hit_targets(targets, _base(p) * p.heavy_mult(), DamageInfo.Kind.HEAVY, t.knockback_heavy, true,
		t.hitstop_heavy * punch, t.shake_heavy * punch, center)
	if targets.is_empty():
		Combat.shake(t.shake_light)


## Shared light-swing damage: the finisher hits harder and fires both events.
func _swing(p: Player, targets: Array, finisher: bool, impact: Vector3) -> void:
	var t: CombatTuning = GameData.tuning
	p.hit_targets(targets, _base(p), DamageInfo.Kind.LIGHT, t.knockback_heavy * 0.6 if finisher else t.knockback_light,
		false, t.hitstop_light, t.shake_light, impact)


## How much faster than a plain heavy your blow throws stone: up to structure_blast, fully charged.
func _blast(p: Player) -> float:
	return lerpf(1.0, GameData.tuning.structure_blast, p.heavy_charge)


## Breaks the props a forward swing of `reach` m covers (Breakable): a circle filling the arc in front.
func _smash_ahead(p: Player, reach: float, heavy := true) -> void:
	Breakable.smash_near(p.get_tree(), p.global_position + p.facing * reach * 0.5, reach * 0.5, p.global_position, heavy, _blast(p))


## Breaks the props in a circle around you.
func _smash_around(p: Player, radius: float, heavy := true) -> void:
	Breakable.smash_near(p.get_tree(), p.global_position, radius, p.global_position, heavy, _blast(p))


func _reach(p: Player) -> float:
	return GameData.num(p.weapon(), "weapon_range_m", 2.5) + GameData.tuning.swing_reach_bonus


func _base(p: Player) -> float:
	return GameData.num(p.weapon(), "weapon_base_damage", 15.0)


static func for_class(weapon_class: String, race_id := "") -> WeaponMoveset:
	if weapon_class == "Ranged" and race_id in BLOWGUN_RACES:
		return Blowgun.new()
	match weapon_class:
		"Ranged": return Ranged.new()
		"Caster": return Caster.new()
		"Blade": return Blade.new()
		"Twin": return Twin.new()
		"Polearm": return Polearm.new()
		"Fists": return Fists.new()
		_: return WeaponMoveset.new()  # Heavy


## Swords: wide fast arcs; the finisher spins; heavy is a dash-slash.
class Blade extends WeaponMoveset:
	func launch_scale() -> float:
		return 1.0

	## Sword swings 50% faster (user, 2026-11-08).
	func swing_speed() -> float:
		return 1.5

	func light_anims() -> Array:
		return ["Melee_1H_Attack_Slice_Horizontal", "Melee_1H_Attack_Slice_Diagonal", "Melee_2H_Attack_Spinning"]

	func heavy_anim() -> String:
		return "Melee_1H_Attack_Stab"

	func light_hit(p: Player, finisher: bool) -> void:
		var reach := _reach(p)
		ElementFx.play_own("sword_slash", p.global_position)
		var targets := Combat.enemies_in_radius(p.global_position, reach) if finisher else p.enemies_in_arc(reach, 85.0)
		if finisher:
			_smash_around(p, reach, false)
		else:
			_smash_ahead(p, reach, false)
		_swing(p, targets, finisher, p.global_position + p.facing * reach * 0.5)

	func heavy_hit(p: Player) -> void:
		var t: CombatTuning = GameData.tuning
		var dash := 5.0
		var start := p.global_position
		p.lunge(p.facing * dash)
		var targets := _in_line(start, p.facing, dash + 1.0, 1.2)
		Breakable.smash_line(p.get_tree(), start, p.facing, dash + 1.0, 1.2)
		p.hit_targets(targets, _base(p) * p.heavy_mult(), DamageInfo.Kind.HEAVY, t.knockback_light, false,
			t.hitstop_heavy, t.shake_heavy, start + p.facing * dash * 0.5)


## Twin blades (user, 2026-11-06: their own class): quick cuts with both blades; the
## finisher is a deep double stab; heavy is a spinning flurry all around you.
class Twin extends WeaponMoveset:
	func throw_anim() -> String:
		return "Human_ThrowBoomerang"

	func launch_scale() -> float:
		return 0.8

	func light_anims() -> Array:
		return ["Melee_Dualwield_Attack_Slice", "Melee_Dualwield_Attack_Chop", "Melee_Dualwield_Attack_Stab"]

	func heavy_anim() -> String:
		return "Melee_2H_Attack_Spinning"

	func light_hit(p: Player, finisher: bool) -> void:
		var reach := _reach(p)
		var targets := p.enemies_in_arc(reach + 0.8, 35.0) if finisher else p.enemies_in_arc(reach, 100.0)
		_smash_ahead(p, reach + (0.8 if finisher else 0.0), false)
		_swing(p, targets, finisher, p.global_position + p.facing * reach * 0.5)

	func heavy_hit(p: Player) -> void:
		var t: CombatTuning = GameData.tuning
		var radius := _reach(p) + 1.0
		_smash_around(p, radius)
		ElementFx.play_own("khopesh_spin", p.global_position, radius)
		Vfx.ring(p.global_position, radius, Color(1.0, 0.85, 0.6))
		p.hit_targets(Combat.enemies_in_radius(p.global_position, radius), _base(p) * p.heavy_mult(),
			DamageInfo.Kind.HEAVY, t.knockback_light, false, t.hitstop_heavy, t.shake_heavy, p.global_position)


## Spears, tridents, scythes, naginata: long thrusts; the finisher sweeps; heavy is a full circle.
class Polearm extends WeaponMoveset:
	func throw_anim() -> String:
		return "Human_ThrowSpear"

	func launch_scale() -> float:
		return 1.1

	func light_anims() -> Array:
		return ["Melee_2H_Attack_Stab", "Melee_2H_Attack_Stab", "Melee_2H_Attack_Slice"]

	func heavy_anim() -> String:
		return "Melee_2H_Attack_Spin"

	func light_hit(p: Player, finisher: bool) -> void:
		var reach := _reach(p) + 0.8
		var targets := p.enemies_in_arc(reach, 70.0) if finisher else _in_line(p.global_position, p.facing, reach, 0.9)
		if finisher:
			_smash_ahead(p, reach, false)
		else:
			Breakable.smash_line(p.get_tree(), p.global_position, p.facing, reach, 0.9, false)
		_swing(p, targets, finisher, p.global_position + p.facing * reach * 0.7)

	func heavy_hit(p: Player) -> void:
		var t: CombatTuning = GameData.tuning
		var radius := _reach(p) + 0.6
		_smash_around(p, radius)
		ElementFx.play_own("naginata_sweep", p.global_position, radius)
		Vfx.ring(p.global_position, radius, Color(0.9, 0.9, 1.0))
		p.hit_targets(Combat.enemies_in_radius(p.global_position, radius), _base(p) * p.heavy_mult(),
			DamageInfo.Kind.HEAVY, t.knockback_heavy, false, t.hitstop_heavy, t.shake_heavy, p.global_position)


## Bare hands (user, 2026-11-20: you start with none but the chain): two quick punches and a kick;
## heavy is a front kick that knocks the one in front of you back. Weak, so a found weapon is worth it.
class Fists extends WeaponMoveset:
	func launch_scale() -> float:
		return 0.8

	func light_anims() -> Array:
		return ["Melee_Unarmed_Attack_Punch_A", "Melee_Unarmed_Attack_Punch_A", "Melee_Unarmed_Attack_Kick"]

	func heavy_anim() -> String:
		return "Melee_Unarmed_Attack_Kick"

	func idle_anim() -> String:
		return "Melee_Unarmed_Idle"

	func heavy_hit(p: Player) -> void:
		var t: CombatTuning = GameData.tuning
		var reach := _reach(p) + 0.6
		_smash_ahead(p, reach)
		p.hit_targets(p.enemies_in_arc(reach, 45.0), _base(p) * p.heavy_mult(), DamageInfo.Kind.HEAVY, t.knockback_heavy, true,
			t.hitstop_heavy, t.shake_heavy, p.global_position + p.facing * reach * 0.6, "Physical", false, false)


## Enemies inside a capsule from `start` along `dir`.
static func _in_line(start: Vector3, dir: Vector3, length: float, width: float) -> Array:
	var out: Array = []
	for e in Combat.enemies_in_radius(start + dir * length * 0.5, length * 0.5 + width):
		var to: Vector3 = e.global_position - start
		to.y = 0.0
		var along := to.dot(dir)
		if along >= -0.3 and along <= length and (to - dir * along).length() <= width:
			out.append(e)
	return out


# Pantheon Valley sidearms (bow, blowgun, staff), back after the arena merge (2026-12-18).
const BLOWGUN_RACES := ["frog"]


## Bows and crossbows: arrows; the finisher fires a 3-arrow spread; heavy is a piercing shot.
class Ranged extends WeaponMoveset:
	func launch_scale() -> float:
		return 1.0

	func light_anims() -> Array:
		return ["Ranged_Bow_Release", "Ranged_Bow_Release", "Ranged_Bow_Release"]

	func heavy_anim() -> String:
		return "Ranged_Bow_Draw"

	func idle_anim() -> String:
		return "Ranged_Bow_Idle"

	func light_hit(p: Player, finisher: bool) -> void:
		var spread: Array = [-0.15, 0.0, 0.15] if finisher else [0.0]
		for angle in spread:
			p.fire_projectile(p.facing.rotated(Vector3.UP, angle), 45.0, _base(p), DamageInfo.Kind.LIGHT, 0,
				["on_light_hit", "on_combo_finisher"] if finisher else ["on_light_hit"])

	func heavy_hit(p: Player) -> void:
		p.fire_projectile(p.facing, 60.0, _base(p) * p.heavy_mult(), DamageInfo.Kind.HEAVY, 0, ["on_heavy_hit"])  # no pierce: that's a godly gift's (user, 2026-11-05)


## A blowgun: the bow's shots as darts, the tube held at the mouth in the bow's aiming pose.
class Blowgun extends Ranged:
	func light_anims() -> Array:
		return ["Ranged_Bow_Aiming_Idle", "Ranged_Bow_Aiming_Idle", "Ranged_Bow_Aiming_Idle"]

	func heavy_anim() -> String:
		return "Ranged_Bow_Aiming_Idle"

	func idle_anim() -> String:
		return "Ranged_Bow_Aiming_Idle"

	func weapon_bone() -> String:
		return "head"


## Staffs and whips (as spell foci): magic bolts in the god's element; heavy is a blast at range.
class Caster extends WeaponMoveset:
	func launch_scale() -> float:
		return 1.0

	func light_anims() -> Array:
		return ["Ranged_Magic_Shoot", "Ranged_Magic_Shoot", "Ranged_Magic_Spellcasting"]

	func heavy_anim() -> String:
		return "Ranged_Magic_Summon"

	func light_hit(p: Player, finisher: bool) -> void:
		var count := 3 if finisher else 1
		for i in count:
			p.fire_projectile(p.facing.rotated(Vector3.UP, (i - (count - 1) * 0.5) * 0.12), 30.0, _base(p),
				DamageInfo.Kind.LIGHT, 0, ["on_light_hit", "on_combo_finisher"] if finisher else ["on_light_hit"], true)

	const BOLT_SPEED := 22.0  ## the heavy's bolt (m/s): slow enough to see
	const BOLT_PULL := 45.0  ## degrees a second it turns toward the one in your crosshair: a slight homing
	const BURST := 3.0  ## its burst's radius (m)

	## A bolt of your god's power that drifts toward your target and bursts on contact (user, 2026-11-08).
	func heavy_hit(p: Player) -> void:
		var base := _base(p) * p.heavy_mult()
		var burst := func(center: Vector3) -> void:
			if not is_instance_valid(p):
				return
			var t: CombatTuning = GameData.tuning
			var element := p.element()
			ElementFx.area(element, center, BURST)
			Breakable.smash_near(p.get_tree(), center, BURST, center, true, _blast(p))
			p.hit_targets(Combat.enemies_in_radius(center, BURST), base, DamageInfo.Kind.HEAVY,
				t.knockback_explosion, true, t.hitstop_heavy, t.shake_heavy, center, element, true)
		if p.fire_burst_bolt(BOLT_SPEED, BOLT_PULL, burst) == null:
			burst.call(p.global_position + p.facing * 8.0)
