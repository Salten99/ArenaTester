# Lane N: bugs and risks (Stage 0), read-only check on valley-mode at 8fdcb77

Read-only. Nothing in game/ or tools/ was changed, no Godot run. "Today" means the code as it is at 8fdcb77.
Status key: FIXED (commit named), CONFIRMED (bug is in the code today, path given), REFUTED (checked, not a bug),
DECIDED (user decided, code kept as is or changed per the decision), LEFT (open, waiting for the user),
UNCHECKED (not verified today; the source is named).
Kind: BUG = pure bug, no design call needed; DESIGN = needs a balance or feel call from the user.

## Summary counts

Rows in the table: 74. Counted by the status text in each row (first word):

| Status | Rows |
|---|---|
| FIXED (RULE-1 is fixed in part, counted here) | 27 |
| DECIDED (user decision, kept or changed) | 2 |
| REFUTED | 13 |
| CONFIRMED, still open | 7 |
| LEFT for the user | 12 |
| UNCHECKED | 10 |
| Other (LEAN-3 partly done, NOTE-1 a count note, and one row with a partial status) | 3 |

Pure bugs versus design calls: most open rows are DESIGN (LEFT, DECIDED, and the look calls in SCALE-7 and HO-*).
The open pure bugs are SCALE-1, SCALE-2, SCALE-3, SCALE-5, SCALE-6, SCALE-8, TEST-1, TEST-2, TEST-3, BL-1,
and the latent RISK-1, RISK-4, B11 and B14b.

## The table

Source keys: SW = docs/archive/council/audit-swarm-2026-12-18.md; BL = docs/archive/council/baseline-2026-12-18.md;
A19 = docs/archive/AUDIT_2026-12-19.md; A19b = docs/archive/AUDIT_2026-12-19b.md; HO = HANDOFF.md; GL = git log since 2026-12-16.

