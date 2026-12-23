class_name CombatTuning
extends Resource
## Every "feel" number in one place. Open res://tuning/combat_tuning.tres in the
## Godot editor to change these in the Inspector without touching code.

@export_group("Hit-stop")
## Freeze length on a light hit, in seconds of real time.
@export_range(0.0, 0.3, 0.005) var hitstop_light := 0.055  # 0.04 until 2026-11-25: hit harder (user)
## Freeze length on a heavy hit or slam.
@export_range(0.0, 0.3, 0.005) var hitstop_heavy := 0.12  # 0.09 until 2026-11-25
## Game speed during a freeze (0 = full stop).
@export_range(0.0, 1.0, 0.01) var hitstop_time_scale := 0.05
## Slow motion after a perfect dodge and on a finisher: how long (real s) and the game speed.
@export_range(0.0, 2.0, 0.05) var perfect_dodge_slow_time := 0.35
@export_range(0.05, 1.0, 0.05) var perfect_dodge_slow_scale := 0.3
@export_range(0.0, 2.0, 0.05) var finisher_slow_time := 0.25
@export_range(0.05, 1.0, 0.05) var finisher_slow_scale := 0.25
## Your dash slows the enemies and enemy shots near you (user, 2026-11-20): those within dash_slow_radius (m)
## when it starts move and animate at dash_enemy_slow_scale, shots at dash_projectile_slow_scale, for dash_enemy_slow_time (s).
@export_range(0.0, 15.0, 0.5) var dash_slow_radius := 3.0
@export_range(0.05, 1.0, 0.05) var dash_projectile_slow_scale := 0.35
@export_range(0.0, 2.0, 0.05) var dash_enemy_slow_time := 0.5  # 0.33 until 2026-11-20 (user)
@export_range(0.05, 1.0, 0.05) var dash_enemy_slow_scale := 0.5  # 0.4 until 2026-11-20 (user)

@export_group("Camera shake")
@export_range(0.0, 1.0, 0.01) var shake_light := 0.16  # 0.12 until 2026-11-25
@export_range(0.0, 1.0, 0.01) var shake_heavy := 0.45  # 0.35 until 2026-11-25
@export_range(0.0, 1.0, 0.01) var shake_explosion := 0.25
@export_range(0.0, 1.0, 0.01) var shake_player_hit := 0.3
## How fast shake fades, per second.
@export_range(0.1, 10.0, 0.1) var shake_decay := 2.2
@export_range(0.0, 2.0, 0.01) var shake_max_offset := 0.35

@export_group("Knockback")
@export_range(0.0, 30.0, 0.5) var knockback_light := 5.5  # 4 until 2026-11-25
@export_range(0.0, 30.0, 0.5) var knockback_heavy := 14.5  # 11 until 2026-11-25
@export_range(0.0, 30.0, 0.5) var knockback_explosion := 7.0
## Seconds an enemy stays down after a knockdown.
@export_range(0.0, 3.0, 0.05) var knockdown_time := 1.0
## How fast knockback slows down (higher = shorter slide).
@export_range(1.0, 30.0, 0.5) var knockback_friction := 9.0
## A charger (barbarian or beast-man) throws you the way it runs: this fast along the ground (m/s) and up into the air (m/s).
@export_range(0.0, 40.0, 0.5) var charge_throw_speed := 16.0
@export_range(0.0, 20.0, 0.5) var charge_throw_up := 10.0
## After the throw you land and take this long to get back up (s).
@export_range(0.0, 3.0, 0.05) var charge_getup_time := 0.6

@export_group("Player movement")
## Walking speed, m/s (sam-movement SPEED 5.0, lowered 45% on 2026-10-22; 33% faster on 2026-11-20, and 33% again later that day).
@export_range(1.0, 15.0, 0.05) var move_speed := 5.0  # 4.85, then 5.6 on 2026-11-24; 5.0 the same day: a strong man's quick run (user)
## Speed while holding Sprint (sam-movement 15, lowered 45%; 33% faster on 2026-11-20, and 33% again: was 11).
@export_range(1.0, 40.0, 0.05) var sprint_speed := 13.0  # 14.65, then 16.1 on 2026-11-24; 13 the same day: just past a world-record sprint (12.4), not a car (user)
## Weight (user, 2026-11-24): how fast your feet change your speed on the ground, m/s per second.
## Higher = snappier; lower = heavier. Turning round at a sprint takes about 2 x sprint_speed / this.
@export_range(5.0, 200.0, 1.0) var ground_accel := 70.0
## Hard ceiling on horizontal speed, whatever the source (40, was 30: +33% with the rest, 2026-11-20).
@export_range(1.0, 60.0, 0.5) var max_speed := 40.0
## Your fall, m/s per second (11.25, was 15: 25% less so jumps hang and go higher, user 2026-11-20).
@export_range(1.0, 40.0, 0.25) var gravity := 20.0  # 13.5 until 2026-11-24: heavier, punchier jumps (user); jump speeds raised to keep the heights
## Falling, gravity is this many times stronger than rising: the jump keeps its height but drops fast, not floaty (user, 2026-11-24).
@export_range(1.0, 4.0, 0.05) var fall_gravity_mult := 1.8
## Jump velocity when standing still.
@export_range(1.0, 30.0, 0.5) var jump_velocity_base := 9.5  # 8 until 2026-11-24, with gravity 20
## Extra jump velocity per m/s of horizontal speed.
@export_range(0.0, 2.0, 0.01) var jump_speed_scale := 0.25
@export_range(1.0, 40.0, 0.5) var jump_velocity_max := 22.0  # 18 until 2026-11-24, with gravity 20
## Landing this fast or faster (m/s down) kicks up the landing dust (models/own/fx/movement/landing.tscn).
## A standing jump lands at about jump_velocity_base, so the default skips those.
@export_range(1.0, 40.0, 0.5) var landing_fx_speed := 10.0
## Speed added on top of current speed when a slide starts.
@export_range(0.0, 20.0, 0.1) var slide_speed_gain := 3.3  # 2.5 until 2026-11-20 (+33%)
## Extra speed when jumping out of a slide.
@export_range(0.0, 20.0, 0.1) var slide_jump_speed_gain := 2.0  # 1.5 until 2026-11-20 (+33%)
@export_range(0.05, 5.0, 0.05) var slide_duration := 0.6
## Slide length when sliding out of a sprint.
@export_range(0.05, 5.0, 0.05) var slide_duration_sprint := 1.5
## How fast a slide loses speed, m/s per second.
@export_range(0.0, 30.0, 0.5) var slide_friction := 4.0
## How fast speed above walk/sprint fades while still moving (0 = never).
@export_range(0.0, 20.0, 0.1) var momentum_decay := 1.5
## How fast you stop when no movement key is held on the ground.
@export_range(0.0, 80.0, 0.5) var ground_friction := 32.0
@export_range(0.0, 2.0, 0.05) var wall_jump_cooldown := 0.3
## Walls (user, 2026-11-20). A wall jump throws you up this fast (m/s) and out from the wall this fast,
## keeping your speed along it: jump between two walls to go up them.
@export_range(0.0, 30.0, 0.5) var wall_jump_up := 12.0  # 10 until 2026-11-24, with gravity 20
@export_range(0.0, 30.0, 0.5) var wall_jump_push := 7.0
## Wall run: in the air, moving along a wall at least wall_run_min_speed (m/s), you run on it at
## wall_run_speed or faster for up to wall_run_time (s), going up at wall_run_lift (m/s) as it starts,
## falling at only wall_run_gravity of your gravity. Touching the ground (or a wall jump) gives it back.
@export_range(0.0, 20.0, 0.5) var wall_run_min_speed := 5.0
@export_range(1.0, 40.0, 0.5) var wall_run_speed := 14.0
@export_range(0.1, 5.0, 0.05) var wall_run_time := 1.2
@export_range(0.0, 15.0, 0.5) var wall_run_lift := 3.0
@export_range(0.0, 1.0, 0.05) var wall_run_gravity := 0.2
## Climbing a rough wall (the mossy ones): push into it and you go up at climb_speed (m/s); at the top
## you pop up at climb_top_pop (m/s) and over onto it.
@export_range(0.5, 15.0, 0.25) var climb_speed := 5.0
@export_range(0.0, 15.0, 0.5) var climb_top_pop := 3.0
## Chain sling: hold grab aiming at a gold ring on a tall wall's lip within sling_range (m) and the
## chain hauls you up at sling_speed (m/s) and over onto the top.
@export_range(5.0, 60.0, 0.5) var sling_range := 30.0
@export_range(5.0, 60.0, 0.5) var sling_speed := 24.0
## Column swing: hold grab on a column's ring and you swing around it at column_swing_speed (m/s);
## letting go flings you off along the swing with column_fling_lift (m/s) upward.
@export_range(4.0, 40.0, 0.5) var column_swing_speed := 16.0
@export_range(0.0, 20.0, 0.5) var column_fling_lift := 6.0
## Walking speed while crouched (hold Slide while standing still, then move), m/s.
@export_range(0.5, 6.0, 0.1) var crouch_speed := 2.9  # 2.2 until 2026-11-20 (+33%)
## Camera drop while sliding or crouching, in meters.
@export_range(-2.0, 0.0, 0.05) var slide_camera_offset := -0.6
## Movement speed while doing a light attack or casting (fraction of walk speed).
@export_range(0.0, 1.0, 0.05) var attack_move_factor := 0.7  # 0.3 until 2026-11-25: move freely while swinging (user)
## Movement speed during a heavy attack (fraction of walk speed; 0 roots you, as until 2026-11-25).
@export_range(0.0, 1.0, 0.05) var heavy_move_factor := 0.35
@export_range(1.0, 40.0, 0.5) var dodge_speed := 21.5  # 16 until 2026-11-20 (+33%)
@export_range(0.05, 1.0, 0.01) var dodge_duration := 0.22
## Invulnerable for this long at the start of a dodge.
@export_range(0.0, 1.0, 0.01) var dodge_iframes := 0.2
@export_range(0.0, 100.0, 1.0) var dodge_stamina_cost := 15.0  # 25 until 2026-11-25: weave more (user)
## The dash's after-images: one left behind every this many seconds, fading out over dash_ghost_fade.
@export_range(0.01, 0.5, 0.01) var dash_ghost_every := 0.05
@export_range(0.05, 2.0, 0.05) var dash_ghost_fade := 0.3
@export var dash_ghost_color := Color(0.55, 0.8, 1.0, 0.45)
## The Guardian parries on the dodge key (shield up). A hit from the front in the
## first parry_window seconds is parried; later in the raise it lands as normal.
@export_range(0.05, 1.0, 0.01) var parry_window := 0.25
## How long the shield stays up (you can't attack or move meanwhile).
@export_range(0.05, 1.5, 0.01) var parry_duration := 0.45
@export_range(0.0, 100.0, 1.0) var parry_stamina_cost := 15.0
## A parried attacker reels this long (large ones half as long).
@export_range(0.1, 4.0, 0.05) var parry_stagger := 1.4
## After a parry: this long of faster, harder light attacks (the follow-up).
@export_range(0.1, 5.0, 0.1) var riposte_time := 1.5
@export_range(0.0, 300.0, 5.0) var riposte_speed_pct := 60.0
@export_range(0.0, 300.0, 5.0) var riposte_damage_pct := 50.0
@export_range(0.0, 200.0, 1.0) var base_stamina := 100.0
@export_range(0.0, 200.0, 1.0) var stamina_regen := 35.0
## Seconds after spending stamina before it starts coming back.
@export_range(0.0, 3.0, 0.05) var stamina_regen_delay := 0.6
## Stamina per second while sprinting.
@export_range(0.0, 100.0, 1.0) var sprint_stamina := 12.0
## Hostile people (not animals or monsters without a body like yours) get this x
## their sheet health (user, 2026-10-30: +50%), except minions (Melee, Ranged and
## Magic roles), which keep their sheet health so they fall in 1-2 hits (pivot, 2026-11-18).
@export_range(0.5, 5.0, 0.05) var humanoid_health_mult := 1.5
## Run out and you can't sprint again until stamina is back to this % of the bar.
@export_range(0.0, 100.0, 1.0) var sprint_recover_pct := 25.0
## Stamina each spell costs (god abilities). Not enough: the spell doesn't cast.
@export_range(0.0, 100.0, 1.0) var signature_stamina := 20.0
@export_range(0.0, 100.0, 1.0) var movement_stamina := 15.0
@export_range(0.0, 100.0, 1.0) var ultimate_stamina := 35.0
@export_range(10.0, 3000.0, 5.0) var base_health := 400.0  # 600 until 2026-11-05 (user: a third less, fights felt too easy)

