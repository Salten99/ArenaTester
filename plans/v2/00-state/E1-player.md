# Lane E1: the player's systems as the player meets them

Base: branch valley-mode, commit 8fdcb77. Read-only pass by reading code, tuning and docs. Nothing was played or run.
Labels: **FACT** = seen in a file (source given). **UNCHECKED** = not verified. Line numbers are from the files as they are today.

Abbreviations: `T` = `game/scripts/combat/combat_tuning.gd` (the numbers live here as `@export` defaults; `game/tuning/combat_tuning.tres` is empty and holds no values, FACT: the .tres has only a script reference). "Both" = used in arena and valley.

---

## 0. How input reaches the player (shared by every section)

- **Keys:** `game/scripts/autoload/controls.gd` lines 6-32 (KEYS, MOUSE, WHEEL, REBINDABLE). Players can rebind in the Controls menu; saves go to `user://controls.cfg` (controls.gd:33, 100-112).
- **Reading keys:** `game/scripts/player/player_input.gd` `read()` (lines 44-90) turns keys into a `PlayerIntent`. Light and heavy only count when the mouse is captured (`captured and ...`).
- **Side-button slide/dash:** `player_input.gd:25-41`. A tap (under `SLIDE_HOLD_MSEC` = 300 ms) sends one dash; a hold slides. Only in the arena (`endless_arena.gd:169` sets `slide_dashes`).
- **Physics loop:** `player.gd` `_physics_process` (214-355) and `_update_state` (355-414), `_move` (414-613).
- **Priority of the button block:** `player.gd:292-330`. Order: grab check (hold light 0.3 s), mount, dodge/parry, light, heavy, knife, spells.

### Key map (FACT, controls.gd)
| Action | Key | Note |
|---|---|---|
| Move | W A S D | |
| Jump | Space | |
| Sprint | Shift | |
| Dodge | Ctrl | also the god Dash in the arena via side button |
| Slide / dash | Mouse side button (XBUTTON1) | tap = dash (arena), hold = slide |
| Light attack | Mouse left | hold 0.3 s = grab (player.gd:296-306) |
| Heavy attack | Mouse right | |
| Signature | Q | |
| Special | E | |
| Ultimate | R | |
| Throw weapon | G | hold to charge force (player.gd:713-720) |
| Throwing knife | V | |
| Drink potion | H | bound in controls.gd only; no handler found in player.gd or player_input.gd (grep). **UNCHECKED** elsewhere |
| Sidearm (bow/staff) | C | also mouse wheel (either way) |
| Spyglass | Z (hold) | |
| Mount / ride / call | X (hold = send away) | |
| Interact (mount, plant, take) | F | weapon racks use F (weapon_rack.gd:3) |
| Camera view toggle | T | camera_rig.gd:60 |
| Valley map | M or Tab | |
| Release mouse | Esc | |

---

## 1. Movement

### 1.1 Walk, run, sprint, acceleration
- **Does:** ground movement toward the key direction, with acceleration and friction. `player.gd:414-613` (`_move`).
- **Controls:** WASD; Shift = sprint (`player.gd:980-1005`, `_can_sprint`).
- **Tuning (T):** `move_speed` 5.0 (T:50); `sprint_speed` 13.0 (T:52); `ground_accel` 70 (T:55); `max_speed` 40 (T:57); `ground_friction` 32 (T:82); `momentum_decay` 1.5 (T:80); `crouch_speed` 2.9 (T:109). Sprint costs `sprint_stamina` 12 per second (T:142); sprint recover `sprint_recover_pct` 25 (T:148).
- **Hard-coded:** none found in this block. **UNCHECKED** (not read line by line).
- **Tests:** `game/tests/tests_player.gd` (sprint and movement cases; not individually read). 
- **Bugs:** none recorded in the audits for walking itself. The council swarm listed "hard-coded feel numbers in player.gd" as a risk (docs/archive/council/audit-swarm-2026-12-18.md:61).
- **Arena / valley:** both (same Player).

### 1.2 Jump, charged jump, fall gravity
- **Does:** ground jump with a charge (hold longer = higher, up to a cap). Gravity is heavier on the way down.
- **Controls:** Space (hold to charge; `i.jump_held`, player_input.gd:64).
- **Tuning (T):** `gravity` 20 (T:59); `fall_gravity_mult` 1.8 (T:61); `jump_velocity_base` 9.5 (T:63); `jump_speed_scale` 0.25 (T:65); `jump_velocity_max` 22 (T:66); `jump_charge_time` 2.0 (T:185); `jump_charge_max` 1.3 (T:186); `jump_crouch_min` 0.12 (T:188); `landing_fx_speed` 10 (T:69).
- **Jump code:** `player.gd:1082` `_jump_now`; charge in `_move` area (~490-520).
- **Hard-coded:** the buffer and the "short hop when released early" were planned (ticket 31) but **UNCHECKED** whether they exist. Grep for a jump buffer or early-release gravity was not done.
- **Tests:** `tests_player.gd` (jump cases, **UNCHECKED** exact names).
- **Arena / valley:** both.