| id | area | one-line description | code location today | status | kind | test that could prove it (not written) |
|---|---|---|---|---|---|---|
| B1 | waves | Wave mix gives 1-2 beast-men and 2-4 shields a wave, not the commented 1 in 4 | game/scripts/arena/endless_arena.gd:22, 42-51, 109-112 | DECIDED: user kept today's mix (SW decision); comments now say 1-2 and 2-4 | DESIGN | none needed; a wave-mix count test already exists in spirit (BL table) |
| B2 | combat | Statuses thorns, drain, blood, death, turn, light, dark, air have no code | no `"thorns"` or `"drain"` string in game/scripts (grep 0 hits); status hooks at game/scripts/combat/status_effects.gd:_on_applied | REFUTED for play (SW Lane B): only shelved gods' abilities use them. Code gap is real if those gods return | DESIGN (if gods return) | a test that applies each status id from data/*.json and checks it does something; only needed when those gods come back |
| B3 | combat | Ignite splash includes the target (double hit) | game/scripts/combat/element_reactions.gd (Ignite radius call, Shatter excludes target and hits it separately) | REFUTED (SW Lane B): the target is hit once by the reaction in every case | BUG if it were true | n/a |
| B4 | combat | Ice at 3 stacks re-freezes on every Ice hit | game/scripts/combat/status_effects.gd:~126-135 (`active["ice"].stacks = 0` after the freeze) | FIXED: d1045ed (user decision: reset like Void) | DESIGN (decided) | test_review_decisions (d1045ed) |
| B5 | player | Held minion takes unscaled enemy damage; you take enemy_damage_scale | game/scripts/player/grabber.gd:246 (comment), game/scripts/player/player.gd:1443 (scale applies to player) | DECIDED: user kept full damage for the minion; code unchanged, comment says so | DESIGN | none (intentional) |
| B6 | player | Overlapping lunges: second lunge() doesn't kill the first tween | game/scripts/player/player.gd:1121-1126 (`_lunge.kill()` added) | FIXED: eac348d (test_review_lane_b) | BUG | n/a |
| B7 | player | Slide-key dash tap shorter than one physics tick is lost | game/scripts/player/player_input.gd:25 | REFUTED (SW Lane B): only a press and release inside one 17 ms tick; human taps are longer | BUG (minor) | n/a |
| B8 | player | Wheel scroll while dead reels the chain in on respawn | game/scripts/player/player_input.gd:9 | REFUTED (SW Lane B): dead player never reads input; retry makes a new PlayerInput | BUG | n/a |
| B9 | spells | Tapped Signature/Special uses the raw camera point (up to 120 m) | game/scripts/player/player.gd:345 and 1311, 1339 now pass through aim_target (1387-1398, clamps to aim_reach) | FIXED: d1045ed (user decision: tap limited to range) | BUG | a test that taps a blast ability aimed 100 m away and checks the landing point is within range_m |
| B10 | spells | Crits only via make_hit; god moves, burn ground, fire trail, ice patch never crit | game/scripts/player/god_moves.gd:43-46 (_hit calls player.make_hit), player.gd:1151-1163 (make_hit, roll_crit) | FIXED: d1045ed (user decision: god moves crit) | BUG | a test with a forced crit chance that checks a god-move hit sets is_crit |
| B11 | spells | Storm cage bolt overflow dropped (b.f = 0.0), speed compounds | game/scripts/player/spells.gd:897-898; game/scripts/combat/combat_tuning.gd:434 (cage_speedup = 1.0) | REFUTED at shipped tuning (SW Lane B). Latent: if cage_speedup is raised above 1.0 the speed compounds | BUG (latent) | a test with cage_speedup 1.2 that checks bolt speed stays capped |
| B12 | spells | Fire ultimate fallback parents dragons under a plain Node | ability_runner.gd:158 not re-read today | REFUTED (SW Lane B): fallback only runs with no effects root, never in an arena | BUG (if reached) | n/a |
| B13 | enemies | Refused shooter walks in instead of waiting | game/scripts/enemies/enemy.gd:~481-484 (ranged in range now holds, state WAIT); crowd_director.gd request_token still refuses shooters; full() (crowd_director) counts melee only and is called at enemy.gd:484 | FIXED: d1045ed (user decision: hold at range). full() still counts melee only (a shooter at range hits the WAIT branch first, so no visible effect) | BUG | a headless test with max_ranged_attackers reached and a shooter in range: it stays in WAIT |
| B14 | enemies | Global randi() sets each unit's think timing (breaks RunRng replay) | game/scripts/enemies/enemy.gd:247 now `RunRng.randi_range(0, 11)` | FIXED: 9849baa (lane A; test fails on old code) | BUG | n/a. Still global random elsewhere, see the next row |
| B14b | seeded replay | Other global randi/randf in gameplay-adjacent code: ability_runner.gd:181-197 (weave side and phase), spells.gd:874 and 939 (pillar pick, comment says visual only), player.gd:2075 (jump clip set) | as listed | UNCHECKED whether each one changes gameplay (ability_runner weave and spells pillar pick may) | BUG if gameplay | a seeded run replayed at two frame rates and compared hit lists |
| B15 | visuals | Bird wing tracks removed from a shared Animation resource | game/scripts/visual/beast_model.gd:249-260 | REFUTED (SW Lane B): clips are per file; every user has the same wings | n/a | n/a |
| B16 | data | DataCheck validates by_id while rows() drops shelved rows | not re-read | REFUTED as bug (SW: intended, game_data.gd says so) | n/a | n/a |
| R1 | enemies | Killed enemy can get back up | not re-read | REFUTED (SW) | n/a | n/a |
| R2 | spells | _sand_fist .mesh on Node3D var may not compile | not re-read | REFUTED (SW): suite compiles and passes | n/a | n/a |
| RISK-1 | status | stone and ice hooks call has_method on a possibly null parent | game/scripts/combat/status_effects.gd:122 and 127 (`get_parent()` then has_method) | REFUTED (BL Lane A): StatusEffects is always a child of its character | BUG (latent) | a test that removes the parent then fires the hook; currently not needed |
| RISK-2 | spells | _update_magma reads player after it may be freed | game/scripts/player/spells.gd:~206-212 now checks `_alive(player)` before use | REFUTED (BL Lane A): Spells is freed with the player; the guard is also there now | n/a | n/a |
| RISK-3 | visuals | element_fx AnimatedSprite3D with null SpriteFrames breaks play | game/scripts/combat/element_fx.gd:368-376 (`sprite_frames != null` check) | FIXED: 9849baa (lane A test) | BUG | n/a |
| RISK-4 | enemies | far_crowd divide by zero on empty skinned surface | game/scripts/enemies/far_crowd.gd: `per := b.size() / verts.size()` (inside the skin branch, no guard seen on the lines read) | REFUTED (BL Lane A): Godot meshes can't hold a surface with no vertices. Code has no guard, so it still depends on that engine rule | BUG (latent) | a test building a skinned mesh with zero vertices |
| SCALE-1 | vfx | One Label3D + tween per hit, no cap | game/scripts/combat/vfx.gd:54-; called per hit from game/scripts/autoload/combat.gd:162 | CONFIRMED (no cap in the code read) | BUG (perf) | count Label3D nodes after 500 hits in a headless test |
| SCALE-2 | vfx | Blood: per-hit particles, stains and raycasts with no budget | game/scripts/combat/vfx.gd:78-156 (range only; not re-read in full) | UNCHECKED | BUG (perf) | frame time with 400 hits per second (test_performance family) |
| SCALE-3 | vfx | ring, burst, bolt, blood_splat, blood_pool build a new mesh each call | vfx.gd (not re-read) | UNCHECKED | BUG (perf) | allocation count over a loop of 100 calls |
| SCALE-4 | HUD | Hidden stats formatted every frame; waves.alive() called twice per frame | game/scripts/ui/hud.gd:211, 213 (one alive() call per branch) | UNCHECKED for "twice"; one call per branch confirmed | BUG (perf, minor) | n/a |
| SCALE-5 | visuals | _snake_tube allocates ~2,300 arrays per frame during Ice Snake | not re-read | UNCHECKED | BUG (perf) | a frame-time test during the snake ride |
| SCALE-6 | visuals | find_bone("upperarm.l") per frame per model for left-hand IK | not re-read | UNCHECKED | BUG (perf) | profile a 40-enemy test |
| SCALE-7 | visuals | element_skin.gdshader 27-cell 3D Voronoi per pixel (Fire avatar only) | shader not re-read | UNCHECKED | DESIGN (look) | GPU profile; no headless test |
| SCALE-8 | waves | Reinforcement reserve grows 1 token per 12 s while a wave stalls | not re-read | UNCHECKED | BUG (minor) | a timed test with a stalled wave |
| TEST-1 | tests | test_controls_rebind: final check has `or file_exists` escape and reads the player's real controls | game/tests/tests_arena.gd:256 (`or FileAccess.file_exists(Controls.SAVE_PATH)`) | CONFIRMED, still there | BUG (test) | a test that fails when the save file is absent |
| TEST-2 | tests | Wall-clock wait in tests | game/tests/tests_arena.gd:475 (`OS.delay_msec`) | CONFIRMED, still there | BUG (test) | none; change to frame waits |
| TEST-3 | tests | Real-time timer wait in tests | game/tests/tests_spells.gd:771 (`create_timer(cloud.lifetime + 0.4)`) | CONFIRMED, still there (a scene timer, not OS wall-clock; the SW wording "real-time" is slightly off) | BUG (test) | none |
| TEST-4 | tests | test_runner.gd keeps a hand list of ~120 names; a forgotten name never runs | game/tests/test_runner.gd (list not re-counted) | UNCHECKED for count; the risk is structural (CONFIRMED by design of list) | BUG (test) | a check that every test_* function is in the list |
| TEST-5 | tests | No test for HUD timers, status rules, Ignite/Ice, ranged token, wing mutation | n/a | CONFIRMED gap (SW) for the items with no test listed; Ice reset now has test_review_decisions | BUG (coverage) | per item |
| RULE-1 | tuning | Hard-coded feel numbers outside combat_tuning.tres | 43 moved in 90aadb7 (lane C); about 80 bare numbers remain in god_moves, spells, element_fx, vfx and others (SW) | FIXED in part: 90aadb7 (43); the rest UNCHECKED count | BUG (rule break) | test that each named tuning value is unchanged (exists for 43) |
| LEAN-1 | lean | races.json 24 stat columns unread; more unread columns in gods, units, weapons, abilities | game/data/*.json (not counted today) | LEFT: user kept every races.json column (SW Lane D) | DESIGN | grep per column |
| LEAN-2 | lean | Dead Rings shape (_rings + tuning exports) | not re-read | LEFT/UNCHECKED: user kept Rings spell (SW Lane D) | DESIGN | grep |
| LEAN-3 | lean | Dead branches and duplicates listed in SW (_boosted target, look vector, crosshair, hit-pose block, etc.) | several | Partly done in Lane D; the rest kept on purpose (SW) | BUG (hygiene) | n/a |
| LEAN-4 | lean | Hand-run tool scenes in game/tests (about -600 lines) | game/tests/*.gd | LEFT: user kept all 9 tool scenes (SW Lane D) | DESIGN | n/a |
| A19-1 | valley | Small XP shares rounded to 0 | game/scripts/progression/level_system.gd:27 and add_xp | FIXED: 6c4b096 | BUG | n/a |
| A19-2 | valley | Tribe you wronged never becomes an ally | game/scripts/world/diplomacy.gd:22 | FIXED: 6c4b096 | BUG | n/a |
| A19-3 | save | Broken main save could delete a good .tmp | game/scripts/run/save_system.gd:_read | FIXED: 6c4b096; A19b notes it tries the main file first, then .tmp (same result) | BUG | n/a |
| A19-4 | valley | Merge lost helper calls: water monsters on land, mount flanking, valley spawns on roofs and water | game/scripts/enemies/enemy.gd, game/scripts/arena/wave_director.gd | FIXED: 6c4b096 | BUG | n/a |
| A19-5 | valley | Minigun demon crash with no model; empty node leak; lambda on freed demon | game/scripts/enemies/enemy.gd:_spin_barrels | FIXED: 6c4b096 | BUG | n/a |
| A19-6 | combat | Crit: blows used level-ups and gifts; burning ground and hazards used base 5% | game/scripts/player/player.gd:1151-1163 (roll_crit) | FIXED: 6c4b096 (and d1045ed for god moves) | BUG | n/a |
| A19-7 | combat | Masterwork's Fire part never called | game/scripts/combat/godly_gift_manager.gd:ultimate_status; AbilityRunner._add_status | FIXED: 6c4b096 | BUG | n/a |
| A19-8 | combat | Hurt Shield grew without cap | game/scripts/combat/godly_gift_manager.gd:~318 | FIXED: 6c4b096 (cap at max health) | BUG | n/a |
| A19-9 | valley | Encounters could pay out twice | game/scripts/world/encounter_system.gd:finish | FIXED: 6c4b096 | BUG | n/a |
| A19-10 | run | Resume and new run picked the sidearm by different rules | game/scripts/autoload/run.gd:resume | FIXED: 6c4b096 | BUG | n/a |
| A19-11 | combat | Multi-hit spells wasted hits on the dead | game/scripts/player/ability_runner.gd:_multi_hit | FIXED: 6c4b096 | BUG | n/a |
| A19-12 | spells | Barrage and Sand Demon used global randf | game/scripts/player/spells.gd:381, 573 (RunRng now) | FIXED: 6c4b096 (Fire ultimate dragon paths stay on randf: looks only) | BUG | n/a |
| A19-13 | combat | Status loop read removed statuses | game/scripts/combat/status_effects.gd:_physics_process | FIXED: 6c4b096 | BUG | n/a |
| A19-14 | hygiene | Dead code removed (_practice_offer_gods etc.) | several | FIXED: 6c4b096 | BUG (hygiene) | n/a |
| A19-15 | valley | Villagers' cheer does nothing: no cheer, wave or fold-arms clip loaded | game/scripts/enemies/enemy.gd:2051 (cheer), game/scripts/valley/valley.gd:1114 (caller) | LEFT: user to choose a clip or drop it (A19 item 15). Clip load not re-checked | DESIGN | a valley fight win test that checks a clip plays |
| A19-16 | valley | Play kills don't fill the bestiary | game/scripts/arena/arena.gd:473 (`if not Run.active ...`) | LEFT: design choice (A19 item 16) | DESIGN | n/a |
| A19-17 | combat | storm_tempest "ultimate lasts 30% longer" never offered | game/scripts/combat/godly_gift_manager.gd:162 is_implemented gate | LEFT (hidden on purpose; building it is new work) | DESIGN | n/a |
| A19b-1 | input | Valley printed an engine error on most key presses (debug_teleport action missing); F10/F12 did nothing | game/scripts/valley/valley.gd:_unhandled_input; autoload/controls.gd | FIXED: eabcdda (test_input_actions_registered) | BUG | n/a |
| A19b-2 | valley log | A fight you died in was never logged as lost | game/scripts/valley/valley.gd:_on_player_died | FIXED: eabcdda (test_fight_death_is_logged) | BUG | n/a |
| A19b-3 | seeded replay | Endless wave ramp ran on drawn frames, not physics ticks: seeds differ by frame rate | game/scripts/arena/endless_arena.gd (ramp) | FIXED: eabcdda (test_wave_ramp_on_physics_ticks) | BUG | n/a |
| A19b-4 | log | Playtest overlay update logged an error every frame if its setup failed | game/scripts/autoload/playtest.gd:_process | FIXED: eabcdda (test_playtest_frame_without_overlay) | BUG | n/a |
| A19b-5 | hygiene | Unused HORDE_ROW constant | game/scripts/world/evil_tribe.gd | FIXED: eabcdda | BUG (hygiene) | n/a |
| A19b-6 | visuals | In the air the player always plays Jump_Idle; _air_clip has no caller | game/scripts/player/player.gd:2115 (_air_clip, only definition found by grep) | LEFT: user to restore jump clips or delete _air_clip (confirmed, 0 callers) | DESIGN | grep test: no function without a caller (for this one) |
| A19b-7 | visuals | No-zero-scale fix applies to every animation clip, not only Spawn clips | game/scripts/visual/character_model.gd:1264, 1281 (_no_zero_scale) | LEFT: user to choose all clips or only Spawn_Ground (fix itself in cdc94fc) | DESIGN | a clip with a bone at zero scale on purpose |
| A19b-8 | playtest log | Shrine wake logged as "run ended (died)" then a new run | game/scripts/autoload/playtest.gd:death; valley.gd:_on_player_died | LEFT: user's choice (A19b item 8) | DESIGN | n/a |
| A19b-9 | recap | Deaths, dungeons, camps counted but not in the recap | game/scripts/flow/run_director.gd:436 RECAP list has no deaths row | CONFIRMED open (list read today); the choice to add is LEFT | DESIGN | n/a |
| HO-1 | valley | Fists in the valley's starting-weapon pick (5 choices) | not checked today | LEFT (HANDOFF open question) | DESIGN | n/a |
| HO-2 | valley | Tower climb gap raised 3.6 to 4.3 m | not checked today (value in tuning or valley scripts) | UNCHECKED (applied per HANDOFF) | DESIGN | a jump test |
| HO-3 | valley | Valley animation picks removed; swim and emote clips may show plain | not checked today | LEFT (play-test needed) | DESIGN | n/a |
| HO-4 | valley | Retro screen filter off; valley ground still uses grit texture | not checked today | LEFT (look call) | DESIGN | n/a |
| BL-1 | tests | test_tutorial flaky in the full suite (drop kick passes, a weapon lies ready; random seed moves weapons) | test_tutorial (BL "found on the way"); the check now prints step and weapon | CONFIRMED flaky (BL, 1 of 4 full runs); no fix yet | BUG (test) | run the tutorial test 20 times with fixed seeds to find the one that fails |
| NOTE-1 | tests | GDScript count changed; BL said 23,418 lines in game/**/*.gd | git ls-files 'game/**/*.gd' today = 40,039 lines (includes tests) | counted differently from BL (BL counts game scripts only, probably); not a bug | n/a | n/a |