@export_group("Player attacks")
## Fraction of a light attack spent winding up before the hit lands.
@export_range(0.0, 1.0, 0.01) var light_windup_fraction := 0.25  # 0.35 before the reels: a short wind-up, the blow lands fast, a long follow-through
@export_range(0.05, 1.5, 0.01) var heavy_windup := 0.42
@export_range(0.05, 1.5, 0.01) var heavy_recovery := 0.35
## Heavy attack damage = weapon damage x this.
@export_range(1.0, 5.0, 0.05) var heavy_multiplier := 1.5
## Holding heavy charges it after the windup: up to this many seconds more,
## draining stamina, for up to heavy_charge_bonus more damage (1 = double).
@export_range(0.0, 3.0, 0.05) var heavy_charge_time := 1.0
@export_range(0.0, 3.0, 0.05) var heavy_charge_bonus := 1.0
@export_range(0.0, 100.0, 1.0) var heavy_charge_stamina := 30.0
## A full charge also knocks back this much harder (1 = double).
@export_range(0.0, 3.0, 0.05) var heavy_charge_knockback := 1.0
## Cleave (Small Magic overhaul): a fully charged blade, twin or axe heavy, still held, aims a cut.
## The world runs at cleave_aim_scale while you aim; mouse up/down tilts the line; let go to cut.
@export_range(0.0, 1.0, 0.01) var cleave_aim_scale := 0.05
## Real seconds the world stops when the cut lands.
@export_range(0.0, 0.5, 0.01) var cleave_freeze := 0.1
## How far ahead the cut reaches (m), and how close to the line an enemy must stand (m).
@export_range(1.0, 30.0, 0.5) var cleave_reach := 9.0
@export_range(0.2, 4.0, 0.1) var cleave_width := 1.2
## Cleave damage = weapon damage x heavy multiplier x this.
@export_range(0.5, 10.0, 0.1) var cleave_damage_mult := 2.5
## Degrees the line tilts per pixel of mouse movement.
@export_range(0.01, 2.0, 0.01) var cleave_tilt_per_px := 0.25
## Seconds the cut halves lie before they shrink away; and the glow on the cut faces.
@export_range(1.0, 60.0, 0.5) var cleave_half_life := 8.0
@export var cleave_glow := Color(1.0, 0.55, 0.15)
## Holding jump (user, 2026-11-05): a tap jumps 100%, held it rises to jump_charge_max after jump_charge_time seconds.
@export_range(0.0, 5.0, 0.1) var jump_charge_time := 2.0
@export_range(1.0, 2.0, 0.05) var jump_charge_max := 1.3
## A jump crouches at least this long (s) first: knees bend even on a tap (user, 2026-11-06).
@export_range(0.0, 0.4, 0.02) var jump_crouch_min := 0.12
## The camera's view while you hold an attack with a bow or spell weapon (it's 70 otherwise).
@export_range(30.0, 90.0, 1.0) var aim_fov := 58.0
## Half-angle of the light attack arc, in degrees.
@export_range(10.0, 180.0, 1.0) var light_arc_degrees := 95.0  # 70 until 2026-11-25: swings cleave more of a crowd (user)
## Every weapon's swings reach this far past the weapon's own length (m; 0.4 until 2026-11-25).
@export_range(0.0, 3.0, 0.05) var swing_reach_bonus := 0.9
## Your weapon hits (and fists) deal this many times their damage (user, 2026-11-25: hit harder).
## Enemy health is set from the plain hit, so this makes them die in fewer hits.
@export_range(0.5, 3.0, 0.05) var weapon_damage_mult := 1.3
## Lunge into hits (user, 2026-11-25): a light swing carries you up to this far (m) toward the
## nearest enemy in its arc, stopping hit_lunge_stop short of it, so combos travel. 0 = off.
@export_range(0.0, 5.0, 0.1) var hit_lunge_m := 1.6
@export_range(0.5, 3.0, 0.05) var hit_lunge_stop := 1.3
## Elemental hits (user, 2026-11-25): every weapon and fist hit also deals this share of its damage in
## your god's element, with that element's burst and status (fire burns, ice chills, lightning chains,
## stone staggers). 0 = off.
@export_range(0.0, 2.0, 0.05) var element_hit_share := 0.3

@export_range(0.0, 1.0, 0.01) var cast_hold_time := 0.25  ## a cast holds you this long (s)...
@export_range(0.0, 1.6, 0.01) var cast_clip_time := 0.4  ## ...while its animation plays this long
## s after leaving a wall that a jump still counts as off the wall.
@export_range(0.0, 0.6, 0.01) var wall_grace := 0.15
@export_range(0.0, 0.32, 0.01) var grab_clamp_time := 0.08  ## s from the grab to the hands closing on the minion
## s a heavy's dash forward (the sword) takes, so it doesn't look like a teleport.
@export_range(0.0, 0.6, 0.01) var lunge_time := 0.15
## A perfect dodge (a hit within this many s of the dodge's start) gives +bonus % damage for buff_time s.
@export_range(0.0, 0.8, 0.01) var perfect_dodge_window := 0.2  ## s from the dodge's start
@export_range(0.0, 240.0, 0.5) var perfect_dodge_bonus := 60.0  ## damage % for perfect_dodge_buff_time s
@export_range(0.0, 8.0, 0.05) var perfect_dodge_buff_time := 2.0

@export_group("God moves")
## Each god's moves built into your dodge, combo finisher, heavy and hits (GodMoves, user 2026-11-25).
## Base damage of a dodge touching an enemy (Ember Dash, Frost Dash, Bolt Step), before your bonuses.
@export_range(0.0, 100.0, 1.0) var god_move_dash_damage := 8.0
## How close an enemy must be to your dodge to be touched (m).
@export_range(0.5, 4.0, 0.1) var god_move_dash_radius := 1.6
## Frost Dash through a chilled enemy shatters it: this many times the dash damage.
@export_range(1.0, 10.0, 0.5) var god_move_shatter_mult := 4.0
## Dash trails (user, 2026-12-05): how long Forge's burning ground and Sand's quicksand last (s), and how
## fast quicksand pulls enemies to its middle (m/s).
@export_range(0.5, 10.0, 0.1) var fire_trail_time := 2.5
@export_range(0.5, 10.0, 0.1) var quicksand_time := 3.0
@export_range(0.0, 15.0, 0.5) var quicksand_pull := 4.0
## How deep enemies caught in quicksand sink (m; only their look, not their body).
@export_range(0.0, 1.5, 0.05) var quicksand_sink := 0.35
## Sand Fists (Sand Q): how long they last (s) and how much harder your blows hit with them.
@export_range(1.0, 20.0, 0.5) var sand_fists_time := 6.0
@export_range(1.0, 3.0, 0.05) var sand_fists_mult := 1.5
## How big the fist of sand that lands with each blow is (1 = about 1 m).
@export_range(0.3, 4.0, 0.05) var sand_fist_size := 1.5
## Sand Demon (Sand R): how long you ride the tornado (s), how often it flings those in it (s) and how often
## the sand crocodile head snaps at the nearest enemy (s), and that bite's damage.
@export_range(1.0, 20.0, 0.5) var sand_demon_time := 6.0
@export_range(0.1, 2.0, 0.05) var sand_demon_tick := 0.4
@export_range(0.3, 5.0, 0.1) var sand_demon_snap := 1.5
## Sand Special (Sand E): how fast each wave rolls out (m/s); an enemy is hit when it arrives.
@export_range(2.0, 60.0, 0.5) var sand_wave_speed := 14.0
@export_range(0.0, 200.0, 1.0) var sand_demon_bite := 25.0
## How long the crocodile head takes to lunge at its target and back (s); it bites halfway.
@export_range(0.1, 2.0, 0.05) var sand_demon_bite_lunge := 0.4
## The crocodile's jaw: how wide it opens (radians) and how fast it snaps shut (s).
@export_range(0.0, 1.5, 0.05) var sand_jaw_open := 0.7
@export_range(0.01, 0.5, 0.01) var sand_jaw_snap := 0.06
## Sand Fists: how long a fist of sand takes to fly into the enemy (s).
@export_range(0.01, 0.5, 0.01) var sand_fist_punch_time := 0.08
## Sand double jump: how long the dust column keeps trailing below you (s).
@export_range(0.0, 2.0, 0.05) var sand_column_time := 0.3
## Rock Armor: seconds after a Lord of Beasts dodge with no knockback and staggering hits.
@export_range(0.0, 10.0, 0.25) var god_move_armor_time := 3.0
## Stone Pillar (Lord of Beasts dodge): how fast it throws you up (m/s); its reach is the ability row's radius_m.
@export_range(0.0, 30.0, 0.5) var god_move_pillar_up := 11.0
## Combo finishers (Flame Uppercut, Flash Freeze, Marked Strike, Fissure Stomp): base damage.
@export_range(0.0, 200.0, 1.0) var god_move_finisher_damage := 18.0
## How hard finishers and pillars launch (x the launch speed).
@export_range(0.0, 3.0, 0.05) var god_move_launch := 1.2
@export_range(0.5, 8.0, 0.1) var god_move_zone_radius := 3.5
@export_range(0.0, 5.0, 0.1) var god_move_freeze_time := 1.5
@export_range(1.0, 20.0, 0.5) var god_move_fissure_length := 8.0
## Bursts (Overheat, Static Charge, Glacier Wall, Pillar Vault, Rocket Jump landing): base damage and radius.
@export_range(0.0, 200.0, 1.0) var god_move_burst_damage := 25.0
@export_range(0.5, 10.0, 0.1) var god_move_burst_radius := 4.0
## Overheat: weapon hits that charge the Forge's next heavy into a blast.
@export_range(1, 30) var god_move_overheat_hits := 6
## Static Charge: seconds of sprinting to fill it.
@export_range(0.2, 10.0, 0.1) var god_move_static_time := 1.5
## Double jump (Ice, Storm, Sand; user 2026-12-05): how fast it throws you up (m/s). Forge uses the Rocket
## Jump speeds, Earth the pillar's.
@export_range(0.0, 40.0, 0.5) var double_jump_up := 13.0
## Rocket Jump: launch speeds (m/s).
@export_range(0.0, 40.0, 0.5) var god_move_rocket_up := 16.0
@export_range(0.0, 40.0, 0.5) var god_move_rocket_forward := 9.0
## Seconds after a light attack in which the next combo hit can start.
@export_range(0.05, 1.5, 0.01) var combo_window := 0.45
@export_range(0.0, 100.0, 0.5) var base_crit_chance := 5.0
@export_range(100.0, 400.0, 5.0) var base_crit_damage := 150.0