### 1.3 Double jump (the god's Double Jump row)
- **Does:** an air jump once per airtime. Fires `god_moves.on_double_jump(dir)`. For Forge it is the Rocket Jump (`god_moves.gd:72-79`, `rocket_jump` at 433-437). Desert/Sand, Ice, Storm and Animal also have a Double Jump row in `god_abilities.json`.
- **Call site:** `player.gd:538`: `god_moves.on_double_jump(move_dir if move_dir.length() > 0.1 else facing)`.
- **Height:** the plain double jump uses `T.double_jump_up` 13.0 (T:276, used at god_moves.gd:92). **Contradiction:** ticket `movesets/tickets/03-input-plumbing.md` says the height is `double_jump_velocity`, default 12. That tuning name does **not** exist in the code (grep: no `double_jump_velocity` anywhere in `game/`). The code uses `double_jump_up`.
- **Rocket tuning:** `god_move_rocket_up` 16 (T:278), `god_move_rocket_forward` 9 (T:279).
- **Once per airtime:** ticket 03 says it resets on landing. `_double_jump_used` flag **not found** by grep. `god_moves.has_double_jump()` is at god_moves.gd:67-68 (checks the Double Jump row exists). The "once per airtime" rule is **UNCHECKED** (the flag name in the ticket is not in the code; the reset may be elsewhere).
- **Tests:** `tests_player.gd:409` (Forge double jump), `tests_spells.gd:798` (sand double jump, "sand overhaul step 8").
- **Arena / valley:** both.

### 1.4 Dash (god Dash row, side button or Ctrl)
- **Does:** a fast dodge that also runs the god's Dash row: Forge leaves burning ground; Ice slides on ice; Storm teleports 5 m; Earth spikes; Sand quicksand (`god_moves.gd:138-180`, `on_dodge` and `_row("Dash")`).
- **Controls:** side button tap (arena), or Ctrl (both). `player_input.gd:38-39` sets `dodge` and `dash` on a tap.
- **Tuning:** `dodge_speed` 21.5 (T:116); `dodge_duration` 0.22 (T:117); `dodge_iframes` 0.2 (T:119); `dodge_stamina_cost` 15 (T:120); `dash_ghost_every` 0.05, `dash_ghost_fade` 0.3, `dash_ghost_color` (T:122-124). Dash slow: `dash_slow_radius` 3.0, `dash_projectile_slow_scale` 0.35, `dash_enemy_slow_time` 0.5, `dash_enemy_slow_scale` 0.5 (T:20-23). God dash damage `god_move_dash_damage` 8 and radius 1.6 (T:222-224). Trail times `fire_trail_time` 2.5, `quicksand_time` 3.0, `quicksand_pull` 4.0, `quicksand_sink` 0.35 (T:229-233).
- **Hard-coded:** `_slow_near` (player.gd:1245) and the dodge start (1227) **UNCHECKED** for literal numbers.
- **Bugs (FACT, ticket 01):** "Ember Dash's trail is only a visual that never burns anyone who walks in later." Status of that fix **UNCHECKED** (ticket 01 is closed; no later note found).
- **Tests:** dodge appears in 7 test files (grep). Perfect-dodge in 2 (grep).
- **Arena / valley:** both for the dodge; god-dash rows are arena-facing (**UNCHECKED** whether the valley uses them).

### 1.5 Dodge (Ctrl) and perfect dodge
- **Does:** dodge with i-frames. A dodge that starts inside `perfect_dodge_window` (0.2 s) gives a damage buff for 2 s (`player.gd:1201` `_perfect_dodge`).
- **Tuning:** `perfect_dodge_window` 0.2 (T:215); `perfect_dodge_bonus` 60 (% damage, T:216); `perfect_dodge_buff_time` 2.0 (T:217); `perfect_dodge_slow_time` 0.35, `perfect_dodge_slow_scale` 0.3 (T:14-15).
- **Rule:** dodge cancels a swing (ticket 05, FACT).
- **Arena / valley:** both.

### 1.6 Parry
- **Does:** dodge-key while a Guardian (class) parries. `player.gd:312-315`; `parries()` (1255-1256) is true only for class `Guardian`. A flag `parry_for_all` (player.gd:1196, default false) would let everyone parry with the dodge key while standing still.
- **Tuning:** `parry_window` 0.25 (T:127); `parry_duration` 0.45 (T:129); `parry_stamina_cost` 15 (T:130); `parry_stagger` 1.4 (T:132); `riposte_time` 1.5, `riposte_speed_pct` 60, `riposte_damage_pct` 50 (T:134-136).
- **Tests:** parry appears in 4 test files.
- **Gap:** `parry_for_all` is a variable; whether any code sets it true is **UNCHECKED**.

### 1.7 Slide
- **Does:** hold the side button (300 ms+) to slide. Slide jump gains speed.
- **Tuning:** `slide_speed_gain` 3.3 (T:71); `slide_jump_speed_gain` 2.0 (T:73); `slide_duration` 0.6 (T:74); `slide_duration_sprint` 1.5 (T:76); `slide_friction` 4.0 (T:78); `slide_camera_offset` -0.6 (T:111); `slide_time` 0.4 (T:454, a second slide value; **which one is used is UNCHECKED**).
- **Note:** two `slide` time numbers exist (T:74 and T:454). **Contradiction / unclear.**
- **Tests:** slide appears in 8 test files.
- **Arena / valley:** both.

### 1.8 Wall run, wall jump, wall grace
- **Does:** push into a wall to run along it; jump off a wall (`_wall_move`, player.gd:629; `_touch_wall` 613).
- **Tuning:** `wall_jump_cooldown` 0.3 (T:83); `wall_jump_up` 12 (T:86); `wall_jump_push` 7 (T:87); `wall_run_min_speed` 5, `wall_run_speed` 14, `wall_run_time` 1.2, `wall_run_lift` 3, `wall_run_gravity` 0.2 (T:91-95); `wall_grace` 0.15 (T:210).
- **Tests:** wall appears in 6 test files.

### 1.9 Climb (mossy walls)
- **Does:** push into a wall in group `climbable`, climb at `climb_speed`; at the top pop up at `climb_top_pop` (combat_tuning.gd:96-99; `arena_course.gd:10-30`, `endless_arena.gd:248`).
- **Tuning:** `climb_speed` 5.0 (T:98); `climb_top_pop` 3.0 (T:99).
- **Tests:** climb appears in 4 test files.
- **Arena:** arena (valley **UNCHECKED**).

