# Audit swarm, 2026-12-18: merged findings

Seven read-only auditors, one per area. Claude spot-checked the riskiest claims; status shown as
CONFIRMED (checked), REFUTED (checked, false), or UNVERIFIED (auditor's word only).
Already fixed earlier the same day (commit 6bd59df): stale moves spreadsheet, test-runner timeout,
exit-gate run log, jail file cache, wave ramp alive() check.

## Bugs and inconsistencies
| # | Area | Finding | Status |
|---|---|---|---|
| B1 | Arena | wave_units: brute/shooter/tough branches run before darter and shield, so waves get 1-2 beast-men instead of ~1 in 4, and 2-4 shields (wave 10: 43 enemies, 2 darters, 13 shooters). Fix is a balance call. | CONFIRMED (recomputed) |
| B2 | Combat | Statuses applied by abilities have no code: thorns (20% reflect), drain (heal 10%), and rows blood, death, turn, light, dark, air do nothing. | UNVERIFIED |
| B3 | Combat | Ignite reaction splash includes the target (double hit); Shatter, Arc and Eruption exclude it (element_reactions.gd:39). | UNVERIFIED |
| B4 | Combat | Ice at max stacks re-freezes on every Ice hit (never resets like void does), status_effects.gd:114. | UNVERIFIED |
| B5 | Player | A held minion takes unscaled enemy damage; you take enemy_damage_scale x (grabber.gd:259 vs player.gd:1326). | UNVERIFIED |
| B6 | Player | Overlapping lunges: second lunge() doesn't kill the first tween, both move the body (player.gd:1013). | UNVERIFIED |
| B7 | Player | Slide-key dash tap shorter than a physics tick is lost (player_input.gd:25). | UNVERIFIED |
| B8 | Player | Wheel scroll while dead carries over and reels the chain in on respawn input (player_input.gd:9). | UNVERIFIED |
| B9 | Spells | Tapped Signature/Special passes the raw camera point (up to 120 m), the held path clamps to aim_reach (player.gd:292). abilities.cast may clamp anyway. | PLAUSIBLE |
| B10 | Spells | Crit rolls only through make_hit; GodMoves hits, burn ground, fire trail, ice patch never crit. | UNVERIFIED |
| B11 | Spells | Storm cage bolt overflow dropped (b.f = 0.0), speed compounds; bolt can stall at a pillar. | UNVERIFIED |
| B12 | Spells | Fire ultimate fallback parents dragons under a plain Node (ability_runner.gd:158). | UNVERIFIED |
| B13 | Enemies | full() counts only melee holders, request_token also refuses shooters: a refused shooter walks in instead of waiting (crowd_director.gd:75 vs 46). | UNVERIFIED |
| B14 | Enemies | Global randi() sets each unit's think timing (enemy.gd:239), breaking the RunRng replay rule. | CONFIRMED (seen) |
| B15 | Visuals | Bird wing tracks removed from a shared Animation resource: affects every instance of that .glb (beast_model.gd:270). | UNVERIFIED |
| B16 | Data | DataCheck validates against by_id (keeps shelved rows) while rows() drops them. | UNVERIFIED |
| R1 | Enemies | "A killed enemy can get back up" | REFUTED (_think skips the throw update for a dead ragdoll; the capsule path checks `not dead`) |
| R2 | Spells | "_sand_fist assigns .mesh to a Node3D-typed var, may not compile" | REFUTED (suite compiles and passes) |

## Risks (crash or freed node)
- status_effects.gd:110/117 stone and ice hooks call has_method on a possibly null parent.
- spells.gd _update_magma reads player.global_position after the player may be freed.
- element_fx.gd:375 AnimatedSprite3D with null SpriteFrames breaks play_own.
- far_crowd.gd:245 divide by zero for an empty skinned surface.

## Scale and speed
- Damage numbers: one Label3D + tween per hit, no cap (vfx.gd:54).
- Blood: per-hit particles + stains + raycasts with no per-frame budget (vfx.gd:78-156).
- ring/burst/bolt/blood_splat/blood_pool build a new mesh each call; others are cached.
- HUD formats hidden stats every frame and calls waves.alive() twice per frame.
- _snake_tube allocates ~2,300 small arrays per frame during the Ice Snake ride.
- find_bone("upperarm.l") per frame per model with left-hand IK.
- element_skin.gdshader 27-cell 3D Voronoi per pixel (Fire avatar only).
- Reinforcement reserve grows 1 token / 12 s while a wave stalls (strings, tiny).

## Tests
- test_controls_rebind: final check has an `or file_exists` escape hatch, and it loads the player's real controls.cfg.
- Wall-clock waits: tests_arena.gd:450 OS.delay_msec, tests_spells.gd:771 real-time timer.
- No test: HUD message timers, status rules above, Ignite/Ice rules, ranged token refusal, wing mutation, uncapped effect paths.
- test_runner.gd keeps a hand list of ~120 test names (all present today); a forgotten name never runs.

## Lean (delete, merge)
- races.json: 24 stat columns unread since races lost stats (2026-11-24), about -480 JSON lines. More unread columns in gods, units, weapons, abilities (some are design notes).
- Dead "Rings" shape: _rings + 2 tuning exports, no row uses it (~-35).
- Dead branches: _update_cage bounce refill; _slam redundant test; FireDragon tint path; _boosted's unused target param (~9 callers); ArenaMenu.is_open (tests only); player_intent.ultimate_released (no reader); _flat_gap (one caller).
- Duplicates: look vector built 4x (player, chain x2, grabber); max hp/stamina formula 2x; crosshair raycast near-copy; hit-pose block 2x in enemy.gd; drop mesh/material in Vfx and ElementFx; stalagmite mesh in UltimateFx and Spells; TestArena/TutorialArena loadout-skip wrapper; Arena/EndlessArena _on_player_died.
- Hand-run scenes in game/tests (clip_probe, *_shots, retarget_*, fx_preview, art_checklist, anim_library): load fine, not wired to the runner; user must say which are still used (~-600).
- Lean total claimed: roughly -150 gd lines plus -540 JSON lines, plus up to -600 if hand-run scenes go.

## Rule breaks (project rule: feel numbers belong in combat_tuning.tres)
Hard-coded feel numbers in grabber.gd, chain.gd, player.gd, camera_rig.gd, enemy.gd (charge, poise, ram, death launch, large resist), endless_arena.gd (HEALTH_MULT, COUNT_MULT, RAMP_EVERY, PACE, WAVE_GAP), arena_hazard.gd, god_moves.gd, witch_circle.gd, spells.gd, element_fx.gd, vfx.gd. Roughly 80 numbers. Moving them is net zero lines but makes them tunable.

## Docs
CLAUDE.md, ARCHITECTURE.md, CODE_MAP.md spot-checked: ON_FIELD, autoload list, tuning counts match.

## Lane B results (2026-12-18, commit after 9849baa)
| # | Result |
|---|---|
| B6 overlapping lunges | CONFIRMED and FIXED. A second lunge 3 frames into the first threw the player (10.7, 0, -6.7) instead of (0, 0, 4); the first tween is now killed. Test: test_review_lane_b (fails on the old code). |
| B2 unhandled statuses | REFUTED for play today: thorns, drain, blood, death, turn, light, dark and air are only on shelved gods' abilities. They matter only if those gods come back. |
| B3 Ignite hits the target | REFUTED as an inconsistency: every reaction also hits the target (Shatter and Eruption do it with a separate call, Ignite through its radius). |
| B7 dash tap lost | REFUTED in practice: only a press and release inside one 17 ms physics tick is lost; human taps last far longer. |
| B8 wheel while dead | REFUTED: a dead player never reads input again, and "Try again" reloads the scene with a new PlayerInput. |
| B11 storm cage bolts | REFUTED at the shipped tuning: cage_speedup is 1.0, so speed never compounds; the dropped overflow is at most one tick of travel. |
| B12 fire ultimate fallback | REFUTED: the fallback only runs with no effects root, which is never the case in an arena. |
| B15 wing tracks | REFUTED as harmful: the clips are per model file, and every user of that file has the same wings. |
| B16 DataCheck and shelved rows | Intended: shelved rows stay loadable by id (game_data.gd says so). |
| Unseeded randomness in abilities | REFUTED as gameplay: the fire ultimate's main dragon lands on the spot at a fixed time; only the other dragons' paths and the spike looks are random (visual). |

### Confirmed, parked for the user (they change how combat plays)
- B4 Ice: at 3 stacks, every further Ice hit freezes again (status_effects.gd:114), so steady Ice hits keep an enemy frozen. Void, by contrast, resets at full stacks.
- B5 Held minion: an enemy blow it takes for you is dealt in full; the same blow on you is scaled by enemy_damage_scale (grabber.gd:259 vs player.gd:1326).
- B9 Tapped spells: a tapped Signature or Special that is a plain blast or leap lands at the camera point, up to 120 m away. Holding to aim clamps it to the ability's range_m (player.gd:292 passes the raw point; ability_runner.gd _cast_now uses it as is).
- B10 Crits: hits built by GodMoves (moves, burning ground, Fire dash trail, Ice patches) never crit; hits made through Player.make_hit roll base_crit_chance.
- B13 Shooter tokens: a shooter refused a token isn't sent to wait, because full() only counts melee holders. It keeps walking in until its kiting distance makes it back off.
- B1 Wave mix (from the swarm): 1-2 beast-men and 2-4 shields per wave instead of the commented 1 in 4.

## The user's decisions on the parked six (2026-12-18)
| # | Decision | Done |
|---|---|---|
| B4 Ice refreeze | Reset after a freeze, like Void | The stacks go to 0 on a freeze; the status (slow, Shatter, Arc) stays. A 0-stack tick deals nothing. |
| B5 Shield minion | Keep full damage | Comment in grabber.gd says it's on purpose. |
| B9 Tapped spells | Limit taps to range | A tap goes through aim_target, the same clamp as holding to aim. |
| B10 Crits | Let god moves crit | GodMoves._hit uses make_hit; Player.roll_crit is shared; a hazard you set rolls on each pulse. |
| B13 Shooters | Hold at range | A shooter in range with no turn waits where it stands. |
| B1 Wave mix | Keep today's mix | The comments now say 1-2 beast-men and 2-4 shields a wave. |
Test: test_review_decisions (all 5 checks fail on the old code).

## Lane C results (2026-12-18)
43 named feel constants moved into combat_tuning.gd, each with its old value; test_review_lane_c checks all 43 (it fails if one changes).
- Player: cast_hold_time, cast_clip_time, wall_grace, grab_clamp_time, lunge_time, perfect_dodge_window/_bonus/_buff_time.
- Enemies: poise_max/_rest/_recovery/_break_time, kite_near, charge_wind/_speed/_time/_cooldown, death_launch, ram_time/_radius/_min_speed/_min_power, enemy_item_throw_windup, thrown_stun, element_burst_radius, witch_circle_delay/_radius.
- Grab, crush and hurl: hurl_windup, crush_blood, hurl_up_share, hurl_boost, squeeze_heavies, grab_slam_radius/_push, chain_yank_time, chain_wall_slam_damage, chain_kick_lead.
- New group "Waves and arena hazards": wave_health_mult, wave_count_mult, wave_ramp_every, wave_gap, hazard_fire_radius, hazard_burn_every.
Left as constants on purpose: collision layers, gravity, model and rope geometry, draw and update ranges, wave slot rules (CASTER_FROM and the like, which the B1 decision kept), ability_runner's own LUNGE_TIME (0.18, the leap's).
Not moved yet: bare numbers inside functions (god_moves, spells, element_fx, vfx). They have no name to move, so each needs a name chosen first.

## Lane D results (2026-12-18)
Deleted (grep-proven dead, nothing plays differently):
- PlayerIntent.ultimate_released: written by the input, never read (the test set it too; now it just lets go).
- FireDragon.build's tint path: its only caller never passes a tint (the lightning dragons that used it are gone).
- The storm cage's bounce refill: a cage starts with all cage_max_bolts bolts and never loses one, so "add one when below the cap" never ran; the loop's copy of the list went with it.
Kept by the user: the Rings spell (Lava Ripple, Ring of Ice), every races.json column, and all 9 hand-run tool scenes.
Not done, checked:
- _boosted's unused target: dropping it leaves make_hit's target unused in turn (14 callers); not worth the churn.
- Look vector "4x": only Player.look_direction exists now. Arena/EndlessArena _on_player_died: an override, not a copy. Max health and stamina: one line each in setup and _on_stats_changed, which do different things (fill up vs keep the fraction).
- Crosshair raycast, hit-pose block, drop and stalagmite meshes, loadout-skip wrapper: near-copies that differ in their details; merging them adds a helper for each, so they stay.