@export_group("Abilities")
## How far away you can aim an ultimate (hold the key, release to cast). An
## ultimate with a longer range_m on the God Abilities sheet uses that.
@export_range(2.0, 60.0, 0.5) var ultimate_aim_range := 20.0
## How far the Lightning beam (E) lunges you before it fires.
@export_range(0.0, 10.0, 0.25) var lance_lunge_m := 3.0
## The beam fires from a magic circle this wide (m) this far in front of your forehead (m). Its length
## and width are range_m and radius_m (half its width) on the God Abilities data.
@export_range(0.2, 3.0, 0.05) var lance_circle_diameter := 1.0
@export_range(0.0, 1.5, 0.05) var lance_circle_ahead := 0.4
## The beam's circle sits this far (m) in front of your chest instead (user, 2026-11-20).
@export_range(0.0, 3.0, 0.05) var lance_chest_ahead := 1.0
## Fired in the air pointing down (user, 2026-11-20), the beam's push carries you: away from where
## it points, this fast (m/s), so aiming at the ground under you lifts you up.
@export_range(0.0, 40.0, 0.5) var lance_fly_speed := 12.0
## How much faster the circle spins while the beam fires (degrees a second, on top of its own turn; user, 2026-11-19).
@export_range(0.0, 2000.0, 10.0) var lance_circle_beam_spin := 540.0
## The Lightning beam (E, user 2026-11-20): it shoots from a magic circle before your forehead for this long (s).
@export_range(0.1, 3.0, 0.05) var lightning_beam_time := 0.5
## The Magma ball (Fire Q, user 2026-11-20): you reach into the ground and pull it out over this long (s),
## hold it this long (s), then hurl it where you aimed: the throw releases this long (s) after it starts
## and the ball flies nearly flat this fast (m/s), dropping this much (m/s each second), this big
## (radius, m), bursting on the first thing it touches (user, 2026-11-20: faster, no lob).
@export_range(0.05, 1.5, 0.01) var magma_pull_time := 0.2
@export_range(0.0, 1.0, 0.01) var magma_hold_time := 0.04
@export_range(0.05, 1.0, 0.01) var magma_throw_windup := 0.08
@export_range(5.0, 120.0, 1.0) var magma_speed := 45.0
@export_range(0.0, 20.0, 0.5) var magma_drop := 4.0
@export_range(0.1, 2.0, 0.01) var magma_ball_size := 0.56
## How fast the Fireball's burst plays (1 = as the effect was made; user, 2026-12-23: faster).
@export_range(0.25, 4.0, 0.05) var magma_burst_speed := 1.25

@export_group("Ultimate magic circle")
## Every Ultimate (user, 2026-11-10): you raise your weapon, a magic circle opens in the sky over
## where you aimed, then the element falls from it (UltimateFx).
## How long you hold your weapon up (s).
@export_range(0.2, 2.0, 0.05) var ult_raise_time := 0.8
## How high the circle hangs over the aimed spot (m).
@export_range(3.0, 30.0, 0.5) var ult_circle_height := 10.0
## The circle's size, times the ultimate's blast radius.
@export_range(0.3, 3.0, 0.05) var ult_circle_scale := 1.15
## How fast the circle spins (degrees per second; the inner rings turn the other way, 1.5x faster).
@export_range(0.0, 720.0, 5.0) var ult_circle_spin := 60.0
## From the cast until the attack leaves the circle (s).
@export_range(0.1, 3.0, 0.05) var ult_circle_delay := 0.7
## How long the meteor, icicles, bomb or shards take to fall to the ground (s). The damage lands
## at delay + fall.
@export_range(0.05, 2.0, 0.05) var ult_fall_time := 0.4
## How long the storm, the tornado, the poison cloud and the circle last after the hit (s).
@export_range(0.2, 6.0, 0.1) var ult_tail_time := 1.6
## Lightning: how many strikes in the storm (the first one deals the damage).
@export_range(1, 30) var ult_storm_strikes := 7
## Stone: how many rock shards rain down.
@export_range(1, 80) var ult_shard_count := 26
## Fire (user, 2026-11-20): you rise this high (m) off the ground over this long (s), and hang there
## until the dragons land.
@export_range(0.0, 15.0, 0.5) var ult_lift_height := 5.0
@export_range(0.1, 2.0, 0.05) var ult_lift_time := 0.4
## Five magic circles open in an arc over your head, this far above it (m),
## the arc this wide (radius, m), each circle this big (radius, m), one after another this far apart
## (s). After this long (s) a flame dragon pours out of each, snakes out and up, and they all dive
## into the aimed spot, taking this long (s) from the circle to the ground; the blast lands then.
## Its body is this many pieces, this thick at the head (radius, m), weaving this far each side (m)
## this many times on the way.
@export_range(0.5, 6.0, 0.1) var ult_arc_height := 1.6
@export_range(0.5, 6.0, 0.1) var ult_arc_radius := 2.2
@export_range(0.2, 3.0, 0.05) var ult_arc_circle_size := 0.7
## How far (m) in front of you the arc opens (user, 2026-11-21: so first person sees it; 0 = over your head).
@export_range(0.0, 8.0, 0.25) var ult_arc_ahead := 3.0
@export_range(0.0, 0.5, 0.01) var ult_arc_gap := 0.08
## How far round from straight up (degrees) the two circles beside the middle one sit, and the two
## outer ones (user, 2026-11-20: wider; 35 and 70 before).
@export_range(0.0, 90.0, 1.0) var ult_arc_inner_angle := 45.0
@export_range(0.0, 120.0, 1.0) var ult_arc_outer_angle := 90.0
@export_range(0.1, 3.0, 0.05) var ult_dragon_delay := 0.6
@export_range(0.3, 4.0, 0.05) var ult_dragon_time := 1.35  # 0.9 until 2026-11-20 (user: 33% slower)
@export_range(6, 80) var ult_dragon_segments := 30
@export_range(0.2, 3.0, 0.05) var ult_dragon_size := 0.9
@export_range(0.5, 3.0, 0.05) var ult_dragon_head_scale := 1.25  ## the head, this much bigger than the body
## Each dragon's path is pushed up to this far (m) a random way every cast; they still land on the spot.
@export_range(0.0, 10.0, 0.25) var ult_dragon_wander := 4.0
## Each dragon leaves its circle any way at all, pulled this far (m) that way, and dives onto its spot
## from any side, from this far (m) and at least ult_dragon_dive_rise up (0 flat, 1 straight down)
## (user, 2026-11-20: not just up). Its path never dips below ult_dragon_floor (m) off the ground.
@export_range(0.0, 20.0, 0.5) var ult_dragon_launch_m := 7.0
@export_range(0.0, 20.0, 0.5) var ult_dragon_dive_m := 9.0
@export_range(0.0, 1.0, 0.05) var ult_dragon_dive_rise := 0.35
@export_range(0.0, 10.0, 0.5) var ult_dragon_floor := 3.0
@export_range(0.0, 8.0, 0.1) var ult_dragon_wave := 3.75  # 2.5 until 2026-11-20 (user: bigger curves)
@export_range(0.0, 6.0, 0.25) var ult_dragon_coils := 2.0
## Each dragon weaves its own number of times (user, 2026-11-20): ult_dragon_coils, give or take this.
@export_range(0.0, 4.0, 0.25) var ult_dragon_coils_spread := 1.25
## The other four dragons land up to this much (of ult_dragon_time) sooner or later than the middle
## one (user, 2026-11-20), never after the spell ends (you come back down).
@export_range(0.0, 1.0, 0.05) var ult_dragon_land_spread := 0.3
## The other four land at random spots this far out (of the ultimate's radius) from the aimed one (user, 2026-11-20).
@export_range(0.0, 1.5, 0.05) var ult_dragon_land_scatter := 0.8
@export_range(0.0, 2.0, 0.05) var ult_dragon_wave_up := 0.6  ## its up-and-down weave, this much of the side-to-side (0.3 until 2026-11-20)
## How much slower it goes through bends than down straights (0 = the same speed everywhere).
@export_range(0.0, 30.0, 0.5) var ult_dragon_bend_slow := 15.0  # 12 until 2026-11-20 (user: 25% sharper)
## Where the dragon lands the ground burns this long (s), over this much of the ultimate's radius,
## setting alight whoever is in it and dealing this much of the ultimate's damage a second.
@export_range(0.0, 15.0, 0.5) var ult_fire_ground_time := 4.0
@export_range(0.1, 2.0, 0.05) var ult_fire_ground_radius := 0.5
@export_range(0.0, 1.0, 0.01) var ult_fire_ground_damage := 0.1