### 1.10 Vault (sprint into a low obstacle)
- **Does:** sprint into something up to `vault_height` high and go over in `vault_time`. Code: `_try_vault` (player.gd:2090), called from player.gd:814 (`_finish_move` area).
- **Tuning:** `vault_height` 1.2 (T:862); `vault_time` 0.5 (T:865). Dated 2026-11-19 in the comment.
- **Tests:** **none.** Grep for "vault" in `game/tests` and `tests/valley` found no file. **Gap: no test.**

### 1.11 Stamina
- **Does:** one pool for dodge, sprint, swim-sprint, spells and parry. Regenerates after `stamina_regen_delay` (0.6 s) at `stamina_regen` 35/s (T:137-140).
- **Tuning:** `base_stamina` 100 (T:137); `stamina_regen` 35 (T:138); `stamina_regen_delay` 0.6 (T:140); `signature_stamina` 20 (T:150), `movement_stamina` 15 (T:151), `ultimate_stamina` 35 (T:152); `heavy_charge_stamina` 30 (T:166); `swim_sprint_stamina` 15 (T:1076); `rest_regen_pct` 4 and `rest_regen_delay` 5 (T:542-544).
- **Code:** `spend_stamina` (player.gd:1007); the Player checks `stamina >= cost` before dodge/parry (player.gd:313, 315).
- **Tests:** stamina appears in 6 test files.

### 1.12 Health, damage taken, death, invulnerability
- **Does:** `take_hit` (player.gd:1424), `_on_died` (1474), `is_invulnerable` (207), `is_dead` (203). Health is `base_health` 400 (T:153); `humanoid_health_mult` 1.5 (T:146) for humans.
- **Other:** `fall_safe_speed` 12, `fall_damage` 6 (T:621-622); `enemy_damage_scale` 0.7 (T:514) scales what enemies do to you.
- **Gap (audit B5):** a held minion takes unscaled enemy blows (grabber.gd:259 vs player.gd:1326). Status: **UNVERIFIED** in the audit (docs/archive/council/audit-swarm-2026-12-18.md:15, 82).
- **Tests:** none named by grep; **UNCHECKED** exact names.

### 1.13 Camera (camera_rig.gd, 118 lines)
- **Does:** third-person by default, mouse look, spring arm, shake (`add_trauma` 98, `kick` 107). First person is a toggle (`first_person` var, camera_rig.gd:30-35; the T key at line 60-61). The body layer hides in first person (camera_rig.gd:37).
- **Tuning:** `aim_shoulder_offset` 0.8 (T:624); `aim_fov` 58 (T:190); `camera_side_deg` 15 (T:627); `camera_kick` 0.2 (T:656); `shake_light` 0.16, `shake_heavy` 0.45, `shake_explosion` 0.25, `shake_player_hit` 0.3, `shake_decay` 2.2, `shake_max_offset` 0.35 (T:26-32).
- **Lock-on:** **NOT FOUND.** Grep for lock-on or lockon in `game/scripts` returned only the word "unlocked" and "locking" in spells.gd and run.gd. The spec line "lock-on" in the request has no code behind it. **Question for the user** (see section Q).
- **Default view:** **UNCHECKED** (first_person default is `false` at camera_rig.gd:30; the rest of `_ready` was not read).
- **Tests:** camera appears in 15 test files.
- **Arena / valley:** both.

---

## 2. Attacks, combos, Cleave, lunges, hit-stop, knockback, grabbing and throwing

### 2.1 Light attack and combo
- **Does:** tap Mouse left for a light swing; chains up to `light_combo_hits` (weapons.json: fists 3, warhammer 3, and so on). `_start_light` (player.gd:930), `_do_light_hit` (964), `_combo_hits` (829), `_light_duration` (833). Queued light (`_queued_light`) so a tap during a swing chains.
- **Tuning:** `light_windup_fraction` 0.25 (T:157); `combo_window` 0.45 (T:281); `light_arc_degrees` 95 (T:192); `swing_reach_bonus` 0.9 (T:194); `light_speed_mult` 1.25 (T:665); `attack_move_factor` 0.7 (T:113) (move while swinging, per ticket 05).
- **Hard-coded:** none recorded.
- **Tests:** combo appears in 4 test files.

### 2.2 Heavy attack and heavy charge
- **Does:** Mouse right. Windup 0.42 s, recovery 0.35 s (player.gd:849-853; T:158-159). Heavy is a dash-slash for the sword (`weapon_moveset.gd:135-141`). Holding charges: `heavy_charge_time` 1.0, bonus `heavy_charge_bonus` 1.0 (T:164-165), with stamina `heavy_charge_stamina` 30.
- **Tuning:** `heavy_multiplier` 1.5 (T:161); `heavy_move_factor` 0.35 (T:115) (move during heavy); `heavy_charge_knockback` 1.0 (T:168).
- **Note:** ticket 05 said heavies "root you completely" before; now 0.35 (FACT, the move factor was changed 2026-11-25).
- **Tests:** heavy is covered across combat tests (**UNCHECKED** exact names).

### 2.3 Weapon moves (weapon_moveset.gd)
- **Does:** per weapon class: `light_hit` (47), `heavy_hit` (55), `_swing` (71), `_smash_ahead` (78), `_smash_around` (83), `_base` (91) with a `match weapon_class` (98). Swords: wide fast arcs, finisher spins, heavy is a dash-slash (comment line 108).
- **Weapons (weapons.json, FACT):**