## Notes

- Fixed in the last 3 days (GL): 9849baa, eac348d, d1045ed, 6c4b096, eabcdda, cdc94fc (stretched mesh), 38231c8 (Cleave restored after the valley merge), 383bdfc (arena wins where the valley leaked into the arena).
- The valley merge (9a1557f .. 383bdfc) is where most of the open merge damage came from. A19 and A19b both say the merge kept helpers and lost their callers. Only _air_clip was left with no caller (A19b-6) among the ones the second pass checked. A full grep for callerless functions is not done (**unchecked**).
- Crash and freed-node risks found on the way: RISK-1 (null parent hook, latent), RISK-4 (divide by zero, relies on the engine rule), and the global random calls in B14b. The blood and damage-number paths (SCALE-1, SCALE-2) have no per-frame cap.
- Counts above come from the table rows. A row is one status even if it has notes.

## Unchecked list

- SCALE-2, SCALE-3, SCALE-5, SCALE-6, SCALE-7, SCALE-8: need a read of vfx.gd, the ice snake code, element_skin.gdshader and the reinforcement code.
- B12 (ability_runner.gd:158), R1, R2, B16 and LEAN-2: not re-read today, status copied from SW.
- B14b: whether each global random call changes gameplay.
- A19-15 clip load: whether any cheer clip is loaded today.
- HO-2 to HO-4: values and clip lists not re-read.
- TEST-4: count of names in test_runner.gd.
- RULE-1: the exact remaining count of bare numbers.
- Callerless-function check for the whole game (only _air_clip checked).
- Full play-test: nothing played; only static reading.

## Questions for the user

1. SCALE-1 and SCALE-2: is a cap on damage numbers and blood particles wanted, and what cap? (a feel and look call)
2. B2: if the shelved gods (thorns, drain, blood, death, turn, light, dark, air) are going to come back in 2.0, the status rules must be built first. Do you want them in 2.0 scope?
3. A19-15: load a cheer clip (for example UAL2_Idle_FoldArms_Loop) or drop the feature?
4. A19b-6: restore the jump clips in the air, or delete _air_clip?
5. A19b-7: should the no-zero-scale fix apply to all clips or only Spawn_Ground?
6. A19b-9: add deaths and other counted numbers to the recap?
7. A19-16: should Play kills fill the bestiary?
8. A19-17: build "ultimate lasts 30% longer", or leave it hidden?
9. HO-1: drop fists from the valley's starting-weapon pick?
10. HO-3 and HO-4: play-test decisions on swim and emote clips, and on the retro filter.