@export_group("Stone eruption")
## The Stone special (user, 2026-11-16): a magic circle on the aimed ground, then spikes erupt from it.
## From the cast until the spikes come up (s).
@export_range(0.1, 2.0, 0.05) var erupt_delay := 0.5
## How tall a spike is (m; one under an impaled enemy grows with its size).
@export_range(0.5, 6.0, 0.1) var erupt_spike_height := 2.4
## Spikes coming up around the ones under enemies, for the look.
@export_range(0, 40) var erupt_spike_count := 10
## How long the ground cracks stay before fading (s).
@export_range(0.5, 20.0, 0.5) var erupt_crack_time := 5.0

@export_group("Spells")
## The arena's spells (Arena Magic Attacks sheet, user 2026-11-20; scripts/player/spells.gd).
## From the key press to the slam or chop that sets a spell off (s): Lava Ripple, Ring of Ice,
## Thunder Crash, Bolt Fan.
@export_range(0.0, 1.0, 0.01) var spell_release_delay := 0.22
## Lava Ripple and Ring of Ice: how fast the rings roll out (m/s), how many you see, the time
## between them (s), and how hard the edge hits next to the middle (1 = as hard).
@export_range(2.0, 40.0, 0.5) var ripple_speed := 12.0
@export_range(1, 6) var ripple_rings := 3
@export_range(0.0, 0.5, 0.01) var ripple_ring_gap := 0.12
@export_range(0.0, 1.0, 0.05) var ripple_edge_strength := 0.35
## Ring of Ice: how long a hit enemy stays frozen (s), how tall the icicles are (m) and how long
## they stand before shattering (s).
@export_range(0.0, 6.0, 0.1) var ice_ring_freeze := 2.0
## Freeze (s) when ice reaches its full stacks, and when ice lands on a wet enemy.
@export_range(0.0, 6.0, 0.1) var ice_stack_freeze := 1.5
@export_range(0.0, 6.0, 0.1) var wet_freeze := 2.0
## How far lightning jumps to the next enemy (m): the Storm clap and the wet-arc reaction.
@export_range(1.0, 15.0, 0.5) var lightning_jump_radius := 6.0
@export_range(0.3, 4.0, 0.1) var icicle_height := 1.4
@export_range(0.1, 4.0, 0.1) var icicle_stay := 1.0
## Bolt Fan: how wide the fan of bolts spreads in front of you (degrees).
@export_range(10.0, 360.0, 5.0) var fan_arc_deg := 130.0
## Kaminari (user, 2026-11-20): press R once and you fly up; click to place cage_pillars pillars where you aim, within
## cage_place_time s (after that the rest stand at random round the ones placed). Then bolts bounce between
## them for cage_time s at cage_bolt_speed m/s (each bounce cage_speedup times faster, at most
## cage_max_bolts at once), each carried by a lightning hawk cage_hawk_size m across the wings, and
## the same enemy is struck again after cage_rehit s at the soonest.
@export_range(1.0, 30.0, 0.5) var cage_time := 5.0
@export_range(2, 10) var cage_pillars := 3  # 5 until 2026-11-20 (user)
@export_range(0.5, 30.0, 0.5) var cage_place_time := 3.0
## Each click throws: the throw's release this many s in.
@export_range(0.05, 1.0, 0.05) var cage_throw_windup := 0.1
@export_range(2.0, 80.0, 0.5) var cage_bolt_speed := 28.0
@export_range(1.0, 1.5, 0.01) var cage_speedup := 1.0
## You fall this many s after the last pillar is placed (user, 2026-11-20; you used to float the whole cage_time).
@export_range(0.0, 10.0, 0.1) var cage_fall_delay := 0.5
@export_range(1, 60) var cage_max_bolts := 3  # 24 until 2026-11-20 (user: three hawks in all)
@export_range(0.05, 2.0, 0.05) var cage_rehit := 0.4
## Bolts meet each pillar anywhere from 1 m up to this high (m), and caught enemies bounce no higher.
@export_range(1.5, 40.0, 0.5) var cage_bolt_top := 10.0
## Caught enemies (inside the pillars when it starts, or hit by a bolt) fly this fast (m/s),
## bouncing off the pillars' bounds, the ground and that ceiling until it ends.
@export_range(2.0, 80.0, 1.0) var cage_fling_speed := 30.0
@export_range(0.2, 15.0, 0.1) var cage_hawk_size := 5.0
## Each pillar is a large lightning bolt (your bolt pictures) this tall and wide (m), a new picture every this many s.
@export_range(2.0, 40.0, 0.5) var cage_pillar_height := 14.0
@export_range(0.5, 10.0, 0.25) var cage_pillar_width := 3.0
@export_range(0.02, 0.5, 0.01) var cage_pillar_frame := 0.06
## Whoever stands inside the pillars when it starts is caught there until it ends, struck every
## cage_rehit s for this much of its damage. You float this high (m) while it lasts.
@export_range(0.0, 1.0, 0.05) var cage_trap_damage := 0.25
@export_range(0.0, 20.0, 0.5) var cage_lift_height := 7.0  # 10 until 2026-11-20 (user: 3 m lower)
## Ice Slide: how long the slide takes (s) and how long its ice trail stays (s).
@export_range(0.1, 2.0, 0.05) var slide_time := 0.4
@export_range(0.5, 10.0, 0.5) var ice_trail_time := 3.0
## Ice Snake (the Ice ultimate): how long you ride it (s), how fast it flies (m/s), how fast it turns
## where you look, the lowest it flies (m), how near its body freezes (m) and for how long (s), how
## many pieces long it is and how big, and the highest it flies (m).
@export_range(1.0, 15.0, 0.5) var ice_snake_time := 5.0
@export_range(2.0, 40.0, 0.5) var ice_snake_speed := 13.0
@export_range(0.5, 20.0, 0.5) var ice_snake_turn := 4.0
@export_range(0.0, 6.0, 0.1) var ice_snake_height := 1.8
@export_range(0.2, 5.0, 0.1) var ice_snake_reach := 1.6
@export_range(0.5, 10.0, 0.25) var ice_snake_freeze := 3.0
@export_range(6, 80) var ice_snake_segments := 28
@export_range(0.2, 4.0, 0.05) var ice_snake_size := 1.5
@export_range(1.0, 40.0, 0.5) var ice_snake_max_height := 12.0
## Its icicle breath (a click while riding): icicles a breath, how wide they fan (degrees), how fast
## they fly (m/s), the damage each, and the time between breaths (s).
@export_range(1, 15) var ice_breath_icicles := 9
@export_range(0.0, 90.0, 1.0) var ice_breath_spread_deg := 30.0
@export_range(5.0, 120.0, 1.0) var ice_breath_speed := 80.0
@export_range(0.0, 200.0, 1.0) var ice_breath_damage := 20.0
@export_range(0.05, 2.0, 0.05) var ice_breath_gap := 0.15
## Crushing Pillars: how wide the clash knocks enemies out (m across; half of it each side of the spot),
## and how long the rams take to rise out of their circles (s). (user 2026-11-20: rams, no charge.)
@export_range(4.0, 30.0, 0.5) var pillar_gap := 16.0
@export_range(0.0, 2.0, 0.05) var pillar_delay := 0.5
## Crushing Pillars: how big the two stone rams are (1 = the war ram mount's own size), and the stone
## bits each sheds 20 times a second while rearing.
@export_range(0.5, 4.0, 0.1) var ram_size := 2.6
@export_range(0, 10) var ram_shed_chunks := 2
## Crushing Pillars: how long the rams stand reared up on their hind legs before they lunge (s), and
## how long the lunge into the clash takes (s).
@export_range(0.0, 3.0, 0.05) var ram_rear_time := 0.5
@export_range(0.05, 1.0, 0.05) var ram_lunge_time := 0.1

@export_group("Enemies")
## How many enemies may be winding up or striking at once (attack tokens).
@export_range(1, 20) var max_attackers := 3
## Wind-up telegraph before an enemy strike, in seconds.
@export_range(0.1, 2.0, 0.05) var enemy_telegraph := 0.6
## Pause after an enemy strikes before it can wind up again (first playtest: 0.6 felt relentless).
@export_range(0.0, 2.0, 0.05) var enemy_recovery := 1.0
## At most this many of the attackers may be shooters or casters (they hit from range).
@export_range(0, 20) var max_ranged_attackers := 1
## Large units, champions and bosses wind up and recover this many times slower
## than others: slow, heavy, dodgeable hits.
@export_range(1.0, 3.0, 0.05) var large_slowdown := 1.5
## Shooters and casters wait this long between shots.
@export_range(0.0, 5.0, 0.05) var ranged_recovery := 2.0
## Shooters and casters stop following you this long before they shoot, and aim
## where you were: keep running (or dodge) and the shot misses (user, 2026-10-29).
@export_range(0.0, 2.0, 0.05) var ranged_aim_lock := 0.5
## Speed of enemy arrows, sling stones and bolts (m/s), and of enemy spells.
@export_range(5.0, 80.0, 1.0) var enemy_shot_speed := 30.0
@export_range(5.0, 80.0, 1.0) var enemy_spell_speed := 18.0
## Magic shots bend toward their target by up to this many degrees per second
## (a slight pull); arrows, bolts and stones fly straight. Enemy spells only: yours fly where you aim them.
@export_range(0.0, 360.0, 5.0) var enemy_magic_pull_deg := 40.0
## Enemy hits on you do this fraction of their sheet damage (first playtest, 2026-10-26:
## at 1.0 three attackers took a Birdman's 540 health in about 35 s; raised from 0.35 to 0.7 on
## 2026-11-10: a logged Short run had no deaths and a beginner ended raids at 94% health).
@export_range(0.05, 2.0, 0.05) var enemy_damage_scale := 0.7
## Enemies without an attack token circle at this distance.
@export_range(1.0, 15.0, 0.1) var wait_ring_distance := 4.5
@export_range(0.1, 3.0, 0.05) var enemy_speed_scale := 1.0
## Short stagger when hit, in seconds.
@export_range(0.0, 1.0, 0.01) var hit_stagger := 0.18
## After any blow (yours or a spell's) an enemy can't land a strike for this long, large ones too (user, 2026-11-20).
@export_range(0.0, 2.0, 0.05) var enemy_hit_attack_lock := 0.25
## A blow rocks it back: a light hit leans it about this far (degrees) the way it was hit; heavier
## knockback leans it further, up to the max, and combo hits stack.
@export_range(0.0, 45.0, 1.0) var enemy_hit_lean_deg := 28.0
@export_range(5.0, 80.0, 1.0) var enemy_hit_lean_max_deg := 65.0
## A blow from the side twists the torso this many times the lean, spinning the struck shoulder back.
@export_range(0.0, 4.0, 0.1) var enemy_hit_twist := 2.0
## Hit again within this many seconds, it snaps to the other side: how far sideways (vs back) the
## snap throws it, and how much faster than a first hit it moves.
@export_range(0.1, 2.0, 0.05) var enemy_hit_snap_window := 0.7
@export_range(0.0, 4.0, 0.1) var enemy_hit_snap_side := 1.5
@export_range(0.5, 5.0, 0.1) var enemy_hit_snap_speed := 2.6
## How snappy the lean spring is (higher = whips back faster; ~2 pi / this = one sway in seconds).
@export_range(2.0, 40.0, 0.5) var enemy_hit_lean_spring := 13.0
## 1 = straightens with no sway; lower = overshoots upright and wobbles (0.3-0.6 feels weighty).
@export_range(0.1, 1.5, 0.05) var enemy_hit_lean_damping := 0.35
## Of the lean, the share that tips the whole body over its feet; the rest bends the spine.
@export_range(0.0, 1.0, 0.05) var enemy_hit_lean_body_share := 0.3
@export_range(0.3, 3.0, 0.05) var separation_radius := 1.2