| weapon_id | class | base dmg | attacks/s | reach m | heavy |
|---|---|---|---|---|---|
| fists | Fists | 8 | 3.6 | 1.6 | front kick knockback |
| warhammer | Heavy | 22 | 1.2 | 2.8 | ground slam, 4 m shockwave, knockdown |
| greatsword ("Sword and Shield") | Blade | 24 | 1.1 | 3.2 | dash-slash through a line |
| twin_khopesh | Twin | 10 | 2.8 | 2.2 | spinning flurry |
| naginata | Polearm | 19 | 1.3 | 3.8 | full-circle sweep |
| bow | Ranged | 13 | 2 | 35 | heavy arrow that pins to walls |
| staff | Caster | 12 | 1.8 | 20 | blast in god's element, 8 m ahead |

- **Hard-coded:** `_base` (weapon_moveset.gd:91-98) **UNCHECKED** for literal numbers in the match body.
- **Tests:** weapon classes appear in many test files (weapon appears widely). Per-class test names **UNCHECKED**.
- **Gap:** the class `class_name` for the Barbarian/Guardian/Rogue/Lancer classes is in weapons.json (`class_name` field, e.g. warhammer: Barbarian). Only Barbarian's row read; the others **UNCHECKED**.

### 2.4 Cleave (charged blade heavy, clip-plane split)
- **Does:** `scripts/combat/cleave.gd` (235 lines). Hold heavy, aim, release to cut in a line. **Status:** ticket 22 is **open** (Phase 1, blocked by the feedback kit / pace). Council 2026-12-18 decided: keep world freeze and clip-plane split, drop the ring (ticket 22, FACT). But the code exists: `cleave_released()` at player.gd:985 and `cleave.gd` exists.
- **Tuning (T):** `cleave_aim_scale` 0.05 (T:171); `cleave_freeze` 0.1 (T:173); `cleave_reach` 9 (T:175); `cleave_width` 1.2 (T:176); `cleave_damage_mult` 2.5 (T:178); `cleave_tilt_per_px` 0.25 (T:180); `cleave_half_life` 8 (T:182); `cleave_glow` (T:183).
- **Contradiction:** ticket 22 says the ring is dropped in v1. Whether `cleave.gd` still has the ring is **UNCHECKED** (not read).
- **Tests:** cleave appears in 3 test files.
- **Arena:** arena (valley **UNCHECKED**).

### 2.5 Lunge (each swing carries you toward the target)
- **Does:** a light swing carries you up to `hit_lunge_m` 1.6 m toward the nearest enemy in the arc, stopping `hit_lunge_stop` 1.3 m short (ticket 05 FACT). Code: `_lunge_to_target` (player.gd:941), `lunge` (1121), `_lunge_step` (1129). Tween time `lunge_time` 0.15 (T:213).
- **Bug (audit B6, CONFIRMED and FIXED in the council swarm):** a second lunge 3 frames into the first threw the player. Fixed by killing the first tween (docs/archive/council/audit-swarm-2026-12-18.md:69). Line references in the audit (player.gd:1013) are **stale**: `lunge()` is now at player.gd:1121.
- **Tests:** lunge appears in 3 test files. The regression test for B6 is named in the audit (`test_revie...`, truncated in the audit line 69).

### 2.6 Hit-stop
- **Does:** freezes time briefly on hits. Autoload `hit_stop.gd` is **not** in `scripts/autoload/` (the file is missing: grep of `game/scripts/combat/hit_stop.gd` said "No such file"). The hit-stop code lives in `scripts/autoload/combat.gd` (242 lines) **UNCHECKED** which function.
- **Tuning:** `hitstop_light` 0.055 (T:8); `hitstop_heavy` 0.12 (T:10); `hitstop_time_scale` 0.05 (T:12); `hitstop_enabled` (T:631); `finisher_slow_time` 0.25, `finisher_slow_scale` 0.25 (T:16-17); `cleave_freeze` 0.1 (T:173).
- **Gap:** the council question "whether a 0.1 s freeze reads as lag in a horde" is open (ticket 22).

### 2.7 Knockback and knockdown
- **Does:** `knockback_light` 5.5 (T:35), `knockback_heavy` 14.5 (T:36), `knockback_explosion` 7 (T:37), `knockback_friction` 9 (T:41), `knockdown_time` 1.0 (T:39), `knockback_friction`. Enemy launch: `launch_speed` 9, `launch_lift` 7, `launch_velocity_mult` 1.3, `enemy_fall_gravity_mult` 2.0 (T:598-610).
- **Tests:** knockback appears in combat tests **UNCHECKED** exact names.

### 2.8 Grab (hold light 0.3 s), crush, hurl, throw grabbed enemy
- **Does:** holding Mouse left for `grab_hold_time` 0.3 s grabs the nearest enemy (player.gd:296-306 calls `_try_grab`; 905-929). With no enemy in reach, it fires the chain (`chain.fire`, player.gd:917). A broken enemy is finished (`_finisher`, 1211).
- **Grabber (grabber.gd, 264 lines):** `grab` (88), `update` (113), `squeeze_damage` (149), `slam` (157), `crush` (192), `hurl` (222), `drop` (238), `shields` (247).
- **Tuning:** `grab_reach` 2.4 (T:672); `grab_arc_degrees` 60 (T:673); `crush_time` 0.3 (T:675); `hurl_speed` 20 (T:677); `hurl_lift` 3 (T:678); `hurl_burst_radius` 3 (T:679); `grab_move_factor` 0.6 (T:681); `large_carry_factor` 0.5 and `large_throw_factor` 0.6 (T:684-685); `grab_clamp_time` 0.08 (T:211).
- **Hard-coded (council FACT):** grabber.gd, chain.gd, player.gd, camera_rig.gd carry feel numbers in code (docs/archive/council/audit-swarm-2026-12-18.md:61). Listed: hurl_windup, crush_blood, hurl_up_share, hurl_boost, squeeze_heavies, grab_slam_radius/_push, chain_yank_time, chain_wall_slam_damage, chain_kick_lead (audit-swarm.md:103). Some of those names are **not** in T (grep needed); **UNCHECKED** which are now in T.
- **Tests:** grab appears in 7 test files.
- **Arena / valley:** both.