## Outside fights you heal this % of your max health per second...
@export_range(0.0, 20.0, 0.5) var rest_regen_pct := 4.0
## ...starting this many seconds after you were last hit.
@export_range(0.0, 30.0, 0.5) var rest_regen_delay := 5.0

## Posture: hits fill it (light 30, heavy 70, magic 50) to poise_max, which breaks it: it reels for poise_break_time s,
## and a grab finishes it. poise_rest s after the last hit it drains at poise_recovery a second.
@export_range(0.0, 400.0, 0.5) var poise_max := 100.0
@export_range(0.0, 4.8, 0.05) var poise_rest := 1.2
@export_range(0.0, 100.0, 0.5) var poise_recovery := 25.0  ## per second, after poise_rest
@export_range(0.0, 10.0, 0.05) var poise_break_time := 2.5
@export_range(0.0, 28.0, 0.05) var kite_near := 7.0  ## shooters back off when you come closer than this
## The barbarian's, minotaur's and beast-man's charge: it winds up (s), rushes at this speed (m/s) for charge_time s, then waits charge_cooldown s.
@export_range(0.0, 3.2, 0.01) var charge_wind := 0.8
@export_range(0.0, 68.0, 0.5) var charge_speed := 17.0
@export_range(0.0, 4.4, 0.05) var charge_time := 1.1
@export_range(0.0, 24.0, 0.05) var charge_cooldown := 6.0
## A killing blow that knocks back launches the body this much harder (user, 2026-11-19: "launched").
@export_range(0.0, 5.32, 0.05) var death_launch := 1.33
## A body launched by your weapon knocks into the enemies it passes for ram_time s, within ram_radius m.
@export_range(0.0, 4.8, 0.05) var ram_time := 1.2
@export_range(0.0, 4.8, 0.05) var ram_radius := 1.2
@export_range(0.0, 12.0, 0.05) var ram_min_speed := 3.0  ## m/s along the ground: slower, it just tumbles
@export_range(0.0, 1.4, 0.01) var ram_min_power := 0.35  ## a chain stops passing it on below this
## s before an enemy's thrown item leaves its hands that the throw clip starts.
@export_range(0.0, 0.8, 0.01) var enemy_item_throw_windup := 0.2
## s an enemy hit by a thrown body stays stunned.
@export_range(0.0, 6.0, 0.05) var thrown_stun := 1.5
## m an element burst (an elemental enemy dying) reaches.
@export_range(0.0, 18.0, 0.05) var element_burst_radius := 4.5
## The witch's ring: it fills in over this many s, then bursts, this many m across (radius).
@export_range(0.0, 4.8, 0.05) var witch_circle_delay := 1.2
@export_range(0.0, 10.4, 0.05) var witch_circle_radius := 2.6

@export_group("Weapons, shots and launches")
## Every weapon in a hand is drawn this much bigger (user, 2026-11-01: 30%).
@export_range(0.5, 3.0, 0.05) var weapon_scale := 1.3
## A thrown weapon's hit: the launch is this much harder, and if it carries the enemy into a wall,
## tree or rock it's pinned there this long, taking this damage.
@export_range(1.0, 4.0, 0.05) var pin_launch_scale := 1.6
## An explosion launches the ones it ragdolls this much faster (user, 2026-11-08: 33%).
@export_range(1.0, 3.0, 0.05) var explosion_launch_scale := 1.33
@export_range(0.5, 20.0, 0.5) var pin_seconds := 5.0
@export_range(0.0, 500.0, 5.0) var pin_damage := 40.0
## Throwing your weapon (G, user 2026-11-20): it flies through every enemy in its path and pins them
## to walls, then lies where it lands (or sticks in a wall, a new one laid out). A tap throws at weapon_throw_speed; held
## for weapon_throw_charge_time it flies at weapon_throw_speed_max and hits twice as hard.
## Its hit is the weapon's damage times weapon_throw_damage_mult.
@export_range(5.0, 150.0, 1.0) var weapon_throw_speed := 35.0
@export_range(5.0, 150.0, 1.0) var weapon_throw_speed_max := 70.0
@export_range(0.05, 3.0, 0.05) var weapon_throw_charge_time := 0.6
@export_range(0.5, 10.0, 0.1) var weapon_throw_damage_mult := 3.0
## How fast a thrown weapon falls (m/s per second).
@export_range(0.0, 30.0, 0.25) var weapon_throw_drop := 6.0
## How many weapons lie about the arena; more are laid out after each wave to make up the count.
@export_range(0, 20, 1) var weapon_pickups := 6
## Your heavy and magic hits launch enemies: how fast and how high (m/s), before launch_velocity_mult.
@export_range(0.0, 40.0, 0.5) var launch_speed := 9.0
## A weapon's hit (melee heavies, the kick, thrown weapons and bodies; user 2026-11-20) launches back,
## not up: this fast and this high instead. The body knocks into enemies behind it for ram_damage and
## launches them the same way, each one ram_chain_falloff as hard as the one that hit it.
@export_range(0.0, 40.0, 0.5) var weapon_launch_speed := 14.0
@export_range(0.0, 20.0, 0.5) var weapon_launch_lift := 2.5
@export_range(0.0, 200.0, 1.0) var ram_damage := 10.0
@export_range(0.1, 1.0, 0.05) var ram_chain_falloff := 0.8
@export_range(0.0, 20.0, 0.5) var launch_lift := 7.0  # 4 before the reels' frame-by-frame (2026-11-18): launched enemies hang high
## Every launched enemy flies this many times faster (user, 2026-11-01: 30% more).
@export_range(0.5, 3.0, 0.05) var launch_velocity_mult := 1.3
## A flying enemy falls this many times harder than it rises (user, 2026-11-19: a heavier descent).
@export_range(1.0, 4.0, 0.05) var enemy_fall_gravity_mult := 2.0  # 1.6 until 2026-11-24: launched enemies slam down harder (user)
## Blood drops from a hit, and from being slammed into something (x gore_amount; 24 since the
## combat feel plan, 2026-11-18: over the top).
@export_range(0, 60) var blood_hit_drops := 24
@export_range(0, 120) var blood_slam_drops := 40
## A thrown enemy that suddenly loses this much speed hit something (a tree, a
## house, a rock) and takes this much damage per m/s lost.
@export_range(1.0, 20.0, 0.5) var throw_impact_min := 6.0
@export_range(0.0, 20.0, 0.25) var throw_impact_damage := 3.0
## Falling (user, 2026-11-05): an enemy landing faster than this (m/s; 12 is about a 5 m drop) takes
## fall_damage per m/s over it. You take none for now.
@export_range(1.0, 40.0, 0.5) var fall_safe_speed := 12.0
@export_range(0.0, 50.0, 0.5) var fall_damage := 6.0
## With a bow, crossbow or spell weapon the camera sits this far to the right (m), over your shoulder.
@export_range(0.0, 2.0, 0.05) var aim_shoulder_offset := 0.8
## The third-person camera swings this many degrees round to your right, still looking at you in the
## middle of the screen (user, 2026-11-20: 15; 0 = straight behind you).
@export_range(0.0, 60.0, 1.0) var camera_side_deg := 15.0

@export_group("Feedback")
@export var show_damage_numbers := true
@export var hitstop_enabled := true

@export_group("Battles")
## Enemies on the field at once; the rest of a wave waits its turn (WaveDirector.reserve).
@export_range(5, 80) var battle_size := 35
## Every spell cooldown is multiplied by this (user, 2026-11-22: 80% shorter).
@export_range(0.05, 1.0, 0.05) var spell_cooldown_scale := 0.2

@export_group("Gore and hit effects")
## Combat feel plan (user, 2026-11-18): over-the-top blood. Every drop count below is
## multiplied by this; 0 turns blood off, 1 is the plan's amount.
@export_range(0.0, 3.0, 0.05) var gore_amount := 1.0
## Drops from a kill (on top of the hit's own drops).
@export_range(0, 200) var blood_kill_drops := 70
## Stains a hit leaves on the ground, stretched the way the blow went (a kill leaves twice as many).
@export_range(0, 12) var blood_stains_per_hit := 3
## How long a stain stays before it fades (user: 20 s), and how many at most (the oldest fade first).
@export_range(1.0, 120.0, 1.0) var blood_stain_seconds := 20.0
@export_range(10, 1000) var blood_stain_max := 300
## Hit effects (numbers, blood, sparks) started in one frame; the rest of a big swing's follow in the next frames.
@export_range(5, 500) var effects_per_frame := 24
## The swing trail: how long a point of it lasts (s), and how much of your god's element tints the steel (user: a slight tinge).
@export_range(0.03, 0.5, 0.01) var swing_trail_time := 0.14
@export_range(0.0, 1.0, 0.05) var swing_trail_tint := 0.25
## A launched person tumbles end over end this fast (radians per second).
@export_range(0.0, 30.0, 0.5) var launch_spin := 9.0
## The camera's kick toward a blow you land (m); heavy hits kick twice as far.
@export_range(0.0, 1.0, 0.01) var camera_kick := 0.2  # 0.1 until 2026-11-25, 0.14 until 2026-11-28 (the kick stopped building up each frame)
## Sparks from a hit on armour, and how many armour pieces may be flying at once.
@export_range(0, 60) var metal_sparks := 14
## Size of an element hit's particles (1 = the old size, which hid you and the fight), and the
## white flash where a heavy blow lands (m; was 0.9).
@export_range(0.1, 2.0, 0.05) var hit_fx_size := 0.4
@export_range(0.0, 2.0, 0.05) var heavy_flash_radius := 0.4
## A fire explosion: how many flames it throws, how long they burn (s), and how many puffs of dark
## smoke stand behind them (0 = none).
@export_range(4, 60) var fire_flames := 26
@export_range(0.2, 2.0, 0.05) var fire_time := 0.55
@export_range(0, 40) var fire_smoke := 18
## A fire warhammer's heavy freezes and shakes this many times harder than other heavies (user, 2026-12-21: more punch).
@export_range(1.0, 2.5, 0.05) var fire_heavy_punch := 1.6
@export_range(0, 60) var armor_pieces_max := 20
## Melee light attacks are this much faster than the sheet's attacks per second (user: 25%).
@export_range(0.5, 2.0, 0.05) var light_speed_mult := 1.25

@export_group("Grab, crush and hurl")
## Hold light attack this long (s) with a minion in reach to grab it (user: 0.3 s); let go sooner
## and it's a normal swing (combat feel plan, 2026-11-18).
@export_range(0.05, 1.0, 0.01) var grab_hold_time := 0.3
## How far (m) and how wide (degrees each side of your facing) your hand reaches.
@export_range(0.5, 5.0, 0.1) var grab_reach := 2.4
@export_range(10.0, 90.0, 1.0) var grab_arc_degrees := 60.0
## Keep holding this long (s) and the minion is crushed (user: 0.2 s, 2026-11-20; was 1 s).
@export_range(0.1, 5.0, 0.05) var crush_time := 0.3
## A hurled minion flies this fast ahead (m/s) and this much up; its wall burst hurts everyone this close (m).
@export_range(5.0, 50.0, 0.5) var hurl_speed := 20.0
@export_range(0.0, 15.0, 0.5) var hurl_lift := 3.0
@export_range(0.5, 8.0, 0.1) var hurl_burst_radius := 3.0
## How fast you walk while holding something (x your speed).
@export_range(0.0, 1.0, 0.05) var grab_move_factor := 0.6
## Large units (user, 2026-12-05): you can grab them any time, but carrying one is slower (x grab_move_factor)
## and its throw flies this share of your throw distance.
@export_range(0.1, 1.0, 0.05) var large_carry_factor := 0.5
@export_range(0.1, 1.0, 0.05) var large_throw_factor := 0.6
## The chain grab (user, 2026-11-18): it reaches this far (m, user: 15) at what's within this many
## degrees of your crosshair, and flies this fast (m/s). No cooldown.
@export_range(3.0, 40.0, 0.5) var chain_range := 25.0  # 15 until 2026-11-27
@export_range(1.0, 30.0, 0.5) var chain_cone_deg := 20.0  # 8 until 2026-11-27
@export_range(10.0, 200.0, 1.0) var chain_speed := 130.0  # 93 until 2026-12-04
## Scrolling the wheel back reels the rope in this fast (m/s); all the way in, it's in your hand.
@export_range(2.0, 80.0, 1.0) var chain_reel_speed := 29.0  # 22 until 2026-11-20 (+33%)
## The rope (chain rework, user 2026-11-27). Its near end sits this far (m) out from your hand along your
## aim, so whipping your view whips it; a stretched rope hauls the body back in this hard (higher is a
## stiffer, snappier chain; a heavy unit answers it slower); right click yanks the body at you this fast
## (m/s, less for a heavy one). The links hang this much longer than the gap they span (1 = taut, more = sag).
@export_range(0.5, 6.0, 0.1) var chain_lever := 1.2  # 2.5 until 2026-11-28: the kick lands closer
@export_range(1.0, 60.0, 0.5) var chain_rope_pull := 32.0  # 20 until 2026-12-04
@export_range(2.0, 60.0, 0.5) var chain_yank_speed := 40.0  # 30 until 2026-12-04
## How many times faster than your aim turns a taut rope spins the body round you (exaggerated swings).
@export_range(1.0, 6.0, 0.1) var chain_whip_gain := 3.5  # 2.5 until 2026-11-28
## m/s² the rope can speed a man-sized body up by while you whip it (heavier ones less).
@export_range(10.0, 400.0, 5.0) var chain_whip_accel := 380.0  # 240 until 2026-12-04
## m/s top speed of a body on the rope.
@export_range(10.0, 80.0, 1.0) var chain_swing_max := 60.0  # 45 until 2026-11-28
## Weight (user, 2026-12-03): the whip only keeps pace with your aim at first, and takes this long (s) of turning to reach full speed...
@export_range(0.0, 1.5, 0.05) var chain_windup := 0.1  # 0.2 until 2026-12-04
## ...and once your aim slows or stops, only this share of the force holds the body back: it carries on past (1 = stops at once).
@export_range(0.0, 1.0, 0.05) var chain_carry := 0.2
## The chain hauling you starts slow too, and takes this long (s) to build to full speed.
@export_range(0.0, 1.0, 0.05) var chain_pull_windup := 0.25
## A body off the chain that loses this much speed (m/s) against ground or wall breaks it up: rock, dust, a freeze
## and a shake that grow with the speed, full at chain_swing_max.
@export_range(5.0, 60.0, 1.0) var chain_slam_min := 14.0
## How much longer the links hang than the gap they span (1 = taut, more = sag).
@export_range(1.0, 1.3, 0.01) var chain_slack := 1.04
## The spin (user, 2026-11-19, back 2026-12-03): sweep the mouse sideways at least this fast (radians/s) through
## this much turn (degrees) and a hooked small enemy spins round you on its own, at this radius (m)...
@export_range(0.5, 20.0, 0.1) var chain_swing_rate := 4.0
@export_range(10.0, 720.0, 5.0) var chain_swing_start_deg := 90.0
@export_range(1.0, 8.0, 0.1) var chain_swing_radius := 3.5
## ...starting at this spin (radians/s), each full turn adding this much, up to the cap. It winds up to speed
## this fast (radians/s each second) and the body follows the chain this hard (lower trails farther behind).
@export_range(1.0, 30.0, 0.5) var chain_swing_spin := 12.0
@export_range(0.0, 10.0, 0.25) var chain_swing_spin_per_turn := 3.25
@export_range(1.0, 60.0, 0.5) var chain_swing_spin_max := 32.0
@export_range(5.0, 200.0, 1.0) var chain_swing_windup := 53.0
@export_range(2.0, 60.0, 0.5) var chain_swing_pull := 14.0
## Let go and it flies where you look at hurl_speed times this; at the spin cap the throw and the hits it
## lands are this much stronger (1 = double).
@export_range(0.5, 4.0, 0.05) var chain_swing_throw_scale := 1.5
@export_range(0.0, 3.0, 0.05) var chain_swing_speed_bonus := 1.0
## Tie-up: swing a hooked enemy round chain_bind_turns full turns before letting go and the chain
## winds round it; it lies tied up chain_bind_time s longer where it lands.
@export_range(0.5, 6.0, 0.5) var chain_bind_turns := 2.0
@export_range(0.0, 10.0, 0.5) var chain_bind_time := 3.0
## The chain itself deals none (user, 2026-12-04); what a body on it slams into, by speed, and your kick x this.
@export_range(0.0, 2.0, 0.05) var chain_damage := 0.5  # 1 until 2026-12-03
## Chain on a bare surface above you: you swing from it; your move keys pump the swing this hard (m/s each second).
@export_range(0.0, 40.0, 0.5) var chain_pendulum_pump := 18.0  # 12 until 2026-11-28
## On a Large unit or boss the chain pulls you this fast (m/s) to within this reach (m) for the drop kick.
@export_range(5.0, 80.0, 1.0) var chain_pull_speed := 38.0  # 28 until 2026-11-28
@export_range(0.5, 5.0, 0.1) var chain_kick_reach := 1.6  # 2.2 until 2026-11-28
## The chain kick (user, 2026-11-19) sends a Large unit or boss it doesn't kill sliding back on its
## feet at this speed (m/s); it slows like any knockback. Small ones are launched instead.
@export_range(0.0, 60.0, 1.0) var chain_kick_push := 38.0  # 28 until 2026-11-28

@export_range(0.0, 0.6, 0.01) var hurl_windup := 0.15  ## s from right click to letting go (the reels: a short wind-back)
@export_range(0, 16) var crush_blood := 4  ## a squeeze kill's blood: x blood_kill_drops
@export_range(0.0, 2.8, 0.01) var hurl_up_share := 0.7  ## a throw straight up goes this share of hurl_speed
@export_range(0.0, 5.32, 0.05) var hurl_boost := 1.33  ## your throws (hand and chain) fly a third faster than hurl_speed (user, 2026-11-19)
## Squeeze damage (arena tactics) x your heavy hit: a minion with more health left is slammed instead.
@export_range(0.0, 6.4, 0.05) var squeeze_heavies := 1.6
## A held minion slammed down: m it knocks enemies within, and how hard it pushes them.
@export_range(0.0, 14.0, 0.05) var grab_slam_radius := 3.5
@export_range(0.0, 44.0, 0.5) var grab_slam_push := 11.0
@export_range(0.0, 2.4, 0.01) var chain_yank_time := 0.6  ## s a yank has to bring it into kicking reach
@export_range(0.0, 5.6, 0.05) var chain_wall_slam_damage := 1.4  ## spun into a wall: x a heavy hit
@export_range(0.0, 0.6, 0.01) var chain_kick_lead := 0.15  ## s before you reach a big one that the drop kick starts, so its strike frame lands on arrival

@export_group("Colossus")
## A colossus (a giant boss): its size (x a man), how far (m) its hook points take the chain, how hard your
## move keys pump the swing (m/s each second), and how much faster you fly off when you let go.
@export_range(1.0, 8.0, 0.1) var colossus_scale := 5.0
@export_range(3.0, 40.0, 0.5) var colossus_hook_reach := 14.0
@export_range(0.0, 40.0, 0.5) var colossus_swing_pump := 10.0
@export_range(1.0, 3.0, 0.05) var colossus_release_boost := 1.5