### 2.9 Throw your weapon (G)
- **Does:** hold G to charge, let go to throw. `_update_throw` (player.gd:714), `throw_weapon` (733), `_throw_clip` (780), `aim_direction` (687).
- **Tuning:** `weapon_throw_speed` 35 (T:589); `weapon_throw_speed_max` 70 (T:590); `weapon_throw_charge_time` 0.6 (T:591); `weapon_throw_damage_mult` 3.0 (T:592); `weapon_throw_drop` 6 (T:594); `weapon_throw_drop` vs `weapon_launch_speed` 14 (T:602).
- **Tests:** throw appears in 13 test files.

### 2.10 Throwing knife (V) and homing knife
- **Does:** `throw_knife` (player.gd:1887); `sure_target` (1871) and `sure_range` (1863) pick a target in a cone; the homing knife is `combat/homing_knife.gd` (220 lines). Knife flight in `_update_thrown` (1910).
- **Controls:** V.
- **Tests:** knife appears in 2 test files; homing in 1.
- **Tuning:** **UNCHECKED** which `T` fields feed the knife (grep was not done).
- **Gap:** the knife's own tuning and whether it is valley or arena **UNCHECKED**.

### 2.11 Chain (the grapple hook, fired by a light hold with no enemy in reach)
- **Does:** `scripts/player/chain.gd` (769 lines). Finds a target in a cone (`find_target` 77), fires (`fire` 171), reels in (`_pull_rope` 352), swings (`_swing` 428), flings (`_fling` 460), slams into walls (`_wall_slam` 481), kicks (`kick` 559). Mouse wheel reels a chain in (player_input.gd:13).
- **Tuning:** `chain_range` 25 (T:688); `chain_cone_deg` 20 (T:689); `chain_speed` 130 (T:690); `chain_reel_speed` 29 (T:692); `chain_lever` 1.2 (T:697); `chain_rope_pull` 32 (T:698); `chain_yank_speed` 40 (T:699); `chain_whip_gain` 3.5 (T:701); `chain_whip_accel` 380 (T:703); `chain_swing_max` 60 (T:705); `chain_windup` 0.1 (T:707); `chain_slam_min` 14 (T:714); `chain_slack` 1.04 (T:716); `chain_swing_rate` 4, `chain_swing_radius` 3.5, `chain_swing_spin` 12 (T:719-724).
- **Bugs (council swarm, UNVERIFIED):** B8: wheel scroll while dead carries over and reels the chain in on respawn (player_input.gd:9, **line is now 13**, stale ref).
- **Tests:** chain appears in 4 test files.

### 2.12 Hit targets, damage and crit
- **Does:** `hit_targets` (player.gd:1015), `make_hit` (1151), `roll_crit` (1159), `_boosted` (1139), `enemies_in_arc` (1179). Crit: `base_crit_chance` 5 (T:282), `base_crit_damage` 150 (T:283). Bonus: `weapon_damage_mult` 1.3 on weapon and fist hits (T:197).
- **Element share:** `element_hit_share` 0.3 (T:205): every weapon and fist hit adds 30% of its damage in the god's element (ticket 05 FACT). `_element_hit` at player.gd:1058.
- **Bug (audit #6, FIXED):** blows and burning ground used different crit rules. One `roll_crit` now serves both (docs/archive/AUDIT_2026-12-19.md item 6).
- **Tests:** crit appears in combat tests **UNCHECKED** names.

### 2.13 Hit reactions on enemies (for context; enemy side is Lane E2/E3)
- `enemy_hit_lean_deg` 28, `enemy_hit_lean_max_deg` 65, `enemy_hit_twist` 2, snap window/side/speed (T:524-532). Not analysed further here.

---

## 3. Weapons, sidearms, knife, pickups, racks

### 3.1 Your main weapon and class
- **Does:** the main weapon is in `weapons.json` (7 rows, see 2.3). `equip(id, side)` (player.gd:166); `weapon()` (190); `weapon_class()` (194); `_hand_model()` (186).
- **Class:** the class is the main weapon's `class_name` (player.gd:1259). Classes in the data: Barbarian (warhammer row), and others **UNCHECKED** beyond that.
- **Fists:** the default when no weapon. Start with only fists and the chain (game_data.gd:40-41, `FISTS := "fists"`, ticket 05: "you start with only your fists and the chain").

### 3.2 Sidearm (bow or staff) on C and the wheel
- **Does:** `_use_sidearm(on, force)` (player.gd:1781). The bow is `attack_category` Ranged (weapons.json: bow, 35 m reach, 2 attacks/s). Staff is Caster (20 m reach, blast 8 m ahead).
- **Controls:** C; mouse wheel either way (controls.gd:21-22).
- **Tests:** sidearm 3, bow 4, staff 3 test files.
- **Gap:** the sidearm numbers are only in weapons.json; `fire_projectile` (1958) and `fire_burst_bolt` (2008) take values from the caller **UNCHECKED** for the bow/staff specifics.

### 3.3 Weapon pickups and racks
- **Does:** `weapon_pickup.gd` (110 lines), `weapon_rack.gd` (46 lines): rack gives throwing spears (weapon_rack.gd:3, user 2026-12-05); interact F. Pickup count: `weapon_pickups` 6 (T:596).
- **Tests:** pickup 8 test files; rack 7.
- **Arena:** arena. Valley **UNCHECKED**.

### 3.4 Potion (H)
- Key bound (controls.gd:9, 29). `potion` appears in `run_state.gd`. No handler in player.gd or player_input.gd (grep). **UNCHECKED** whether it works. **Gap or dead key until verified.**

---

## 4. Gods, abilities, signatures, specials, ultimates, rides, godly gifts, duo gifts

### 4.1 Gods (gods.json: 15 rows, FACT)
- Fire `forge_god` (Lord of the Forge), Thorns `nature_god`, Blood `war_god`, Poison `disease_god`, Death `death_god`, Turn `chaos_god`, Sand `desert_god` (Dune Keeper), Light `sun_god`, Dark `moon_god`, Ice `snow_god` (Warden of Winter), Drain `harvest_god`, Water `sea_god`, Lightning `storm_god` (Storm Caller), Air `wind_god`, Stone `animal_god` (Lord of Beasts). The element list in the data also includes "void" (status_effects.json, 16 entries).
- **Shelved (game_data.gd:35-36, FACT):** nature, war, disease, death, chaos, sun, moon, harvest, sea, wind. **Kept:** forge, snow (Ice), storm (Lightning), animal (Stone), desert (Sand, "back 2026-12-05").
- **Kept gods:** 5. This matches the moveset MAP ("Fire, Ice, Storm, Earth and Sand"). Note MAP calls Earth = `animal_god` **inferred** from the sheet; the game id is `animal_god` (FACT in ticket 01).
- **Tests:** the gods test (`tests_arena.gd:12`) checks `size == 15 - SHELVED.size`. Gods used in `tests_spells.gd` 686, 741 etc.

### 4.2 Abilities (god_abilities.json: 55 rows, FACT)
- **Slots in data:** Signature (Q), Special (E), Ultimate (R), and for some gods Double Jump and Dash.
- **Coverage (FACT, counted):** forge (5 rows: Signature, Double Jump, Ultimate, Dash, Special), desert (Signature, Special, Ultimate, Double Jump, Dash), snow (Signature, Dash, Ultimate, Double Jump, Special), storm (Signature, Special, Ultimate, Double Jump, Dash), animal (Signature, Ultimate, Double Jump, Dash, Special). The 10 shelved gods have 3 rows each (Signature, Special, Ultimate).
- **Runner (ability_runner.gd, 477 lines):** `remaining` tracks cooldowns for Signature, Special, Ultimate only (ability_runner.gd:36). The Dash and Double Jump rows are not in the runner; they run through `god_moves` (see 1.3, 1.4).
- **Contradiction:** the moveset ticket 01 says "the Movement rows (E)" and the runner "knows Signature, Movement and Ultimate". The code now says "Special" (ability_runner.gd:36, 132; player.gd:333). The word "Movement" still appears in `run_director.gd:547` only. Naming is mixed; **not a bug, but two words for one slot.**
- **Descriptions vs names:** `god_abilities.json` display names for Special rows are sometimes "Movement" in the description (e.g. `Thorns Movement`, `Blood Movement`). **Unclear** naming; the description says "Movement" for E rows (FACT, JSON display_name).
- **Ultimate:** `_fire_ultimate` (ability_runner or spells). Ultimate tuning in `T` lines 315-389 (magic circle and dragon), `ult_*`. `ultimate_aim_range` 20 (T:288).
- **Ride ultimates:** the Ice Serpent (`snow_god` ult) and the Sand Demon (`desert_god` ult) are steered with WASD and attacks are locked while riding (movesets MAP, Decisions). Code: `Spells._snake_ride` (per ticket 01). Steering: **UNCHECKED** in code.
- **Tests:** ultimate appears in 4 test files; `tests_spells.gd` covers casts for forge, snow and desert.

### 4.3 Signature (Q), Special (E), Ultimate (R) and casting
- **Does:** `_cast(slot, aim_yaw, at)` (player.gd:1399). Hold the key to aim a circle on the ground, let go to cast (player.gd:330-345 comment, user 2026-11-20). Cast hold: `cast_hold_time` 0.25, `cast_clip_time` 0.4 (T:207-208). Release delay `spell_release_delay` 0.22 (T:404).
- **Cooldown scale:** `spell_cooldown_scale` 0.2 (T:637) **UNCHECKED** whether it scales all cooldowns.
- **Stamina cost:** Signature 20, Special (movement_stamina) 15, Ultimate 35 (player.gd:1401).
- **Tests:** signature 3 cases in `tests_spells.gd:741` (forge special, storm signature, snow signature).

### 4.4 God moves (god_moves.gd, 475 lines)
- Dash and double jump (see 1.3 and 1.4).
- Finisher: `god_move_finisher_damage` 18 (T:261); `god_move_armor_time` 3 (T:257); `god_move_pillar_up` 11 (T:259); `god_move_launch` 1.2 (T:263); `god_move_zone_radius` 3.5 (T:264); `god_move_freeze_time` 1.5 (T:265); `god_move_fissure_length` 8 (T:266); `god_move_burst_damage` 25 (T:268); `god_move_burst_radius` 4 (T:269); `god_move_overheat_hits` 6 (T:271); `god_move_static_time` 1.5 (T:273).
- Rocket jump: 16 up, 9 forward (T:278-279).
- **Tests:** god move appears in combat and spell tests; `tests_player.gd:409`.

### 4.5 Godly gifts and duo gifts
- **Data:** `godly_gifts.json` 94 rows; `duo_godly_gifts.json` 20 rows (FACT, counted). Columns include trigger_event, effect_type, value, max_rank, status_effect, chance_pct, internal_cooldown_s.
- **Code:** `godly_gift_manager.gd` (signals: on_combo_finisher, on_crit, on_kill, on_multi_kill, on_dodge, on_parry, on_signature_cast, on_movement_cast, on_ultimate_cast, on_take_damage, on_low_health; line 7, 16). `godly_gift_rules.gd` (rules, **UNCHECKED** size).
- **Bugs fixed (audit 2026-12-19):** #7 Masterwork "sets everything it hits on Fire" was never wired; fixed (`godly_gift_manager.gd:ultimate_status`). #8 Hurt Shield grew without limit; capped (`godly_gift_manager.gd:318`).
- **Gap (audit 2026-12-19 item 17):** `storm_tempest` "Ultimate lasts 30% longer" is never offered: its stat is not read anywhere; hidden on purpose by `is_implemented`. Building it is new work.
- **Tests:** godly 4, duo 1 test file.
- **Valley:** the gift system is **UNCHECKED** in valley mode.

---

## 5. Elements, status effects, element reactions

### 5.1 Elements
- The gods carry an element (gods.json `element`). The player's element: `element()` (player.gd:199). Weapon hits add `element_hit_share` 0.3 in that element (T:205, see 2.12).
- Elements in data: Fire, Thorns, Blood, Poison, Death, Turn, Sand, Light, Dark, Ice, Drain, Water, Lightning, Air, Stone (+ void in status_effects.json).
- Visual and sound per element: `combat/element_fx.gd`, `combat/sfx.gd` **UNCHECKED** detail.

### 5.2 Status effects (status_effects.gd, 131 lines; status_effects.json 16 rows)
- **Does:** statuses on enemies (`freeze`, `water`, `poison`, `fire`, `ice`, `sand`, and others). `sand` = 15% slow and 40% of attacks missing, 4 s (ticket 01, FACT).
- **Bug (audit #13, FIXED):** the status loop read removed statuses (`status_effects.gd:_physics_process`).
- **Tuning:** `ice_ring_freeze` 2 (T:413); `ice_stack_freeze` 1.5 (T:415); `wet_freeze` 2 (T:416); `ice_snake_freeze` 3 (T:464); `cage_*`; `pin_seconds` 5, `pin_damage` 40 (T:583-584); `thrown_stun` 1.5 (T:568).
- **Tests:** status 7 test files.

### 5.3 Element reactions (element_reactions.gd, 104 lines, FACT)
- **Shatter:** heavy on an Ice enemy: double damage and shards near it (`SHATTER_RADIUS` 3.0).
- **Ignite:** Fire on a Poison enemy: poison explodes (`IGNITE_RADIUS` 3.5), damage 1.5x.
- **Arc:** Lightning on a Water or Ice enemy: chains to soaked enemies within `lightning_jump_radius` (T:418 = 6).
- **Freeze:** Ice on a Water enemy: frozen (`wet_freeze` 2 s).
- **Eruption:** Stone on a Fire enemy: knockdown blast (`ERUPTION_RADIUS` 3.0).
- Reaction damage uses `Kind.CHAIN`, so it never sets off another reaction (file header, element_reactions.gd:12-13).
- **Tests:** reaction appears in 3 test files.
- **Gap:** the reaction constants (3.0, 3.5, 3.0) are **hard-coded** in element_reactions.gd lines 14-16, not in T. Also `_hit` damage multipliers (1.5, 0.9, 0.5, 0.4) are hard-coded (element_reactions.gd:31-72). **Violates the CLAUDE.md rule that feel numbers belong in combat_tuning.tres.**

---

## 6. Traversal

### 6.1 Ledges (ledge_anchor.gd)
- **Does:** `LedgeAnchor.make` (ledge_anchor.gd:12) places grab points (group `ledge_anchors`). Placed in the arena by `endless_arena.gd:287, 380, 561` and in field battles (`field_battle.gd:350`).
- **Tests:** ledge 3 test files.
- **Gap:** the ledge grab itself in player.gd **UNCHECKED** (no function named "ledge" in player.gd; grep showed none). Possibly handled in `_update_state` or `chain.gd`; not verified.

### 6.2 Swimming (water)
- **Does:** `_update_swimming` (player.gd:1795) and `_swim` (1811). Deep water = swim (`combat.gd:26`, "Anyone deeper than about chest height swims").
- **Tuning:** `swim_speed` 2.2 (T:1066); `swim_sprint_speed` 3.3 (T:1069); `swim_mount_factor` 1.5 (T:1072); `swim_sprint_stamina` 15 per second (T:1076).
- **Controls:** WASD; Shift = faster swim (T:1065).
- **Tests:** swim appears in 1 test file. **Thin.**
- **Valley:** swimming is a valley feature (water monsters, ticket and audit item 4). **Arena:** UNCHECKED.

### 6.3 Gliding (angels and bird people)
- **Does:** `GLIDERS := ["angel", "bird"]` (player.gd:1739). Slow fall at `glide_fall_speed` 3 (T:858); jump boost `glide_jump_mult` 1.8 (T:855).
- **Code:** player.gd:454-455 (slow glide when not thrown), 500 and 512-513 (jump boost). 
- **Tests:** glide appears in 2 test files.
- **Note:** the gliding is for two races only. **UNCHECKED** whether any race in races.json lists angel/bird and is kept (races.json not read).

### 6.4 The mount (mount.gd, 417 lines)
- **Does:** the horse-like mount. `ride` (94), `dismount` (115), `toggle` (87), `double_jump` (157), `jump_speed` (153), `attack_force` (161), `absorb` (177), `_headbutt` (230), `_trample` (242), companion (268), `send_away` (288), `order` (297), `come_back` (321), `_set_mark` (334), `_call_companion` (391).
- **Controls:** X (ride / call), hold X to send away (controls.gd:29).
- **Mount ride rules:** dodge does nothing while riding (player.gd:310-311).
- **Tuning:** **UNCHECKED** which `T` fields (mount is in mounts.json: `game/data/mounts.json`, plus `models/*/mounts.json`).
- **Tests:** mount appears in 7 test files.
- **Valley:** the mount is shared (audit item 4: "your mount no longer circled..." restored).

### 6.5 The spyglass (Z)
- **Does:** hold Z for a narrow view (`spyglass_fov` 12 degrees, `spyglass_range` 450 m identifies creatures, combat_tuning.gd:909-913). Creatures seen go in the bestiary (meta.gd:50). Through the spyglass the mount can attack or go there (controls.gd:29).
- **Tests:** spyglass 1 test file. **Thin.**
- **Arena vs valley:** bestiary is valley-only. Audit item 16: "Play kills don't fill the bestiary"; design choice left to the user.

---

## Coverage and gaps summary (this lane)

- **Tests with no name hit (0 files):** vault, lock-on (feature absent), potion (key only).
- **Thin tests (1 file):** spyglass, swim, homing knife (1), duo gifts (1).
- **Hard-coded feel numbers outside T (FACT):** element_reactions.gd:14-16 and :31-72; grabber, chain, player, camera_rig, enemy (audit-swarm :61, :101-105).
- **Dead or unclear keys:** potion (H).
- **Duplicate/unclear slot naming:** Special vs Movement.

## Contradictions (list)

1. **Double jump height:** ticket 03 names `double_jump_velocity` (default 12); code uses `double_jump_up` 13.0 (combat_tuning.gd:276; god_moves.gd:92). No `double_jump_velocity` exists.
2. **Double jump once per airtime:** ticket 03 names a `_double_jump_used` flag reset on landing in player.gd. The flag does not exist (grep). **UNCHECKED** how the rule is enforced.
3. **Sand shelved?** ticket 01 (2026-12-05 early) says desert_god is shelved and missing from `KEPT_GODS` in `tools/moves_sheet.py`. Current code: desert_god is **not** in SHELVED_GODS (game_data.gd:35-36), and the MAP says it is built. `tools/moves_sheet.py` **not found** in `tools/` (only blender, build_model.py, build_monster.py, open_editor.bat, pixelfx_scene.py, play.bat, run_tests.bat, run_tests.py, sculta). Ticket 01 and the sheet script are stale or missing.
4. **Spreadsheet:** MAP and tickets refer to `god_abilities.xlsx`; CLAUDE.md says "There is no spreadsheet here; edit the JSON directly." No `.xlsx` in git (`git ls-files | grep xlsx` empty). **UNCHECKED** whether a copy exists outside git.
5. **Slide time:** two tuning fields, `slide_duration` 0.6 (T:74) and `slide_time` 0.4 (T:454). **UNCHECKED** which is used where.
6. **Cleave ring:** council 2026-12-18 dropped the ring (ticket 22). `cleave.gd` exists (235 lines); whether the ring code is removed **UNCHECKED**.
7. **Audit line references are stale:** audit-swarm B6 `player.gd:1013` (now `lunge()` at 1121); B8 `player_input.gd:9` (now 11-13). Audit B5 cites `player.gd:1326` (now `_update_aim` area at 1304; **UNCHECKED** which line holds the enemy scaling).
8. **Moveset MAP says all 5 slots built for 5 gods (2026-12-05); ticket 01 says 13 "reuse", 5 "new", and all five Sand moves need work.** Tickets are closed; the MAP "Built" line is later. Treat the MAP as the newer claim, but no test list per move was checked.
9. **Ride ultimates steering** (MAP): "WASD steers relative to the camera". Code not checked (UNCHECKED).
10. **Ember Dash trail** (ticket 01): visual only, does not burn later arrivals. Fix not confirmed.

## Unchecked list (what I did not verify)

- Jump buffer and early-release hop (ticket 31) exist or not.
- Dodge start and `_slow_near` literal numbers.
- Which `slide` time is used.
- `parry_for_all` setters.
- Lock-on existence in any other file (grep only found "unlocked"/"locking").
- Camera default view (`first_person` at startup).
- Potion handler (H) anywhere.
- `hit_stop` location (combat.gd not read line by line).
- Knife and homing knife tuning fields.
- `mount.gd` tuning fields and the mount's `T` fields.
- Ledge grab logic in player.gd.
- Race list (races.json) for angel/bird; whether they are kept.
- Whether `cleave.gd` still has the ring.
- Ride steering code (snake and demon).
- Per-class weapon rows beyond Barbarian.
- Exact test function names for most systems (only file counts from grep).
- Valley-only vs arena-only for: chain, grab, cleave, god moves, knife, spyglass.
- `spell_cooldown_scale` scope.
- Whether any hard-coded number in `player.gd` beyond those cited (not read line by line; 2172 lines).

## Questions for the user (unanswered; design or intent)

1. **Lock-on:** the request lists "lock-on" for the camera. There is none in code. Is lock-on wanted now, or is it a 2.0 item?
2. **Potion (H):** the key exists but nothing uses it. Build it, or remove the binding?
3. **Vault and spyglass:** no real tests. Keep them as shipped, or should the 2.0 plan add tests?
4. **Parry:** only Guardian parries. Should parry be open to every class (the `parry_for_all` flag)?
5. **Double jump:** keep the height as 13 (`double_jump_up`), or the 12 the ticket names?
6. **Cleave ring:** confirm the ring is gone for v1 (council said yes; code status unknown).
7. **Slide:** which of the two slide times should stay?
8. **Sand (desert_god):** it is kept (MAP) but the old ticket said shelved. Confirm kept for 2.0.
9. **Bestiary and arena kills:** should arena kills count (audit item 16)?
10. **Feel numbers in code:** should element reaction numbers move into combat_tuning.tres now or in 2.0 (CLAUDE.md rule says they belong there)?