@export_group("Throwable items")
## An item hitting something slower than this (m/s) bumps along whole; faster, it breaks.
@export_range(0.0, 40.0, 0.5) var item_break_speed := 8.0
## Barrels, crates, loose boulders and branches (user, 2026-11-18). Large enemies pick one up within
## this reach (m), lift it this long (s), throw it at targets this far away (m), then wait this long (s).
@export_range(1.0, 10.0, 0.5) var item_pickup_reach := 4.0
@export_range(0.1, 3.0, 0.05) var item_lift_time := 0.7
@export_range(0.0, 20.0, 0.5) var item_throw_min := 5.0
@export_range(5.0, 40.0, 0.5) var item_throw_max := 20.0
@export_range(0.5, 30.0, 0.5) var item_throw_cooldown := 6.0
## A Large enemy's thrown item hits this many times as hard as its own blow.
@export_range(0.5, 5.0, 0.1) var item_throw_damage_mult := 1.5

@export_group("Crowd split")
## In a crowd bigger than this, only this many nearest you fight at full rate; the rest take turns
## (combat feel plan, 2026-11-18: 150 crushable minions at 60 fps).
@export_range(10, 300) var crowd_full_fighters := 80
## Big battles (user, 2026-11-28: 300-500 soldiers): past this many metres from you, a unit thinks,
## moves and animates crowd_far_stride_mult times less often than the rest of the crowd.
@export_range(20.0, 200.0, 1.0) var crowd_far_range := 45.0
@export_range(1, 4) var crowd_far_stride_mult := 2

@export_group("Arena look")
## Glowing motes of magic drifting over the arena floor (fantasy pivot, 2026-11-19): how many are
## in the air at once (0 = none), and their color.
@export_range(0, 1000, 10) var arena_motes := 240
@export var arena_mote_color := Color(1.0, 0.78, 0.4)

@export_group("Field battle formations")
## Regiments (FieldBattle) fight as blocks: each soldier keeps its slot and breaks from it only to
## strike a foe within formation_break metres. The block walks at formation_speed and picks its
## target together every formation_retarget seconds.
@export_range(0.5, 10.0, 0.1) var formation_break := 3.0
@export_range(0.5, 8.0, 0.1) var formation_speed := 2.5
@export_range(0.1, 3.0, 0.05) var formation_retarget := 0.5

@export_group("Battle objects")
## Ballista: seconds to wind the bolt back. A bolt pierces every foe within ballista_width m of its
## line, out to ballista_range m, doing ballista_damage and launching them ballista_launch x a heavy knock.
@export_range(0.5, 20.0, 0.5) var ballista_reload := 4.0
@export_range(10.0, 200.0, 5.0) var ballista_range := 90.0
@export_range(0.2, 4.0, 0.1) var ballista_width := 1.2
@export_range(0.0, 300.0, 1.0) var ballista_damage := 60.0
@export_range(0.0, 3.0, 0.05) var ballista_launch := 1.5
## Oil barrel: its burst is a fire blast of barrel_blast_radius m doing barrel_blast_damage to all in it (you too).
@export_range(1.0, 10.0, 0.1) var barrel_blast_radius := 4.0
@export_range(0.0, 300.0, 1.0) var barrel_blast_damage := 40.0
## Rally banner: planted, it flies banner_time s. Your soldiers within banner_radius m hit for
## banner_damage_mult x and walk banner_speed_mult x. Foes in its reach lose banner_rout_per_sec of
## their army toward routing (FieldBattle.morale), up to banner_rout_cap.
@export_range(5.0, 120.0, 1.0) var banner_time := 40.0
@export_range(2.0, 30.0, 0.5) var banner_radius := 10.0
@export_range(1.0, 3.0, 0.05) var banner_damage_mult := 1.3
@export_range(1.0, 3.0, 0.05) var banner_speed_mult := 1.15
@export_range(0.0, 0.2, 0.001) var banner_rout_per_sec := 0.01
@export_range(0.0, 0.5, 0.01) var banner_rout_cap := 0.1
## Weapon rack: how many throwing spears it holds (one interact takes one).
@export_range(1, 20) var rack_spears := 6
## How near (m) you must stand to man a ballista, plant a banner or take a spear from a rack.
@export_range(0.5, 8.0, 0.1) var ballista_reach := 2.5
@export_range(0.5, 8.0, 0.1) var banner_reach := 3.0
@export_range(0.5, 8.0, 0.1) var rack_reach := 2.2

@export_group("Breaking structures")
## Force of a hit at its middle; it fades to nothing structure_reach m away (or the hit's own radius, if
## smaller). A block breaks loose where the force is at least its material's toughness (materials.json; stone is 1).
@export_range(0.0, 10.0, 0.1) var structure_force_heavy := 2.0
@export_range(0.0, 10.0, 0.1) var structure_force_light := 0.8
@export_range(0.5, 6.0, 0.1) var structure_reach := 2.0
## Seconds the blocks around a break hold firm, so a structure comes down in steps.
@export_range(0.0, 10.0, 0.5) var structure_hold := 1.0
## How fast (m/s) the blocks a hit knocks out fly.
@export_range(0.0, 40.0, 0.5) var structure_push := 18.0
## Spells, a Cleave and a fully charged heavy throw them this many times faster.
@export_range(1.0, 4.0, 0.1) var structure_blast := 1.5
## At most this many chunks from the stones one hit shatters; the rest it knocks out fly whole.
@export_range(0, 400, 10) var structure_chunks := 120
## How fast what lost its support tips away from the hit (m/s for each metre above the break).
@export_range(0.0, 3.0, 0.1) var structure_topple := 0.8
## Loose blocks and rubble in the level at once; past this the oldest rubble goes. Read when a level loads.
@export_range(50, 2000, 10) var debris_max := 750
## Falling blocks: one hurts from debris_min_impact (kg x m/s) up, doing debris_damage for each 1000, and
## knocks its target down from debris_heavy_mass kg. Only blocks of debris_player_mass kg or more hurt you
## (a wall stone is 150 to 450 kg, a long one in a thick wall 900).
@export_range(0.0, 5000.0, 50.0) var debris_min_impact := 400.0
@export_range(0.0, 100.0, 1.0) var debris_damage := 15.0
@export_range(0.0, 2000.0, 10.0) var debris_heavy_mass := 100.0
@export_range(0.0, 2000.0, 10.0) var debris_player_mass := 500.0
## Stones a hit sends flying knock enemies away at this speed (m/s).
@export_range(0.0, 30.0, 0.5) var debris_launch := 8.0
## Moving faster than debris_kick_speed (m/s; walking is move_speed) you kick settled stones up to debris_kick_mass kg aside.
@export_range(0.0, 20.0, 0.5) var debris_kick_speed := 6.0
@export_range(0.0, 1000.0, 10.0) var debris_kick_mass := 200.0

@export_group("Waves and arena hazards")
## Enemy health is wave_health_mult of its HITS_TO_KILL row (user, 2026-11-24: a little less health, for the bigger crowds).
@export_range(0.0, 3.2, 0.01) var wave_health_mult := 0.8
## Every wave has this many times more enemies than its base size, and waves grow without a cap
## (1.33 from 2026-11-22; 3.3 from 2026-11-24, user: 2-3x more enemies).
@export_range(0.0, 13.2, 0.05) var wave_count_mult := 3.3
## While a wave goes on, one more enemy joins every this many seconds (user, 2026-11-22).
@export_range(0.0, 48.0, 0.5) var wave_ramp_every := 12.0
## Seconds between waves, and the health orb and barrel left in that pause.
@export_range(0.0, 20.0, 0.05) var wave_gap := 5.0
## A fire pit: m across (radius), and s between burns for whoever is in it.
@export_range(0.0, 8.8, 0.05) var hazard_fire_radius := 2.2
@export_range(0.0, 2.4, 0.01) var hazard_burn_every := 0.6

@export_group("Sound")
## Every sound effect's volume (dB; 0 = the file as recorded). Heavy blows add 3 dB on top.
@export_range(-40.0, 12.0, 0.5) var sfx_volume_db := -4.0
## Each sound plays this much higher or lower at random (0.08 = within 8%), so repeats don't sound copied.
@export_range(0.0, 0.3, 0.01) var sfx_pitch_jitter := 0.08


# ---------------------------------------------------------------- from Pantheon Valley (2026-12-18)
## Angels and bird people (Player.GLIDERS): how much harder they jump, and their fastest fall (m/s).
@export_range(1.0, 4.0, 0.05) var glide_jump_mult := 1.8


@export_range(0.5, 15.0, 0.25) var glide_fall_speed := 3.0


## Vaulting (2026-11-19): sprinting into something up to this high (m) carries you over in vault_time s.
@export_range(0.3, 2.0, 0.05) var vault_height := 1.2


@export_range(0.2, 1.5, 0.05) var vault_time := 0.5


## Stealth (user, 2026-11-05): crouched, enemies notice you only this fraction as far away...
@export_range(0.1, 1.0, 0.05) var stealth_notice_scale := 0.45


## ...and this fraction of that again when you're behind them (out of their sight).
@export_range(0.1, 1.0, 0.05) var stealth_behind_scale := 0.5


## A siege (user, 2026-11-16): seconds to get ready before the attack reaches the village (F starts it sooner).
@export_range(5.0, 180.0, 5.0) var siege_prep_seconds := 60.0


@export_range(0.0, 3.0, 0.05) var heavy_charge_speed := 0.6


## How far your arrows, bolts and spells fly (m).
@export_range(10.0, 200.0, 5.0) var missile_range := 75.0


## Aiming help (user, 2026-11-05): an enemy this close to the crosshair (degrees), within the weapon's
## sure range, is hit: bows and crossbows aim true at it; spells launch anywhere in the wider circle
## and pull toward it.
@export_range(0.0, 15.0, 0.5) var aim_cone_missile_deg := 3.0


@export_range(0.0, 30.0, 0.5) var aim_cone_magic_deg := 10.0


@export_range(5.0, 100.0, 1.0) var sure_range_bow := 30.0


@export_range(5.0, 100.0, 1.0) var sure_range_caster := 45.0


@export_range(0.0, 720.0, 10.0) var cast_pull_deg := 240.0


## The spyglass: how narrow the view gets (degrees) and how far it identifies creatures (m).
@export_range(4.0, 40.0, 1.0) var spyglass_fov := 12.0


@export_range(50.0, 1000.0, 10.0) var spyglass_range := 450.0


## Spells burst where they land: this wide (m), dealing this share of the spell's damage to those around.
@export_range(0.0, 8.0, 0.5) var spell_blast_radius := 2.5


@export_range(0.0, 200.0, 5.0) var spell_blast_pct := 50.0


@export_group("Ultimate magic circle")


## XP needed scales with this; lower = faster level-ups.
@export_range(0.1, 5.0, 0.05) var xp_scale := 1.0


## XP to the next level = 20 x level ^ this x xp_scale. Higher = later levels take longer
## (1.4 until 2026-11-19, for 2-4 hour runs: level 10 needs 1000 XP instead of 500).
@export_range(1.0, 2.5, 0.05) var xp_curve_exponent := 1.7

@export_group("Healing")


## Potions you carry; resting at a shrine fills them back up (H to drink).
@export_range(0, 10) var potion_max := 3


## A potion heals this % of your max health.
@export_range(0.0, 100.0, 1.0) var potion_heal_pct := 40.0


## Food (dropped by beasts and animals, found in barrels and crates) heals this % when you walk over it.
@export_range(0.0, 100.0, 1.0) var food_heal_pct := 15.0


## Percent chance a beast or animal you kill drops food...
@export_range(0.0, 100.0, 1.0) var food_drop_chance_beast := 40.0


## ...and a barrel or crate you smash.
@export_range(0.0, 100.0, 1.0) var food_drop_chance_crate := 20.0

@export_group("Mounts")


## Multiplies the Mounts sheet's speed_mps / sprint_mps. 1.0 = the sheet's speeds
## (a horse sprints 16 m/s, about twice your 8.25 m/s run).
@export_range(0.5, 4.0, 0.05) var mount_speed_scale := 1.0


## Count Fuckula's pushes come this many times the sheet's advance_interval_min apart
## (user, 2026-10-30: more time between them).
@export_range(0.5, 4.0, 0.05) var evil_push_scale := 1.75


## Seconds to reach a village under attack before its region falls (120 x run length until 2026-10-30).
@export_range(30.0, 900.0, 10.0) var border_defense_seconds := 300.0


## A mount's health = its sheet hp x this (user, 2026-10-30: half).
@export_range(0.1, 3.0, 0.05) var mount_health_mult := 0.5


## Trampled at a full gallop (sprinting): the enemy is thrown back this fast (m/s,
## Your mount on foot walks this far to your side (m).
@export_range(1.0, 15.0, 0.5) var mount_follow_gap := 2.5  # 3.5 until 2026-11-05 (user: within 3 m of you)


## Your mount on foot fights only enemies this close to you, so it stays at your side.
@export_range(1.0, 30.0, 0.5) var mount_leash := 6.0


## How fast your arrows and bolts fall (m/s per second): a little drop over distance.
@export_range(0.0, 30.0, 0.25) var missile_gravity := 5.0


## The throwing knife on G (HomingKnife).
@export_range(0.0, 500.0, 1.0) var knife_damage := 40.0


@export_range(0.5, 15.0, 0.25) var knife_radius := 4.5


@export_range(0.0, 30.0, 0.25) var knife_cooldown := 4.0


@export_range(5.0, 80.0, 1.0) var knife_speed := 20.0


## How far it looks for someone to chase (m).
@export_range(5.0, 120.0, 1.0) var knife_range := 40.0


## and up), goes ragdoll (people; animals fly whole) and gets back up if it lives.
@export_range(0.0, 40.0, 0.5) var mount_throw_speed := 16.0


@export_range(0.0, 20.0, 0.5) var mount_throw_lift := 6.0


## A charging mount attacks just before it hits someone (user, 2026-11-01): it starts this
## many seconds before reaching them, and the attack plays over mount_butt_time seconds.
## The head comes down about a third of the way through, so keep lead near time x 0.36.
@export_range(0.0, 1.0, 0.05) var mount_butt_lead := 0.25


@export_range(0.2, 1.5, 0.05) var mount_butt_time := 0.7


## Upward speed of a mount's jump (Space while riding). Gravity is 15, so 6.5 is
## about 0.9 s in the air: a full gallop clears about 25 m (the narrow parts of a river).
@export_range(0.0, 20.0, 0.5) var mount_jump_velocity := 6.5


## The war chest's help in the final battle (WarChest): a catapult's stone and a meteor.
@export_range(1.0, 30.0, 0.5) var catapult_interval := 5.0


@export_range(0.0, 1000.0, 5.0) var catapult_damage := 90.0


@export_range(0.5, 15.0, 0.5) var catapult_radius := 4.0


@export_range(1, 30, 1) var meteors_per_volley := 8


@export_range(0.0, 2000.0, 10.0) var meteor_damage := 250.0


@export_range(0.5, 20.0, 0.5) var meteor_radius := 6.0


## Trampled enemies are thrown only after this many seconds at a full gallop (user, 2026-11-05).
@export_range(0.0, 10.0, 0.1) var mount_throw_after := 2.0


## A mount on a road goes this much faster (user, 2026-11-05: roads you can ride).
@export_range(1.0, 2.0, 0.05) var road_mount_speed := 1.25

@export_group("Swimming")


## Swimming speed (Shift for faster), on foot. A swimming mount goes swim_mount_factor x that.
@export_range(0.5, 15.0, 0.05) var swim_speed := 2.2


@export_range(0.5, 15.0, 0.05) var swim_sprint_speed := 3.3


@export_range(0.5, 4.0, 0.1) var swim_mount_factor := 1.5


## Stamina per second while swimming fast (Shift).
@export_range(0.0, 100.0, 1.0) var swim_sprint_stamina := 15.0

@export_group("Battles")


## Enemy health per second the player clears at level 1 with no godly gifts, measured
## by tests/battle_sim.tscn. Battles are sized from this and the Encounters
## sheet's target_minutes, so raise it if fights end too fast.
@export_range(1.0, 300.0, 0.5) var battle_player_dps := 131.0  # measured 120.6, 136.1, 129.8, 136.6 after the animation picks (2026-11-19; was 114, before that 91)


## What warriors beside you add: battle_ally_dps x (number of warriors ^ battle_ally_scaling).
## Each extra warrior adds less (they get swarmed and fall during long fights).
## Measured: 4 warriors add ~21, 10 add ~29 enemy HP per second.
@export_range(0.0, 100.0, 0.5) var battle_ally_dps := 0.0  # measured 0 on 3 seeds (2026-11-18): a raid's guards don't speed you up


@export_range(0.1, 1.0, 0.05) var battle_ally_scaling := 0.35


## How much stronger you count per level and per godly gift (0.06 = +6% each).
@export_range(0.0, 0.5, 0.01) var battle_level_growth := 0.06


@export_range(0.0, 0.5, 0.01) var battle_godly_gift_growth := 0.04


## The final battle is a pitched battle (user, 2026-10-30): your tribe's warriors,
## each allied tribe's, and each tribe Count Fuckula converted (on his side).
@export_range(0, 60) var battle_home_warriors := 14


@export_range(0, 40) var battle_ally_warriors := 10


@export_range(0, 40) var battle_converted_warriors := 8


## The final battle has at least this many on each side (user, 2026-11-05: 30 against 30).
@export_range(0, 1000) var final_battle_min_side := 30


## The final battle keeps at most this many of his army on the field; the rest march in
## from behind his line as they fall (user, 2026-11-12: 500 on screen).
@export_range(35, 1000) var final_battle_on_field := 500


## Warriors fighting beside you are this much tougher than their sheet health (so they last the fight).
@export_range(0.5, 10.0, 0.1) var ally_health_mult := 3.0


## The next wave comes when this fraction of the current one is left (keeps fights flowing).
@export_range(0.0, 0.9, 0.05) var wave_overlap := 0.25


## The most enemies in one wave.
@export_range(5, 80) var max_wave_size := 28


## Every fight: this many waves, each wave_growth times bigger than the one before,
## then a mini boss once the last wave is down (user, 2026-10-29).
@export_range(1, 10) var wave_count := 3


@export_range(1.0, 3.0, 0.05) var wave_growth := 1.5


## The first wave's size, from the fight's health budget, kept between these.
@export_range(1, 40) var first_wave_min := 4


@export_range(1, 40) var first_wave_max := 12


## A mini boss has this many times its sheet health (and is drawn 2x size).
@export_range(1.0, 10.0, 0.1) var mini_boss_hp_mult := 3.0

@export_group("Waves")


## Enemies per wave; the arena runs through them in order.
@export var wave_sizes: PackedInt32Array = PackedInt32Array([8, 14, 22, 30, 40])


@export_range(0.0, 10.0, 0.5) var time_between_waves := 2.0


## Show a godly gift choice after every cleared wave.
@export var godly_gift_after_each_wave := true

@export_group("Feedback")


## How often a wild pack has a giant among it (user, 2026-11-03: giant animals as mini bosses).
@export_range(0.0, 1.0) var giant_chance := 0.16


## x its normal size.
@export var giant_scale := 2.6


## x its normal health, damage and the XP it gives.
@export var giant_health_mult := 5.0


@export var giant_damage_mult := 2.2


@export var giant_xp_mult := 10.0


## A giant of an animal that never fought before hits at least this hard.
@export var giant_min_damage := 18.0

@export_group("Chests in caves and towers")


## A cave's chest; a tower's pays double.
@export var loot_supplies_min := 15


@export var loot_supplies_max := 35


@export var loot_xp := 18.0


## Percent chance of a godly gift offer as well.
@export_range(0.0, 100.0) var loot_gift_chance_cave := 35.0


## Clearing a dungeon (a cave, or a castle down to its boss; user, 2026-11-06): XP and supplies,
## plus a godly gift or a weapon.
@export_range(0.0, 400.0, 5.0) var dungeon_xp := 60.0


@export_range(0, 300, 5) var dungeon_supplies := 50


## Chance (%) a chest also holds a weapon you can swap for (user, 2026-11-06).
@export_range(0.0, 100.0) var loot_weapon_chance := 60.0


@export_range(0.0, 100.0) var loot_gift_chance_tower := 70.0

@export_group("Battles")


## ...and the mini boss (or champion) comes in when only this many are left.
@export_range(0, 40) var boss_when_left := 10

@export_group("Gore and hit effects")


## Loose boulders and branches around you in the valley: one cell of this size (m) in so many
## holds one (x the biome's rocks or trees), out to item_field_radius.
@export_range(5.0, 60.0, 1.0) var item_field_cell := 16.0


@export_range(0.0, 1.0, 0.01) var item_field_chance := 0.35


@export_range(20.0, 200.0, 5.0) var item_field_radius := 70.0

@export_group("Crowd split")
